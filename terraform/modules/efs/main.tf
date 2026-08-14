locals {
  common_tags = merge(
    {
      Project     = var.project_name
      ManagedBy   = "Terraform"
      Env         = "dev"
      Responsible = "devops"
    },
    var.tags
  )
}

resource "aws_efs_file_system" "this" {
  creation_token   = "${var.project_name}-efs"
  encrypted        = true
  performance_mode = "generalPurpose"
  throughput_mode  = "elastic"

  tags = merge(local.common_tags, { Name = "${var.project_name}-efs" })
}

resource "aws_efs_mount_target" "this" {
  count = length(var.private_subnet_ids)

  file_system_id  = aws_efs_file_system.this.id
  subnet_id       = var.private_subnet_ids[count.index]
  security_groups = [var.efs_security_group_id]
}

resource "aws_efs_access_point" "postgres" {
  file_system_id = aws_efs_file_system.this.id

  posix_user {
    uid = var.postgres_uid
    gid = var.postgres_gid
  }

  root_directory {
    path = var.postgres_access_point_path

    creation_info {
      owner_uid   = var.postgres_uid
      owner_gid   = var.postgres_gid
      permissions = "0700"
    }
  }

  tags = merge(local.common_tags, { Name = "${var.project_name}-efs-ap-postgres" })
}

resource "aws_efs_backup_policy" "this" {
  file_system_id = aws_efs_file_system.this.id

  backup_policy {
    status = var.enable_backup ? "ENABLED" : "DISABLED"
  }
}
