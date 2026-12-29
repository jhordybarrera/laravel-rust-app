use laravel::config::database::{ConnectionConfig, Database};
use laravel::config::{self, Env};

#[config::section]
fn database(env: &Env) -> Database {
    let database_url = env.require::<String>("DATABASE_URL");
    let mut database = Database::from_env(env);

    database
        .add_connection("postgres", ConnectionConfig::new(database_url))
        .apply_env(env);

    database
}
