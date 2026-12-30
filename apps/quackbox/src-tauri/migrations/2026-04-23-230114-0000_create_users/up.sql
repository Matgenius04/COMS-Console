-- Your SQL goes here
create table users(
    user_id integer primary key autoincrement not null,
    username varchar(150) unique not null,
    about_me varchar(500),
    profile_pic blob,
    crumbs int not null default 0
);