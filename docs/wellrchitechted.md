# AWS Well-Architected Framework – CampusConnect

**Project:** CampusConnect  
**Roll Number:** 2402900100323  
**AWS Region:** Asia Pacific (Mumbai) – ap-south-1

## 1. Operational Excellence
CampusConnect uses AWS CloudWatch to monitor the EC2 web server and collect VPC Flow Logs. CloudWatch Logs Insights helps analyze network traffic, while CloudWatch alarms provide notifications through Amazon SNS when CPU utilization exceeds the configured threshold.

## 2. Security
The project uses a custom VPC with public and private subnets. Security groups restrict access to EC2, RDS and EFS resources. IAM roles follow least-privilege principles where practical. The RDS database is not publicly accessible, and uploaded application files are stored in Amazon EFS.

## 3. Reliability
Amazon RDS automated backups and a manual database snapshot support recovery. An RDS read replica was created and verified during the project. EFS provides persistent shared file storage, allowing uploaded student photos to remain available after an EC2 reboot.

## 4. Performance Efficiency
The application uses an EC2 web server, Amazon RDS MySQL for structured student data and Amazon EFS for uploaded files. An RDS read replica was tested to demonstrate read-scaling capabilities.

## 5. Cost Optimization
The project uses appropriately sized training resources, including a small EC2 instance and a small RDS instance. Temporary DMS resources and the read replica were deleted after testing. Unused resources are scheduled for cleanup to reduce unnecessary charges.

## 6. Sustainability
The project uses right-sized cloud resources and removes temporary infrastructure after completing migration and testing. Managed services such as RDS and EFS reduce the need to operate and maintain additional infrastructure manually.
