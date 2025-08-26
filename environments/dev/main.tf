# Development Environment - Main Configuration
# Clean and minimal main file

terraform {
  required_version = ">= 1.5"
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 6.0"
    }
  }
}

# Provider Configuration
provider "google" {
  project = local.config.project.project_id
  region  = local.config.project.region
  zone    = local.config.project.zone
}

# Pub/Sub Module
module "pubsub" {
  source = "../../modules/pubsub"
  
  project_id    = local.config.project.project_id
  topics        = local.config.pubsub
  common_labels = local.config.labels
  resource_name = "${local.config.project.environment}-%s"
}
