# Production Environment - Local Values
# All configuration values for the production environment

locals {
  # GCP Project Configuration
  project = {
    project_id  = "helmi-sandbox"
    region      = "europe-west1"
    zone        = "europe-west1-b"
    environment = "production"
  }

  # Organization and Project Metadata
  organization = {
    name         = "helmi-org"
    project_name = "pubsub-demo"
  }

  # Naming Convention
  naming = {
    convention = "{environment}-{resource_name}"
    prefix     = ""
    suffix     = ""
  }

  # Business and Organizational Metadata
  business = {
    unit        = "engineering"
    cost_center = "rd-infrastructure"
    team        = "platform-team"
    owner       = "helmi-dev"
    application = "pubsub-messaging"
  }

  # Operational Metadata - Production settings
  operations = {
    data_classification     = "confidential"
    backup_required         = true
    monitoring_enabled      = true
    compliance_requirements = ["gdpr", "iso27001"]
  }

  # Custom Labels - Production specific
  labels = {
    "purpose"     = "production-workload"
    "deployment"  = "terraform"
    "region-code" = local.region_shortname  # From regions.tf
    "criticality" = "high"
  }

  # Production Pub/Sub Topics Configuration - More robust settings
  pubsub_topics = [
    {
      name                       = "user-events"
      message_retention_duration = "1209600s"  # 14 days for production
      enable_message_ordering    = true
      create_subscription        = true
      subscription_config = {
        ack_deadline_seconds         = 60
        enable_exactly_once_delivery = true
        message_retention_duration   = "1209600s"
        retain_acked_messages        = true
      }
    },
    {
      name                       = "system-notifications"
      message_retention_duration = "604800s"   # 7 days for production
      create_subscription        = true
      subscription_config = {
        ack_deadline_seconds  = 30
        retain_acked_messages = true
      }
    },
    {
      name                       = "data-processing"
      message_retention_duration = "2592000s"  # 30 days for production
      create_subscription        = true
      subscription_config = {
        ack_deadline_seconds         = 120
        retain_acked_messages        = true
        enable_exactly_once_delivery = true
      }
    },
    {
      name                       = "audit-events"
      message_retention_duration = "2592000s"  # 30 days for compliance
      create_subscription        = true
      subscription_config = {
        ack_deadline_seconds         = 180
        retain_acked_messages        = true
        enable_exactly_once_delivery = true
      }
    }
  ]
}