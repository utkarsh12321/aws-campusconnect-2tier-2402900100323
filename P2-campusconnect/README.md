# CampusConnect starter files

This project is designed for the AWS console-only CampusConnect lab.

## Contents
- `app/`: Node.js/Express student directory.
- `scripts/web-userdata.sh`: EC2 user data for the web server. Fill in the six values at the top before launching EC2.
- `scripts/legacy-mariadb-userdata.sh`: EC2 user data for the temporary legacy MariaDB server.

## Important
1. Replace every placeholder in the web user-data script before launching the web EC2 instance.
2. Do not upload a filled-in user-data script, passwords, or other secrets to GitHub.
3. Keep the GitHub repository public, on branch `main`, as required by the lab.
4. The app expects an RDS database named `studentdb` and an EFS mount at `/mnt/efs`.
5. The legacy script creates 20 sample students in a MariaDB database named `studentdb`.

These scripts are pasted into the EC2 Launch instance > Advanced details > User data box. No terminal or SSH is required.
