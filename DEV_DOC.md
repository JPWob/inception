### `DEV_DOC.md`

```markdown
# Developer Documentation — Inception

This document explains how to set up, build, debug, and maintain the Inception infrastructure from scratch.

## Prerequisites

* A Linux VM (Debian/Ubuntu recommended) with root/sudo privileges
* **Docker** and **Docker Compose** (v2)
* **GNU Make**

## Before starting the project for the first time, configure local domain resolution, environment variables, and secrets:

1. **Configure Local Domain (`/etc/hosts`):**
   Ensure the domain points to localhost by adding this line to `/etc/hosts`:
   ```text
   127.0.0.1 <login>.42.fr
   ```

2. Configure Environment Variables (srcs/.env):
    Create srcs/.env containing the non-sensitive configuration 
    DOMAIN_NAME \
    MYSQL_DATABASE \
    MYSQL_USER \
    WP_ADMIN_USER \
    WP_ADMIN_EMAIL \
    WP_USER, WP_USER_EMAIL \

3. Create Secrets (./secrets):
    Credentials are excluded from Git and must be placed inside a secrets/ folder at the root of the repository:
    You need to create ./secrets and inside:
    - db_password.txt
    - db_root_password.txt
    - wp_user_password.txt
    - wp_admin_password.txt \

## Project arquitecture

```
.
├── Makefile
├── secrets/                        # Sensitive credentials (ignored by Git)
│   ├── db_password.txt
│   ├── db_root_password.txt
│   ├── wp_admin_password.txt
│   └── wp_user_password.txt
└── srcs/
    ├── .env                        # Non-sensitive environment variables
    ├── docker-compose.yml          # Service orchestration, networks, volumes, secrets
    └── requirements/
        ├── mariadb/
        │   ├── Dockerfile
        │   ├── conf/50-server.cnf  # MariaDB network & port configuration
        │   └── tools/init_db.sh    # Database/user bootstrap script
        ├── nginx/
        │   ├── Dockerfile
        │   ├── conf/nginx.conf     # TLSv1.2/1.3 & FastCGI reverse proxy rules
        │   └── tools/setup.sh      # Self-signed SSL certificate generation
        └── wordpress/
            ├── Dockerfile
            ├── conf/www.conf       # PHP-FPM pool config (port 9000, www-data)
            └── tools/setup.sh      # WP-CLI installation & wp-config.php setup
              
