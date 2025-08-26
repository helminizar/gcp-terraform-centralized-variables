# Pub/Sub Module Outputs

output "topics" {
  description = "Created Pub/Sub topics"
  value = [
    for topic in google_pubsub_topic.topics : {
      name = topic.name
      id   = topic.id
    }
  ]
}

output "subscriptions" {
  description = "Created Pub/Sub subscriptions"
  value = [
    for sub in google_pubsub_subscription.subscriptions : {
      name  = sub.name
      topic = sub.topic
      id    = sub.id
    }
  ]
}

output "dead_letter_topics" {
  description = "Created dead letter topics"
  value = [
    for topic in google_pubsub_topic.dead_letter_topics : {
      name = topic.name
      id   = topic.id
    }
  ]
}

output "topic_names" {
  description = "List of topic names"
  value       = [for topic in google_pubsub_topic.topics : topic.name]
}

output "subscription_names" {
  description = "List of subscription names"
  value       = [for sub in google_pubsub_subscription.subscriptions : sub.name]
}
