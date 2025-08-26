# GCP Terraform Infrastructure Design Document

## Overview
This document outlines a minimal-cost GCP infrastructure designed for testing centralized variable management through Terraform modules. The infrastructure focuses exclusively on Pub/Sub resources to demonstrate modular architecture patterns while maintaining cost efficiency.

## Architecture Goals
1. **Centralized Variable Management**: All configuration values are defined through variables and managed centrally
2. **Modular Design**: Reusable Pub/Sub module for consistent resource creation
3. **Cost Optimization**: Use only free-tier Pub/Sub resources
4. **Environment Flexibility**: Support for multiple environments (dev, production)
5. **DRY Principle**: Common variables module eliminates duplication across environments

## Resource Selection Rationale

### Selected Resources (Free/Minimal Cost)
1. **Pub/Sub Topics & Subscriptions**: Free tier includes 10GB/month
2. **Labels & Tags**: Free for resource organization
3. **IAM Roles for Pub/Sub**: Free for access control

### Architecture Components

```
├── Root Configuration (Simplified Approach)
│   ├── variables.tf (centralized variables)
│   ├── main.tf (module instantiation)
│   ├── outputs.tf (centralized outputs)
│   └── terraform.tfvars (environment-specific values)
│
├── Modules
│   ├── common-variables/        # NEW: Centralized variable declarations
│   │   ├── variables.tf         # Common variable definitions
│   │   └── outputs.tf           # Processed variable outputs
│   └── pubsub/
│       ├── variables.tf
│       ├── main.tf
│       └── outputs.tf
│
└── Environments
    ├── dev/
    │   ├── main.tf              # Uses common-variables module
    │   ├── outputs.tf
    │   ├── terraform.tfvars
    │   └── variables.tf         # Thin wrapper around common-variables
    └── production/
        ├── main.tf              # Uses common-variables module
        ├── outputs.tf
        ├── terraform.tfvars
        └── variables.tf         # Thin wrapper around common-variables
```

## Variable Strategy

### Centralized Variable Management Architecture

#### Common Variables Module (`modules/common-variables/`)
- **Purpose**: Single source of truth for variable declarations
- **Benefits**: 
  - Eliminates duplication between environments
  - Ensures consistent validation rules
  - Centralized type definitions
  - Environment-agnostic variable processing

#### Variable Categories
1. **Global Variables**: Project ID, region, zone, environment
2. **Pub/Sub Variables**: Topic configurations with subscriptions  
3. **Naming Variables**: Resource prefixes and suffixes with random ID generation
4. **Labeling Variables**: Common labels for resource management

#### Variable Flow
```
terraform.tfvars → environment/variables.tf → common-variables module → processed outputs
```

### Variable Hierarchy
1. **terraform.tfvars**: Environment-specific actual values
2. **environment/variables.tf**: Environment-specific defaults using common module
3. **modules/common-variables/**: Centralized variable definitions and validation
4. **Module variables**: Passed from processed common variables

## Module Design Principles

### Common Variables Module Benefits
- **Consistency**: Same variable definitions across all environments
- **Validation**: Centralized validation rules prevent configuration errors
- **Maintainability**: Single place to update variable definitions
- **Type Safety**: Consistent type definitions prevent runtime errors
- **Environment Awareness**: Built-in environment-specific processing

### Pub/Sub Module
- Creates multiple topics based on variable configuration
- Creates subscriptions for each topic with configurable settings
- Supports dead letter topics and advanced delivery options
- Configurable message retention and filtering
- Consistent labeling and naming conventions using string formatting
- Uses single module call with topic array for efficiency

## Current Implementation Details

### Common Variables Module Features
- **Validation**: Built-in validation for project IDs, regions, topic names
- **Type Definitions**: Complex object types for Pub/Sub configurations
- **Environment Processing**: Automatic environment-specific label injection
- **Default Values**: Sensible defaults with environment-specific overrides
- **Naming Standards**: Enforced naming conventions across environments

### Environment Configuration Pattern
Each environment now follows this pattern:
1. **variables.tf**: Thin wrapper that calls common-variables module
2. **main.tf**: Uses processed outputs from common-variables module
3. **terraform.tfvars**: Environment-specific values only
4. **outputs.tf**: Environment-specific output formatting

### Benefits of This Architecture
1. **Reduced Duplication**: Variable definitions exist in one place
2. **Consistent Validation**: Same rules applied across environments
3. **Easy Maintenance**: Update variables in one place
4. **Type Safety**: Consistent types prevent configuration errors
5. **Environment Flexibility**: Easy to add new environments

## Testing Scenarios

### Variable Management Testing
1. **Centralized Updates**: Change variable definitions in common module
2. **Environment Consistency**: Verify same types across environments
3. **Validation Testing**: Test validation rules with invalid inputs
4. **Environment Switching**: Use different tfvars files with consistent structure

### Common Variables Module Testing
1. **Validation Rules**: Test all validation constraints
2. **Type Definitions**: Verify complex object types work correctly
3. **Environment Processing**: Test environment-specific label injection
4. **Default Values**: Verify environment-specific defaults

## Deployment Strategy

### Prerequisites
1. GCP Project with billing enabled
2. Terraform >= 1.5 installed
3. Google Cloud SDK configured
4. Service account with Pub/Sub Admin permissions

### Deployment Commands

#### Environment-Specific Deployment (Recommended)
```bash
# Development
cd environments/dev
terraform init
terraform plan
terraform apply

# Production
cd environments/production
terraform init
terraform plan
terraform apply
```

### Adding New Environments
1. Create new environment directory (e.g., `environments/staging/`)
2. Copy and modify variables.tf from existing environment
3. Create environment-specific terraform.tfvars
4. Update common-variables module if needed
5. Deploy using standard commands

## Example Usage

### Adding New Variable Type
To add a new variable type to all environments:

1. **Update common-variables module**:
```hcl
# In modules/common-variables/variables.tf
variable "new_setting" {
  description = "New configuration setting"
  type        = string
  default     = "default-value"
  
  validation {
    condition     = length(var.new_setting) > 0
    error_message = "New setting cannot be empty."
  }
}
```

2. **Environments automatically inherit**: No changes needed in environment files

3. **Override in terraform.tfvars** (optional):
```hcl
new_setting = "environment-specific-value"
```

### Environment-Specific Customization
```hcl
# In environments/dev/variables.tf
variable "resource_prefix" {
  description = "Prefix for resource names"
  type        = string
  default     = "dev"  # Environment-specific default
}

# In environments/production/variables.tf
variable "resource_prefix" {
  description = "Prefix for resource names"
  type        = string
  default     = "prod"  # Different default for production
}
```

This centralized approach provides a robust foundation for variable management while maintaining environment-specific flexibility and ensuring consistency across your infrastructure.
