# SEIR Foundations - Class 5: Output, S3 Backend, Six Subnets, Internet Gateway

**Student version - beginner / slow-paced / read without attending class**

**Existing source:** https://github.com/BalericaAI/tf_demo/tree/main/class5

## Tonight's contract (read this before touching Terraform)

We are NOT starting a new VPC. We are continuing the one created last class.
The existing class uses **AWS eu-west-1**, **aws_vpc.app1**, **10.32.0.0/16**.
We are NOT creating NAT, routes, EC2, load balancers or security groups tonight.

**Absolutely no `terraform destroy`, `terraform state rm`, `terraform init -reconfigure` during migration, deleting local state before verification, or `-auto-approve`.** If a plan proposes destroying your existing VPC, STOP and ask the instructor.

### A subtle rule: Terraform sees ALL `.tf` files in its current directory

The GitHub repository already contains `2-Subnets.tf`, `3-IGW.tf`, `4-NAT.tf`, and many later `.tf` files. If left together in your live working folder, Terraform can plan many resources even though you only studied `0-Auth.tf` and `1-VPC.tf`.

**Before any main-project plan:** run `terraform state list` (after confirming which backend is active) and confirm that the ONLY managed resource is `aws_vpc.app1`. If more exist, do not move or remove code - ask your instructor because removing a resource block may schedule its destruction.

For students who truly only deployed the VPC, the instructor should have them move the later `.tf` files into a sibling folder, such as `class5_later/`, **outside** `class5/`, and copy back just the files covered tonight at the indicated steps. Do not rename the existing `0-Auth.tf` or `1-VPC.tf`. The separate `bootstrap_state/` folder is safe: Terraform does not read nested folders as part of a root module.

**Do not blindly overwrite the Git repository's existing `A-backend.tf`:** it currently names bucket `mylocalterraform` and key `MyLinuxBox`, which are not our new state location.

## 0. Preparations and vocabulary

- **Resource:** AWS object created by Terraform, for example `aws_vpc.app1`.
- **Output:** a value Terraform prints, for example the AWS VPC ID; output does not create the VPC.
- **State:** Terraform's mapping between resource addresses and AWS objects. Today, students have local `terraform.tfstate`.
- **Backend:** where Terraform reads and writes its state. We will use S3.
- **S3 bucket:** globally unique container for objects; bucket naming must be unique across AWS.
- **S3 folder/prefix:** logical path in an object name; `class5/` is a prefix, not a filesystem directory.
- **S3 object key:** `class5/terraform.tfstate` is the complete state filename within the bucket.
- **Terraform root module:** the `.tf` files together in one directory; our bootstrap and application are TWO separate root modules.

The progression is: local Terraform state -> Terraform-created S3 bucket -> `terraform init -migrate-state` -> remote Terraform state -> six subnets -> IGW.

Check tools and AWS identity:

```bash
terraform version
aws --version
aws sts get-caller-identity
aws ec2 describe-availability-zones --region eu-west-1 --query 'AvailabilityZones[?State==`available`].ZoneName' --output table
pwd
```

**STOP** if `eu-west-1a`, `eu-west-1b`, `eu-west-1c` are not available to your account, or the AWS account is not your approved student account. Do not switch AWS region without also adapting the VPC files.

## 1. Teach OUTPUTS first (5-10 minutes)

**FIRST, before running any main-project `terraform plan` or `terraform apply`:** take the protected local-state backup described in Section 2 and stage the not-yet-taught `.tf` files outside the active `class5/` directory. The GitHub repository already contains many future resources. The only managed infrastructure expected at this point is `aws_vpc.app1`. If `terraform state list` includes more resources, STOP rather than removing their configuration. If the existing `A-backend.tf` prevents local-state inspection, have the instructor check the active backend configuration and the preserved local state before proceeding. After staging, return here for the first output exercise.

In `class5/`, copy `lesson_files/outputs.tf` to `outputs.tf` without copying any of the later network files yet. Students already have `0-Auth.tf` and `1-VPC.tf`.

