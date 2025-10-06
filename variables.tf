variable "key_group_cloudfront" {
  type        = string
  description = "the ID of the key group that contains the public key linked to the key you want to use for signing URLs"
}

variable "metadata_filename" {
  type        = string
  description = "Name of the JSON-file that contains the metadata in same manner as sample-metadata.json"
}
