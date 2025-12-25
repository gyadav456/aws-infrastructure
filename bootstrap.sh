#!/bin/bash
set -e

# Generate a random suffix for uniqueness
SUFFIX=$(date +%s)
BUCKET_NAME="terraform-state-${SUFFIX}"
TABLE_NAME="terraform-locks"
REGION="us-east-1"

echo "Creating S3 bucket: ${BUCKET_NAME}..."
aws s3api create-bucket --bucket ${BUCKET_NAME} --region ${REGION}

# Enable versioning
aws s3api put-bucket-versioning --bucket ${BUCKET_NAME} --versioning-configuration Status=Enabled

echo "Creating DynamoDB table: ${TABLE_NAME}..."
aws dynamodb create-table \
    --table-name ${TABLE_NAME} \
    --attribute-definitions AttributeName=LockID,AttributeType=S \
    --key-schema AttributeName=LockID,KeyType=HASH \
    --provisioned-throughput ReadCapacityUnits=5,WriteCapacityUnits=5 \
    --region ${REGION} || echo "Table ${TABLE_NAME} might already exist, skipping..."

echo "Generating backend.tf..."
cat > backend.tf <<EOF
terraform {
  backend "s3" {
    bucket         = "${BUCKET_NAME}"
    key            = "global/s3/terraform.tfstate"
    region         = "${REGION}"
    dynamodb_table = "${TABLE_NAME}"
    encrypt        = true
  }
}
EOF

echo "Backend configuration generated successfully!"
echo "You can now run 'terraform init'"
