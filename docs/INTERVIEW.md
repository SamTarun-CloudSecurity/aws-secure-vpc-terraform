# Interview Guide – Project 01: Secure AWS VPC with Terraform

## 60-second explanation

> "I designed a two-tier network in AWS: a VPC with a public subnet for a web server and a private subnet for a database. The private subnet has no route to the internet, a stateless NACL that only allows MySQL from the web subnet, and the database security group only accepts port 3306 from the web server's security group — so it's defense in depth.
>
> I first built it in the console, then brought it under Terraform without recreating anything. I wrote matching resource blocks organised into network and security modules, used Terraform 1.5 import blocks for all 17 resources, and proved the code matched reality because the plan showed 17 to import and zero changes.
>
> Once it was in code, I fixed a real security issue: SSH was open to 0.0.0.0/0. I parameterised the source CIDR, restricted it to a single /32, reviewed the plan — one in-place change — and applied it. A final plan showed no drift. I avoided NAT Gateways to keep cost near zero."

## Resume bullets

- Imported 17 manually-created AWS networking resources (VPC, subnets, IGW, route tables, NACL, security groups) into Terraform using declarative import blocks, achieving a zero-drift plan with no downtime or resource recreation.
- Structured Terraform into reusable `network` and `security` modules with variables and outputs; pinned provider versions via lock file.
- Remediated an internet-exposed SSH rule (0.0.0.0/0 → single /32) through a reviewed Terraform plan, applying least-privilege access.
- Implemented defense in depth for a two-tier architecture: isolated private subnet, stateless NACL, and security-group referencing for database access.

## Common interview questions

**1. Security group vs NACL?**
SG = instance (ENI) level, **stateful** (return traffic automatic), allow rules only. NACL = subnet level, **stateless** (must allow return traffic, hence the 1024–65535 outbound rule), allow *and* deny, rules evaluated in number order.

**2. What makes a subnet "public"?**
Only its route table: a `0.0.0.0/0` route to an Internet Gateway. The name means nothing to AWS.

**3. How can the private DB get OS updates without internet?**
NAT Gateway (costs ~hourly + per GB), VPC endpoints for AWS services, or a patched AMI. I skipped NAT on purpose to control cost.

**4. What is Terraform state and why does it matter?**
A mapping of code addresses to real resource IDs plus attributes. Without it Terraform cannot know what it manages. In teams, use a remote backend (S3) with locking so two applies can't corrupt it.

**5. `import` block vs `terraform import` command?**
The block is code: it appears in `plan`, is reviewable in a PR, and can be applied in one go. The CLI command writes to state immediately with no preview. Both only change state, not infrastructure.

**6. What happens if your code doesn't match the imported resource?**
`plan` shows changes — or even a **replacement** if an immutable attribute (e.g. SG `name`/`description`, subnet CIDR) differs. That's why I read the real config with the AWS CLI first and aimed for a zero-change plan before any apply.

**7. What is drift and how do you detect it?**
A difference between real infrastructure and code, usually from console changes. `terraform plan` (or `plan -detailed-exitcode`, exit 2 = drift) in a scheduled CI job detects it.

**8. Why separate `aws_vpc_security_group_ingress_rule` resources instead of inline rules?**
Each rule has its own ID and lifecycle, so adding or removing one rule doesn't rewrite the whole group, and mixing styles (a common source of flapping plans) is avoided.

**9. Why reference the Web SG instead of the web server's IP for MySQL?**
IPs change; SG membership doesn't. Any instance with the Web SG gets access, nothing else does.

**10. What does `~> 6.0` mean, and what is the lock file?**
Any 6.x version, never 7.0 (major versions can break). `.terraform.lock.hcl` records the exact version and hashes so every run uses the same provider — commit it.

**11. How would you make this production-ready?**
Two AZs, remote state with locking, SSM Session Manager instead of SSH, VPC Flow Logs, CI with `fmt`/`validate`/`tflint`/`checkov`, and separate environments (workspaces or directories).

**12. What would you never commit to Git?**
State files, `.terraform/`, `.pem` keys, credentials, and tfvars containing personal or secret values.
