use chrono::{DateTime, NaiveDateTime, Utc};
use diesel::{
    deserialize::{self, FromSql, FromSqlRow},
    expression::AsExpression,
    prelude::*,
    serialize::{self, Output, ToSql},
    sql_types::Timestamp,
    sqlite::{Sqlite, SqliteValue},
};
use serde::Serialize;

/// Diesel maps SQLite's `timestamp` type to `NaiveDateTime`, which carries no time zone.
/// We store every timestamp in UTC, so this type reads and writes that `NaiveDateTime`
/// and converts it to and from the `DateTime<Utc>` the models expose.
#[derive(Debug, Clone, Copy, AsExpression, FromSqlRow)]
#[diesel(sql_type = Timestamp)]
pub struct UtcTimestamp(NaiveDateTime);

impl From<UtcTimestamp> for DateTime<Utc> {
    fn from(value: UtcTimestamp) -> Self {
        value.0.and_utc()
    }
}

impl From<DateTime<Utc>> for UtcTimestamp {
    fn from(value: DateTime<Utc>) -> Self {
        UtcTimestamp(value.naive_utc())
    }
}

impl FromSql<Timestamp, Sqlite> for UtcTimestamp {
    fn from_sql(value: SqliteValue<'_, '_, '_>) -> deserialize::Result<Self> {
        <NaiveDateTime as FromSql<Timestamp, Sqlite>>::from_sql(value).map(UtcTimestamp)
    }
}

impl ToSql<Timestamp, Sqlite> for UtcTimestamp {
    fn to_sql<'b>(&'b self, out: &mut Output<'b, '_, Sqlite>) -> serialize::Result {
        <NaiveDateTime as ToSql<Timestamp, Sqlite>>::to_sql(&self.0, out)
    }
}

#[derive(Queryable, Selectable, Debug, Serialize)]
#[diesel(table_name = crate::db::schema::authentication_manager)]
#[diesel(check_for_backend(diesel::sqlite::Sqlite))]
pub struct AuthenticationManager {
    pub user_id: i32,
}

#[derive(Queryable, Selectable, Debug, Serialize)]
#[diesel(table_name = crate::db::schema::belongs_to)]
#[diesel(check_for_backend(diesel::sqlite::Sqlite))]
pub struct BelongsTo {
    pub game_id: i32,
    pub genre_id: i32,
}

#[derive(Queryable, Selectable, Debug, Serialize)]
#[diesel(table_name = crate::db::schema::favorites)]
#[diesel(check_for_backend(diesel::sqlite::Sqlite))]
pub struct Favorites {
    pub user_id: i32,
    pub game_id: i32,
    #[diesel(deserialize_as = UtcTimestamp, serialize_as = UtcTimestamp)]
    pub favorite_time: DateTime<Utc>,
}

#[derive(Queryable, Selectable, Debug, Clone, Serialize, Insertable)]
#[diesel(table_name = crate::db::schema::game)]
#[diesel(check_for_backend(diesel::sqlite::Sqlite))]
pub struct Game {
    pub game_id: i32,
    pub title: String,
    pub author: String,
    pub summary: String,
    #[diesel(deserialize_as = UtcTimestamp, serialize_as = UtcTimestamp)]
    pub release_date: DateTime<Utc>,
    pub cover_image: Vec<u8>,
    pub multiplayer_id: i32,
}

#[derive(Queryable, Selectable, Debug, Serialize)]
#[diesel(table_name = crate::db::schema::game_image)]
#[diesel(check_for_backend(diesel::sqlite::Sqlite))]
pub struct GameImage {
    pub game_image_id: i32,
    pub game_id: i32,
    pub image: Vec<u8>,
    pub shape: String,
}

#[derive(Queryable, Selectable, Debug, Serialize)]
#[diesel(table_name = crate::db::schema::genre)]
#[diesel(check_for_backend(diesel::sqlite::Sqlite))]
pub struct Genre {
    pub genre_id: i32,
    pub genre_name: String,
}

#[derive(Queryable, Selectable, Debug, Serialize, Insertable)]
#[diesel(table_name = crate::db::schema::leaderboard_entry)]
#[diesel(check_for_backend(diesel::sqlite::Sqlite))]
pub struct LeaderboardEntry {
    pub lb_entry_id: i32,
    pub user_id: i32,
    pub game_id: i32,
    pub value_num: f64,
    pub value_name: String,
    #[diesel(deserialize_as = UtcTimestamp, serialize_as = UtcTimestamp)]
    pub lb_timestamp: DateTime<Utc>,
}

#[derive(Queryable, Selectable, Debug, Serialize)]
#[diesel(table_name = crate::db::schema::local_login)]
#[diesel(check_for_backend(diesel::sqlite::Sqlite))]
pub struct LocalLogin {
    pub local_login_id: i32,
    pub user_id: i32,
    pub salthash: String,
}

#[derive(Queryable, Selectable, Debug, Serialize, Insertable)]
#[diesel(table_name = crate::db::schema::multiplayer)]
#[diesel(check_for_backend(diesel::sqlite::Sqlite))]
pub struct Multiplayer {
    pub multiplayer_id: i32,
    pub local_min: i32,
    pub local_max: i32,
    pub online_multiplayer: bool,
}

#[derive(Queryable, Selectable, Debug, Serialize)]
#[diesel(table_name = crate::db::schema::plays)]
#[diesel(check_for_backend(diesel::sqlite::Sqlite))]
pub struct Plays {
    pub user_id: i32,
    pub game_id: i32,
    #[diesel(deserialize_as = UtcTimestamp, serialize_as = UtcTimestamp)]
    pub time_begin: DateTime<Utc>,
    #[diesel(deserialize_as = UtcTimestamp, serialize_as = UtcTimestamp)]
    pub time_end: DateTime<Utc>,
}

#[derive(Queryable, Selectable, Debug, Serialize)]
#[diesel(table_name = crate::db::schema::reviews)]
#[diesel(check_for_backend(diesel::sqlite::Sqlite))]
pub struct Reviews {
    pub user_id: i32,
    pub game_id: i32,
    #[diesel(deserialize_as = UtcTimestamp, serialize_as = UtcTimestamp)]
    pub review_time: DateTime<Utc>,
    pub is_liked: bool,
}

#[derive(Queryable, Selectable, Debug, Serialize)]
#[diesel(table_name = crate::db::schema::rit_login)]
#[diesel(check_for_backend(diesel::sqlite::Sqlite))]
pub struct RitLogin {
    pub rit_login_id: i32,
    pub user_id: i32,
    pub rit_uid: String,
}

#[derive(Queryable, Selectable, Debug, Serialize, Insertable)]
#[diesel(table_name = crate::db::schema::saves)]
#[diesel(check_for_backend(diesel::sqlite::Sqlite))]
pub struct Save {
    pub save_id: i32,
    pub filename: String,
    pub user_id: i32,
    pub game_id: i32,
    pub data: Vec<u8>,
    #[diesel(deserialize_as = UtcTimestamp, serialize_as = UtcTimestamp)]
    pub save_timestamp: DateTime<Utc>,
}

#[derive(Queryable, Selectable, Debug, Serialize, Insertable)]
#[diesel(table_name = crate::db::schema::users)]
#[diesel(check_for_backend(diesel::sqlite::Sqlite))]
pub struct User {
    pub user_id: i32,
    pub username: String,
    pub about_me: Option<String>,
    pub profile_pic: Option<Vec<u8>>,
    pub crumbs: i32,
}
