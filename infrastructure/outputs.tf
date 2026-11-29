output "notebook_instance_name" {
  description = "Name of the SageMaker notebook instance."
  value       = aws_sagemaker_notebook_instance.ni.name
}

output "notebook_instance_url" {
  description = "URL of the SageMaker notebook instance (opens JupyterLab after login in the AWS console)."
  value       = aws_sagemaker_notebook_instance.ni.url
}

output "code_repository_name" {
  description = "Name of the SageMaker code repository registered for the notebook instance."
  value       = aws_sagemaker_code_repository.example.code_repository_name
}

output "iam_role_arn" {
  description = "ARN of the IAM role used by the notebook instance."
  value       = aws_iam_role.sagemaker.arn
}
