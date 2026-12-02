variable "region" {
  type = string
}

variable "env" {
  type = string
  validation {
    // for now
    condition     = contains(["dev"], var.env)
    error_message = "Variable `env` must be a valid environment."
  }
}

variable "java_version" {
  type    = number
  default = 11
}

variable "app_path" {
  type        = string
  description = "Path to the binary of the application."
}

variable "app_version" {
  type = string
}

variable "git_sha" {
  type = string
}

variable "github_org" {
  type = string
}

variable "github_repo" {
  type = string
}

variable "syft_bin" {
  type    = string
  default = null
}
