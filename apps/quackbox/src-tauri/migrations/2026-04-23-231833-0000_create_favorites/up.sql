-- Your SQL goes here
create table favorites(
    user_id int not null references users(user_id) on delete cascade,
    game_id int not null references game(game_id) on delete cascade,
    favorite_time timestamp not null default current_timestamp,
    primary key (user_id, game_id)
);