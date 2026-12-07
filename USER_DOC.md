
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
* **Restart services (delete all data):**\
    ```
    make re
    ```

## locate and manage credentials
Credentials are stored inside ./secrets/*.txt and env is stored in src/.env. \
Edit these befor starting the container.

* **Acess the Website and Admin Panel**\
Website: https://jpaselt.42.fr \
WordPress Admin Panel: https://<login>.42.fr/wp-admin \
Note: Because the site uses a self-signed TLS certificate, your browser will display a security warning on first visit. Accept the certificate to proceed.

* **Manage credentials**\
    To change a user's password after setup, 
    - log in to https://jpaselt.42.fr/wp-admin
    - go to Users, select the account
    - click Set New Password. \
    (Note: Changing a password in the dashboard updates the database, not the files in ./secrets.)
    

* **Checking Status** 
* **Check running containers:** \
**VM level:**\
(All three containers (nginx, wordpress, mariadb) should show status Up.)
    ```
    docker ps
    ```
    **Container level:** \
    Runs the Linux ps aux command inside the wordpress container \
to list every individual program/process running within it (such as php-fpm).\
    ```
    docker exec <containerName> ps aux
    ```
    
* **Check service logs:** 
    ```
    docker compose -f srcs/docker-compose.yml logs -f
    ```
* **Verify HTTPS access:** \
    (A healthy setup returns an HTTP 200 OK (or 301/302 redirect) response.)
    ```
    curl -kI https://jpaselt.42.fr
    ```

* **Accessing a Container Terminal** 
    ```
    docker exec -it <containerName> /bin/bash
    ```