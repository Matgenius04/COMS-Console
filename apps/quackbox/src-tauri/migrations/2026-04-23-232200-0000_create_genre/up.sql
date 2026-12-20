-- Your SQL goes here
create table Genre(
    genre_id integer primary key autoincrement,
    genre_name varchar(100) unique not null
);