# Development Environment Outputs

# Common Variables Configuration Status
output "common_variables_status" {
  description = "Status and configuration from common variables module"
  value = {
    processed_config  = module.common_variables.processed_config
    project_config    = module.common_variables.project_config
    validation_status = module.common_variables.validation_status
  }
}

# Project configuration output
output "project_info" {
  description = "Basic project information"
  value = {
    project_id  = local.config.project.project_id
    region      = local.config.project.region
    zone        = local.config.project.zone
    environment = local.config.project.environment
    region_code = local.region_shortname  # From regions.tf
  }
}

# Pub/Sub configuration output
output "pubsub_info" {
  description = "Pub/Sub configuration summary"
  value = {
    topics_count = length(local.config.pubsub)
    topics       = [for topic in local.config.pubsub : topic.name]
  }
}

# Environment-specific information (keep only this one)
output "environment_info" {
  description = "Environment-specific settings"
  value = {
    is_production    = local.config.environment.is_production
    is_development   = local.config.environment.is_development
    enable_dlq       = local.config.environment.enable_dlq
    monitoring_level = local.config.environment.monitoring_level
    region_shortname = local.region_shortname
  }
}
