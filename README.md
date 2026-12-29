# aws-campusconnect-2tier-2402900100323
# CampusConnect – AWS Two-Tier Web Application – 2402900100323

**Author:** Utkarsh Chauhan · ABESIT CRC Training 2026-27  
**Live link:** http://13.201.187.94/

## Problem

Educational institutions need a centralized platform to manage student information and uploaded profile photos. Traditional systems may lack reliable storage, secure database access, monitoring and recovery mechanisms.

CampusConnect addresses this problem through an AWS-hosted two-tier web application using EC2, RDS and EFS.

## Architecture

![CampusConnect Architecture](docs/architecture.png)

The application is deployed in a custom Amazon VPC in the Mumbai region (`ap-south-1`).

- **Web tier:** Amazon EC2 hosts the CampusConnect application.
- **Database tier:** Amazon RDS MySQL stores student information.
- **File storage:** Amazon EFS stores uploaded student photos.
- **Networking:** Public and private subnets, Internet Gateway, route tables, security groups and Network ACLs.
- **Monitoring:** Amazon CloudWatch, VPC Flow Logs and Amazon SNS.
- **Private S3 connectivity:** S3 Gateway VPC Endpoint.

## AWS services used

1. Amazon EC2 – Application hosting.
2. Amazon RDS MySQL – Student database.
3. Amazon EFS – Persistent photo storage.
4. Amazon VPC – Network isolation.
5. Internet Gateway – Internet connectivity.
6. VPC Gateway Endpoint – Private S3 connectivity.
7. AWS IAM – Access management and roles.
8. AWS Database Migration Service (DMS) – Database migration.
9. Amazon CloudWatch – Monitoring and logging.
10. VPC Flow Logs – Network traffic monitoring.
11. Amazon SNS – Email notifications.
12. Amazon S3 – Object storage.

## What I did (one line per part)

- **Part 1 – GitHub Setup:** Created the project repository and uploaded the application starter files.
- **Part 2 – VPC Networking:** Created a custom VPC, public and private subnets, Internet Gateway, route tables and network configuration.
- **Part 3 – Security:** Configured security groups, Network ACLs and IAM roles following least-privilege principles.
- **Part 4 – Database and Storage:** Created Amazon RDS MySQL, configured automated backups and deployed Amazon EFS with two mount targets.
- **Part 5 – Web Application:** Deployed the CampusConnect application on EC2 and connected it to RDS and EFS.
- **Part 6 – Database Migration:** Used AWS DMS to migrate 20 student records from a legacy MariaDB database to Amazon RDS MySQL and verified the migration.
- **Part 7 – Persistence and Recovery:** Tested student record and photo persistence after EC2 reboot, created an RDS manual snapshot, inspected PITR and tested an RDS read replica.
- **Part 8 – Monitoring and Alerts:** Configured an S3 Gateway Endpoint, VPC Flow Logs, CloudWatch Logs Insights, SNS email notifications and a CPU utilization alarm.
- **Part 9 – Documentation:** Prepared the architecture diagram, project documentation and final repository evidence.

## Screenshots

Project screenshots are stored in the `screenshots/` directory.

Important evidence includes:

- VPC resource map and network configuration.
- Security group and Network ACL rules.
- EFS and RDS configuration.
- CampusConnect application homepage and health endpoint.
- DMS migration completion and 20-row verification.
- Student record and photo persistence after EC2 reboot.
- RDS manual snapshot and read replica.
- S3 Gateway Endpoint and VPC Flow Logs.
- CloudWatch Logs Insights results.
- SNS email confirmation and CloudWatch alarm notification.
- Final AWS resource cleanup.

## Cost and cleanup

Cost optimization measures included:

- Selecting small EC2 and RDS instance configurations.
- Using an S3 Gateway Endpoint instead of a NAT Gateway for S3 connectivity.
- Deleting temporary DMS resources after migration.
- Deleting the RDS read replica after verification.
- Configuring CloudWatch log retention.
- Planning the removal of unused AWS resources after project evidence collection.

**Cleanup status:** Temporary migration resources and the read replica have been deleted. Final cleanup of the remaining project infrastructure is pending.

## What I learned

- Creating and configuring a custom AWS VPC.
- Deploying a two-tier web application using EC2 and RDS.
- Configuring secure communication between AWS resources.
- Using Amazon EFS for persistent file storage.
- Migrating databases using AWS DMS.
- Implementing database backups, snapshots and read replicas.
- Monitoring network traffic using VPC Flow Logs.
- Using CloudWatch Logs Insights to analyze traffic.
- Configuring SNS email notifications and CloudWatch alarms.
- Understanding AWS resource management and cleanup.
