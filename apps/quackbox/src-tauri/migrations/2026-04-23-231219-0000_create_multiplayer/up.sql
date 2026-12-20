-- Your SQL goes here
create table multiplayer(
    multiplayer_id integer primary key autoincrement not null,
    local_min int not null default 1,
    local_max int not null default 1,
    online_multiplayer boolean not null default false
);