# Inception

## Description

Inception is a system administration project from the 42 Common Core. The goal is to build a small infrastructure using Docker and Docker Compose.

The infrastructure consists of three independent services, each running in its own container and built from a custom Dockerfile.

## Architecture

The project uses the following services:

- **NGINX**: The only entry point to the infrastructure. It handles HTTPS connections on port 443 using TLS 1.2 and TLS 1.3.
- **WordPress**: Runs WordPress with PHP-FPM. It communicates with the MariaDB service.
- **MariaDB**: Provides the database used by WordPress.

All services communicate through a dedicated Docker bridge network.

### Volumes

Two persistent Docker named volumes are used:

- `inception_mariadb`: Stores MariaDB database files.
- `inception_wordpress`: Stores WordPress files.

The volumes use the local Docker driver and store their data on the host under `/home/imelero-/data/`.

### Diagram

```text
                 User
                   |
                   | HTTPS :443
                   |
              +---------+
              |  NGINX  |
              +---------+
                   |
                   | FastCGI :9000
                   |
              +-----------+
              | WordPress |
              |  PHP-FPM  |
              +-----------+
                   |
                   | MySQL :3306
                   |
              +---------+
              | MariaDB |
              +---------+

          Dedicated Docker network
```

## Instructions

### Requirements

- Docker
- Docker Compose
- A Linux virtual machine

### Configuration

The environment variables are defined in `srcs/.env`.

Database credentials are stored separately in Docker Secrets under the `secrets/` directory.

The required files must exist before starting the infrastructure:

- `secrets/db_password.txt`
- `srcs/.env`

### Build and launch

From the project root, run:

```bash
make
```

This builds the custom images and starts all services in detached mode.

### Available commands

| Command | Description |
|---|---|
| `make` | Build and start the infrastructure |
| `make build` | Build Docker images |
| `make up` | Start containers |
| `make down` | Stop and remove containers |
| `make clean` | Stop containers and remove Docker volumes |
| `make logs` | Display container logs |
| `make re` | Rebuild and restart the infrastructure |

### Accessing WordPress

Open the following address in your browser:

```text
https://imelero-.42.fr
```

The HTTPS certificate is self-signed, so the browser may display a security warning.

Make sure the domain resolves to the local machine by configuring `/etc/hosts` if necessary.

## Project Structure

```text
inception/
├── Makefile
├── README.md
├── USER_DOC.md
├── DEV_DOC.md
├── .gitignore
├── secrets/
│   ├── db_password.txt
│   └── wp_password.txt
└── srcs/
    ├── .env
    ├── docker-compose.yaml
    └── requirements/
        ├── mariadb/
        │   ├── Dockerfile
        │   └── tools/
        │       └── init.sh
        ├── wordpress/
        │   ├── Dockerfile
        │   └── tools/
        │       └── entrypoint.sh
        └── nginx/
            ├── Dockerfile
            └── conf/
                └── nginx.conf
```
