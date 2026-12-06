### `DEV_DOC.md`

```markdown
# Developer Documentation — Inception

This document explains how to set up, build, debug, and maintain the Inception infrastructure from scratch.

## Prerequisites

* A Linux VM (Debian/Ubuntu recommended) with root/sudo privileges
* **Docker** and **Docker Compose** (v2)
* **GNU Make**
* Domain mapping in `/etc/hosts` pointing your domain to localhost:
  ```text
  127.0.0.1 <login>.42.fr