-- Your SQL goes here
create table plays(
    user_id int not null references users(user_id) on delete cascade,
    game_id int not null references game(game_id),
    time_begin timestamp not null,
    time_end timestamp not null,
    primary key (user_id, game_id)
);