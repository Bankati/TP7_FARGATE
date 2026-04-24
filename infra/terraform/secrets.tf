resource "aws_secretsmanager_secret" "db_password" {
  name        = "${var.project_name}/db-password"
  description = "RDS password for TP7"
}

resource "aws_secretsmanager_secret_version" "db_password" {
  secret_id     = aws_secretsmanager_secret.db_password.id
  secret_string = var.db_password
}

resource "aws_secretsmanager_secret" "db_url" {
  name        = "${var.project_name}/database-url"
  description = "Full DATABASE_URL for ECS"
}

resource "aws_secretsmanager_secret_version" "db_url" {
  secret_id     = aws_secretsmanager_secret.db_url.id
  secret_string = "postgresql://tp7user:${var.db_password}@${aws_db_instance.main.endpoint}/tp7db?schema=public"
}
