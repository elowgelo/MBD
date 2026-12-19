DROP DATABASE IF EXISTS mmorpg_db;
CREATE DATABASE mmorpg_db;
USE mmorpg_db;

CREATE TABLE players (
    player_id INT PRIMARY KEY AUTO_INCREMENT,
    username VARCHAR(32) NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    gems INT NOT NULL DEFAULT 1000,
    shards INT NOT NULL DEFAULT 0,
    last_discount_draw DATE DEFAULT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT chk_player_gems CHECK (gems >= 0),
    CONSTRAINT chk_player_shards CHECK (shards >= 0)
) ENGINE=InnoDB;

CREATE TABLE cards (
    card_id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(255) NOT NULL,
    rarity ENUM('R', 'SR', 'SSR') NOT NULL,
    power INT NOT NULL,
    shard_refund INT NOT NULL DEFAULT 10,
    CONSTRAINT chk_card_power CHECK (power > 0),
    CONSTRAINT chk_shard_refund CHECK (shard_refund >= 0)
) ENGINE=InnoDB;

CREATE TABLE gacha_banner (
    banner_id INT PRIMARY KEY AUTO_INCREMENT,
    banner_name VARCHAR(255) NOT NULL,
    cost_single INT NOT NULL DEFAULT 100,
    cost_multi INT NOT NULL DEFAULT 900,
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    CONSTRAINT chk_cost_single CHECK (cost_single > 0),
    CONSTRAINT chk_cost_multi CHECK (cost_multi > 0)
) ENGINE=InnoDB;

CREATE TABLE player_cards (
    collection_id INT PRIMARY KEY AUTO_INCREMENT,
    player_id INT NOT NULL,
    card_id INT NOT NULL,
    rarity ENUM('R', 'SR', 'SSR') NOT NULL,
    obtained_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT uq_player_card UNIQUE (player_id, card_id),
    CONSTRAINT fk_pc_player FOREIGN KEY (player_id) REFERENCES players(player_id) ON DELETE CASCADE,
    CONSTRAINT fk_pc_card FOREIGN KEY (card_id) REFERENCES cards(card_id) ON DELETE RESTRICT
) ENGINE=InnoDB;

CREATE TABLE gacha_logs (
    log_id INT PRIMARY KEY AUTO_INCREMENT,
    player_id INT NOT NULL,
    banner_id INT NOT NULL,
    card_id INT NOT NULL,
    is_duplicate BOOLEAN NOT NULL DEFAULT FALSE,
    shards_gained INT NOT NULL DEFAULT 0,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_gl_player FOREIGN KEY (player_id) REFERENCES players(player_id) ON DELETE CASCADE,
    CONSTRAINT fk_gl_banner FOREIGN KEY (banner_id) REFERENCES gacha_banner(banner_id) ON DELETE RESTRICT,
    CONSTRAINT fk_gl_card FOREIGN KEY (card_id) REFERENCES cards(card_id) ON DELETE RESTRICT
) ENGINE=InnoDB;

CREATE TABLE shard_shop (
    shop_id INT PRIMARY KEY AUTO_INCREMENT,
    card_id INT NOT NULL,
    shard_price INT NOT NULL,
    stock_limit INT NOT NULL DEFAULT 10,
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    CONSTRAINT chk_shard_price CHECK (shard_price > 0),
    CONSTRAINT chk_stock_limit CHECK (stock_limit >= 0),
    CONSTRAINT fk_ss_card FOREIGN KEY (card_id) REFERENCES cards(card_id) ON DELETE RESTRICT
) ENGINE=InnoDB;

CREATE UNIQUE INDEX idx_players_username ON players (username);

CREATE INDEX idx_cards_rarity_power ON cards (rarity, power);

CREATE INDEX idx_banner_active ON gacha_banner (is_active);

CREATE INDEX idx_logs_player_created ON gacha_logs (player_id, created_at DESC);

CREATE INDEX idx_shop_active_price ON shard_shop (is_active, shard_price);

