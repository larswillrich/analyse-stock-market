# analyse-stock-market

Infrastructure-as-code for a cloud notebook environment that is meant to be used for stock market analysis. Terraform provisions an AWS SageMaker notebook instance that is wired to this Git repository, so the notebook can clone the project directly.

> **Status:** early stage. The repository currently contains the infrastructure definition and an empty Jupyter notebook (`Untitled.ipynb`). The analysis code itself has not been written yet.

## Features

- Creates an IAM role that SageMaker and EC2 can assume.
- Attaches the managed `AmazonSageMakerFullAccess` policy to that role.
- Registers this repository as a SageMaker code repository.
- Starts a SageMaker notebook instance (default `ml.t2.medium`) with the repository as its default code repository.
- Stores Terraform state remotely in S3 with DynamoDB locking.

## Tech stack

| Area | Technology |
| --- | --- |
| Infrastructure as code | Terraform (`>= 1.5.0`), AWS provider `~> 5.0` |
| Cloud | AWS: SageMaker, IAM, S3 and DynamoDB (for the state backend) |
| Analysis environment | Jupyter notebooks on SageMaker |

## Project structure

```
.
├── .gitignore                # Terraform, Jupyter and macOS ignore rules
├── README.md
├── Untitled.ipynb            # Empty notebook, placeholder for the analysis
└── infrastructure/
    ├── main.tf               # Provider, backend, IAM role, SageMaker resources
    └── variables.tf          # Configurable inputs with defaults
```

## Prerequisites

- [Terraform](https://developer.hashicorp.com/terraform/downloads) 1.5.0 or newer.
- An AWS account and credentials with permission to manage IAM, SageMaker, S3 and DynamoDB. Configure them in the usual way, for example with `aws configure` or environment variables such as `AWS_PROFILE`.
- The remote state infrastructure must already exist, because Terraform does not create it:
  - an S3 bucket named `terraform-state-lars-willrich` in `eu-central-1`
  - a DynamoDB table named `terraform-state-locks` with a partition key `LockID` (string)

## Setup and usage

```bash
cd infrastructure

# Download providers and connect to the remote state backend
terraform init

# Preview the changes
terraform plan

# Create or update the resources
terraform apply
```

To deploy into a different region or instance size without editing the files, pass variables on the command line:

```bash
terraform plan -var="region=eu-west-1" -var="instance_type=ml.t3.medium"
```

To tear everything down again:

```bash
terraform destroy
```

## Configuration

Inputs are defined in `infrastructure/variables.tf`. The defaults reproduce the current deployment.

| Variable | Default | Description |
| --- | --- | --- |
| `region` | `eu-central-1` | AWS region for the provider and all resources. |
| `instance_type` | `ml.t2.medium` | SageMaker notebook instance type. |
| `code_repository_url` | `https://github.com/larswillrich/analyse-stock-market.git` | Git repository that SageMaker clones into the notebook. |

The S3 backend settings in `infrastructure/main.tf` (bucket, key, region, lock table) are literal values because Terraform does not allow variables in the `backend` block. Change them there if you use a different state bucket.

No secrets are stored in this repository. AWS credentials must come from your environment or AWS profile and must never be committed.

## Things to be aware of

- **Cost:** a running SageMaker notebook instance is billed by the hour. Stop it when you are not using it, or run `terraform destroy`.
- **Permissions:** `AmazonSageMakerFullAccess` is broad. Replace it with a narrower policy before using the role for anything beyond experiments.
- **Resource names:** the Terraform resource labels (for example `example` for the code repository) are part of the state. Renaming them makes Terraform plan to destroy and recreate the resource unless you use `moved` blocks or `terraform state mv`.

## License

No license file is included. All rights are reserved by the author until a license is added.
