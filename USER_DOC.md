# User Documentation

## 1. Accessing the Website

The WordPress website is available at:

https://imelero-.42.fr

The website uses HTTPS with a self-signed SSL certificate. Your browser may display a security warning. This is expected in this project.

If the domain cannot be resolved, check that the following entry exists in `/etc/hosts`:

```text
127.0.0.1 imelero-.42.fr
```

## 2. WordPress Accounts

WordPress provides two user accounts:

- **Administrator**: Has full control over the website, including content, users, themes and settings.
- **Subscriber**: Can log in and manage their own profile.

The credentials are stored locally in the `secrets/` directory. They should never be shared publicly or committed to a Git repository.

To access the administration panel, visit:

https://imelero-.42.fr/wp-admin

## 3. Starting and Stopping the Services

The infrastructure can be managed from the project root using the Makefile.

| Command | Description |
|---|---|
| `make` | Build and start the infrastructure |
| `make up` | Start the services |
| `make down` | Stop and remove containers |
| `make logs` | Display service logs |

## 4. Data Persistence

Website files and database data are stored in persistent Docker volumes.

The data is located on the host machine at:

- `/home/imelero-/data/wordpress`
- `/home/imelero-/data/mariadb`

Stopping or recreating containers does not delete this data.

**Warning:** Removing Docker volumes with `make clean` does not directly delete the host directories, but it removes the Docker volume references. Do not remove or modify the data directories manually unless you know what you are doing.

## 5. Troubleshooting

### Website is unavailable

Check that all containers are running:

```bash
docker compose -f srcs/docker-compose.yaml ps
```

If necessary, start the infrastructure:

```bash
make up
```

### Website displays an error

Check the service logs:

```bash
make logs
```

### WordPress login problems

Make sure you are using the correct WordPress account credentials.

The credentials file is stored locally under `secrets/`.

### SSL certificate warning

The project uses a self-signed certificate. This warning is expected and does not necessarily indicate a problem with the infrastructure.
