# Custom AWS VPC Networking & Infrastructure Automation using Terraform

This repository demonstrates a production-ready cloud networking architecture deployed entirely via Infrastructure as Code (IaC) using Terraform. Instead of relying on the default AWS network, this project provisions an isolated, secure, and custom network topology.

## 📐 Network Architecture Overview
The infrastructure setup includes:
1. **Custom VPC:** A dedicated private network space with a `10.0.0.0/16` CIDR block.
2. **Public Subnet:** A segmented network block (`10.0.1.0/24`) configured to host public-facing resources.
3. **Internet Gateway (IGW):** Detached boundary node enabling communication between the custom VPC and the public internet.
4. **Route Table & Association:** Defined routing logic (`0.0.0.0/0` traffic pointed to the IGW) and explicitly linked it to the Public Subnet.
5. **Custom Security Group:** A firewall acting as a security guard, allowing strictly inbound SSH (Port 22) and HTTP (Port 80) traffic.
6. **Automated EC2 Web Server:** Hosted inside our custom subnet, bootstrapped via `user_data` to automatically spin up an Nginx Web Server.

## 🛠️ Tools Used
* **IaC Engine:** Terraform v1.15.6
* **Cloud Provider:** Amazon Web Services (AWS)
* **Environment:** Implemented inside an isolated AWS Academy Sandbox

## 📸 Deployment & Verification Evidence

### 1. Successful Execution (7 Resources Added)
Terraform compiled the dependency graph perfectly and safely provisioned all 7 network and compute resources:
![Terraform VPC Output](./screenshots/1-terraform-vpc-output.png)

### 2. Custom AWS VPC Dashboard
Validation from the AWS Management Console (N. Virginia region) confirming that our isolated network `DevOps-Project3-VPC` is live and active with CIDR `10.0.0.0/16`:
![AWS VPC Verification](./screenshots/2-aws-vpc-dashboard.png)

## 🧹 Cleanup & Resource Lifecycle
To maintain cloud hygiene and adhere to strict budget practices in sandbox environments, the entire infrastructure topology was destroyed smoothly via:
`terraform destroy`
