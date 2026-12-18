#!/usr/bin/env bash
# Sourced by scripts 02, 03, 05 and 11. Do not run directly.
#
# ensure_tfstate_backend : creates the S3 state bucket if missing (idempotent),
#                          then writes terraform/backend.hcl
# tf_init                : ensure_tfstate_backend + terraform init
# delete_tfstate_bucket  : empties (all versions) and deletes the bucket

_LIB_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TF_DIR="$(cd "$_LIB_DIR/../../terraform" && pwd)"

ensure_tfstate_backend() {
  REGION="${AWS_REGION:-ap-south-1}"
  ACCOUNT_ID="$(aws sts get-caller-identity --query Account --output text)" || {
    echo "❌ AWS credentials not working. Run: aws sts get-caller-identity" >&2; return 1; }
  BUCKET="${TFSTATE_BUCKET:-cm-tfstate-${ACCOUNT_ID}-${REGION}}"

  if [[ ! "$BUCKET" =~ ^[a-z0-9][a-z0-9.-]{1,61}[a-z0-9]$ ]]; then
    echo "❌ Invalid S3 bucket name: '$BUCKET'" >&2; return 1
  fi

  echo "🪣 Checking Terraform state bucket: $BUCKET"
  local out
  if out="$(aws s3api head-bucket --bucket "$BUCKET" --region "$REGION" 2>&1)"; then
    echo "   already exists"
  elif grep -qE "404|Not Found|NoSuchBucket" <<<"$out"; then
    echo "   not found → creating it"
    if [[ "$REGION" == "us-east-1" ]]; then
      aws s3api create-bucket --bucket "$BUCKET" --region "$REGION" >/dev/null
    else
      aws s3api create-bucket --bucket "$BUCKET" --region "$REGION" \
        --create-bucket-configuration LocationConstraint="$REGION" >/dev/null
    fi
    aws s3api wait bucket-exists --bucket "$BUCKET" --region "$REGION"
  else
    echo "❌ Cannot access bucket '$BUCKET':" >&2
    echo "   $out" >&2
    echo "   (403 = name taken by another account or no s3 permission; set TFSTATE_BUCKET to a different unique name)" >&2
    return 1
  fi

  # Always (re)apply hardening; every call is idempotent.
  aws s3api put-bucket-versioning --bucket "$BUCKET" --region "$REGION" \
    --versioning-configuration Status=Enabled
  aws s3api put-bucket-encryption --bucket "$BUCKET" --region "$REGION" \
    --server-side-encryption-configuration '{"Rules":[{"ApplyServerSideEncryptionByDefault":{"SSEAlgorithm":"AES256"}}]}'
  aws s3api put-public-access-block --bucket "$BUCKET" --region "$REGION" \
    --public-access-block-configuration BlockPublicAcls=true,IgnorePublicAcls=true,BlockPublicPolicy=true,RestrictPublicBuckets=true

  cat > "$TF_DIR/backend.hcl" <<HCL
bucket = "$BUCKET"
region = "$REGION"
HCL
  export TFSTATE_BUCKET="$BUCKET"
  echo "✅ State bucket ready: $BUCKET (wrote terraform/backend.hcl)"
}

tf_init() {
  ensure_tfstate_backend
  ( cd "$TF_DIR" && terraform init -input=false -reconfigure -backend-config=backend.hcl )
}

delete_tfstate_bucket() {
  local bucket="$1" region="${AWS_REGION:-ap-south-1}" payload
  echo "🧹 Emptying s3://$bucket (all versions and delete markers)..."
  while :; do
    payload="$(aws s3api list-object-versions --bucket "$bucket" --region "$region" --max-items 500 --output json \
      | jq -c '{Objects: ([(.Versions // [])[], (.DeleteMarkers // [])[]] | map({Key: .Key, VersionId: .VersionId})), Quiet: true}')"
    [[ "$(jq '.Objects | length' <<<"$payload")" -eq 0 ]] && break
    aws s3api delete-objects --bucket "$bucket" --region "$region" --delete "$payload" >/dev/null
  done
  aws s3api delete-bucket --bucket "$bucket" --region "$region"
  rm -f "$TF_DIR/backend.hcl"
  echo "✅ Deleted bucket $bucket"
}
