use chrono::{DateTime, Utc};
use serde::Serialize;
use sqlx::{FromRow, PgPool};
use uuid::Uuid;

#[derive(FromRow, Serialize)]
pub struct Pie {
    pub id: Uuid,
    pub prediction: String,
    pub created_at: DateTime<Utc>,
}

pub async fn random_pie(pool: &PgPool) -> Result<Pie, sqlx::Error> {
    sqlx::query_as::<_, Pie>(
        "SELECT id, prediction, created_at FROM pies ORDER BY random() LIMIT 1",
    )
    .fetch_one(pool)
    .await
}
