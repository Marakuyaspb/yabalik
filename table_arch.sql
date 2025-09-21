CREATE TABLE guild(
	id_guild SERIAL PRIMARY KEY,
	guild_name VARCHAR(30),
	guild_icon VARCHAR(255)
);

CREATE TABLE level(
	id_level SERIAL PRIMARY KEY,
	level_title VARCHAR(30),
	level_range VARCHAR(255)
);

CREATE TABLE category(
	id_category SERIAL PRIMARY KEY,
	category_title VARCHAR(30),
	category_icon VARCHAR(255)
);

CREATE TABLE circle_unit(
	id_circle_unit SERIAL PRIMARY KEY,
	circle_unit_title VARCHAR(30),
	circle_unit_range VARCHAR(255)
);

CREATE TABLE achieve(
    id_achieve SERIAL PRIMARY KEY,
    achieve_icon VARCHAR(255),
    achieve_title VARCHAR(32)
);

CREATE TABLE vocabulary(
    id_word SERIAL PRIMARY KEY,
    word_tat TEXT UNIQUE NOT NULL DEFAULT 'чәкчәк',
    word_rus TEXT UNIQUE NOT NULL DEFAULT 'чак-чак'
);

CREATE TABLE question(
	id_question SERIAL PRIMARY KEY,
	q_level INT REFERENCES level(id_level),
	q_category INT REFERENCES category(id_category),
	q_circle_unit INT REFERENCES circle_unit(id_circle_unit),
	question TEXT,
	answer VARCHAR(80),
	var_1 VARCHAR(20),
	var_2 VARCHAR(20),
	var_3 VARCHAR(20),
	var_4 VARCHAR(20),
	score_cost INT,
	is_hard BOOLEAN DEFAULT false,
	is_active BOOLEAN DEFAULT true
);

CREATE TABLE question_vocabulary(
    id_question INT REFERENCES question(id_question) ON DELETE CASCADE,
    id_word INT REFERENCES vocabulary(id_word) ON DELETE CASCADE,
    PRIMARY KEY (id_question, id_word)
);



/* 1.  Why the coins changed */
CREATE TYPE coin_reason AS ENUM (
    'daily_streak',
    'lesson_complete',
    'admin_grant',
    'purchase'
);



CREATE TABLE balikche_user(
	id_user SERIAL PRIMARY KEY,
	username VARCHAR(12),
	user_image VARCHAR(255),
	login VARCHAR(50),
	password VARCHAR(50),
	email VARCHAR(50),
	phone VARCHAR(20),
	registration TIMESTAMPTZ,
	last_lesson TIMESTAMPTZ,
	last_visit TIMESTAMPTZ,
	row_days_current INT,
	row_days_max INT,
	language_app VARCHAR(4) DEFAULT 'rus',
	language_learn VARCHAR(4) DEFAULT 'tat',
	guild INT REFERENCES guild(id_guild),
	score INT,
	chack_chack_score INT,
	is_active BOOLEAN DEFAULT true
);

CREATE TABLE chack_chack_coin_log (
    id_log     SERIAL PRIMARY KEY,
    id_user    INT REFERENCES balikche_user(id_user) ON DELETE CASCADE,
    amount     INT NOT NULL DEFAULT 1,
    reason     coin_reason,
    created_at TIMESTAMPTZ DEFAULT NOW()
);


