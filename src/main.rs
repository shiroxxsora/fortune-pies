use axum::{Json, Router, extract::State, http::StatusCode, routing::get};
use prediction_pies::db::{Pie, random_pie};
use sqlx::PgPool;
use std::env;
use tokio::net::TcpListener;

#[tokio::main]
async fn main() -> Result<(), Box<dyn std::error::Error>> {
    let pool = PgPool::connect(&env::var("DATABASE_URL")?).await?;
    let port: u16 = env::var("PORT")?.parse()?;
    let listener = TcpListener::bind(("127.0.0.1", port)).await?;
    let app = Router::new().route("/pie", get(pie)).with_state(pool);
    axum::serve(listener, app).await?;
    Ok(())
}

async fn pie(State(pool): State<PgPool>) -> Result<Json<Pie>, StatusCode> {
    random_pie(&pool).await.map(Json).map_err(|error| {
        if matches!(error, sqlx::Error::RowNotFound) {
            StatusCode::NOT_FOUND
        } else {
            StatusCode::INTERNAL_SERVER_ERROR
        }
    })
}
