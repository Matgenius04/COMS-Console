-- Your SQL goes here
create table game_image(
    game_image_id integer primary key autoincrement not null,
    game_id int not null references game(game_id),
    image blob not null,
    shape varchar(30) not null
    constraint c1 check(shape in ('landscape', 'portrait', 'square'))
);