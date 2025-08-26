# Main Terraform Configuration - Pub/Sub Focus
terraform {
  required_version = ">= 1.5"
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 5.0"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.0"
    }
  }
}

# Provider Configuration
provider "google" {
  project = var.project_id
  region  = var.region
  zone    = var.zone
}

# Random ID for unique resource naming
resource "random_id" "suffix" {
  byte_length = 4
}

# Local values for consistent naming and labeling
locals {
  # Naming convention
  name_prefix = var.resource_prefix != "" ? "${var.resource_prefix}-" : ""
  name_suffix = var.resource_suffix != "" ? "-${var.resource_suffix}" : "-${random_id.suffix.hex}"
  
  # Combined labels
  common_labels = merge(
    var.common_labels,
    {
      environment = var.environment
      project     = var.project_id
      region      = var.region
    }
  )
  
  # Resource naming helper
  pubsub_topic_name = "${local.name_prefix}%s${local.name_suffix}"
}

# Pub/Sub Module
module "pubsub" {
  source = "./modules/pubsub"
  
  project_id     = var.project_id
  topics         = var.pubsub_topics
  common_labels  = local.common_labels
  resource_name  = local.pubsub_topic_name
}
