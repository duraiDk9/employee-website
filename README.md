# Employee Portal

A small employee directory with a Java Spring Boot backend, MySQL persistence, and a responsive web form. It stores full name, work email, department, and job title.

## Prerequisites

- Java 21 (JDK) and Maven 3.9+ to build locally. The Ubuntu server setup installs the Java 21 runtime and Nginx.
- A MySQL 8 database, such as the provided RDS endpoint, reachable from the application server.

## Create the database and table

1. In the RDS security group, allow inbound MySQL (TCP 3306) from the EC2 instance's security group. Avoid opening MySQL to the public internet.
2. Connect to the RDS instance with an administrator account, for example:

   ```sh
   mysql -h empolyeedata.c5sssmwkco37.ap-southeast-2.rds.amazonaws.com -P 3306 -u ADMIN_USER -p --ssl-mode=REQUIRED
   ```

3. Run [`sql/create_database.sql`](sql/create_database.sql). Change the sample app-user password in the commented SQL before creating the user and granting permissions. Keep the app username and password private.

The schema creates `employee_db.employees` with `id`, `name`, `email`, `department`, `job_title`, and `created_at`. Email is unique.

## Run locally

Set credentials in your shell, then start the app (or build a JAR):

```sh
export DB_URL='jdbc:mysql://empolyeedata.c5sssmwkco37.ap-southeast-2.rds.amazonaws.com:3306/employee_db?useSSL=true&requireSSL=true&serverTimezone=UTC'
export DB_USERNAME='employee_app'
export DB_PASSWORD='YOUR_SECRET'
mvn spring-boot:run
```

Open `http://localhost:8080`. The API is `GET /api/employees` and `POST /api/employees`; POST accepts JSON with `name`, `email`, `department`, and `jobTitle`.

## Deploy to Ubuntu EC2

1. Configure the instance security group to allow inbound TCP 22 from your current IP and TCP 80 from the intended visitors. Allow outbound TCP 3306 to the RDS security group. Keep SSH and MySQL closed to the world.
2. Copy this repository to the instance or build the JAR locally with Java 21 and Maven:

   ```sh
   mvn -DskipTests package
   ```

3. Install Java and Nginx and create the systemd service and reverse proxy:

   ```sh
   scp scripts/setup-server.sh ubuntu@PUBLIC_IP:/tmp/setup-server.sh
   ssh ubuntu@PUBLIC_IP 'sudo bash /tmp/setup-server.sh'
   ```

4. On the instance, create `/etc/employee-portal/employee-portal.env` with the DB settings:

   ```sh
   sudo install -m 0600 /dev/null /etc/employee-portal/employee-portal.env
   sudo sh -c 'cat > /etc/employee-portal/employee-portal.env' <<'EOF'
   DB_URL="jdbc:mysql://empolyeedata.c5sssmwkco37.ap-southeast-2.rds.amazonaws.com:3306/employee_db?useSSL=true&requireSSL=true&serverTimezone=UTC"
   DB_USERNAME=employee_app
   DB_PASSWORD=YOUR_SECRET
   EOF
   ```

   Use a strong password and restrict this file to root.

5. Deploy the built JAR from this repository:

   ```sh
   ./scripts/deploy.sh ubuntu@PUBLIC_IP /path/to/ssh-key.pem
   ```

6. Visit `http://PUBLIC_IP`. Check service logs with `sudo journalctl -u employee-portal -n 100 --no-pager`.

For a production public site, point a DNS name at the instance and configure HTTPS before collecting real employee information.
