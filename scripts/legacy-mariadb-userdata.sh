#!/bin/bash
# TEMPORARY LEGACY DATABASE SERVER - replace the password before launching.
LEGACY_DB_PASSWORD="REPLACE_WITH_LETTERS_AND_NUMBERS_ONLY"
set -euxo pipefail
exec > >(tee /var/log/legacy-db-setup.log | logger -t legacy-db-setup -s 2>/dev/console) 2>&1

dnf update -y
dnf install -y mariadb105-server
systemctl enable --now mariadb

mysql <<SQL
CREATE DATABASE IF NOT EXISTS studentdb;
CREATE USER IF NOT EXISTS 'dms'@'%' IDENTIFIED BY '${LEGACY_DB_PASSWORD}';
GRANT SELECT, SHOW VIEW, TRIGGER, LOCK TABLES ON studentdb.* TO 'dms'@'%';
FLUSH PRIVILEGES;
USE studentdb;
CREATE TABLE IF NOT EXISTS students (
  id INT PRIMARY KEY,
  name VARCHAR(120) NOT NULL,
  email VARCHAR(190) NOT NULL,
  course VARCHAR(120) DEFAULT '',
  photo VARCHAR(500) DEFAULT NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  UNIQUE KEY unique_email (email)
);
INSERT IGNORE INTO students (id,name,email,course) VALUES
(1,'Aarav Sharma','aarav.sharma@example.edu','B.Tech Computer Science'),
(2,'Aditi Verma','aditi.verma@example.edu','B.Tech Information Technology'),
(3,'Rohan Gupta','rohan.gupta@example.edu','B.Tech Electronics'),
(4,'Priya Singh','priya.singh@example.edu','B.Tech Computer Science'),
(5,'Kabir Mehta','kabir.mehta@example.edu','BBA'),
(6,'Ananya Patel','ananya.patel@example.edu','B.Tech Mechanical'),
(7,'Ishaan Kumar','ishaan.kumar@example.edu','B.Tech Civil'),
(8,'Meera Joshi','meera.joshi@example.edu','BCA'),
(9,'Arjun Malhotra','arjun.malhotra@example.edu','B.Tech Computer Science'),
(10,'Sana Khan','sana.khan@example.edu','B.Tech Information Technology'),
(11,'Devansh Rao','devansh.rao@example.edu','B.Tech Electrical'),
(12,'Kavya Nair','kavya.nair@example.edu','B.Com'),
(13,'Vihaan Das','vihaan.das@example.edu','B.Tech Computer Science'),
(14,'Ira Chawla','ira.chawla@example.edu','B.Sc Mathematics'),
(15,'Advik Shah','advik.shah@example.edu','B.Tech Electronics'),
(16,'Myra Kapoor','myra.kapoor@example.edu','BBA'),
(17,'Reyansh Bose','reyansh.bose@example.edu','B.Tech Civil'),
(18,'Diya Mishra','diya.mishra@example.edu','BCA'),
(19,'Atharv Jain','atharv.jain@example.edu','B.Tech Mechanical'),
(20,'Tara Reddy','tara.reddy@example.edu','B.Tech Computer Science');
SQL

# Permit remote MariaDB connections. The cc-legacy-sg must allow inbound TCP 3306
# from cc-dms-sg only. Do not open this database to the internet.
sed -i 's/^bind-address.*/bind-address=0.0.0.0/' /etc/my.cnf.d/mariadb-server.cnf || true
if ! grep -q 'bind-address=0.0.0.0' /etc/my.cnf.d/mariadb-server.cnf; then
  printf '\\n[mysqld]\\nbind-address=0.0.0.0\\n' >> /etc/my.cnf.d/mariadb-server.cnf
fi
systemctl restart mariadb