```

## Network & Isolation
All three containers communicate over a single custom bridge network (inception_net).
Only NGINX exposes a port to the host (443:443). WordPress (9000) and MariaDB (3306) are reachable only inside the internal Docker network.

## Environment & Secrets Setup
1. **Create srcs/.env**

```
DOMAIN_NAME=<login>.42.fr
MYSQL_DATABASE=wordpress
MYSQL_USER=wp_user
WP_TITLE=Inception
WP_ADMIN_USER=<login>
WP_ADMIN_EMAIL=<login>@student.42.fr
WP_USER=editor
WP_USER_EMAIL=editor@student.42.fr
```

2. **Create ./secrets/*.txt**
Populate the four secret files at the repository root with plain-text passwords (no trailing spaces):
```
secrets/db_password.txt
secrets/db_root_password.txt
secrets/wp_admin_password.txt
secrets/wp_user_password.txt
```


## Build & Lifecycle Commands

Run all commands from the repository root:

| Command | Action |
| :--- | :--- |
| `make` / `make up` | Creates `/home/$USER/data/{mariadb,wordpress}`, builds images from `debian:bookworm`, and starts containers in detached mode (`-d`). |
| `make down` | Stops and removes containers and networks while preserving volumes and host data. |
| `make stop` / `make start` | Pauses or resumes existing containers without recreating them. |
| `make clean` | Stops and removes all containers, images, and networks (keeps host data). |
| `make fclean` | Runs `clean`, removes Docker volumes, and deletes `/home/$USER/data/mariadb/*` and `/home/$USER/data/wordpress/*`. |
| `make re` | Executes `fclean` followed by `all` for a clean rebuild from scratch. |


## Debugging & Inspection Commands

### Check Running Processes & PID 1
Verify that each container runs its main service as **PID 1** (via `exec` in entrypoint scripts) and that WordPress runs only `php-fpm` (no Apache or NGINX):
```bash
docker exec nginx ps aux
docker exec wordpress ps aux
docker exec mariadb ps aux
```
* **Check service logs:** 
    ```
    docker compose -f srcs/docker-compose.yml logs -f
	```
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
* **Accessing a Container Terminal** 
    ```
    docker exec -it <containerName> /bin/bash
    ```
* **Verify HTTPS access:** \
    (A healthy setup returns an HTTP 200 OK (or 301/302 redirect) response.)
    ```
    curl -kI https://<login>.42.fr
    ```

### Inspect Volumnes
```bash
docker volume ls
docker inspect mariadb
```

docker volume ls: your mariadb_data and wordpress_data volumes will appear in the list (bind mounts never appear here). \
docker inspect mariadb :Mounts section: it will show "Type": "volume", not "Type": "bind"


### Inspect Container Cgroups (Resource Control & Isolation)
Docker isolates each container inside its own Linux **cgroup** (control group) for CPU, memory, and PID accounting:

1. **Check the cgroup path inside a container (cgroup v2):**
   ```bash
   docker exec wordpress cat /proc/1/cgroup
   ```
2. **Locate and inspect the container's cgroup directory on the host:**
   ```bash
   CID=$(docker inspect -f '{{.Id}}' wordpress)
   ls -la /sys/fs/cgroup/system.slice/docker-${CID}.scope/
   ```
   *(On systems using the `cgroupfs` driver instead of `systemd`, check `/sys/fs/cgroup/docker/${CID}/`.)*
3. **View live resource usage and cgroup limits:**
   ```bash
   docker stats --no-stream
   ```

### Inspect Network, Volumes & Database Directly
- **Verify bridge network and attached containers:**
  ```bash
  docker network inspect srcs_inception
  ```
- **Query MariaDB directly inside the container:**
  ```bash
  docker exec -it mariadb mysql -u root -p -e "SHOW DATABASES; SELECT user, host FROM mysql.user;"
  ```
- **Verify TLS version and certificate details:**
  ```bash
  openssl s_client -connect <login>.42.fr:443 -tls1_3 </dev/null
  ```

## **Acess the Website and Admin Panel**\
Website: https://<login>.42.fr \
WordPress Admin Panel: https://<login>.42.fr/wp-admin \


## Data Persistence & Shared Volumes

Two Docker named volumes use local bind mounts (`driver_opts` with `o: bind`) mapped to the host filesystem so data survives container recreation and VM reboots:

### 1. Database Volume (`/home/$USER/data/mariadb`)
- Mounted to `/var/lib/mysql` inside the **MariaDB** container.
- Stores raw InnoDB tablespaces, system tables, and the WordPress database directory (`/home/$USER/data/mariadb/wordpress/`), containing tables such as `wp_users`, `wp_posts`, and `wp_options`.
- Inspect on the host:
  ```bash
  sudo ls -la /home/$USER/data/mariadb
  sudo ls -la /home/$USER/data/mariadb/wordpress
  ```

### 2. Website Volume (`/home/$USER/data/wordpress`)
- Mounted to `/var/www/html` inside **both** the **WordPress** and **NGINX** containers.
- Stores WordPress core PHP files, `wp-config.php`, themes, plugins, and `wp-content/uploads`.
- Inspect on the host:
  ```bash
  ls -la /home/$USER/data/wordpress
  ```

### Why NGINX and WordPress Share `/home/$USER/data/wordpress`
WordPress runs **PHP-FPM** (FastCGI Process Manager) rather than an embedded HTTP server, while **NGINX** acts as the sole web server and TLS entry point:
1. **Static assets (CSS, JS, images, uploads):** NGINX serves static files directly from `/var/www/html` without invoking PHP, improving speed and reducing load on PHP-FPM.
2. **Dynamic PHP requests (`index.php`, `wp-admin`):** NGINX checks whether the requested path exists on disk (`try_files`), then forwards the script path (`SCRIPT_FILENAME`) over FastCGI (`wordpress:9000`) to PHP-FPM. Because both containers mount the exact same directory at `/var/www/html`, PHP-FPM finds and executes the exact file path NGINX references.
## System Users vs. Application Users

The stack separates **Linux OS system users** (which own files and run background daemons) from **application/database users** (which authenticate inside MariaDB and WordPress).

### 1. Root-to-Non-Root Privilege Drop (Build & Startup Lifecycle)
Both Docker image builds and container startups follow the standard Unix privilege-drop pattern:

1. **During `docker build`:** Official base images like debian:bookworm have USER root configured at the root of their image layer metadata. Every `RUN` instruction executes as Linux **`root`** by default so 
- `apt-get` can install packages (`nginx`, `php-fpm`, `mariadb-server`)
- create directories (`/run/php`, `/var/www/html`) 
- leave build context and read Secrets
2. **At Container Startup (`ENTRYPOINT`):** Each container starts its entrypoint script as **`root`** so it can perform privileged initialization tasks (such as generating SSL certificates, fixing volume permissions with `chown`, or reading `/run/secrets/*`).
3. **Dropping Privileges at Runtime:** Once setup finishes, the main daemons switch from `root` to unprivileged system accounts before serving traffic:
   - **NGINX:** he master process actually stays running as root the entire time so it can manage worker reloads and hold port 443. It spawns worker processes running as **`www-data`** (configured via `user www-data;` in `nginx.conf`).
   - **PHP-FPM (WordPress):** The master process starts as `root` and forks worker pool children that run as **`www-data`** (configured via `user = www-data` and `group = www-data` in `www.conf`). (PHP-FPM refuses to start as root unless forced with -R).
   - **MariaDB:** Does not switch on its own unless told to. In ENTRYPOINT script, explicitly pass --user=mysql (or `user = mysql` in `50-server.cnf`). The server initializes as `root` and immediately drops privileges to the **`mysql`** user to manage `/var/lib/mysql`.

### 2. Linux OS System Users (Created Automatically by Debian/Packages)
When `apt-get` installs `mariadb-server`, `php-fpm`, and `nginx` inside the Debian Bookworm images, the OS automatically creates dedicated, unprivileged system accounts in `/etc/passwd`:

- **`mysql` (MariaDB container):**
  - Created automatically when installing `mariadb-server`.
  - Runs the `mariadbd` daemon after privilege drop.
  - All files inside `/var/lib/mysql` (`/home/$USER/data/mariadb`) must be owned by `mysql:mysql` (`chown -R mysql:mysql /var/lib/mysql`); otherwise MariaDB fails to initialize or lock InnoDB files.
- **`www-data` (WordPress & NGINX containers):**
  - Built into Debian Bookworm (UID/GID `33`) and used automatically by `nginx` and `php-fpm` worker processes.
  - Sharing the exact same UID/GID (`33`) across both containers ensures that when WordPress (via PHP-FPM) writes media uploads or updates plugins in `/var/www/html`, NGINX immediately has read permissions to serve those files.

### 3. Application & Database Users (Created by Your Setup Scripts)
These accounts do not exist at the Linux OS level—they live inside MariaDB's privilege tables and WordPress's database, and are provisioned by your entrypoint scripts (`init_db.sh` and `setup.sh`) using `.env` and `./secrets/`:

- **MariaDB `root` (`'root'@'localhost'`):**
  - Built-in SQL superuser initialized during database bootstrap. Your script secures it with the password from `secrets/db_root_password.txt`.
- **MariaDB WordPress user (`$MYSQL_USER`, e.g., `wp_user`):**
  - Created by your MariaDB `init_db.sh` script with `ALL PRIVILEGES` restricted strictly to `$MYSQL_DATABASE` (password from `secrets/db_password.txt`).
- **WordPress Admin & Regular Users (`$WP_ADMIN_USER`, `$WP_USER`):**
  - Created by your WordPress `setup.sh` script via `wp core install` and `wp user create` (passwords from `secrets/wp_admin_password.txt` and `secrets/wp_user_password.txt`).

