# Development Environment - Local Values
# All configuration values for the dev environment

locals {
  # GCP Project Configuration
  project = {
    project_id  = "helmi-sandbox"
    region      = "europe-west1"
    zone        = "europe-west1-b"
    environment = "dev"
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

  # Operational Metadata
  operations = {
    data_classification     = "internal"
    backup_required         = true
    monitoring_enabled      = true
    compliance_requirements = ["gdpr"]
  }

  # Custom Labels - include region shortname from regions.tf
  labels = {
    "purpose"     = "testing"
    "deployment"  = "terraform"
    "region-code" = local.region_shortname  # From regions.tf
    "criticality" = "low"
  }

  # Development Pub/Sub Topics Configuration
  pubsub_topics = [
    {
      name                       = "user-events"
      message_retention_duration = "604800s"
      enable_message_ordering    = true
      create_subscription        = true
      subscription_config = {
        ack_deadline_seconds         = 30
        enable_exactly_once_delivery = true
        message_retention_duration   = "604800s"
      }
    },
    {
      name                       = "system-notifications"
      message_retention_duration = "86400s"
      create_subscription        = true
      subscription_config = {
        ack_deadline_seconds  = 10
        retain_acked_messages = false
      }
    },
    {
      name                       = "data-processing"
      message_retention_duration = "172800s"
      create_subscription        = true
      subscription_config = {
        ack_deadline_seconds  = 60
        retain_acked_messages = true
      }
    },
    {
      name                       = "dev-testing"
      message_retention_duration = "86400s"
      create_subscription        = true
      subscription_config = {
        ack_deadline_seconds = 15
      }
    },
    {
      name                       = "debug-events"
      message_retention_duration = "86400s"
      create_subscription        = true
      subscription_config = {
        ack_deadline_seconds = 20
      }
    }
  ]
}