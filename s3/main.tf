locals {
  all_files = fileset(var.website_files_path, "**")

  website_files = [
    for file in local.all_files : file
    if !contains([".DS_Store"], basename(file))
  ]
}

resource "aws_s3_bucket" "putzplan" {
  bucket = "putzplan"
}

resource "aws_s3_bucket" "putzplan_tracker" {
  bucket = "putzplan-tracker"
}

# resource "aws_s3_object" "object" {
#   for_each = { for file in local.website_files : file => file }

#   bucket = aws_s3_bucket.putzplan.id
#   key    = each.key
#   source = "${var.website_files_path}/${each.key}"
#   etag   = filemd5("${var.website_files_path}/${each.key}")


#   content_type = lookup({
#     html = "text/html"
#     css  = "text/css"
#     js   = "application/javascript"
#   }, split(".", each.key)[length(split(".", each.key)) - 1], "binary/octet-stream")
# }

resource "aws_s3_object" "index" {
  bucket = aws_s3_bucket.putzplan.id
  key    = "index.html"
  content = templatefile("${var.website_files_path}/index.html.tpl", {
    api_gateway_url = var.lambda_endpoint
  })
  content_type = "text/html"
}


resource "aws_s3_bucket_website_configuration" "static_website" {

  bucket = aws_s3_bucket.putzplan.id
  index_document {
    suffix = "index.html"
  }
}

resource "aws_s3_bucket_public_access_block" "public_access" {
  bucket = aws_s3_bucket.putzplan.id

  block_public_acls       = false
  block_public_policy     = false
  ignore_public_acls      = false
  restrict_public_buckets = false
}
