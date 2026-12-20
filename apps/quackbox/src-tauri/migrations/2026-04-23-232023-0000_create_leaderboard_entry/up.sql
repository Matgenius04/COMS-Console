-- Your SQL goes here
create table leaderboard_entry(
    lb_entry_id integer primary key autoincrement not null,
    user_id int not null references users(user_id),
    game_id int not null references game(game_id) on delete cascade,
    value_num double precision not null,
    value_name varchar(150) not null,
    lb_timestamp timestamp not null default current_timestamp
);