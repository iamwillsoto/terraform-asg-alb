# Terraform ASG + ALB Web Tier on AWS

This repository contains a production-aligned AWS web tier deployed entirely with Terraform.  
The infrastructure implements a custom VPC, a private Auto Scaling Group, and a public Application Load Balancer to deliver a highly available, self-healing web service.

The focus of this project is correct cloud architecture and operational behavior, not lab-style provisioning.

---

## Architecture Summary

- Custom VPC
- Two public subnets for ingress
- Two private subnets for compute
- Internet Gateway for inbound access
- NAT Gateway for outbound access from private instances
- Application Load Balancer as the public entry point
- Auto Scaling Group running Apache web servers
- Minimum capacity of 2 instances, maximum of 5
- Remote Terraform state stored in S3

Traffic flow:

Internet → Application Load Balancer → EC2 instances (private subnets)

---

## What This Project Covers

- Infrastructure defined and managed using Terraform
- High availability across multiple Availability Zones
- Secure network isolation with no public IPs on instances
- Load-balanced traffic distribution
- Auto Scaling health checks and instance replacement
- Remote state management using S3
- Clean, repeatable deployment workflow

---

## Repository Layout

```bash
terraform-asg-alb/
├── infra/
│ ├── versions.tf
│ ├── providers.tf
│ ├── variables.tf
│ ├── vpc.tf
│ ├── security.tf
│ ├── alb.tf
│ ├── asg.tf
│ ├── outputs.tf
│ └── user_data/
│ └── user_data.sh
├── validation-screenshots/
├── .gitignore
└── README.md
```

---

## Deployment

All Terraform commands are executed from the `infra/` directory.

```bash
cd infra
terraform init
terraform validate
terraform plan
terraform apply
```

After deployment, Terraform outputs the public DNS name of the Application Load Balancer.
Accessing this endpoint verifies load balancing, instance identity, and application availability.

---

## Verification

- Target group reports two healthy instances

- Refreshing the ALB URL distributes traffic across instances

- Terminating an instance triggers automatic replacement

- EC2 instances have no public IPv4 addresses

---

## Summary

This demonstrates a standard AWS web tier architecture using Terraform, emphasizing secure networking, fault tolerance, and operational reliability. The design mirrors real-world cloud deployments rather than one-off infrastructure exercises.