The active outputs are:

```hcl
output "vpc_id" {
  description = "VPC created in class5/1-VPC.tf"
  value       = aws_vpc.app1.id
}
output "vpc_cidr" {
  value = aws_vpc.app1.cidr_block
}
```

What does `aws_vpc.app1.id` mean? It is a resource reference: `aws_vpc` (type) + `app1` (local label) + `.id` (AWS-assigned identifier). Terraform evaluates it after it knows the VPC.

When safely using the existing local state (before backend switch):

```bash
terraform fmt
terraform validate
terraform apply
terraform output
terraform output -raw vpc_id
```

Review plan; if it proposes unexpected VPC changes or more than outputs-only state update, STOP. `terraform output` prints values already stored in state; newly declared outputs often need an approved apply to appear.

## 2. Preserve and inspect your LOCAL state (10 minutes)

Be inside `class5/` and verify the provider remains eu-west-1 and the active state is LOCAL. In the previous session students should have `terraform.tfstate` in this directory. If you initialized a remote backend already, STOP and ask the instructor: this migration is for LOCAL-STATE students only.

```bash
pwd
ls -l terraform.tfstate
terraform state list
```

Expected **for this lesson:** only `aws_vpc.app1` (no subnets, no IGW, no EC2). Output declarations are not managed resources. If you have more resources, **do not remove their HCL**.

**Instructor-supervised protected backup:** copy `terraform.tfstate` to a protected location OUTSIDE the Git repo; do not commit, email, or post it. Local backups may contain secrets. Example:

```bash
mkdir -p "$HOME/terraform-state-backups"
cp terraform.tfstate "$HOME/terraform-state-backups/class5-before-s3.tfstate"
chmod 600 "$HOME/terraform-state-backups/class5-before-s3.tfstate"
```

The backup is temporary recovery evidence; after the remote state is confirmed, move the recovery copy to the approved secure backup location and remove local copies under instructor-approved retention policy. Never delete the ONLY good copy.

### Keep out later `.tf` files

The live class5 directory should have only active `0-Auth.tf`, `1-VPC.tf`, and `outputs.tf` (plus the existing `A-backend.tf`, addressed next) during the backend lesson. On a machine with *only* `aws_vpc.app1` managed, move `2-Subnets.tf` through `13-WAF.tf` to the sibling `class5_later` folder. A **directory within class5 is also acceptable** because Terraform does not recursively load nested modules; for maximum clarity use a sibling folder. Keep the originals intact for later instruction.

**The existing `A-backend.tf` currently points to an unrelated bucket.** Once the instructor verifies your active state is local, move that old file out of the root temporarily, e.g. into the same staging folder. Do not invoke `init -reconfigure` as a shortcut.

## 3. BOOTSTRAP - create S3 with Terraform, not the console (15-25 minutes)

**Problem:** A backend cannot connect to an S3 bucket until that bucket exists. And an S3 backend block cannot read a Terraform resource created in the same root configuration.

**Solution:** A second, small Terraform project creates the bucket FIRST. The files are:

```
class5/
  0-Auth.tf
  1-VPC.tf
  outputs.tf
  bootstrap_state/
    create_s3.tf
    outputs.tf
    terraform.tfvars
```

The bootstrap folder has its **own provider configuration and its own local state**, completely separate from the main VPC. Do not mix bootstrap code with the main class5 files; **do not migrate bootstrap state into its own S3 bucket**.

From `class5/bootstrap_state/`:

```bash
cp terraform.tfvars.example terraform.tfvars
```

Edit only this line:

```hcl
student_id = "chewbacca01"
```

Pick your own distinct lowercase name/ID, 3-24 characters. The resulting bucket is:

`seir-tfstate-<YOUR_12_DIGIT_AWS_ACCOUNT_ID>-<YOUR_STUDENT_ID>`

Run:

```bash
terraform init
terraform fmt
terraform validate
terraform plan -out=bootstrap.tfplan
terraform show bootstrap.tfplan
terraform apply bootstrap.tfplan
terraform output
```

