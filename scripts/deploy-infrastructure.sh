#!/bin/bash
set -e

echo "Deploying infrastructure..."
cd terraform
terraform init
terraform plan
terraform apply -auto-approve
echo "Infrastructure deployed."
terraform output
