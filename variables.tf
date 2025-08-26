# Global Variables - Centralized Configuration for Pub/Sub
variable "project_id" {
  description = "The GCP project ID"
  type        = string
}

variable "environment" {
  description = "Environment name (dev, production)"
  type        = string
  default     = "dev"
  
  validation {
    condition     = contains(["dev", "production"], var.environment)
    error_message = "Environment must be one of: dev, production."
  }
}

variable "region" {
  description = "Default GCP region for resources"
  type        = string
  default     = "us-central1"
}

variable "zone" {
  description = "Default GCP zone for resources"
  type        = string
  default     = "us-central1-a"
}

# Pub/Sub Configuration
variable "pubsub_topics" {
  description = "List of Pub/Sub topics to create"
  type = list(object({
    name                       = string
    message_retention_duration = optional(string, "86400s")
    enable_message_ordering    = optional(bool, false)
    create_subscription        = optional(bool, true)
    subscription_config = optional(object({
      ack_deadline_seconds       = optional(number, 20)
      message_retention_duration = optional(string, "604800s")
      retain_acked_messages      = optional(bool, false)
      enable_exactly_once_delivery = optional(bool, false)
    }), {})
  }))
  default = [
    {
      name = "user-events"
      message_retention_duration = "604800s"
      enable_message_ordering = true
      create_subscription = true
      subscription_config = {
        ack_deadline_seconds = 30
        enable_exactly_once_delivery = true
      }
    },
    {
      name = "system-notifications"
      create_subscription = true
    },
    {
      name = "data-processing"
      message_retention_duration = "172800s"
      create_subscription = true
      subscription_config = {
        ack_deadline_seconds = 60
        retain_acked_messages = true
      }
    }
  ]
}

# Labels and Tags
variable "common_labels" {
  description = "Common labels to apply to all resources"
  type        = map(string)
  default = {
    "managed-by"   = "terraform"
    "team"         = "platform"
    "cost-center"  = "engineering"
  }
}

variable "resource_prefix" {
  description = "Prefix for resource names"
  type        = string
  default     = ""
}

variable "resource_suffix" {
  description = "Suffix for resource names"
  type        = string
  default     = ""
}
