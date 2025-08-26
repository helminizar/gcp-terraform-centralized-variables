# Pub/Sub Topics
resource "google_pubsub_topic" "topics" {
  for_each = { for topic in var.topics : topic.name => topic }
  
  name    = format(var.resource_name, each.value.name)
  project = var.project_id
  
  message_retention_duration = each.value.message_retention_duration
  
  # Remove the message_storage_policy block since eu-west1 is not supported
  # Pub/Sub will use the default global storage policy
  
  labels = merge(
    var.common_labels,
    {
      resource-type = "pubsub-topic"
      topic-name    = each.value.name
    }
  )
}

# Pub/Sub Topic Schemas (optional, for structured messages)
resource "google_pubsub_schema" "topic_schemas" {
  for_each = {
    for topic in var.topics : topic.name => topic
    if topic.name == "user-events" # Only create schema for specific topics
  }
  
  name       = format(var.resource_name, "${each.value.name}-schema")
  type       = "AVRO"
  definition = jsonencode({
    type = "record"
    name = "UserEvent"
    fields = [
      {
        name = "userId"
        type = "string"
      },
      {
        name = "eventType"
        type = "string"
      },
      {
        name = "timestamp"
        type = "long"
      },
      {
        name = "metadata"
        type = {
          type = "map"
          values = "string"
        }
        default = {}
      }
    ]
  })
}

# Pub/Sub Subscriptions
resource "google_pubsub_subscription" "subscriptions" {
  for_each = {
    for topic in var.topics : topic.name => topic
    if topic.create_subscription
  }
  
  name    = format(var.resource_name, "${each.value.name}-sub")
  topic   = google_pubsub_topic.topics[each.key].name
  project = var.project_id
  
  ack_deadline_seconds       = each.value.subscription_config.ack_deadline_seconds
  message_retention_duration = each.value.subscription_config.message_retention_duration
  retain_acked_messages      = each.value.subscription_config.retain_acked_messages
  enable_exactly_once_delivery = each.value.subscription_config.enable_exactly_once_delivery
  
  # Exponential backoff settings
  retry_policy {
    minimum_backoff = "10s"
    maximum_backoff = "600s"
  }
  
  # Dead letter policy for failed messages
  dynamic "dead_letter_policy" {
    for_each = each.value.name == "data-processing" ? [1] : []
    content {
      dead_letter_topic     = google_pubsub_topic.dead_letter_topics[each.key].id
      max_delivery_attempts = 5
    }
  }
  
  labels = merge(
    var.common_labels,
    {
      resource-type = "pubsub-subscription"
      topic-name    = each.value.name
    }
  )
}

# Dead Letter Topics (for failed message handling)
resource "google_pubsub_topic" "dead_letter_topics" {
  for_each = {
    for topic in var.topics : topic.name => topic
    if topic.create_subscription && topic.name == "data-processing"
  }
  
  name    = format(var.resource_name, "${each.value.name}-dlq")
  project = var.project_id
  
  message_retention_duration = "2592000s" # 30 days
  
  labels = merge(
    var.common_labels,
    {
      resource-type = "pubsub-dead-letter-topic"
      topic-name    = each.value.name
    }
  )
}

# Dead Letter Subscriptions
resource "google_pubsub_subscription" "dead_letter_subscriptions" {
  for_each = google_pubsub_topic.dead_letter_topics
  
  name    = format(var.resource_name, "${replace(each.key, "-dlq", "")}-dlq-sub")
  topic   = each.value.name
  project = var.project_id
  
  ack_deadline_seconds       = 60
  message_retention_duration = "2592000s" # 30 days
  
  labels = merge(
    var.common_labels,
    {
      resource-type = "pubsub-dead-letter-subscription"
    }
  )
}

# Data source for current config
data "google_client_config" "current" {}