Expected resources: `aws_s3_bucket.terraform_state`, bucket versioning, public access block, encryption configuration, and `aws_s3_object.folder_marker` (**5 bootstrap resources**). No VPC should appear in the bootstrap plan.

You may see the console show a folder named `class5`. The marker object is `class5/` and is not the state file.

The bootstrap outputs show the real bucket and folder:

```text
bucket_name = "seir-tfstate-123456789012-chewbacca01"
state_folder = "class5/"
state_key = "class5/terraform.tfstate"
state_s3_uri = "s3://seir-tfstate-123456789012-chewbacca01/class5/terraform.tfstate"
```

**These are fictional sample values, not your actual AWS account or bucket.** Bucket creation and versioning require AWS IAM permissions. If AWS denies them, do not attach AdministratorAccess without instructor approval.

Check AWS independently:

```bash
BUCKET=$(terraform output -raw bucket_name)
aws s3api head-bucket --bucket "$BUCKET" --region eu-west-1
aws s3api get-bucket-versioning --bucket "$BUCKET"
aws s3 ls "s3://$BUCKET/class5/"
```

Important: AWS recommends allowing versioning changes to propagate before writing objects, particularly for first-time activation. The instructor should confirm bucket versioning status and allow propagation before migrating a state file.

### Why does the marker exist?

`aws_s3_object.folder_marker` creates a harmless zero-byte object with the key `class5/`. This makes the prefix visible in S3 UIs. When you later migrate, Terraform writes the actual `class5/terraform.tfstate` object. NEVER manually create an empty `terraform.tfstate` object; Terraform needs to migrate the real state.

**STOP if your bucket name already exists under someone else's account.** Choose a different student ID instead of attempting to overwrite it.

## 4. Change `A-backend.tf` to point at your new bucket (5 minutes)

Return to the **main** `class5/` root directory. Put the supplied `lesson_files/A-backend.tf` there, replacing the previous class sample's backend block *only after* bootstrap completed.

Edit `bucket` only; `key` must include `class5/` plus `terraform.tfstate`:

```hcl
terraform {
  backend "s3" {
    bucket       = "seir-tfstate-123456789012-chewbacca01" # YOUR bucket
    key          = "class5/terraform.tfstate"
    region       = "eu-west-1"
    encrypt      = true
    use_lockfile = true
  }
}
```

**This backend block is an instruction to Terraform, not a request to create S3.** Backend blocks have no normal `var.xxx` interpolation, so manually copy the bucket name from the verified bootstrap output.

S3 locking with `use_lockfile = true` requires **Terraform CLI 1.10 or newer** and adequate IAM permission to create and remove the `.tflock` object. Students must already have permissions to list the bucket and read/write the state key. Denied permission is a reason to check IAM, not to disable locking.

### Is the S3 folder really a folder?

In S3 the object key is `class5/terraform.tfstate`; the console draws `/` as a visual folder separator. You do **not** type `folder = ...` in `backend.tf`. You define `key = "class5/terraform.tfstate"`.

## 5. MIGRATE the EXISTING local state into S3 (10-15 minutes)

**Before the command:** verify `terraform.tfstate` still exists locally, protected backup exists, your main `A-backend.tf` refers to YOUR bucket, and you are in the main class5 directory, NOT bootstrap_state.

```bash
pwd
terraform version
terraform init -migrate-state
```

Terraform may ask whether to copy your existing state to the new S3 backend. **Read the actual prompt and approve migration only if the source state and destination bucket/key are correct.** Do not use `-force-copy`, `-reconfigure`, `terraform state push` or `terraform import`.

Verify the real state object in S3; a folder marker alone is NOT proof:

```bash
aws s3api head-object --bucket YOUR_REAL_BUCKET_NAME --key class5/terraform.tfstate
aws s3 ls s3://YOUR_REAL_BUCKET_NAME/class5/
terraform state list
terraform output -raw vpc_id
terraform plan -detailed-exitcode
```

