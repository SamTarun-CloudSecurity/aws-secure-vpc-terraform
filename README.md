# Project 01 – Secure AWS VPC Architecture with Terraform

> Personal hands-on portfolio project, built to practise AWS networking, Terraform and cloud security fundamentals.

A two-tier AWS network (public web tier + private database tier) built in the AWS Console, then **brought under Terraform management by importing it** — no downtime, no duplicate resources — and **security-hardened through code**.

![Terraform](https://img.shields.io/badge/Terraform-1.14-7B42BC?logo=terraform) ![AWS Provider](https://img.shields.io/badge/AWS_provider-6.x-FF9900?logo=amazonaws) ![Region](https://img.shields.io/badge/region-ap--south--1-blue)

## Architecture

```mermaid
flowchart TB
    Internet((Internet))
    Admin["Trusted admin IP (/32)"]

    subgraph VPC["VPC 10.0.0.0/16 – ap-south-1"]
        IGW[Internet Gateway]

        subgraph PUB["Public subnet 10.0.1.0/24 (ap-south-1a)<br/>Route: 0.0.0.0/0 → IGW · NACL: default"]
            WEB["Web server (EC2)<br/>Web SG: 443 any · 80 + 22 trusted IP only"]
        end

        subgraph PRIV["Private subnet 10.0.2.0/24 (ap-south-1a)<br/>Route: local only (no NAT) · NACL: private"]
            DB["Database server (EC2)<br/>DB SG: 3306 from Web SG only"]
        end
    end

    Internet -- "HTTPS 443" --> IGW
    Admin -- "SSH 22 / HTTP 80" --> IGW
    IGW --> WEB
    WEB -- "MySQL 3306" --> DB
```

| Layer | Control | Rule |
|---|---|---|
| Routing | Private route table | No internet route at all; DB is unreachable from and cannot reach the internet |
| Subnet firewall (stateless) | Private NACL | In: TCP 3306 from 10.0.1.0/24 · Out: TCP 1024–65535 to 10.0.1.0/24 · everything else denied |
| Instance firewall (stateful) | Web SG | 443 from anywhere; 80 and 22 from one trusted /32 |
| Instance firewall (stateful) | DB SG | 3306 only from members of the Web SG (SG referencing) |

This is **defense in depth**: an attacker must get past routing, the NACL *and* the security group to reach the database.

## What this project demonstrates

1. **Importing existing infrastructure** with declarative `import` blocks (Terraform ≥ 1.5), verified by a plan of `17 to import, 0 to change`.
2. **Drift-free code**: configuration written to match real AWS settings exactly, confirmed with `terraform plan -detailed-exitcode` (exit 0 = no differences).
3. **Security remediation through IaC**: SSH was open to `0.0.0.0/0`; it was restricted to a single `/32` via a reviewed plan (`1 to change`, updated in place).
4. **Reusable modules**: `network` and `security`, wired together through outputs.
5. **Cost awareness**: no NAT Gateway, VPC endpoints or other hourly-billed resources.

## Repository layout

```
.
├── provider.tf               # AWS provider ~> 6.0, region ap-south-1
├── main.tf                   # calls the network and security modules
├── variables.tf              # inputs (ssh_allowed_cidr has no default on purpose)
├── terraform.tfvars.example  # template – copy to terraform.tfvars (git-ignored)
├── outputs.tf
├── imports.tf                # 17 import blocks: AWS ID -> Terraform address
├── .terraform.lock.hcl       # pins the exact provider version
├── modules/
│   ├── network/              # VPC, subnets, IGW, route tables, associations, private NACL
│   └── security/             # Web & DB security groups, one resource per rule
└── docs/
    ├── INTERVIEW.md          # project pitch, resume bullets, Q&A
    └── screenshots/
```

## Resources managed (17)

| Module | Resources |
|---|---|
| network | `aws_vpc`, 2× `aws_subnet`, `aws_internet_gateway`, 2× `aws_route_table`, 2× `aws_route_table_association`, `aws_network_acl` |
| security | 2× `aws_security_group`, 4× `aws_vpc_security_group_ingress_rule`, 2× `aws_vpc_security_group_egress_rule` |

**Deliberately not managed:** the default VPC, the VPC's default NACL / default SG / main route table (AWS-owned defaults; managing them adds risk without benefit here), and the two EC2 instances (stopped to save cost; a candidate for a later phase).

## Workflow used

```powershell
terraform init                       # download provider, register modules
terraform fmt -recursive             # canonical formatting
terraform validate                   # syntax & internal consistency
terraform plan -out tfplan           # review: 17 to import, 0 to change
terraform apply tfplan               # writes STATE only – AWS untouched
terraform state list                 # confirm all 17 addresses
# harden SSH in terraform.tfvars, then:
terraform plan -out tfplan           # review: 1 to change (in-place)
terraform apply tfplan
terraform plan -detailed-exitcode    # exit 0 = no drift
```

## Terraform state

- **What it is:** `terraform.tfstate` is Terraform's record that *code address X = real AWS object Y*, plus the last known attributes. `plan` compares **code ↔ state ↔ real AWS** to compute changes.
- **Why import only touches state:** importing tells Terraform "this object already exists and is now yours"; no API call modifies AWS.
- **Why it is not in Git:** state can contain sensitive values and must never be edited by two people at once. It is git-ignored.
- **Production approach (next step):** a remote backend — S3 bucket (versioned, encrypted, public access blocked) with state locking (`use_lockfile = true` on S3, or a DynamoDB table in older setups) so teams share one locked, backed-up state.

## How to use

```powershell
git clone <this repo>
cd <repo>
Copy-Item terraform.tfvars.example terraform.tfvars   # put your own /32 IP in it
terraform init
terraform plan
```

> The import blocks reference resource IDs in the author's account. In a different account, remove `imports.tf` and Terraform will **create** a fresh copy of this architecture instead.

## Security notes

- No credentials, keys, `.pem` files or state are committed (see `.gitignore`).
- AWS credentials come from the local AWS CLI profile (`aws configure`), never from code.
- Personal IP addresses live only in the git-ignored `terraform.tfvars`.

## Possible improvements

- Remote S3 backend with state locking
- Manage the EC2 instances (and use SSM Session Manager instead of SSH, removing port 22 entirely)
- Second AZ for high availability
- VPC Flow Logs, and `default_tags` for consistent tagging
- CI pipeline running `fmt -check`, `validate`, `tflint` and `checkov` on every pull request
