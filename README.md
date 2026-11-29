# analyse-stock-market

Infrastructure-as-code for a cloud notebook environment that is meant to be used for stock market analysis. Terraform provisions an AWS SageMaker notebook instance that is wired to this Git repository, so the notebook can clone the project directly.

> **Status:** early stage. The repository currently contains the infrastructure definition, its tests and CI, and an empty Jupyter notebook (`Untitled.ipynb`). The analysis code itself has not been written yet.

## Features

- Creates an IAM role that SageMaker and EC2 can assume.
- Attaches the managed `AmazonSageMakerFullAccess` policy to that role.
- Registers this repository as a SageMaker code repository.
- Starts a SageMaker notebook instance (default `ml.t2.medium`) with the repository as its default code repository.
- Validates the inputs (region, instance type, repository URL) before any plan is made.
- Applies optional tags to all resources through the AWS provider `default_tags`.
- Exports the notebook URL, name, code repository and IAM role ARN as Terraform outputs.
- Stores Terraform state remotely in S3 with DynamoDB locking.
- Unit tests for the configuration (`terraform test`) that run without AWS credentials.
- GitHub Actions CI that checks formatting, validates the configuration and runs the tests.
- Dependabot updates for Terraform providers and GitHub Actions.

## Tech stack

| Area | Technology |
| --- | --- |
| Infrastructure as code | Terraform (`>= 1.5.0`; tests need `>= 1.7`), AWS provider `~> 5.0` |
| Cloud | AWS: SageMaker, IAM, S3 and DynamoDB (for the state backend) |
| Analysis environment | Jupyter notebooks on SageMaker |
| CI | GitHub Actions, `hashicorp/setup-terraform` (Terraform 1.9.8) |

## Project structure

```
.
├── .github/
│   ├── dependabot.yml        # Weekly updates for Terraform and GitHub Actions
│   └── workflows/
│       └── ci.yml            # fmt, validate and test on push and pull requests
├── .gitignore                # Terraform, Jupyter and macOS ignore rules
├── README.md
├── Untitled.ipynb            # Empty notebook, placeholder for the analysis
└── infrastructure/
    ├── main.tf               # Provider, backend, IAM role, SageMaker resources
    ├── outputs.tf            # Values exposed after apply
    ├── variables.tf          # Configurable inputs with defaults and validation
    └── tests/
        └── defaults.tftest.hcl  # Unit tests with a mocked AWS provider
```

## Prerequisites

- [Terraform](https://developer.hashicorp.com/terraform/downloads) 1.5.0 or newer (1.7 or newer to run the tests).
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

# Show the outputs (notebook URL, name, code repository, IAM role ARN)
terraform output
```

To deploy into a different region or instance size without editing the files, pass variables on the command line:

```bash
terraform plan -var="region=eu-west-1" -var="instance_type=ml.t3.medium"
```

To add tags to all resources, pass a map:

```bash
terraform plan -var='tags={"Project"="stock-analysis","Owner"="lars"}'
```

To tear everything down again:

```bash
terraform destroy
```

## Testing

The tests in `infrastructure/tests/` use a mocked AWS provider. They do not need AWS credentials and do not create any resources. They check that the defaults are unchanged, that overrides reach the resources and that invalid inputs are rejected.

```bash
cd infrastructure
terraform init -backend=false
terraform test
```

`-backend=false` skips the S3 backend, so the tests also run without the state bucket.

## Continuous integration

The workflow `.github/workflows/ci.yml` runs on every push to `main` and on every pull request:

1. `terraform fmt -check -recursive`: formatting must match Terraform's canonical style.
2. `terraform init -backend=false` and `terraform validate`: the configuration must be syntactically and logically valid.
3. `terraform test`: the unit tests must pass.

Dependabot (`.github/dependabot.yml`) opens weekly pull requests for AWS provider and GitHub Action updates.

## Configuration

Inputs are defined in `infrastructure/variables.tf`. The defaults reproduce the current deployment.

| Variable | Default | Validation | Description |
| --- | --- | --- | --- |
| `region` | `eu-central-1` | Must look like an AWS region (for example `eu-west-1`). | AWS region for the provider and all resources. |
| `instance_type` | `ml.t2.medium` | Must look like a SageMaker type (`ml.<family>.<size>`). | SageMaker notebook instance type. |
| `code_repository_url` | `https://github.com/larswillrich/analyse-stock-market.git` | Must start with `https://` or `git@`. | Git repository that SageMaker clones into the notebook. |
| `tags` | `{}` | none | Tags applied to all taggable resources through `default_tags`. |

The S3 backend settings in `infrastructure/main.tf` (bucket, key, region, lock table) are literal values because Terraform does not allow variables in the `backend` block. Change them there if you use a different state bucket.

## Outputs

| Output | Description |
| --- | --- |
| `notebook_instance_name` | Name of the SageMaker notebook instance. |
| `notebook_instance_url` | URL of the notebook instance. Open it in the AWS console and log in to reach JupyterLab. |
| `code_repository_name` | Name of the registered SageMaker code repository. |
| `iam_role_arn` | ARN of the IAM role used by the notebook instance. |

No secrets are stored in this repository. AWS credentials must come from your environment or AWS profile and must never be committed.

## Things to be aware of

- **Cost:** a running SageMaker notebook instance is billed by the hour. Stop it when you are not using it, or run `terraform destroy`.
- **Permissions:** `AmazonSageMakerFullAccess` is broad. Replace it with a narrower policy before using the role for anything beyond experiments.
- **Resource names:** the Terraform resource labels (for example `example` for the code repository) are part of the state. Renaming them makes Terraform plan to destroy and recreate the resource unless you use `moved` blocks or `terraform state mv`.
- **Lock file:** no `.terraform.lock.hcl` is committed yet. Run `terraform init` once locally and commit the generated lock file so that provider versions are pinned exactly.

## License

No license file is included. All rights are reserved by the author until a license is added.
