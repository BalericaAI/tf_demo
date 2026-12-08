# Class5 Tonight - Four Beginner Terraform Exercises

**Based on** https://github.com/BalericaAI/tf_demo/tree/main/class5

This is a **teaching overlay**, not a replacement repo. **Read Runbook.md first.**

## Files

- `Runbook.md` - full independent-study walkthrough.
- `bootstrap_state/create_s3.tf` - a standalone Terraform root module that creates S3 bucket + protections + a visual `class5/` marker.
- `bootstrap_state/outputs.tf` - verified bucket/prefix/object location outputs.
- `bootstrap_state/terraform.tfvars.example` - unique student suffix; copy to `terraform.tfvars`.
- `lesson_files/A-backend.tf` - main project backend configuration template, replace placeholder AFTER bootstrap.
- `lesson_files/outputs.tf` - main project VPC outputs; uncomment subnet/IGW outputs when those files are introduced.
- `staged_network/2-Subnets.tf` - same six resource addresses and CIDRs as the existing repo.
- `staged_network/3-IGW.tf` - same IGW resource address as the existing repo.

## Important

The existing `class5` repo contains Terraform files for many advanced resources, even though students have only deployed the VPC. Do **not** run `terraform apply` against all of those files at once. Read the staged-file warning in Runbook.md.

The bootstrap state remains separate and local; the **main VPC state** migrates to S3 using `terraform init -migrate-state`. No local state copy is to be deleted until the remote state object and backup have been verified.
