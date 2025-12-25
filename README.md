# AWS Infrastructure Provisioning with Terraform

This project automates the provisioning of a complete AWS infrastructure stack including VPC, EC2, RDS, Security Groups, and Application Load Balancer (ALB) using Terraform modules. It features remote state storage in S3 and state locking with DynamoDB.

## Architecture
- **VPC**: Custom VPC with Public and Private subnets across 2 Availability Zones.
- **Security Groups**: Granular security groups for ALB, EC2, and RDS.
- **ALB**: Application Load Balancer handling HTTP traffic.
- **EC2**: Web servers in private subnets (serving a simple "Hello from Terraform" page).
- **RDS**: MySQL database in private subnets.

## Prerequisites
- [Terraform](https://www.terraform.io/downloads.html) installed (v1.0+).
- [AWS CLI](https://aws.amazon.com/cli/) installed and configured with credentials.

## Setup Instructions

### 1. Bootstrap Backend
Run the bootstrap script to create the S3 bucket and DynamoDB table for Terraform state:
```bash
./bootstrap.sh
```
This will generate a `backend.tf` file with the unique bucket name.

### 2. Initialize Terraform
Initialize the project to download providers and modules:
```bash
terraform init
```

### 3. Plan Infrastructure
Review the changes that will be made:
```bash
terraform plan
```
You will be prompted for the `db_password`. You can also pass it via `-var="db_password=YOUR_PASSWORD"`.

### 4. Apply Changes
Provision the infrastructure:
```bash
terraform apply
```

### 5. Verify
After `apply` completes, Terraform will output the `alb_dns_name`. Visit this URL in your browser to see the "Hello from Terraform" message.

## Clean Up
To destroy the infrastructure:
```bash
terraform destroy
```
Note: The S3 bucket and DynamoDB table created by `bootstrap.sh` must be deleted manually or via AWS CLI if you want to remove them.
