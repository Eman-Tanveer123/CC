\# Assignment 02: Terraform-Based Nginx Reverse Proxy and Apache Backends



\## 1. Project Overview



This project deploys a cloud-based web infrastructure on AWS using Terraform.



The architecture consists of:

\- One Nginx reverse proxy server.

\- Three Apache backend servers.

\- One AWS VPC.

\- One public subnet.

\- One Internet Gateway.

\- One default route table.

\- Two security groups.



The Nginx server receives HTTPS requests and forwards them to the Apache backend servers. Web-1 and web-2 act as primary servers, while web-3 is configured as a backup backend.



\## 2. Architecture Diagram



```text

&#x20;                Internet / Client

&#x20;                       |

&#x20;                  HTTPS (443)

&#x20;                       |

&#x20;                Nginx Proxy EC2

&#x20;                       |

&#x20;                Reverse Proxy

&#x20;                       |

&#x20;             Backend Security Group

&#x20;                       |

&#x20;            -----------------------

&#x20;            |          |          |

&#x20;          Web-1      Web-2      Web-3

&#x20;         Apache     Apache     Apache

&#x20;         Primary    Primary     Backup



&#x20;             AWS VPC: 10.0.0.0/16

&#x20;             Public Subnet: 10.0.10.0/24

&#x20;             Internet Gateway

&#x20;             Default Route Table

```



All EC2 instances are deployed in the configured public subnet and Availability Zone.



\## 3. Prerequisites



\- AWS account.

\- Terraform installed.

\- AWS CLI configured with appropriate permissions.

\- SSH key pair.

\- Git Bash or terminal.

\- Internet connectivity.



\## 4. Project Configuration



| Setting | Value |

|---|---|

| AWS Region | ap-southeast-1 |

| Availability Zone | ap-southeast-1a |

| VPC CIDR | 10.0.0.0/16 |

| Public Subnet CIDR | 10.0.10.0/24 |

| Environment Prefix | cc-a02-eman |

| EC2 Instance Type | t3.micro |

| Operating System | Amazon Linux 2023 |

| Backend Servers | 3 |



\## 5. Deployment Instructions



1\. Open the project directory.

2\. Configure AWS credentials.

3\. Check terraform.tfvars.

4\. Initialize Terraform:



```bash

terraform init

```



5\. Validate the configuration:



```bash

terraform validate

```



6\. Review the deployment plan:



```bash

terraform plan

```



7\. Deploy infrastructure:



```bash

terraform apply

```



8\. Confirm deployment when prompted.



9\. View deployment outputs:



```bash

terraform output

```



\## 6. Terraform Modules



\### Networking Module



Location: modules/networking/



Responsibilities:

\- Creates the public subnet.

\- Creates the Internet Gateway.

\- Configures the VPC default route table.

\- Routes internet traffic through the Internet Gateway.



Inputs:

\- vpc\_id

\- default\_route\_table\_id

\- subnet\_cidr\_block

\- availability\_zone

\- env\_prefix



Outputs:

\- vpc\_id

\- subnet\_id

\- igw\_id

\- route\_table\_id



\### Security Module



Location: modules/security/



Responsibilities:

\- Creates Nginx security group.

\- Creates backend security group.

\- Controls SSH, HTTP and HTTPS access.



Inputs:

\- vpc\_id

\- env\_prefix

\- my\_ip



Outputs:

\- nginx\_sg\_id

\- backend\_sg\_id



\### Webserver Module



Location: modules/webserver/



Responsibilities:

\- Creates EC2 instances.

\- Creates SSH key pairs.

\- Executes installation scripts using EC2 user data.

\- Configures Nginx and Apache servers.



Inputs:

\- env\_prefix

\- instance\_name

\- instance\_type

\- ami\_id

\- availability\_zone

\- subnet\_id

\- security\_group\_id

\- public\_key

\- script\_path

\- instance\_suffix

\- common\_tags



Outputs:

\- instance\_id

\- public\_ip

\- private\_ip



\## 7. VPC and Routing Configuration



The root main.tf creates the AWS VPC using the configured CIDR block.



The VPC ID and default route table ID are passed to the networking module:



\- vpc\_id = aws\_vpc.myapp\_vpc.id

\- default\_route\_table\_id = aws\_vpc.myapp\_vpc.default\_route\_table\_id



The networking module creates a public subnet and Internet Gateway.



The default route table contains:



\- Destination: 0.0.0.0/0

\- Target: Internet Gateway



This allows internet-bound traffic from the public subnet to use the Internet Gateway.



\## 8. Security Group Rules



\### Nginx Security Group



| Protocol | Port | Source |

|---|---:|---|

| TCP | 22 | Client public IP only |

| TCP | 80 | 0.0.0.0/0 |

| TCP | 443 | 0.0.0.0/0 |

| All | All | Outbound to 0.0.0.0/0 |



\### Backend Security Group



| Protocol | Port | Source |

|---|---:|---|

| TCP | 22 | Client public IP only |

| TCP | 80 | Nginx security group only |

| All | All | Outbound to 0.0.0.0/0 |



Backend HTTP access is restricted to the Nginx security group.



\## 9. Backend Configuration



The project deploys three Apache backend servers:



\- web-1: Primary backend.

\- web-2: Primary backend.

\- web-3: Backup backend.



The Nginx configuration uses an upstream block to distribute requests between primary servers and use web-3 as a backup.



The backup server is selected when primary backends are unavailable according to Nginx upstream behavior.



\## 10. Testing and Verification



The following tests are used to verify the deployment:



1\. Verify that all EC2 instances are running.

2\. Verify Nginx service status.

3\. Verify Apache service status on backend servers.

4\. Test the Nginx HTTPS endpoint.

5\. Test the backend response through the reverse proxy.

6\. Stop primary backend services to verify backup behavior.

7\. Restart backend services and verify recovery.

8\. Check backend health monitoring logs.



Backup test evidence should demonstrate that the backup backend responds when primary backends are unavailable.



\## 11. Log Locations



\### Nginx Logs



\- Access log: /var/log/nginx/access.log

\- Error log: /var/log/nginx/error.log



\### Apache Logs



\- Access log: /var/log/httpd/access\_log

\- Error log: /var/log/httpd/error\_log



\### Health Monitoring



\- Health monitoring log: /var/log/backend-health.log



\## 12. Troubleshooting



| Problem | Possible Solution |

|---|---|

| SSH connection fails | Check SSH key and security group |

| Nginx does not start | Run nginx -t and inspect error log |

| Apache unavailable | Check systemctl status httpd |

| HTTP request fails | Verify backend private IP and port |

| Terraform initialization fails | Check AWS credentials and backend configuration |

| Backend health check fails | Check Apache service and network connectivity |



\## 13. Backup Configuration and Limitation



The third backend server, web-3, is configured as a backup server in the Nginx upstream configuration.



The infrastructure currently uses one Nginx proxy and one Availability Zone.



Therefore, the Nginx proxy is a single point of failure. If the proxy instance or its Availability Zone becomes unavailable, clients may lose access to the application.



A highly available production architecture would require multiple proxy instances across different Availability Zones.



\## 14. Resource Tags



Terraform applies the following common tags:



\- Project: Assignment-2

\- Environment: cc-a02-eman

\- ManagedBy: Terraform



These tags help identify and verify assignment resources in AWS.



\## 15. Infrastructure Cleanup



After completing all tests and saving evidence, infrastructure can be removed using:



```bash

terraform destroy

```



Confirm the destroy operation only after reviewing the resources in the Terraform plan.



Verify that the Terraform state is empty after successful cleanup.

