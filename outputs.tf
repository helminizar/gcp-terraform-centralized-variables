# Global Outputs - Pub/Sub Focus
output "project_info" {
  description = "Project information"
  value = {
    project_id  = var.project_id
    environment = var.environment
    region      = var.region
    zone        = var.zone
  }
}

output "resource_naming" {
  description = "Resource naming configuration"
  value = {
    prefix = local.name_prefix
    suffix = local.name_suffix
    labels = local.common_labels
  }
}

# Pub/Sub Outputs
output "pubsub_resources" {
  description = "Pub/Sub topics and subscriptions"
  value = {
    topics = {
      for topic in module.pubsub.topics : topic.name => {
        name = topic.name
        id   = topic.id
      }
    }
    subscriptions = {
      for sub in module.pubsub.subscriptions : sub.name => {
        name  = sub.name
        topic = sub.topic
        id    = sub.id
      }
    }
    topic_names = module.pubsub.topic_names
  }
}

# Summary Output
output "infrastructure_summary" {
  description = "Summary of all created resources"
  value = {
    resource_counts = {
      pubsub_topics        = length(module.pubsub.topics)
      pubsub_subscriptions = length(module.pubsub.subscriptions)
      dead_letter_topics   = length(module.pubsub.dead_letter_topics)
    }
    estimated_monthly_cost = "< $1 USD (using free tier Pub/Sub resources)"
    architecture_focus     = "Pub/Sub messaging and event-driven patterns"
  }
}
