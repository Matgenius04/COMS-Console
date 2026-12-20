-- Your SQL goes here
create table genre(
    genre_id integer primary key autoincrement not null,
    genre_name varchar(100) unique not null
);