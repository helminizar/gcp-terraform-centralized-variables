# Common Variables Module - Single Source of Truth
# All variable declarations are centralized here

# Core Configuration Variables
variable "project_id" {
  description = "The GCP project ID where resources will be created"
  type        = string
  validation {
    condition     = length(var.project_id) > 0
    error_message = "Project ID cannot be empty."
  }
}

variable "region" {
  description = "Default GCP region for resources"
  type        = string
  default     = "europe-west1"
  
  validation {
    condition = contains([
      "us-central1", "us-east1", "us-west1", "us-west2", "us-west3", "us-west4",
      "europe-west1", "europe-west2", "europe-west3", "europe-west4", "europe-west6",
      "asia-east1", "asia-east2", "asia-southeast1", "asia-southeast2", "asia-northeast1", "asia-northeast2", "asia-northeast3"
    ], var.region)
    error_message = "Region must be a valid GCP region."
  }
}

variable "zone" {
  description = "Default GCP zone for resources"
  type        = string
  default     = "europe-west1-b"
}

variable "environment" {
  description = "Environment name (dev, staging, production)"
  type        = string
  
  validation {
    condition     = contains(["dev", "staging", "production"], var.environment)
    error_message = "Environment must be one of: dev, staging, production."
  }
}

# Naming and Organization Variables
variable "organization" {
  description = "Organization or company name for resource naming"
  type        = string
  default     = ""
}

variable "project_name" {
  description = "Project name for resource naming"
  type        = string
  default     = ""
}

variable "naming_convention" {
  description = "Naming convention pattern for resources"
  type        = string
  default     = "{environment}-{resource_name}"
  
  validation {
    condition = can(regex("\\{resource_name\\}", var.naming_convention))
    error_message = "Naming convention must include {resource_name} placeholder."
  }
}

variable "resource_prefix" {
  description = "Prefix for resource names (optional)"
  type        = string
  default     = ""
}

variable "resource_suffix" {
  description = "Suffix for resource names (optional)"
  type        = string
  default     = ""
}

# Business and Operational Variables
variable "business_unit" {
  description = "Business unit or department"
  type        = string
  default     = "engineering"
}

variable "cost_center" {
  description = "Cost center for billing and accounting"
  type        = string
  default     = "infrastructure"
}

variable "team" {
  description = "Team responsible for the resources"
  type        = string
  default     = "platform"
}

variable "owner" {
  description = "Owner or maintainer of the resources"
  type        = string
  default     = ""
}

variable "application" {
  description = "Application or service name"
  type        = string
  default     = "pubsub-infrastructure"
}

variable "data_classification" {
  description = "Data classification level"
  type        = string
  default     = "internal"
  
  validation {
    condition     = contains(["public", "internal", "confidential", "restricted"], var.data_classification)
    error_message = "Data classification must be one of: public, internal, confidential, restricted."
  }
}

variable "backup_required" {
  description = "Whether backup is required for this resource"
  type        = bool
  default     = true
}

variable "monitoring_enabled" {
  description = "Whether monitoring should be enabled"
  type        = bool
  default     = true
}

variable "compliance_requirements" {
  description = "List of compliance requirements"
  type        = list(string)
  default     = []
  
  validation {
    condition = alltrue([
      for req in var.compliance_requirements : 
      contains(["gdpr", "hipaa", "sox", "pci-dss", "iso27001", "none"], req)
    ])
    error_message = "Compliance requirements must be from: gdpr, hipaa, sox, pci-dss, iso27001, none."
  }
}

variable "common_labels" {
  description = "Common labels to apply to all resources"
  type        = map(string)
  default     = {}
}

# Pub/Sub Topic Configuration
variable "pubsub_topics" {
  description = "List of Pub/Sub topics to create with their configurations"
  type = list(object({
    name                       = string
    message_retention_duration = optional(string, "86400s")
    enable_message_ordering    = optional(bool, false)
    create_subscription        = optional(bool, true)
    subscription_config = optional(object({
      ack_deadline_seconds         = optional(number, 20)
      message_retention_duration   = optional(string, "604800s")
      retain_acked_messages        = optional(bool, false)
      enable_exactly_once_delivery = optional(bool, false)
    }), {})
  }))
  default = []
  
  validation {
    condition     = length(var.pubsub_topics) > 0
    error_message = "At least one Pub/Sub topic must be defined."
  }
}

# Static creation date to prevent drift
variable "creation_date" {
  description = "Static creation date for resources (YYYY-MM-DD)"
  type        = string
  default     = "2025-01-22"
  
  validation {
    condition = can(regex("^[0-9]{4}-[0-9]{2}-[0-9]{2}$", var.creation_date))
    error_message = "Creation date must be in YYYY-MM-DD format."
  }
}