CREATE TABLE player_active_sessions (
    session_token VARCHAR(64) PRIMARY KEY,
    player_id INT NOT NULL,
    login_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    last_activity TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX idx_sess_player (player_id) USING HASH,
    CONSTRAINT fk_pas_player FOREIGN KEY (player_id) REFERENCES players(player_id) ON DELETE CASCADE
) ENGINE=MEMORY;

-- A. Data Pemain Awal (10 Pemain)
INSERT INTO players (username, password_hash, gems, shards, last_discount_draw) VALUES
('Kirito', 'e10adc3949ba59abbe56e057f20f883e', 15000, 500, NULL),
('Asuna', 'e10adc3949ba59abbe56e057f20f883e', 12000, 300, NULL),
('Shinon', 'e10adc3949ba59abbe56e057f20f883e', 8000, 100, NULL),
('Klein', 'e10adc3949ba59abbe56e057f20f883e', 500, 50, NULL),
('Agil', 'e10adc3949ba59abbe56e057f20f883e', 2000, 0, NULL),
('Leafa', 'e10adc3949ba59abbe56e057f20f883e', 3000, 20, NULL),
('Alice', 'e10adc3949ba59abbe56e057f20f883e', 25000, 1500, NULL),
('Eugeo', 'e10adc3949ba59abbe56e057f20f883e', 450, 10, NULL),
('Silica', 'e10adc3949ba59abbe56e057f20f883e', 1200, 0, NULL),
('Lisbeth', 'e10adc3949ba59abbe56e057f20f883e', 900, 0, NULL);

-- B. Data Kartu (Tier R, SR, SSR)
INSERT INTO cards (name, rarity, power, shard_refund) VALUES
-- Tier R (10 Kartu)
('Slime Fighter', 'R', 50, 10),
('Goblin Archer', 'R', 60, 10),
('Skeleton Warrior', 'R', 70, 10),
('Orc Bruiser', 'R', 80, 10),
('Murloc Scout', 'R', 45, 10),
('Bandit Rogue', 'R', 75, 10),
('Forest Nymph', 'R', 55, 10),
('Stone Golem', 'R', 90, 10),
('Ice Sprite', 'R', 65, 10),
('Fire Imp', 'R', 85, 10),
-- Tier SR (6 Kartu)
('Wind Knight', 'SR', 250, 50),
('Shadow Assassin', 'SR', 280, 50),
('Light Cleric', 'SR', 210, 50),
('Dark Sorcerer', 'SR', 300, 50),
('Earth Defender', 'SR', 320, 50),
('Lightning Striker', 'SR', 290, 50),
-- Tier SSR (4 Kartu)
('Dragon Slayer', 'SSR', 850, 200),
('Holy Archangel', 'SSR', 900, 200),
('Demon Lord', 'SSR', 950, 200),
('Cosmic Weaver', 'SSR', 1000, 200);

-- C. Data Banner Gacha
INSERT INTO gacha_banner (banner_name, cost_single, cost_multi, is_active) VALUES
('Standard Hero Banner', 100, 900, TRUE),
('Light & Dark Epic Banner', 150, 1350, TRUE),
('New Year Special Banner (Expired)', 50, 450, FALSE);

-- D. Data Katalog Shard Shop
INSERT INTO shard_shop (card_id, shard_price, stock_limit, is_active) VALUES
(17, 1000, 5, TRUE),  -- Dragon Slayer (SSR)
(18, 1200, 3, TRUE),  -- Holy Archangel (SSR)
(11, 300, 10, TRUE),  -- Wind Knight (SR)
(12, 300, 10, TRUE);  -- Shadow Assassin (SR)

-- E. Data Koleksi Awal Pemain
INSERT INTO player_cards (player_id, card_id, rarity) VALUES
(1, 17, 'SSR'),
(1, 11, 'SR'),
(2, 18, 'SSR'),
(2, 13, 'SR'),
(3, 12, 'SR'),
(4, 1, 'R'),
(5, 8, 'R');

CREATE USER IF NOT EXISTS 'server_api'@'localhost' IDENTIFIED BY 'megalodon';

GRANT EXECUTE ON mmorpg_db.* TO 'server_api'@'localhost';

show grants for 'server_api'@'localhost';

FLUSH PRIVILEGES;

