-- Your SQL goes here
create table authentication_manager(
    user_id int not null references users(user_id) on delete cascade,
    primary key (user_id)
);