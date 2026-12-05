use chrono::{DateTime, Utc};
use serde::Serialize;
use sqlx::PgPool;
use uuid::Uuid;

#[derive(Serialize)]
pub struct Pie {
    pub id: Uuid,
    pub prediction: String,
    pub created_at: DateTime<Utc>,
    pub category: String,
}

pub async fn random_pie(pool: &PgPool) -> Result<Pie, sqlx::Error> {
    sqlx::query_as!(
        Pie,
        "SELECT id, prediction, created_at, category FROM pies ORDER BY random() LIMIT 1"
    )
    .fetch_one(pool)
    .await
}
