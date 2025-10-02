output "s3_endpoint" {
  value = aws_s3_bucket_website_configuration.static_website.website_endpoint
}

output "s3_domain" {
  value = aws_s3_bucket.putzplan.bucket_regional_domain_name
}

output "s3_arn" {
  value = aws_s3_bucket.putzplan.arn
}

output "s3_id" {
  value = aws_s3_bucket.putzplan.id
}

output "metadata_bucket_arn" {
  value = aws_s3_bucket.putzplan_tracker.arn
}

output "metadata_bucket_name" {
  value = aws_s3_bucket.putzplan_tracker.id
}
