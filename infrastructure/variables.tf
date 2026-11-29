variable "region" {
  description = "AWS region for the provider and all resources."
  type        = string
  default     = "eu-central-1"
}

variable "instance_type" {
  description = "SageMaker notebook instance type."
  type        = string
  default     = "ml.t2.medium"
}

variable "code_repository_url" {
  description = "Git repository that SageMaker clones into the notebook instance."
  type        = string
  default     = "https://github.com/larswillrich/analyse-stock-market.git"
}
