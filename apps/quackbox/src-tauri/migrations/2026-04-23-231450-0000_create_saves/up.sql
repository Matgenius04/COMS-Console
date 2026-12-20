-- Your SQL goes here
create table Saves(
    save_id integer primary key autoincrement,
    filename varchar(200) not null,
    user_id int not null references Users(user_id) on delete cascade,
    game_id int not null references Game(game_id),
    data blob not null,
    save_timestamp timestamptz not null default current_timestamp,
    unique (user_id, filename)
);