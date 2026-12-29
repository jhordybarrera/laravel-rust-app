<p align="center"><a href="https://laravel.com" target="_blank"><img src="https://raw.githubusercontent.com/laravel/art/master/logo-lockup/5%20SVG/2%20CMYK/1%20Full%20Color/laravel-logolockup-cmyk-red.svg" width="400" alt="Laravel Logo"></a></p>

## About Laravel

Laravel for Rust is a full-stack web framework built for ambitious applications. We believe building software should be a productive, rewarding experience from day one. Laravel gives you everything you need out of the box by handling the foundational pieces of modern web development, such as:

- [Simple, fast routing engine](https://laravel.com/rust/docs/routing).
- Modern frontends in React or Vue with [Inertia](https://laravel.com/rust/docs/inertia).
- Expressive [request validation](https://laravel.com/rust/docs/validation).
- Multiple back-ends for [session](https://laravel.com/rust/docs/session) and [cache](https://laravel.com/rust/docs/cache) storage.
- Expressive, intuitive [database ORM](https://laravel.com/rust/docs/models).
- Database agnostic [schema migrations](https://laravel.com/rust/docs/migrations).
- [Robust background job processing](https://laravel.com/rust/docs/queues).
- [Concurrent task management](https://laravel.com/rust/docs/tasks).
- [Durable, fault-tolerant workflows](https://laravel.com/rust/docs/workflows).
- [Real-time event broadcasting](https://laravel.com/rust/docs/broadcasting).

Laravel is accessible, powerful, and provides tools required for large, robust applications.

## Learning Laravel

Laravel for Rust has extensive and thorough [documentation](https://laravel.com/rust/docs), making it a breeze to get started with the framework. If you're new to Laravel for Rust, start with the [installation guide](https://laravel.com/rust/docs/installation).

## Docker

The multi-stage Docker build produces a runtime image containing the release binary, built frontend assets, and Inertia view. The container workflow builds `linux/amd64` and `linux/arm64` on native runners in parallel, caches Rust dependencies between builds, and publishes multi-platform images to GitHub Container Registry (GHCR) on pushes to `0.x` and on version tags matching `v*`. The default branch also receives the `latest` tag. The included [compose.yml](./compose.yml) runs the web server, a queue worker, and PostgreSQL using `ghcr.io/jhordybarrera/laravel-rust-app:0.x`; Docker selects the image matching the host architecture.

Create `.env.uat` or `.env.prod` in the project directory. Keep these files private and provide the application and database settings, for example:

```dotenv
APP_ENV=staging
APP_DEBUG=false
APP_KEY=base64:replace-with-your-app-key
DB_CONNECTION=postgres
DATABASE_URL=postgres://laravel:replace-with-your-password@db:5432/laravel
POSTGRES_DB=laravel
POSTGRES_USER=laravel
POSTGRES_PASSWORD=replace-with-your-password
```

Use `APP_ENV=production` in `.env.prod`. URL-encode special characters in the database password when placing it in `DATABASE_URL`.

Pass the selected environment file explicitly. Compose does not fall back to `.env.prod` when `APP_ENV_FILE` is missing:

```sh
APP_ENV_FILE=.env.uat docker compose --env-file .env.uat pull
APP_ENV_FILE=.env.uat docker compose --env-file .env.uat up -d
# or
APP_ENV_FILE=.env.prod docker compose --env-file .env.prod pull
APP_ENV_FILE=.env.prod docker compose --env-file .env.prod up -d
```

The web server is available on port `8000`; `storage` and PostgreSQL data persist in named volumes. Containers are named `laravel-rust-app`, `laravel-rust-queue`, and `laravel-rust-db`. These fixed names allow only one stack per Docker host and prevent scaling the queue service. Run migrations once, then inspect service logs:

```sh
APP_ENV_FILE=.env.uat docker compose --env-file .env.uat run --rm app migrate
APP_ENV_FILE=.env.uat docker compose --env-file .env.uat logs -f app queue
```

To run another Laravel for Rust console command, replace `migrate` in the `run` command with that command. To scale queue workers, remove `container_name` from the `queue` service first. If the GHCR package is private, authenticate with `docker login ghcr.io` before starting Compose. Never commit `.env.uat` or `.env.prod` or bake secrets into the image.

## Contributing

We welcome bug reports and feature ideas as [issues](https://github.com/laravel/rust/issues). This repository doesn't accept pull requests from outside contributors. Instead, once the Laravel team approves an issue, an agent makes the change and opens the pull request. To learn what makes a good issue and what happens after you open one, check out the [contribution guide](CONTRIBUTING.md).

## Code of Conduct

In order to ensure that the Laravel community is welcoming to all, please review and abide by the [Code of Conduct](https://laravel.com/docs/contributions#code-of-conduct).

## Security Vulnerabilities

Please review [our security policy](https://github.com/laravel/rust/security/policy) on how to report security vulnerabilities.

## License

Laravel for Rust is open-sourced software licensed under the [MIT license](https://opensource.org/licenses/MIT).
