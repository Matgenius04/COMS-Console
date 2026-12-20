// @generated automatically by Diesel CLI.

diesel::table! {
    authentication_manager (user_id) {
        user_id -> Integer,
    }
}

diesel::table! {
    belongs_to (game_id, genre_id) {
        game_id -> Integer,
        genre_id -> Integer,
    }
}

diesel::table! {
    favorites (user_id, game_id) {
        user_id -> Integer,
        game_id -> Integer,
        favorite_time -> TimestamptzSqlite,
    }
}

diesel::table! {
    game (game_id) {
        game_id -> Integer,
        #[max_length = 250]
        title -> Text,
        #[max_length = 150]
        author -> Text,
        #[max_length = 500]
        summary -> Text,
        release_date -> TimestamptzSqlite,
        cover_image -> Binary,
        multiplayer_id -> Integer,
    }
}

diesel::table! {
    game_image (game_image_id) {
        game_image_id -> Integer,
        game_id -> Integer,
        image -> Binary,
        #[max_length = 30]
        shape -> Text,
    }
}

diesel::table! {
    genre (genre_id) {
        genre_id -> Integer,
        #[max_length = 100]
        genre_name -> Text,
    }
}

diesel::table! {
    leaderboard_entry (lb_entry_id) {
        lb_entry_id -> Integer,
        user_id -> Integer,
        game_id -> Integer,
        value_num -> Double,
        #[max_length = 150]
        value_name -> Text,
        lb_timestamp -> TimestamptzSqlite,
    }
}

diesel::table! {
    local_login (local_login_id) {
        local_login_id -> Integer,
        user_id -> Integer,
        #[max_length = 98]
        salthash -> Text,
    }
}

diesel::table! {
    multiplayer (multiplayer_id) {
        multiplayer_id -> Integer,
        local_min -> Integer,
        local_max -> Integer,
        online_multiplayer -> Bool,
    }
}

diesel::table! {
    plays (user_id, game_id) {
        user_id -> Integer,
        game_id -> Integer,
        time_begin -> TimestamptzSqlite,
        time_end -> TimestamptzSqlite,
    }
}

diesel::table! {
    reviews (user_id, game_id) {
        user_id -> Integer,
        game_id -> Integer,
        review_time -> TimestamptzSqlite,
        is_liked -> Bool,
    }
}

diesel::table! {
    rit_login (rit_login_id) {
        rit_login_id -> Integer,
        user_id -> Integer,
        #[max_length = 32]
        rit_uid -> Text,
    }
}

diesel::table! {
    saves (save_id) {
        save_id -> Integer,
        #[max_length = 200]
        filename -> Text,
        user_id -> Integer,
        game_id -> Integer,
        data -> Binary,
        save_timestamp -> TimestamptzSqlite,
    }
}

diesel::table! {
    users (user_id) {
        user_id -> Integer,
        #[max_length = 150]
        username -> Text,
        #[max_length = 500]
        about_me -> Nullable<Text>,
        profile_pic -> Nullable<Binary>,
        crumbs -> Integer,
    }
}

diesel::joinable!(authentication_manager -> users (user_id));
diesel::joinable!(belongs_to -> game (game_id));
diesel::joinable!(belongs_to -> genre (genre_id));
diesel::joinable!(favorites -> game (game_id));
diesel::joinable!(favorites -> users (user_id));
diesel::joinable!(game -> multiplayer (multiplayer_id));
diesel::joinable!(game_image -> game (game_id));
diesel::joinable!(leaderboard_entry -> game (game_id));
diesel::joinable!(leaderboard_entry -> users (user_id));
diesel::joinable!(local_login -> authentication_manager (user_id));
diesel::joinable!(plays -> game (game_id));
diesel::joinable!(plays -> users (user_id));
diesel::joinable!(reviews -> game (game_id));
diesel::joinable!(reviews -> users (user_id));
diesel::joinable!(rit_login -> authentication_manager (user_id));
diesel::joinable!(saves -> game (game_id));
diesel::joinable!(saves -> users (user_id));

diesel::allow_tables_to_appear_in_same_query!(
    authentication_manager,
    belongs_to,
    favorites,
    game,
    game_image,
    genre,
    leaderboard_entry,
    local_login,
    multiplayer,
    plays,
    reviews,
    rit_login,
    saves,
    users,
);
