resource "aws_secretsmanager_secret" "db_password" {
  name                    = "${local.name}/db-password"
  description             = "PostgreSQL password for the Tanay Gaikwad employee portal"
  recovery_window_in_days = 0 # Lab cleanup convenience; use 7-30 days in production.
  tags                    = local.common_tags
}

resource "aws_secretsmanager_secret_version" "db_password" {
  secret_id     = aws_secretsmanager_secret.db_password.id
  secret_string = var.db_password
}

resource "aws_db_instance" "main" {
  identifier              = "${local.name}-postgres"
  engine                  = "postgres"
  instance_class          = var.rds_instance_class
  allocated_storage       = var.rds_allocated_storage
  storage_type            = "gp3"
  storage_encrypted       = true
  db_name                 = var.db_name
  username                = var.db_username
  password                = var.db_password
  db_subnet_group_name    = aws_db_subnet_group.main.name
  vpc_security_group_ids  = [aws_security_group.rds.id]
  publicly_accessible     = false
  multi_az                = false # Lab cost choice; enable in production.
  backup_retention_period = 1
  deletion_protection     = var.rds_deletion_protection
  skip_final_snapshot     = true # Lab cleanup convenience; disable in production.
  apply_immediately       = true

  tags = merge(local.common_tags, { Name = "${local.name}-postgres" })
}