Interpret exit codes: `0` no changes; `1` error; `2` proposed changes. Since only existing VPC and outputs are active, after successful migration and approved outputs apply, expect **0**. If Terraform plans another VPC, your state mapping is wrong; STOP and ask the instructor.

**Important distinction:** Terraform may leave local backup files and a `.terraform` initialization directory. They are not the authoritative remote state after successful migration. Do not blindly `rm -rf` anything. Have the instructor verify remote state object and history, then follow the institution's secure backup retention procedure. On an unmanaged student notebook, remove extra local *copies* of state only after an approved protected backup exists and migration is confirmed. Do not delete remote state.

**Don't commit:** state files, `.terraform/`, temporary plan files, `terraform.tfvars`, credentials.

## 6. SUBNETS - six simple /24 networks (15-20 minutes)

Now, and only now, move/copy `2-Subnets.tf` into the main `class5/` directory (the original file has the same resource addresses; the provided staged copy only reformats and standardizes a spelling error in tags).

### Addressing explanation

A subnet divides the `10.32.0.0/16` VPC into smaller networks. Each `/24` provides 256 IPv4 addresses, of which AWS reserves 5, leaving **251 usable** per subnet.

| AZ | Public subnet CIDR | Private subnet CIDR |
|---|---|---|
| eu-west-1a | `10.32.1.0/24` | `10.32.11.0/24` |
| eu-west-1b | `10.32.2.0/24` | `10.32.12.0/24` |
| eu-west-1c | `10.32.3.0/24` | `10.32.13.0/24` |

- `vpc_id = aws_vpc.app1.id` makes the subnet belong to the *same* existing VPC.
- `availability_zone` chooses the physical AZ label *for your account*.
- `cidr_block` controls the subnet IP address range.
- `map_public_ip_on_launch = true` requests public IPv4 addressing for future instances. **It does not create a default route or an Internet Gateway.**
- `tags` are metadata; naming a subnet `public` is not network configuration.

Commands in main `class5/`:

```bash
terraform fmt
terraform validate
terraform plan -out=subnets.tfplan
terraform show subnets.tfplan
terraform apply subnets.tfplan
terraform state list
```

Expected new resources: **6 subnets**, no VPC replacement. Verify one using AWS CLI:

```bash
aws ec2 describe-subnets --region eu-west-1 --filters "Name=vpc-id,Values=$(terraform output -raw vpc_id)" --query 'Subnets[*].[SubnetId,CidrBlock,AvailabilityZone,MapPublicIpOnLaunch]' --output table
```

Once subnet HCL exists, uncomment `public_subnet_ids` and `private_subnet_ids` in `outputs.tf`, then `terraform fmt`, `terraform plan`, review and `terraform apply`; inspect `terraform output`.

## 7. INTERNET GATEWAY - attach one IGW to app1 (10-15 minutes)

Move/copy `3-IGW.tf` into the main `class5/` folder. It uses:

```hcl
resource "aws_internet_gateway" "igw" {
  vpc_id = aws_vpc.app1.id
  tags = {
    Name = "app1_IG"
    Service = "application1"
    Owner = "Luke"
    Planet = "Mustafar"
  }
}
```

This means Terraform creates an IGW and attaches it to the existing VPC. **An attached IGW by itself does NOT make the public subnets Internet-routable.** We still need a public route table with `0.0.0.0/0 -> IGW` and subnet associations; that is a later class. Do not add NAT or start Route 53 now.

Commands:

```bash
terraform fmt
terraform validate
terraform plan -out=igw.tfplan
terraform show igw.tfplan
terraform apply igw.tfplan
```

Expected new resource: **1 Internet Gateway**. Uncomment the `internet_gateway_id` output in `outputs.tf` and apply the approved outputs-only update.

Verify:

```bash
terraform output internet_gateway_id
aws ec2 describe-internet-gateways --region eu-west-1 --filters "Name=attachment.vpc-id,Values=$(terraform output -raw vpc_id)" --query 'InternetGateways[*].[InternetGatewayId,Attachments[0].VpcId]' --output table
```

