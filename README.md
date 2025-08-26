# GCP Terraform Infrastructure - Pub/Sub Focus

This repository contains Terraform configurations for deploying GCP Pub/Sub infrastructure with centralized variable management through modules.

## Repository Structure

```
terraform/
├── DESIGN.md                    # Comprehensive design document
├── README.md                    # This file
├── deploy.sh                    # Automated deployment script
├── main.tf                      # Root module configuration
├── variables.tf                 # Root module variables
├── outputs.tf                   # Root module outputs
├── modules/                     # Reusable Terraform modules
│   └── pubsub/                 # Pub/Sub topics and subscriptions
│       ├── main.tf
│       ├── variables.tf
│       └── outputs.tf
└── environments/               # Environment-specific configurations
    ├── dev/                    # Development environment
    │   ├── main.tf
    │   ├── variables.tf
    │   ├── outputs.tf
    │   └── terraform.tfvars
    └── production/             # Production environment
        ├── main.tf
        ├── variables.tf
        ├── outputs.tf
        └── terraform.tfvars
```

## Features

### ✅ Current Implementation (Pub/Sub Focus)
- **Pub/Sub Topics**: Multiple topics with configurable retention and ordering
- **Subscriptions**: Automatic subscription creation with dead letter queues
- **Schema Management**: Avro schemas for structured message validation
- **Environment Separation**: Dev and Production with different configurations
- **Centralized Variables**: All configuration managed through variables
- **Modular Design**: Reusable Pub/Sub module for different environments

## Quick Start

### Prerequisites

1. **GCP Project**: Ensure you have a GCP project with billing enabled
2. **Authentication**: Configure Google Cloud SDK
   ```bash
   gcloud auth login
   gcloud config set project YOUR_PROJECT_ID
   ```
3. **Terraform**: Install Terraform >= 1.5
4. **APIs**: Enable required APIs
   ```bash
   gcloud services enable pubsub.googleapis.com
   gcloud services enable cloudresourcemanager.googleapis.com
   ```

### Deployment Options

#### Option 1: Use Environment-Specific Folders (Recommended)

**For Development:**
```bash
cd environments/dev
# Edit terraform.tfvars with your project ID
vim terraform.tfvars
terraform init
terraform plan
terraform apply
```

**For Production:**
```bash
cd environments/production
# Edit terraform.tfvars with your project ID
vim terraform.tfvars
terraform init
terraform plan
terraform apply
```

#### Option 2: Use Root Configuration with tfvars
```bash
# Deploy to dev
terraform plan -var-file="environments/dev/terraform.tfvars"
terraform apply -var-file="environments/dev/terraform.tfvars"

# Deploy to production
terraform plan -var-file="environments/production/terraform.tfvars"
terraform apply -var-file="environments/production/terraform.tfvars"
```

#### Option 3: Use Deployment Script
```bash
# Plan deployment
./deploy.sh dev plan
./deploy.sh production plan

# Apply deployment
./deploy.sh dev apply
./deploy.sh production apply
```

### Verify Deployment
```bash
# List created topics
gcloud pubsub topics list

# List created subscriptions
gcloud pubsub subscriptions list
```

## Environment Configurations

### Development Environment
- **Topics**: 5 topics (user-events, system-notifications, data-processing, dev-testing, debug-events)
- **Retention**: Shorter retention periods (1-7 days)
- **Settings**: Optimized for rapid development and testing
- **Cost**: Minimal (within free tier)

### Production Environment
- **Topics**: 6 topics (user-events, system-notifications, data-processing, audit-logs, critical-alerts, analytics-events)
- **Retention**: Extended retention periods (7-30 days)
- **Settings**: Production-grade reliability with exactly-once delivery
- **Cost**: Still minimal (within free tier)

## Variable Management Examples

### Centralized Topic Configuration
```hcl
pubsub_topics = [
  {
    name = "user-events"
    message_retention_duration = "604800s"  # 7 days
    enable_message_ordering = true
    create_subscription = true
    subscription_config = {
      ack_deadline_seconds = 30
      enable_exactly_once_delivery = true
      message_retention_duration = "604800s"
      retain_acked_messages = true
    }
  }
]
```

### Environment-Specific Overrides
Variables can be customized per environment through `terraform.tfvars`:
- Different retention policies
- Different topic counts
- Different subscription configurations
- Different performance settings

## Testing Variable Management

### 1. Test Different Environments
```bash
# Deploy to dev
cd environments/dev
terraform apply

# Deploy to production
cd environments/production
terraform apply
```

### 2. Test Variable Changes
```bash
# Modify pubsub_topics in terraform.tfvars
# Run plan to see changes
terraform plan
```

### 3. Test Module Reusability
- Same module (`modules/pubsub`) is used by both environments
- Different configurations through variables
- Consistent naming and labeling across environments

## Cost Management

### Free Tier Limits
- **Pub/Sub**: 10GB messages per month (free)
- **Message Storage**: First 10GB free
- **Operations**: First 1M operations free per month

### Estimated Monthly Costs
- **Development**: < $1 USD
- **Production**: < $2 USD
- **Total**: Well within GCP free tier limits

## Monitoring and Operations

### View Resources
```bash
# List all topics
gcloud pubsub topics list --format="table(name)"

# List all subscriptions
gcloud pubsub subscriptions list --format="table(name,topic)"

# View topic details
gcloud pubsub topics describe TOPIC_NAME
```

### Send Test Messages
```bash
# Publish a test message
gcloud pubsub topics publish TOPIC_NAME --message="Test message"

# Pull messages from subscription
gcloud pubsub subscriptions pull SUBSCRIPTION_NAME --auto-ack
```

### Cleanup
```bash
# Destroy infrastructure
terraform destroy

# Or use the deployment script
./deploy.sh dev destroy
```

## Advanced Configuration

### Adding New Topics
1. Edit `terraform.tfvars` in your environment
2. Add new topic configuration to `pubsub_topics` list
3. Run `terraform plan` to review changes
4. Apply with `terraform apply`

### Scaling Across Regions
- Modify `region` variable in `terraform.tfvars`
- Topics will be created in the new region
- Update configurations as needed for regional deployment

## Module Architecture

### Pub/Sub Module Features
- **Topics**: Configurable message retention and ordering
- **Subscriptions**: Automatic creation with customizable settings
- **Dead Letter Queues**: Automatic DLQ creation for failed messages
- **Schemas**: Avro schema support for structured messages
- **IAM**: Proper permissions and access control
- **Monitoring**: Built-in labels for tracking and cost management

## Troubleshooting

### Common Issues
1. **Project ID not set**: Ensure `project_id` is correctly set in `terraform.tfvars`
2. **API not enabled**: Enable required APIs using `gcloud services enable`
3. **Permissions**: Ensure your account has `Editor` or appropriate IAM roles

### Validation
```bash
# Validate Terraform configuration
terraform validate

# Check formatting
terraform fmt -check

# Verify provider authentication
gcloud auth list
```

This infrastructure provides a focused, cost-effective testing ground for Terraform Pub/Sub module patterns with proper environment separation and centralized variable management.
