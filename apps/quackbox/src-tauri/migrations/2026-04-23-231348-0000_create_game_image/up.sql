-- Your SQL goes here
create table Game_Image(
    game_image_id integer primary key autoincrement,
    game_id int not null references Game(game_id),
    image blob not null,
    shape varchar(30) not null
    constraint c1 check(shape in ('landscape', 'portrait', 'square'))
);