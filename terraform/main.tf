# main.tf: the store site, built by Terraform in Floci.
# Run it from the project-store\terraform folder.

# Which plugin (provider) Terraform needs: the AWS provider from HashiCorp.
terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

# Point the AWS provider at Floci instead of real AWS.
provider "aws" {
  region     = "us-east-1"
  access_key = "test" # fake keys: Floci accepts anything
  secret_key = "test"

  # Floci is not real AWS, so skip the checks that need a real account.
  skip_credentials_validation = true
  skip_requesting_account_id  = true
  skip_metadata_api_check     = true

  # Send S3 requests to Floci, as http://localhost:4566/BUCKET/FILE
  s3_use_path_style = true
  endpoints {
    s3 = "http://localhost:4566"
  }
}

# 1. The bucket.
resource "aws_s3_bucket" "store" {
  bucket        = "store-site-tf"
  force_destroy = true # let destroy delete it even if it still holds files

  tags = {
    Project   = "store-site"
    ManagedBy = "terraform"
  }
}

# 2. Turn on static website hosting for the bucket.
resource "aws_s3_bucket_website_configuration" "store" {
  bucket = aws_s3_bucket.store.id

  index_document {
    suffix = "index.html"
  }

  error_document {
    key = "error.html"
  }
}

# 3. Upload the home page from the site folder.
resource "aws_s3_object" "index" {
  bucket       = aws_s3_bucket.store.id
  key          = "index.html"
  source       = "../site/index.html"
  content_type = "text/html"
  etag         = filemd5("../site/index.html") # changes when the file changes
}
