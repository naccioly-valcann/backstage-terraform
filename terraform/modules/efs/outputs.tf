output "file_system_id" {
  description = "ID do EFS file system"
  value       = aws_efs_file_system.this.id
}

output "file_system_arn" {
  description = "ARN do EFS file system"
  value       = aws_efs_file_system.this.arn
}

output "postgres_access_point_id" {
  description = "ID do access point usado pela task definition do Postgres (efsVolumeConfiguration.authorizationConfig.accessPointId)"
  value       = aws_efs_access_point.postgres.id
}

output "postgres_access_point_arn" {
  description = "ARN do access point do Postgres"
  value       = aws_efs_access_point.postgres.arn
}

output "mount_target_ids" {
  description = "IDs dos mount targets (um por subnet privada)"
  value       = aws_efs_mount_target.this[*].id
}
