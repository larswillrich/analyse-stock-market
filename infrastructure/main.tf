# Infrastructure for the stock market analysis notebook environment:
# an IAM role, a SageMaker code repository pointing at this Git repo and a
# SageMaker notebook instance that uses it. Defaults live in variables.tf.

provider "aws" {
  region = var.region

  default_tags {
    tags = var.tags
  }
}

terraform {
  required_version = ">= 1.5.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.74"
    }
  }

  # Backend settings cannot reference variables, so they are literal values.
  # The state bucket and lock table must exist before `terraform init`.
  backend "s3" {
    bucket         = "terraform-state-lars-willrich"
    key            = "larswillrich/analyse-stock-market/terraform.tfstate"
    region         = "eu-central-1"
    dynamodb_table = "terraform-state-locks"
    encrypt        = true
  }
}

resource "aws_iam_role" "sagemaker" {
  name = "sagemaker"

  assume_role_policy = <<EOF
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Action": "sts:AssumeRole",
      "Principal": {
        "Service": ["ec2.amazonaws.com", "sagemaker.amazonaws.com"]
      },
      "Effect": "Allow",
      "Sid": ""
    }
  ]
}
EOF
}

# NOTE: AmazonSageMakerFullAccess is a broad managed policy. Consider replacing
# it with a least-privilege inline policy once the required permissions are known.
resource "aws_iam_policy_attachment" "policy-attachment" {
  name       = "policy-attachment"
  roles      = [aws_iam_role.sagemaker.name]
  policy_arn = "arn:aws:iam::aws:policy/AmazonSageMakerFullAccess"
}

resource "aws_sagemaker_code_repository" "example" {
  code_repository_name = "my-stock-analyse"

  git_config {
    repository_url = var.code_repository_url
  }
}

resource "aws_sagemaker_notebook_instance" "ni" {
  name                    = "my-notebook-instance"
  role_arn                = aws_iam_role.sagemaker.arn
  instance_type           = var.instance_type
  default_code_repository = aws_sagemaker_code_repository.example.code_repository_name
}
