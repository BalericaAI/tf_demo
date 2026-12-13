# AWS learning path

The AWS track lives in `class5/`. It uses `eu-west-1`, VPC `aws_vpc.app1` and CIDR `10.32.0.0/16`.

## Current lesson

[Class 5: Outputs, S3 backend, subnets and Internet Gateway](class5.md) is the detailed beginner runbook. Continue the existing VPC rather than creating a duplicate.

| Source | Topic | Status |
| --- | --- | --- |
| `0-Auth.tf` | AWS provider | Prerequisite |
| `1-VPC.tf` | VPC | Prerequisite |
| `class5_tonight/bootstrap_state/` | S3 bootstrap and outputs | Current |
| `A-backend.tf` | S3 backend migration | Current; use runbook replacement |
| `2-Subnets.tf` | Six subnets | Current |
| `3-IGW.tf` | Internet Gateway | Current |
| `4-NAT.tf`, `5-Route.tf` | NAT and routing | Later |
| `6-SG01-All.tf` | Security groups | Later |
| `7-launchtemplate.tf` to `10-AutoScalingGroup.tf` | Compute and load balancing | Later |
| `11-Key.tf`, `12-Route53.tf`, `13-WAF.tf` | Keys, DNS, WAF | Later; WAF file is empty |

!!! warning
    The original backend sample is not your personal bucket. Follow the migration runbook, not a blind apply of the entire directory.
