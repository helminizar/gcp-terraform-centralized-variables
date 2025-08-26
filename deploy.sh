#!/bin/bash

# Terraform Deployment Script for GCP Pub/Sub Infrastructure

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Function to print colored output
print_status() {
    echo -e "${GREEN}[INFO]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# Check if environment is provided
if [ $# -eq 0 ]; then
    print_error "No environment specified!"
    echo "Usage: $0 <environment> [action]"
    echo "Environments: dev, production"
    echo "Actions: plan, apply, destroy (default: plan)"
    exit 1
fi

ENVIRONMENT=$1
ACTION=${2:-plan}

# Validate environment
if [[ "$ENVIRONMENT" != "dev" && "$ENVIRONMENT" != "production" ]]; then
    print_error "Invalid environment: $ENVIRONMENT"
    echo "Valid environments: dev, production"
    exit 1
fi

# Validate action
if [[ "$ACTION" != "plan" && "$ACTION" != "apply" && "$ACTION" != "destroy" ]]; then
    print_error "Invalid action: $ACTION"
    echo "Valid actions: plan, apply, destroy"
    exit 1
fi

# Set environment directory
ENV_DIR="environments/$ENVIRONMENT"

# Check if environment directory exists
if [ ! -d "$ENV_DIR" ]; then
    print_error "Environment directory not found: $ENV_DIR"
    exit 1
fi

# Check if terraform.tfvars exists
if [ ! -f "$ENV_DIR/terraform.tfvars" ]; then
    print_error "terraform.tfvars not found in $ENV_DIR"
    print_warning "Please create terraform.tfvars with your project configuration"
    exit 1
fi

print_status "Deploying to $ENVIRONMENT environment..."

# Change to environment directory
cd "$ENV_DIR"

# Check if project_id is set in terraform.tfvars
if grep -q "your-.*-project-id" terraform.tfvars; then
    print_error "Please update project_id in terraform.tfvars with your actual GCP project ID"
    print_warning "Edit $ENV_DIR/terraform.tfvars and replace 'your-*-project-id' with your real project ID"
    exit 1
fi

# Initialize Terraform
print_status "Initializing Terraform..."
terraform init

# Validate configuration
print_status "Validating Terraform configuration..."
terraform validate

# Format check
print_status "Checking Terraform formatting..."
terraform fmt -check=true

# Run the specified action
case $ACTION in
    "plan")
        print_status "Planning infrastructure changes..."
        terraform plan -var-file="terraform.tfvars" -detailed-exitcode
        ;;
    "apply")
        print_status "Applying infrastructure changes..."
        terraform plan -var-file="terraform.tfvars" -out=tfplan
        print_warning "Review the plan above. Do you want to apply these changes? (y/N)"
        read -r response
        if [[ "$response" =~ ^[Yy]$ ]]; then
            terraform apply tfplan
            rm -f tfplan
            print_status "Infrastructure deployed successfully!"
            print_status "Listing created Pub/Sub topics:"
            gcloud pubsub topics list --format="table(name)" 2>/dev/null || print_warning "Could not list topics. Make sure gcloud is authenticated."
        else
            print_warning "Deployment cancelled"
            rm -f tfplan
        fi
        ;;
    "destroy")
        print_warning "This will destroy all infrastructure in the $ENVIRONMENT environment!"
        print_warning "Are you sure you want to continue? (y/N)"
        read -r response
        if [[ "$response" =~ ^[Yy]$ ]]; then
            terraform destroy -var-file="terraform.tfvars"
            print_status "Infrastructure destroyed successfully!"
        else
            print_warning "Destruction cancelled"
        fi
        ;;
esac

cd - > /dev/null

print_status "Operation completed for $ENVIRONMENT environment"
