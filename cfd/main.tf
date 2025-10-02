resource "aws_cloudfront_origin_access_identity" "oai" {
  comment = "OAI for my secure static site"
}

resource "aws_cloudfront_origin_request_policy" "api_policy" {
  name = "CleaningAPIPolicy"

  cookies_config {
    cookie_behavior = "none"
  }

  headers_config {
    header_behavior = "none"
  }

  query_strings_config {
    query_string_behavior = "all"
  }
}

resource "aws_cloudfront_distribution" "cfd" {
  origin {
    domain_name = var.bucket_domain
    origin_id   = "S3origin"
    s3_origin_config {
      origin_access_identity = aws_cloudfront_origin_access_identity.oai.cloudfront_access_identity_path
    }
  }

  origin {
    domain_name = var.api_gateway_url
    origin_id   = "api-origin"

    custom_origin_config {
      http_port              = 80
      https_port             = 443
      origin_protocol_policy = "https-only"
      origin_ssl_protocols   = ["TLSv1.2"]
    }

    custom_header {
      name  = "X-API-Key"
      value = var.api_secret
    }
  }

  enabled             = true
  default_root_object = "index.html"
  default_cache_behavior {
    target_origin_id       = "S3origin"
    viewer_protocol_policy = "redirect-to-https"
    allowed_methods        = ["HEAD", "DELETE", "POST", "GET", "OPTIONS", "PUT", "PATCH"]
    cached_methods         = ["GET", "HEAD"]
    # trusted_signers        = ["self"]
    cache_policy_id    = data.aws_cloudfront_cache_policy.caching_optimized.id
    trusted_key_groups = [var.key_group_id]
  }

  ordered_cache_behavior {
    path_pattern     = "/api/*"
    target_origin_id = "api-origin"

    allowed_methods = ["HEAD", "DELETE", "POST", "GET", "OPTIONS", "PUT", "PATCH"]
    cached_methods  = ["GET", "HEAD"]

    cache_policy_id          = data.aws_cloudfront_cache_policy.caching_disabled.id
    origin_request_policy_id = aws_cloudfront_origin_request_policy.api_policy.id
    trusted_key_groups       = [var.key_group_id]

    viewer_protocol_policy = "https-only"
  }

  restrictions {
    geo_restriction {
      restriction_type = "whitelist"
      locations        = ["DE", "AT", "ES"]
    }
  }

  viewer_certificate {
    cloudfront_default_certificate = true
  }

  price_class = "PriceClass_100"
}

# cache policy is required to be attached to cfd
data "aws_cloudfront_cache_policy" "caching_optimized" {
  name = "Managed-CachingOptimized"
}
data "aws_cloudfront_cache_policy" "caching_disabled" {
  name = "Managed-CachingDisabled"
}


resource "aws_s3_bucket_policy" "cdn_access" {
  bucket = var.aws_s3_bucket_putzplan_id
  policy = data.aws_iam_policy_document.grant_cdn_access.json

}

data "aws_iam_policy_document" "grant_cdn_access" {
  statement {
    principals {
      type        = "AWS"
      identifiers = [aws_cloudfront_origin_access_identity.oai.iam_arn]
    }
    actions = [
      "s3:GetObject"
    ]
    resources = [
      "${var.aws_s3_bucket_putzplan_arn}/*"
    ]
  }
}