## 8. End-of-class check: completed or safely parked?

Completion evidence, in order:

1. `terraform output -raw vpc_id` shows same VPC as last class.
2. Bootstrap Terraform outputs show your real bucket and `class5/` folder prefix.
3. `aws s3api head-object` succeeds on `class5/terraform.tfstate`, **not only** `class5/`.
4. `terraform state list` includes exactly one VPC, six subnets, one IGW (eight managed app resources) if all goals were completed.
5. `terraform plan -detailed-exitcode` produces no changes (exit 0) once all approved changes are applied.
6. Local state copies are securely retained/transferred/removed according to instructor policy, never simply deleted to make a folder appear clean.
7. No NAT gateway, security groups, routes, EC2 or ASG were accidentally created.

**If class ends after migrating state:** that is still a successful checkpoint. Leave the VPC and S3 bucket intact. Finish subnets/IGW next session; never rush a state migration.

## 9. Troubleshooting by symptom

| Symptom | Likely issue | Safe action |
|---|---|---|
| `NoCredentialProviders` or expired SSO | Local AWS authentication | Re-authenticate locally; run STS check |
| Wrong region | `0-Auth.tf` must be eu-west-1 | Fix region BEFORE plan; avoid recreating VPC |
| `BucketAlreadyExists` | Global bucket name collision | Pick another student ID; bootstrap plan again |
| S3 AccessDenied | IAM permissions missing | Ask instructor for scoped permissions |
| Backend cannot access bucket | Bucket missing, wrong name/region, or permissions | Check bootstrap outputs, head-bucket, backend block |
| `Error loading state` | Migration/credentials problem | Stop; preserve backups; do not remove state |
| Terraform plans to create VPC again | Wrong state/backend/key/workspace | Stop; verify remote state key and state list |
| Terraform wants 10+ resources | Unused future `.tf` files active | Stage only if none managed; inspect plan |
| Subnet AZ unavailable | Account doesn't expose AZ | Ask instructor before changing AZ strings |
| VPC CIDR conflict | Subnets don't fit VPC or overlap | Check CIDR table, avoid guessing |
| IGW attached but no Internet | No public route yet | Expected! Route-table lesson comes later |
| `use_lockfile` unsupported | Old Terraform CLI | Upgrade Terraform to 1.10+; don't just disable locking |

## 10. Student vocabulary check

1. Does an output create a new AWS resource? **No.**
2. What is `aws_vpc.app1.id`? **The ID of the existing Terraform VPC resource.**
3. Is an S3 folder a Linux directory? **No; it is a prefix in an object key.**
4. What actually holds the live remote state? **The S3 object `class5/terraform.tfstate`.**
5. Why two Terraform projects? **The S3 backend bucket must preexist backend initialization.**
6. Why use `init -migrate-state`? **To transfer current state mappings rather than recreate AWS resources.**
7. Does creating an IGW immediately give Internet to a subnet? **No; routing is still required.**
8. What if a plan unexpectedly wants to replace the VPC? **Stop and investigate.**

## 11. Instructor pacing

- 0-10 min: output `vpc_id` / `vpc_cidr`
- 10-20 min: inspect local state and stage future files
- 20-45 min: build S3 bucket with bootstrap Terraform, inspect 5 resources
- 45-60 min: backend block + instructor-supervised migration
- 60-85 min: six subnets (only if migration is settled)
- 85-100 min: Internet Gateway (optional stretch goal)

The objective is **understanding and a recoverable stopping point**, not racing through the plan. A failed migration checkpoint is NOT an invitation to delete `.terraform`, `terraform.tfstate` or the VPC.

## Official references

- Terraform backend fundamentals: https://developer.hashicorp.com/terraform/language/backend
- S3 backend and lockfile: https://developer.hashicorp.com/terraform/language/backend/s3
- `terraform init -migrate-state`: https://developer.hashicorp.com/terraform/cli/commands/init
- AWS provider S3 bucket: https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/s3_bucket
- AWS provider S3 bucket versioning: https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/s3_bucket_versioning