CREATE TABLE user_answer_status (
	id_user_answer_status SERIAL PRIMARY KEY,
    user_id       INT REFERENCES balikche_user(id_user) ON DELETE CASCADE,
    circle_unit_id INT REFERENCES circle_unit(id_circle_unit) ON DELETE CASCADE,
    is_correct    BOOLEAN,
    timestamp     TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE user_circle_unit_status(
	id_user_circle_unit SERIAL PRIMARY KEY,
	id_user INT REFERENCES balikche_user(id_user) ON DELETE CASCADE,
	id_circle_unit INT REFERENCES circle_unit(id_circle_unit) ON DELETE CASCADE,
	score INT,
	status TEXT CHECK (status IN ('not started', 'completed', 'failed')),
	completed_at TIMESTAMPTZ
);


CREATE TABLE user_vocabulary(
    id_user INT REFERENCES balikche_user(id_user) ON DELETE CASCADE,
    id_word INT REFERENCES vocabulary(id_word) ON DELETE CASCADE,
    added_at TIMESTAMPTZ DEFAULT NOW(),
    PRIMARY KEY (id_user, id_word)
);

CREATE TABLE user_achieve (
    id_user INT REFERENCES balikche_user(id_user) ON DELETE CASCADE,
    id_achieve INT REFERENCES achieve(id_achieve) ON DELETE CASCADE,
    earned_at TIMESTAMPTZ DEFAULT NOW(),
    PRIMARY KEY (id_user, id_achieve)
);

CREATE TABLE followers(
	follower_id INT REFERENCES balikche_user(id_user) ON DELETE CASCADE,
	followed_id INT REFERENCES balikche_user(id_user) ON DELETE CASCADE,
	followed_at TIMESTAMPTZ DEFAULT NOW(),
	PRIMARY KEY (follower_id, followed_id)
);


CREATE OR REPLACE FUNCTION trg_update_coin_balance()
RETURNS TRIGGER
LANGUAGE plpgsql AS
$$
BEGIN
    UPDATE balikche_user
       SET chack_chack_score = COALESCE(chack_chack_score,0) + NEW.amount
     WHERE id_user = NEW.id_user;
    RETURN NEW;
END;
$$;

CREATE TRIGGER tg_update_coin_balance
AFTER INSERT ON chack_chack_coin_log
FOR EACH ROW
EXECUTE FUNCTION trg_update_coin_balance();





/* 1.  guild */
INSERT INTO guild (guild_name, guild_icon) VALUES
('Яңгыр',      '/icons/rain.png'),
('Кояш',       '/icons/sun.png'),
('Ава',        '/icons/wind.png'),
('Ут',         '/icons/fire.png'),
('Су',         '/icons/water.png');

/* 2.  level */
INSERT INTO level (level_title, level_range) VALUES
('A1', '0-199'),
('A2', '200-399'),
('B1', '400-599'),
('B2', '600-799'),
('C1', '800-999');

/* 3.  category */
INSERT INTO category (category_title, category_icon) VALUES
('Хайваннар',     '/cat/animals.png'),
('Тамак',         '/cat/food.png'),
('Гаилә',         '/cat/family.png'),
('Мәктәп',        '/cat/school.png'),
('Сәяхәт',        '/cat/travel.png');

/* 4.  circle_unit */
INSERT INTO circle_unit (circle_unit_title, circle_unit_range) VALUES
('Unit 1', '1-20'),
('Unit 2', '21-40'),
('Unit 3', '41-60'),
('Unit 4', '61-80'),
('Unit 5', '81-100');

/* 5.  achieve */
INSERT INTO achieve (achieve_icon, achieve_title) VALUES
('/ach/1.png', 'Беренче адым'),
('/ach/2.png', '7 көн рәттән'),
('/ach/3.png', '100 сүз'),
('/ach/4.png', 'Серкәү'),
('/ach/5.png', 'Гаилә өчен');

/* 6.  vocabulary */
INSERT INTO vocabulary (word_tat, word_rus) VALUES
('сәлам',     'привет'),
('хәлләр',    'дела'),
('тамак',     'еда'),
('син',       'ты'),
('мин',       'я');

/* 7.  question */
INSERT INTO question (
  q_level, q_category, q_circle_unit, question, answer,
  var_1, var_2, var_3, var_4, score_cost, is_hard, is_active
) VALUES
(1,1,1, 'Сәламнең русча тәрҗемәсе?', 'привет', 'привет','спасибо','пока','да', 10,false,true),
(1,1,1, 'Тамак русча ничек?',     'еда',    'вода','еда','хлеб','молоко', 10,false,true),
(2,2,2, 'Мин ____ син.',          'я',      'ты','он','я','мы', 15,false,true),
(2,2,2, 'Син ____ син.',          'ты',     'я','ты','он','мы', 15,false,true),
(3,3,3, 'Сәгать нече?',           'өч',     'бер','ике','өч','дүрт', 20,true,true);

/* 8.  question_vocabulary  (link every question to its 1st vocab row) */
INSERT INTO question_vocabulary (id_question, id_word)
SELECT q.id_question, v.id_word
FROM (SELECT id_question FROM question LIMIT 5) q
JOIN (SELECT id_word FROM vocabulary LIMIT 5) v ON v.id_word = q.id_question;

/* 9.  balikche_user */
INSERT INTO balikche_user (
  username, login, password, email, registration,
  score, chack_chack_score, guild, is_active
) VALUES
('aida',    'aida',    'pass1', 'a@mail.ru', NOW(), 120, 15, 1, true),
('ilnaz',   'ilnaz',   'pass2', 'i@mail.ru', NOW(),  80,  8, 2, true),
('camille', 'camille', 'pass3', 'c@mail.ru', NOW(), 200, 25, 3, true),
('radik',   'radik',   'pass4', 'r@mail.ru', NOW(),  50,  3, 4, true),
('diana',   'diana',   'pass5', 'd@mail.ru', NOW(),  90, 10, 5, true);

/* 10. chack_chack_coin_log */
INSERT INTO chack_chack_coin_log (id_user, amount, reason)
VALUES
(1, 5, 'daily_streak'),
(2, 3, 'lesson_complete'),
(3, 7, 'admin_grant'),
(4, 2, 'lesson_complete'),
(5, 4, 'purchase');

/* 11. user_answer_status */
INSERT INTO user_answer_status (user_id, circle_unit_id, is_correct)
VALUES
(1,1,true),(1,2,false),(2,1,true),(3,3,true),(4,5,false);

/* 12. user_circle_unit_status */
INSERT INTO user_circle_unit_status (id_user, id_circle_unit, score, status, completed_at)
VALUES
(1,1,95,'completed', NOW()),
(2,2,80,'completed', NOW()),
(3,3,70,'failed',    NOW()),
(4,4,60,'not started',NULL),
(5,5,100,'completed', NOW());

/* 13. user_vocabulary */
INSERT INTO user_vocabulary (id_user, id_word)
VALUES
(1,1),(1,2),(2,3),(3,4),(4,5);

/* 14. user_achieve */
INSERT INTO user_achieve (id_user, id_achieve)
VALUES
(1,1),(1,2),(2,3),(3,4),(5,5);

/* 15. followers  (self-refs inside the same 5 users) */
INSERT INTO followers (follower_id, followed_id)
VALUES
(1,2),(2,3),(3,4),(4,5),(5,1);