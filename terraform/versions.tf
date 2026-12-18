terraform {
  # use_lockfile (S3-native state locking) needs Terraform 1.10+; 1.11+ recommended.
  required_version = ">= 1.11.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }

  # Partial backend configuration.
  # The bucket name is NOT hard-coded: Terraform backends cannot use variables
  # or resources, so scripts/lib/tf-backend.sh creates the bucket automatically
  # (cm-tfstate-<your-account-id>-<region>), writes terraform/backend.hcl and
  # runs: terraform init -reconfigure -backend-config=backend.hcl
  # No manual S3 bucket creation and no <account-id> editing is needed.
  backend "s3" {
    key          = "tanay-gaikwad/terraform.tfstate"
    region       = "ap-south-1"
    encrypt      = true
    use_lockfile = true
  }
}
