# User Documentation — Inception

This document explains how to run, access, and manage the Inception web stack.

## Services Overview

The stack runs three containerized services:
* **NGINX:** Acts as the sole entry point to the infrastructure over HTTPS (port 443) using TLSv1.2/TLSv1.3.
* **WordPress (with PHP-FPM):** Serves the website and administration dashboard.
* **MariaDB:** Stores all WordPress site data, posts, and user accounts.

## Starting and Stopping the Project

From the root directory of the repository:

* **Start all services:**
    ```bash
    make
    ```
* **Stop all services (preserves data)::**
    ```
    make down
    ```
* **Restart services:**
    ```
    make re
    ```
* **Acess the Website and Admin Panel**
Website: https://jpaselt.42.fr \
WordPress Admin Panel: https://<login>.42.fr/wp-admin \
Note: Because the site uses a self-signed TLS certificate, your browser will display a security warning on first visit. Accept the certificate to proceed.


* **Manging Credentials**
Credentials (database passwords, WordPress admin and regular user accounts) must be stored locally inside a secrets folder in the same directory as this file. \
These files are excluded from Git for security.\
You need to create ./secrets and inside:
    - db_password.txt
    - db_root_password.txt
    - wp_user_password.txt
    - wp_admin_password.txt \
To update WordPress user passwords, log in to https://<login>.42.fr/wp-admin, go to Users, select the account, and set a new password.

* **Checking Status**
Check running containers:
    ```
    docker ps
    ```
    (All three containers (nginx, wordpress, mariadb) should show status Up.)
Check service logs:
    ```
    docker compose -f srcs/docker-compose.yml logs -f
    ```
Verify HTTPS access:
    ```
    curl -kI https://jpaselt.42.fr
    ```
    (A healthy setup returns an HTTP 200 OK (or 301/302 redirect) response.)