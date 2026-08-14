variable "project_name" {
  description = "alfaia"
  type        = string
}

variable "repository_name" {
  type        = string
  default     = "alfaia"
}

variable "image_tag_mutability" {
  type        = string
  default     = "MUTABLE"

  validation {
    condition     = contains(["MUTABLE", "IMMUTABLE"], var.image_tag_mutability)
    error_message = "image_tag_mutability deve ser MUTABLE ou IMMUTABLE."
  }
}

variable "scan_on_push" {
  type        = bool
  default     = true
}

variable "untagged_image_expiry_days" {
  type        = number
  default     = 3
}

variable "max_tagged_image_count" {
  type        = number
  default     = 15
}

variable "pull_principal_arns" {
  type        = list(string)
  default     = []
}

variable "push_principal_arns" {
  type        = list(string)
  default     = []
}

variable "tags" {
  type    = map(string)
  default = {}
}
