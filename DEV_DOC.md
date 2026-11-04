# Developer Documentation

## 1. Project Overview

Inception is a system administration project built using Docker and Docker Compose.

The infrastructure consists of three independent services:

- NGINX
- WordPress with PHP-FPM
- MariaDB

Each service is built from a custom Dockerfile based on Debian Trixie.

## 2. Requirements

The following software is required:

- Linux virtual machine
- Docker Engine
- Docker Compose plugin
- GNU Make

Check the installed versions:

```bash
docker --version
docker compose version
make --version
```

## 3. Project Structure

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

## 4. Environment Configuration

Environment variables are defined in `srcs/.env`.

Current configuration:

```env
DB_NAME=wordpress
DB_USER=wpuser
PORT=8000
```

Database passwords are not stored in the environment file.

Docker Secrets are used to provide the database password to MariaDB and WordPress.

The required secret file is:

```text
secrets/db_password.txt
```

The file `secrets/wp_password.txt` contains WordPress account credentials for local reference.

These files must not be committed to the repository.

## 5. Building the Infrastructure

From the project root, run:

```bash
make
```

This command builds the three custom images and starts the containers in detached mode.

Alternatively, use Docker Compose directly:

```bash
docker compose -f srcs/docker-compose.yaml up -d --build
```

## 6. Docker Images

Each service has its own Dockerfile.

| Service | Image | Base image |
|---|---|---|
| MariaDB | `mariadb:1.0` | Debian Trixie |
| WordPress | `wordpress:1.0` | Debian Trixie |
| NGINX | `nginx:1.0` | Debian Trixie |

### MariaDB

The MariaDB Dockerfile installs the database server and configures it to accept connections from the Docker network.

Its initialization script:

1. Reads the database password from Docker Secrets.
2. Initializes the database directory on first startup.
3. Creates the WordPress database.
4. Creates the WordPress database user.
5. Grants the required database privileges.
6. Starts MariaDB in the foreground.

### WordPress

The WordPress Dockerfile installs PHP-FPM and the MySQL PHP extension.

WordPress is downloaded during image construction.

The entrypoint script:

1. Reads the database password from Docker Secrets.
2. Creates `wp-config.php` if it does not already exist.
3. Configures the database connection.
4. Starts PHP-FPM in the foreground on port 9000.

### NGINX

The NGINX Dockerfile installs NGINX and OpenSSL.

A self-signed SSL certificate is generated during image construction.

NGINX listens on port 443 and forwards PHP requests to the WordPress container through PHP-FPM.

Only TLS 1.2 and TLS 1.3 are enabled.

## 7. Docker Network

A dedicated bridge network named `inception` is used.

The services communicate using their Docker Compose service names:

- WordPress connects to MariaDB using the hostname `mariadb`.
- NGINX connects to PHP-FPM using the hostname `wordpress` and port `9000`.

Only NGINX publishes a port on the host:

```text
443:443
```

MariaDB and WordPress are not directly exposed to the host.

## 8. Persistent Volumes

Two Docker named volumes are configured.

| Volume | Container path | Host path |
|---|---|---|
| `inception_mariadb` | `/var/lib/mysql` | `/home/imelero-/data/mariadb` |
| `inception_wordpress` | `/var/www/html` | `/home/imelero-/data/wordpress` |

The volumes use the local Docker driver with bind options to store persistent data in the specified host directories.

This ensures that database and WordPress data survive container recreation.

## 9. Managing the Infrastructure

The following Makefile commands are available:

| Command | Description |
|---|---|
| `make` | Build and start all services |
| `make build` | Build Docker images |
| `make up` | Start containers |
| `make down` | Stop and remove containers |
| `make clean` | Stop containers and remove Docker volumes |
| `make logs` | Display service logs |
| `make re` | Rebuild and restart the infrastructure |

### Useful Docker commands

Check running containers:

```bash
docker compose -f srcs/docker-compose.yaml ps
```

Display logs:

```bash
docker compose -f srcs/docker-compose.yaml logs
```

Display images:

```bash
docker compose -f srcs/docker-compose.yaml images
```

Inspect volumes:

```bash
docker volume ls
```

Inspect the Docker network:

```bash
docker network ls
```

## 10. Security Considerations

- Database credentials are provided through Docker Secrets.
- Secret files are excluded from Git using `.gitignore`.
- Only NGINX exposes a host port.
- HTTPS is enabled using TLS 1.2 and TLS 1.3.
- Each service runs in its own container.
- Containers use the `unless-stopped` restart policy.
