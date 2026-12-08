# CLASS 5 - bootstrap_state/create_s3.tf
# Run Terraform from THIS bootstrap_state folder, NOT class5's main folder.
# The storage bucket must be created BEFORE the class5 backend can use it.
# This bootstrap configuration keeps its OWN local Terraform state.

terraform {
  required_version = ">= 1.10.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 5.0, < 7.0"
    }
  }
}

provider "aws" {
  region = "eu-west-1"
}

variable "student_id" {
  description = "Your unique lowercase name or ID, e.g. chewbacca01 (letters, numbers, hyphens)."
  type        = string
  validation {
    condition     = can(regex("^[a-z0-9][a-z0-9-]{1,22}[a-z0-9]$", var.student_id))
    error_message = "Use 3-24 lowercase letters/numbers/hyphens; start and end with a letter/number."
  }
}

data "aws_caller_identity" "current" {}

locals {
  # S3 bucket names are globally unique across AWS accounts.
  # A dedicated account + student suffix avoids classmate name collisions.
  bucket_name = "seir-tfstate-${data.aws_caller_identity.current.account_id}-${var.student_id}"
  folder      = "class5/"
  state_key   = "${local.folder}terraform.tfstate"
}

resource "aws_s3_bucket" "terraform_state" {
  bucket        = local.bucket_name
  force_destroy = false  # Never empty the state bucket automatically.
  tags = {
    Name      = "Class5 Terraform remote state"
    Purpose   = "Terraform state - preserve"
    StudentID = var.student_id
  }
}

resource "aws_s3_bucket_versioning" "terraform_state" {
  bucket = aws_s3_bucket.terraform_state.id
  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_public_access_block" "terraform_state" {
  bucket                  = aws_s3_bucket.terraform_state.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_server_side_encryption_configuration" "terraform_state" {
  bucket = aws_s3_bucket.terraform_state.id
  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

# This is an OPTIONAL visual folder marker for the S3 console.
# Terraform state actually goes into the object KEY class5/terraform.tfstate.
# Do NOT write or upload terraform.tfstate manually to this folder.
resource "aws_s3_object" "folder_marker" {
  bucket  = aws_s3_bucket.terraform_state.id
  key     = local.folder
  content = ""
  depends_on = [aws_s3_bucket_versioning.terraform_state]
}
