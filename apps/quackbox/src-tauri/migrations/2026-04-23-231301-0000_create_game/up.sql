-- Your SQL goes here
create table game(
    game_id integer primary key autoincrement not null,
    title varchar(250) unique not null,
    author varchar(150) not null,
    summary varchar(500) not null,
    release_date timestamp not null,
    cover_image blob not null,
    multiplayer_id int not null references multiplayer(multiplayer_id)
);