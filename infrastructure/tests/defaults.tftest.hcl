# Unit tests for the Terraform configuration. They use a mocked AWS provider,
# so no credentials are needed and no cloud resources are created.
# Run with: terraform init -backend=false && terraform test
# (requires Terraform 1.7 or newer for mock_provider)

mock_provider "aws" {}

run "defaults_are_unchanged" {
  command = plan

  assert {
    condition     = aws_sagemaker_notebook_instance.ni.instance_type == "ml.t2.medium"
    error_message = "Default instance_type must stay ml.t2.medium."
  }

  assert {
    condition     = aws_sagemaker_code_repository.example.git_config[0].repository_url == "https://github.com/larswillrich/analyse-stock-market.git"
    error_message = "Default code_repository_url must point to this repository."
  }

  assert {
    condition     = aws_sagemaker_notebook_instance.ni.default_code_repository == "my-stock-analyse"
    error_message = "The notebook instance must use the registered code repository."
  }

  assert {
    condition     = aws_iam_policy_attachment.policy-attachment.policy_arn == "arn:aws:iam::aws:policy/AmazonSageMakerFullAccess"
    error_message = "The SageMaker managed policy must be attached to the role."
  }
}

run "custom_instance_type_is_used" {
  command = plan

  variables {
    instance_type = "ml.t3.medium"
  }

  assert {
    condition     = aws_sagemaker_notebook_instance.ni.instance_type == "ml.t3.medium"
    error_message = "instance_type variable must be passed to the notebook instance."
  }
}

run "invalid_instance_type_is_rejected" {
  command = plan

  variables {
    instance_type = "t2.micro"
  }

  expect_failures = [
    var.instance_type,
  ]
}

run "invalid_region_is_rejected" {
  command = plan

  variables {
    region = "frankfurt"
  }

  expect_failures = [
    var.region,
  ]
}

run "invalid_repository_url_is_rejected" {
  command = plan

  variables {
    code_repository_url = "ftp://example.com/repo.git"
  }

  expect_failures = [
    var.code_repository_url,
  ]
}
