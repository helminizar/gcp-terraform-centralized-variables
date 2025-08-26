# Common Variables Module Configuration
# Centralized variable processing for the production environment

module "common_variables" {
  source = "../../modules/common-variables"
  
  # Basic Configuration
  project_id  = local.project.project_id
  region      = local.project.region
  zone        = local.project.zone
  environment = local.project.environment
  
  # Organization and Project Metadata
  organization = local.organization.name
  project_name = local.organization.project_name
  
  # Naming Convention
  naming_convention = local.naming.convention
  resource_prefix   = local.naming.prefix
  resource_suffix   = local.naming.suffix
  
  # Business and Organizational Metadata
  business_unit = local.business.unit
  cost_center   = local.business.cost_center
  team          = local.business.team
  owner         = local.business.owner
  application   = local.business.application
  
  # Operational Metadata
  data_classification     = local.operations.data_classification
  backup_required         = local.operations.backup_required
  monitoring_enabled      = local.operations.monitoring_enabled
  compliance_requirements = local.operations.compliance_requirements
  
  # Custom Labels
  common_labels = local.labels
  
  # Pub/Sub Topics
  pubsub_topics = local.pubsub_topics
}

# Processed configuration from common variables
locals {
  config = module.common_variables.processed_config
}