-- Your SQL goes here
create table local_login(
    local_login_id integer primary key autoincrement not null,
    user_id int not null unique references authentication_manager(user_id) on delete cascade,
    salthash char(98) not null
);