# Google Cloud learning path

The repository root is the GCP track. The existing Google provider uses the 5.x series and `us-central1`. This page is a source map, not a validated deployment runbook. Later exercises will be expanded individually.

| Lesson | Existing source | What to study |
| --- | --- | --- |
| Authentication | `0-authentication.tf` | Provider, project, credentials |
| Backend | `1-backend.tf` | GCS state and the separately declared Grafana disk |
| VPC | `2-vpc.tf` | Compute and Container APIs, two networks |
| Subnets | `3-subnets.tf` | Primary and secondary IP ranges |
| Cloud Router | `4-router.tf` | Regional routing |
| Cloud NAT | `5-nat.tf` | NAT and external address |
| Firewall | `6-firewall.tf` | SSH and HTTP rules; review allowed sources |
| Compute | `7-compute.tf` | Two VM resources |
| Outputs | `8-outputs.tf` | VM names, addresses and SSH command |
| GKE | `9-cluster.tf` | Kubernetes cluster |
| Node pools | `10-nodepool.tf` | General and spot pools |
| Service accounts | `11-serviceaccount.tf` | IAM and workload identity |
| Runtime | `12-runtime.tf` | Credential retrieval and kubectl commands |
| Vertex AI | `13-vertex-agent-iam.tf` | APIs, service account and IAM bindings |

## Network ranges in the existing source

| Subnetwork | Primary | Secondary ranges |
| --- | --- | --- |
| `private` | `10.0.0.0/18` | `10.48.0.0/14`, `10.52.0.0/20` |
| `maria` | `10.1.0.0/18` | `10.248.0.0/14`, `10.252.0.0/20` |

!!! note "Instructor checkpoint"
    Verify your approved project, credentials, billing and existing backend before running Terraform. GKE, VMs, disks and NAT can incur charges. Do not copy credentials from the repository. Detailed GCP gate instructions are not yet published.
