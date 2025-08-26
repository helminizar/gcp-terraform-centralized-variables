# Common Variables Module Outputs - Optimized
# Simplified and streamlined outputs

# Local values for internal processing
locals {
  # Computed naming values
  computed_prefix = var.resource_prefix != "" ? var.resource_prefix : var.environment
  
  # Environment detection
  is_production = var.environment == "production"
  is_development = var.environment == "dev"
  
  # Base labels - no timestamp to prevent drift
  base_labels = merge(
    {
      "managed-by"          = "terraform"
      "environment"         = var.environment
      "project"             = var.project_id
      "region"              = var.region
      "business-unit"       = var.business_unit
      "cost-center"         = var.cost_center
      "team"                = var.team
      "application"         = var.application
      "data-classification" = var.data_classification
      "backup-required"     = tostring(var.backup_required)
      "monitoring-enabled"  = tostring(var.monitoring_enabled)
      "compliance"          = length(var.compliance_requirements) > 0 ? join("-", var.compliance_requirements) : "none"
      "created-date"        = var.creation_date  # Static date, no drift
    },
    var.common_labels,
    var.owner != "" ? { "owner" = var.owner } : {}
  )
  
  # Environment-specific defaults
  env_defaults = {
    retention_duration = local.is_production ? "604800s" : "86400s"
    ack_deadline      = local.is_production ? 60 : 20
    enable_dlq        = local.is_production || var.backup_required
    monitoring_level  = var.monitoring_enabled ? "detailed" : "basic"
    message_retention = local.is_production ? "1209600s" : "604800s"
    retain_messages   = local.is_production
    exactly_once      = local.is_production
  }
}

# Main output - all processed configuration
output "processed_config" {
  description = "All processed configuration for easy consumption"
  value = {
    # Project configuration
    project = {
      project_id  = var.project_id
      region      = var.region
      zone        = var.zone
      environment = var.environment
    }
    
    # Naming configuration
    naming = {
      prefix       = local.computed_prefix
      suffix       = var.resource_suffix
      pattern      = var.naming_convention
      organization = var.organization
      project_name = var.project_name
    }
    
    # Processed labels
    labels = local.base_labels
    
    # Processed Pub/Sub configuration
    pubsub = [
      for topic in var.pubsub_topics : {
        name                       = topic.name
        message_retention_duration = topic.message_retention_duration
        enable_message_ordering    = topic.enable_message_ordering
        create_subscription        = topic.create_subscription
        subscription_config = merge(
          {
            ack_deadline_seconds         = local.env_defaults.ack_deadline
            message_retention_duration   = local.env_defaults.message_retention
            retain_acked_messages        = local.env_defaults.retain_messages
            enable_exactly_once_delivery = local.env_defaults.exactly_once
          },
          topic.subscription_config
        )
      }
    ]
    
    # Environment settings
    environment = {
      is_production     = local.is_production
      is_development    = local.is_development
      enable_dlq        = local.env_defaults.enable_dlq
      monitoring_level  = local.env_defaults.monitoring_level
    }
  }
}

# Simplified project configuration output
output "project_config" {
  description = "Basic project configuration"
  value = {
    project_id  = var.project_id
    region      = var.region
    zone        = var.zone
    environment = var.environment
  }
}

# Validation output
output "validation_status" {
  description = "Configuration validation results"
  value = {
    project_valid     = length(var.project_id) > 0
    region_valid      = length(var.region) > 0  # Simple validation
    environment_valid = contains(["dev", "staging", "production"], var.environment)
    topics_count      = length(var.pubsub_topics)
    labels_count      = length(local.base_labels)
    has_compliance    = length(var.compliance_requirements) > 0
  }
}