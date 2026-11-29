variable "region" {
  description = "AWS region for the provider and all resources."
  type        = string
  default     = "eu-central-1"

  validation {
    condition     = can(regex("^[a-z]{2}(-[a-z]+)+-[0-9]$", var.region))
    error_message = "region must be an AWS region name such as eu-central-1."
  }
}

variable "instance_type" {
  description = "SageMaker notebook instance type."
  type        = string
  default     = "ml.t2.medium"

  validation {
    condition     = can(regex("^ml\\.[a-z0-9]+\\.[a-z0-9]+$", var.instance_type))
    error_message = "instance_type must be a SageMaker instance type such as ml.t2.medium."
  }
}

variable "code_repository_url" {
  description = "Git repository that SageMaker clones into the notebook instance."
  type        = string
  default     = "https://github.com/larswillrich/analyse-stock-market.git"

  validation {
    condition     = can(regex("^(https://|git@)", var.code_repository_url))
    error_message = "code_repository_url must start with https:// or git@."
  }
}

variable "tags" {
  description = "Tags added to all resources that support tagging, via the provider default_tags."
  type        = map(string)
  default     = {}
}
