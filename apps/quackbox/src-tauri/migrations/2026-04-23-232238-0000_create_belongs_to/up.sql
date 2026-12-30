-- Your SQL goes here
create table belongs_to(
    game_id int not null references game(game_id) on delete cascade,
    genre_id int not null references genre(genre_id) on delete cascade,
    primary key (game_id, genre_id)
);