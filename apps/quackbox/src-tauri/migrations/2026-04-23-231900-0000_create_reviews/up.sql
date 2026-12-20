-- Your SQL goes here
create table reviews(
    user_id int not null references users(user_id),
    game_id int not null references game(game_id) on delete cascade,
    review_time timestamp not null default current_timestamp,
    is_liked boolean not null,
    primary key (user_id, game_id)
);