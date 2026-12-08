# Place this file in the main class5/ folder.
# Outputs print Terraform-known values after apply and after state migration.
output "vpc_id" {
  description = "VPC created in class5/1-VPC.tf"
  value       = aws_vpc.app1.id
}
output "vpc_cidr" {
  value = aws_vpc.app1.cidr_block
}

# After placing 2-Subnets.tf into class5/, UNCOMMENT the block below.
# Terraform cannot reference subnets until their resource blocks exist.
# output "public_subnet_ids" {
#   value = {
#     a = aws_subnet.public-eu-west-1a.id
#     b = aws_subnet.public-eu-west-1b.id
#     c = aws_subnet.public-eu-west-1c.id
#   }
# }
# output "private_subnet_ids" {
#   value = {
#     a = aws_subnet.private-eu-west-1a.id
#     b = aws_subnet.private-eu-west-1b.id
#     c = aws_subnet.private-eu-west-1c.id
#   }
# }

# After placing 3-IGW.tf into class5/, UNCOMMENT this output.
# output "internet_gateway_id" {
#   value = aws_internet_gateway.igw.id
# }

# S3 bucket and S3 folder outputs belong in bootstrap_state/outputs.tf:
#   cd bootstrap_state && terraform output
# They cannot reference bootstrap resources from this separate root module.
# To confirm that state EXISTS remotely, use aws s3api head-object.
