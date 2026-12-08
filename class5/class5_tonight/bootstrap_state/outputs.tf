# These outputs refer to resources actually CREATED by bootstrap_state.
# Run them inside bootstrap_state: terraform output
output "bucket_name" {
  description = "S3 bucket managed by the separate bootstrap configuration"
  value       = aws_s3_bucket.terraform_state.bucket
}
output "state_folder" {
  description = "Visual S3 prefix, not a real filesystem directory"
  value       = local.folder
}
output "state_key" {
  description = "Exact S3 object key for the main class5 Terraform state"
  value       = local.state_key
}
output "state_s3_uri" {
  description = "Full location for the future Terraform state object"
  value       = "s3://${aws_s3_bucket.terraform_state.bucket}/${local.state_key}"
}
output "folder_marker_uri" {
  description = "Visible zero-byte folder-marker object created by Terraform"
  value       = "s3://${aws_s3_bucket.terraform_state.bucket}/${aws_s3_object.folder_marker.key}"
}
output "aws_account_id" {
  value = data.aws_caller_identity.current.account_id
}
