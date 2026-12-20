-- Your SQL goes here
create table Multiplayer(
    multiplayer_id integer primary key autoincrement,
    local_min int not null default 1,
    local_max int not null default 1,
    online_multiplayer boolean not null default false
);