-- Your SQL goes here
create table Users(
    user_id integer primary key autoincrement,
    username varchar(150) unique not null,
    about_me varchar(500),
    profile_pic blob,
    crumbs int not null default 0
);