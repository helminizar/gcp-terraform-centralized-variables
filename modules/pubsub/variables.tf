# Pub/Sub Module Variables
variable "project_id" {
  description = "The GCP project ID"
  type        = string
}

variable "topics" {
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
}

variable "common_labels" {
  description = "Common labels to apply to all resources"
  type        = map(string)
  default     = {}
}

variable "resource_name" {
  description = "Resource naming template"
  type        = string
}
