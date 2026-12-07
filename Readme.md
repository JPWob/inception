*This project has been created as part of the 42 curriculum by <login>.*

# Inception

## Description

**Inception** is a system administration project focused on containerizing a multi-service web infrastructure using **Docker** and **Docker Compose** inside a virtual machine. The stack deploys a secure, production-style but default WordPress site served exclusively over HTTPS using custom-built images based on **Debian Bookworm** (`debian:bookworm`).

The infrastructure consists of three isolated containers connected via a dedicated Docker bridge network:
- **NGINX:** Acts as the sole entry point to the stack on port `443` with TLSv1.2 and TLSv1.3 encryption, forwarding PHP requests to WordPress via FastCGI.
- **WordPress + PHP-FPM:** Runs the WordPress core application and PHP-FPM processor (without NGINX or Apache) to handle dynamic content.
- **MariaDB:** Provides a dedicated relational database backend storing all WordPress posts, configuration, and user accounts.

## Instructions

### Prerequisites
- A Linux virtual machine with **Docker**, **Docker Compose (v2)**, and **GNU Make** installed.
- Local domain resolution configured in `/etc/hosts`:
  ```text
  127.0.0.1 <login>.42.fr
  ```
- Environment configuration in `srcs/.env` and password files inside `./secrets/` (`db_password.txt`, `db_root_password.txt`, `wp_admin_password.txt`, `wp_user_password.txt`).

### Execution
Run all commands from the root directory of the repository:

```bash
# Build images and start all containers in detached mode
make

# Stop containers while preserving persistent data
make down

# Stop containers and remove all images, volumes, and host data
make fclean

# Perform a complete wipe and rebuild from scratch
make re
```

Once running, access the website at `https://<login>.42.fr` and the admin dashboard at `https://<login>.42.fr/wp-admin`.

For detailed operational and developer guides, see:
- [User Documentation (`USER_DOC.md`)](USER_DOC.md)
- [Developer Documentation (`DEV_DOC.md`)](DEV_DOC.md)

## Technical Choices & Comparisons

### Virtual Machines vs. Docker
- **Virtual Machines (VMs):** Emulate complete hardware and run a full guest operating system kernel per instance. They provide strong hypervisor-level isolation but consume significant RAM, disk space, and boot time.
- **Docker Containers:** A Process that shares the host Linux kernel while being isolated with its own processes, filesystems, and networks using Linux namespaces and cgroups. Containers start in seconds with minimal overhead, making them ideal for modular microservice architectures where each service runs in its own isolated container.

### Secrets vs. Environment Variables
- **Environment Variables (`.env`):** Stored in plain text and visible via `docker inspect` or process listings. Used here strictly for non-sensitive configuration such as `DOMAIN_NAME`, `MYSQL_DATABASE`, and usernames.
- **Docker Secrets (`secrets/*.txt`):** Mounted in memory at `/run/secrets/<secret_name>` inside specific containers only, keeping sensitive passwords (`db_password`, `db_root_password`, `wp_admin_password`, `wp_user_password`) out of image layers, `docker inspect` output, and version control.

### Docker Network vs. Host Network
- **Host Network (`network_mode: host`):** Removes network isolation between the container and the host, exposing all container ports directly on the host interface.
- **Docker Bridge Network (`inception`):** Creates an isolated virtual network where containers communicate internally by service name (`wordpress:9000`, `mariadb:3306`) while only NGINX exposes port `443` to the host.

### Docker Volumes vs. Bind Mounts
- **Standard Docker Volumes:** Managed entirely by Docker under `/var/lib/docker/volumes/`, abstracting storage locations away from host directory structures.
- **Bind Mounts (`driver_opts` with `o: bind`):** Map named Docker volumes (`mariadb_data` and `wordpress_data`) directly to explicit host directories (`/home/<login>/data/mariadb` and `/home/<login>/data/wordpress`), combining Docker Compose volume management with transparent host-level inspection and persistence across container rebuilds.

## Resources

- [Docker Documentation](https://docs.docker.com/) — Dockerfile best practices, networking, and Docker Secrets
- [Docker Compose Specification](https://docs.docker.com/compose/compose-file/) — Service definitions, volumes, and secrets configuration
- [NGINX Documentation](https://nginx.org/en/docs/) — TLS termination and FastCGI proxy configuration
- [PHP-FPM Documentation](https://www.php.net/manual/en/install.fpm.php) — Pool configuration and process management
- [MariaDB Knowledge Base](https://mariadb.com/kb/en/documentation/) — Server configuration and SQL user privilege management
- [WP-CLI Documentation](https://wp-cli.org/) — Automated WordPress installation and configuration via CLI

### Use of AI
AI assistance (Gemini) was used during development to clarify Linux privilege-dropping mechanics (`root` to `mysql`/`www-data`), verify Makefile cleanup syntax, and structure the project documentation (`README.md`, `USER_DOC.md`, and `DEV_DOC.md`). All Dockerfiles, configuration files, and entrypoint scripts were written, tested, and validated manually.