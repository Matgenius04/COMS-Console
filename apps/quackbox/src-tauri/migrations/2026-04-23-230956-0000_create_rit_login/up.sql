-- Your SQL goes here
create table rit_login(
    rit_login_id integer primary key autoincrement not null,
    user_id int not null unique references authentication_manager(user_id) on delete cascade,
    rit_uid char(32) not null unique
);