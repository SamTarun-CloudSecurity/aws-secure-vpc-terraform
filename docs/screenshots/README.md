# Screenshots

Add these (crop out your account ID and IP addresses before committing):

1. `01-vpc-resource-map.png` – VPC console → your VPC → **Resource map** tab
2. `02-web-sg-inbound.png` – Web SG inbound rules (SSH now restricted to /32)
3. `03-private-nacl.png` – Private NACL inbound/outbound rules
4. `04-plan-import.png` – terminal: `Plan: 17 to import, 0 to add, 0 to change, 0 to destroy.`
5. `05-plan-ssh-fix.png` – terminal: the in-place change of `cidr_ipv4` on `web_ssh`
6. `06-no-drift.png` – terminal: "No changes. Your infrastructure matches the configuration."
