-- Your SQL goes here
create table saves(
    save_id integer primary key autoincrement not null,
    filename varchar(200) not null,
    user_id int not null references users(user_id) on delete cascade,
    game_id int not null references game(game_id),
    data blob not null,
    save_timestamp timestamp not null default current_timestamp,
    unique (user_id, filename)
);