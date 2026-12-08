variable "bucket_name" {
  type     = string
  nullable = false
  validation {
    condition     = length(var.bucket_name) < 64 && length(var.bucket_name) > 3
    error_message = "`bucket_name` must be between 3-63 characters."
  }
}

variable "kms_key_arn" {
  type        = string
  default     = null
  description = "CMK for SSE-KMS. null = SSE-S3 (AES256)."
}

variable "noncurrent_days" {
  type        = number
  default     = 90
  description = "Number of days until versioned data gets expired. Defaults to 90."
}

variable "newer_noncurrent_versions" {
  type        = number
  default     = 10
  description = "Number of versions to keep at all times. Defaults to 10."
}

variable "additional_policy_json" {
  type        = list(string)
  default     = []
  description = "List of additional policies to add to the buckets."
}
