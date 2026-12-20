USE mmorpg_db;

CREATE OR REPLACE VIEW v_player_collection AS
SELECT
    pc.collection_id,
    p.player_id,
    p.username,
    c.card_id,
    c.name AS card_name,
    pc.rarity,
    c.power,
    pc.obtained_at
FROM player_cards pc
JOIN players p ON pc.player_id = p.player_id
JOIN cards c ON pc.card_id = c.card_id;

CREATE OR REPLACE VIEW v_shop_catalog AS
SELECT
    ss.shop_id,
    ss.card_id,
    c.name AS card_name,
    c.rarity,
    c.power,
    ss.shard_price,
    ss.stock_limit,
    ss.is_active
FROM shard_shop ss
JOIN cards c ON ss.card_id = c.card_id
WHERE ss.is_active = TRUE;

CREATE OR REPLACE VIEW v_shard_shop AS
SELECT
    shop_id,
    card_id,
    shard_price,
    stock_limit,
    is_active
FROM shard_shop;

CREATE OR REPLACE VIEW v_gacha_history AS
SELECT
    gl.log_id,
    gl.player_id,
    p.username,
    gl.banner_id,
    b.banner_name,
    gl.card_id,
    c.name AS card_name,
    c.rarity,
    gl.is_duplicate,
    gl.shards_gained,
    gl.created_at
FROM gacha_logs gl
JOIN players p ON gl.player_id = p.player_id
JOIN cards c ON gl.card_id = c.card_id
JOIN gacha_banner b ON gl.banner_id = b.banner_id;

CREATE OR REPLACE VIEW v_player_profile AS
SELECT
    player_id,
    username,
    gems,
    shards,
    last_discount_draw,
    created_at
FROM players;

CREATE OR REPLACE VIEW v_cards AS
SELECT
    card_id,
    name,
    rarity,
    power,
    shard_refund
FROM cards;

CREATE OR REPLACE VIEW v_active_banners AS
SELECT
    banner_id,
    banner_name,
    cost_single,
    cost_multi
FROM gacha_banner
WHERE is_active = TRUE;

DELIMITER $$

DROP FUNCTION IF EXISTS fn_cek_diskon $$
CREATE FUNCTION fn_cek_diskon(p_pid INT)
RETURNS DECIMAL(3,2)
DETERMINISTIC
READS SQL DATA
BEGIN
    DECLARE v_last_draw DATE;
    DECLARE v_diskon DECIMAL(3,2);

    SELECT last_discount_draw INTO v_last_draw
    FROM players
    WHERE player_id = p_pid;

    IF v_last_draw IS NULL OR v_last_draw < CURRENT_DATE() THEN
        SET v_diskon = 0.50;
    ELSE
        SET v_diskon = 1.00;
    END IF;

    RETURN v_diskon;
END $$

DROP FUNCTION IF EXISTS fn_hitung_total_power $$
CREATE FUNCTION fn_hitung_total_power(p_pid INT)
RETURNS INT
DETERMINISTIC
READS SQL DATA
BEGIN
    DECLARE v_total_power INT;

    SELECT IFNULL(SUM(power), 0) INTO v_total_power
    FROM v_player_collection
    WHERE player_id = p_pid;

    RETURN v_total_power;
END $$

DELIMITER ;

DELIMITER $$

DROP TRIGGER IF EXISTS trg_validate_player_register $$
CREATE TRIGGER trg_validate_player_register
BEFORE INSERT ON players
FOR EACH ROW
BEGIN
    IF CHAR_LENGTH(TRIM(NEW.username)) < 3 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = '[ERR_VAL_REGISTER] Format registrasi gagal: Username minimal terdiri dari 3 karakter!';
    END IF;

    IF NEW.gems < 0 OR NEW.shards < 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = '[ERR_VAL_REGISTER] Saldo awal gems atau shards tidak boleh bernilai negatif!';
    END IF;
END $$

DROP TRIGGER IF EXISTS trg_cegah_gems_minus $$
CREATE TRIGGER trg_cegah_gems_minus
BEFORE UPDATE ON players
FOR EACH ROW
BEGIN
    IF NEW.gems < 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = '[ERR_INSUFFICIENT_GEMS] Saldo Gems tidak cukup untuk menyelesaikan transaksi!';
    END IF;

    IF NEW.shards < 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = '[ERR_INSUFFICIENT_SHARDS] Saldo Shards tidak cukup untuk menyelesaikan transaksi!';
    END IF;
END $$

DROP TRIGGER IF EXISTS trg_validate_banner_active $$
CREATE TRIGGER trg_validate_banner_active
BEFORE INSERT ON gacha_logs
FOR EACH ROW
BEGIN
    DECLARE v_banner_status BOOLEAN;

    SELECT is_active INTO v_banner_status
    FROM gacha_banner
    WHERE banner_id = NEW.banner_id;

    IF v_banner_status IS NULL OR v_banner_status = FALSE THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = '[ERR_BANNER_INACTIVE] Banner gacha telah berakhir atau sedang non-aktif!';
    END IF;
END $$

DROP TRIGGER IF EXISTS trg_cegah_stok_shop_minus $$
CREATE TRIGGER trg_cegah_stok_shop_minus
BEFORE UPDATE ON shard_shop
FOR EACH ROW
BEGIN
    IF NEW.stock_limit < 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = '[ERR_SHOP_OUT_OF_STOCK] Stok item kartu di Shard Shop telah habis!';
    END IF;
END $$

DELIMITER ;

DELIMITER $$

DROP PROCEDURE IF EXISTS sp_register_player $$
CREATE PROCEDURE sp_register_player(
    IN p_username VARCHAR(32),
    IN p_password_hash VARCHAR(255),
    IN p_initial_gems INT
)
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    INSERT INTO players (username, password_hash, gems, shards, last_discount_draw)
    VALUES (p_username, p_password_hash, IFNULL(p_initial_gems, 1000), 0, NULL);

    COMMIT;

    SELECT
        player_id,
        username,
        gems,
        shards,
        'Registrasi berhasil!' AS status_message
    FROM v_player_profile
    WHERE player_id = LAST_INSERT_ID();
END $$

DROP PROCEDURE IF EXISTS sp_login_player $$
CREATE PROCEDURE sp_login_player(
    IN p_username VARCHAR(32),
    IN p_password_hash VARCHAR(255)
)
BEGIN
    DECLARE v_pid INT;
    DECLARE v_token VARCHAR(64);

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    SELECT player_id INTO v_pid
    FROM players
    WHERE username = p_username AND password_hash = p_password_hash;

    IF v_pid IS NULL THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = '[ERR_AUTH_FAILED] Login gagal: Username atau password salah!';
    END IF;

    START TRANSACTION;

    SET v_token = SHA2(CONCAT(v_pid, NOW(), RAND()), 256);

    DELETE FROM player_active_sessions WHERE player_id = v_pid;

    INSERT INTO player_active_sessions (session_token, player_id)
    VALUES (v_token, v_pid);

    COMMIT;

    SELECT
        v_pid AS player_id,
        p_username AS username,
        v_token AS session_token,
        'Login berhasil! Sesi aktif tersimpan di In-Memory Table.' AS status_message;
END $$

DROP PROCEDURE IF EXISTS sp_logout_player $$
CREATE PROCEDURE sp_logout_player(
    IN p_session_token VARCHAR(64)
)
BEGIN
    DECLARE v_deleted INT;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    DELETE FROM player_active_sessions
    WHERE session_token = p_session_token;

    SET v_deleted = ROW_COUNT();

    IF v_deleted = 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = '[ERR_LOGOUT_FAILED] Sesi tidak ditemukan atau sudah logout!';
    END IF;

    COMMIT;

    SELECT
        p_session_token AS session_token,
        'Logout berhasil! Sesi telah dihapus.' AS status_message;
END $$

DROP PROCEDURE IF EXISTS sp_check_session $$
CREATE PROCEDURE sp_check_session(
    IN p_session_token VARCHAR(64)
)
BEGIN
    DECLARE v_pid INT;
    DECLARE v_username VARCHAR(32);
    DECLARE v_login_time TIMESTAMP;

    SELECT pas.player_id, p.username, pas.login_time
    INTO v_pid, v_username, v_login_time
    FROM player_active_sessions pas
    JOIN players p ON pas.player_id = p.player_id
    WHERE pas.session_token = p_session_token;

    IF v_pid IS NULL THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = '[ERR_SESSION_INVALID] Sesi tidak valid atau telah berakhir!';
    END IF;

    UPDATE player_active_sessions
    SET last_activity = CURRENT_TIMESTAMP
    WHERE session_token = p_session_token;

    SELECT
        v_pid AS player_id,
        v_username AS username,
        p_session_token AS session_token,
        v_login_time AS login_time,
        'Sesi valid' AS status_message;
END $$

DROP PROCEDURE IF EXISTS sp_topup_gems $$
CREATE PROCEDURE sp_topup_gems(
    IN p_pid INT,
    IN p_amount INT
)
BEGIN
    DECLARE v_player_exists INT;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    IF p_amount <= 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = '[ERR_INVALID_TOPUP] Nominal top-up harus lebih besar dari 0!';
    END IF;

    START TRANSACTION;

    SELECT COUNT(*) INTO v_player_exists
    FROM v_player_profile
    WHERE player_id = p_pid
    FOR UPDATE;

    IF v_player_exists = 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = '[ERR_PLAYER_NOT_FOUND] Akun pemain tidak ditemukan!';
    END IF;

    UPDATE players
    SET gems = gems + p_amount
    WHERE player_id = p_pid;

    COMMIT;

    SELECT
        player_id,
        username,
        gems AS saldo_gems_terbaru,
        p_amount AS gems_ditambahkan,
        'Top-up gems berhasil!' AS status_message
    FROM v_player_profile
    WHERE player_id = p_pid;
END $$

DROP PROCEDURE IF EXISTS sp_get_player_balance $$
CREATE PROCEDURE sp_get_player_balance(
    IN p_pid INT
)
BEGIN
    DECLARE v_exists INT;

    SELECT COUNT(*) INTO v_exists
    FROM v_player_profile
    WHERE player_id = p_pid;

    IF v_exists = 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = '[ERR_PLAYER_NOT_FOUND] Akun pemain tidak ditemukan!';
    END IF;

    SELECT
        player_id,
        username,
        gems,
        shards
    FROM v_player_profile
    WHERE player_id = p_pid;
END $$

DROP PROCEDURE IF EXISTS sp_get_player_profile $$
CREATE PROCEDURE sp_get_player_profile(
    IN p_pid INT
)
BEGIN
    DECLARE v_exists INT;

    SELECT COUNT(*) INTO v_exists
    FROM v_player_profile
    WHERE player_id = p_pid;

    IF v_exists = 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = '[ERR_PLAYER_NOT_FOUND] Akun pemain tidak ditemukan!';
    END IF;

    SELECT
        p.player_id,
        p.username,
        p.gems,
        p.shards,
        p.last_discount_draw,
        fn_cek_diskon(p.player_id) AS diskon_gacha_faktor,
        fn_hitung_total_power(p.player_id) AS total_combat_power,
        (
            SELECT COUNT(*)
            FROM v_player_collection
            WHERE player_id = p.player_id
        ) AS total_kartu_dimiliki,
        p.created_at AS tanggal_bergabung
    FROM v_player_profile p
    WHERE p.player_id = p_pid;
END $$

DROP PROCEDURE IF EXISTS sp_get_player_inventory $$
CREATE PROCEDURE sp_get_player_inventory(
    IN p_pid INT,
    IN p_rarity_filter VARCHAR(10)
)
BEGIN
    DECLARE v_exists INT;

    SELECT COUNT(*) INTO v_exists
    FROM v_player_profile
    WHERE player_id = p_pid;

    IF v_exists = 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = '[ERR_PLAYER_NOT_FOUND] Akun pemain tidak ditemukan!';
    END IF;

    IF p_rarity_filter IS NULL OR UPPER(TRIM(p_rarity_filter)) = 'ALL' OR TRIM(p_rarity_filter) = '' THEN
        SELECT
            collection_id,
            card_id,
            card_name,
            rarity,
            power,
            DATE_FORMAT(obtained_at, '%Y-%m-%d %H:%i:%s') AS obtained_at
        FROM v_player_collection
        WHERE player_id = p_pid
        ORDER BY power DESC, obtained_at DESC;
    ELSE
        SELECT
            collection_id,
            card_id,
            card_name,
            rarity,
            power,
            DATE_FORMAT(obtained_at, '%Y-%m-%d %H:%i:%s') AS obtained_at
        FROM v_player_collection
        WHERE player_id = p_pid AND rarity = UPPER(TRIM(p_rarity_filter))
        ORDER BY power DESC, obtained_at DESC;
    END IF;
END $$

DROP PROCEDURE IF EXISTS sp_get_card_detail $$
CREATE PROCEDURE sp_get_card_detail(
    IN p_pid INT,
    IN p_card_id INT
)
BEGIN
    DECLARE v_owned INT;

    SELECT COUNT(*) INTO v_owned
    FROM v_player_collection
    WHERE player_id = p_pid AND card_id = p_card_id;

    IF v_owned = 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = '[ERR_CARD_NOT_OWNED] Kartu tidak ditemukan dalam koleksi pemain!';
    END IF;

    SELECT
        collection_id,
        player_id,
        username,
        card_id,
        card_name,
        rarity,
        power,
        obtained_at
    FROM v_player_collection
    WHERE player_id = p_pid AND card_id = p_card_id;
END $$

DROP PROCEDURE IF EXISTS sp_hapus_kartu $$
CREATE PROCEDURE sp_hapus_kartu(
    IN p_pid INT,
    IN p_card_id INT
)
BEGIN
    DECLARE v_card_name VARCHAR(255);

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    SELECT card_name INTO v_card_name
    FROM v_player_collection
    WHERE player_id = p_pid AND card_id = p_card_id;

    IF v_card_name IS NULL THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = '[ERR_CARD_NOT_FOUND] Gagal menghapus: Kartu tidak ditemukan di koleksi pemain!';
    END IF;

    DELETE FROM player_cards
    WHERE player_id = p_pid AND card_id = p_card_id;

    COMMIT;

    SELECT
        p_pid AS player_id,
        p_card_id AS card_id,
        v_card_name AS card_name,
        'Kartu berhasil dihapus dari koleksi!' AS status_message;
END $$

DROP PROCEDURE IF EXISTS sp_get_active_banners $$
CREATE PROCEDURE sp_get_active_banners()
BEGIN
    SELECT
        banner_id,
        banner_name,
        cost_single,
        cost_multi
    FROM v_active_banners;
END $$

DROP PROCEDURE IF EXISTS sp_gacha $$
CREATE PROCEDURE sp_gacha(
    IN p_pid INT,
    IN p_banner_id INT,
    IN p_is_multi BOOLEAN
)
BEGIN
    DECLARE v_cost_single INT;
    DECLARE v_cost_multi INT;
    DECLARE v_final_cost INT;
    DECLARE v_pull_count INT;
    DECLARE v_counter INT DEFAULT 1;
    DECLARE v_player_gems INT;
    DECLARE v_rand_val INT;
    DECLARE v_target_rarity ENUM('R', 'SR', 'SSR');
    DECLARE v_card_id INT;
    DECLARE v_card_rarity ENUM('R', 'SR', 'SSR');
    DECLARE v_card_name VARCHAR(255);
    DECLARE v_shard_refund INT;
    DECLARE v_is_duplicate INT;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    SELECT cost_single, cost_multi INTO v_cost_single, v_cost_multi
    FROM v_active_banners
    WHERE banner_id = p_banner_id;

    IF v_cost_single IS NULL THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = '[ERR_BANNER_INVALID] Banner tidak ditemukan atau sedang non-aktif!';
    END IF;

    IF p_is_multi THEN
        SET v_pull_count = 10;
        SET v_final_cost = v_cost_multi;
    ELSE
        SET v_pull_count = 1;
        SET v_final_cost = FLOOR(v_cost_single * fn_cek_diskon(p_pid));
    END IF;

    SELECT gems INTO v_player_gems
    FROM v_player_profile
    WHERE player_id = p_pid
    FOR UPDATE;

    IF v_player_gems < v_final_cost THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = '[ERR_INSUFFICIENT_GEMS] Gagal, Gems tidak cukup untuk tarikan gacha!';
    END IF;

    UPDATE players
    SET gems = gems - v_final_cost,
        last_discount_draw = CURRENT_DATE()
    WHERE player_id = p_pid;

    CREATE TEMPORARY TABLE IF NOT EXISTS temp_gacha_session (
        draw_no INT,
        card_id INT,
        card_name VARCHAR(255),
        rarity ENUM('R', 'SR', 'SSR'),
        status_perolehan VARCHAR(50),
        shards_didapat INT
    );
    TRUNCATE TABLE temp_gacha_session;

    WHILE v_counter <= v_pull_count DO
        SET v_rand_val = FLOOR(1 + (RAND() * 100));

        IF v_rand_val <= 5 THEN
            SET v_target_rarity = 'SSR';
        ELSEIF v_rand_val <= 30 THEN
            SET v_target_rarity = 'SR';
        ELSE
            SET v_target_rarity = 'R';
        END IF;

        SELECT card_id, name, rarity, shard_refund
        INTO v_card_id, v_card_name, v_card_rarity, v_shard_refund
        FROM v_cards
        WHERE rarity = v_target_rarity
        ORDER BY RAND()
        LIMIT 1;

        SELECT COUNT(*) INTO v_is_duplicate
        FROM v_player_collection
        WHERE player_id = p_pid AND card_id = v_card_id;

        IF v_is_duplicate > 0 THEN
            UPDATE players
            SET shards = shards + v_shard_refund
            WHERE player_id = p_pid;

            INSERT INTO gacha_logs (player_id, banner_id, card_id, is_duplicate, shards_gained)
            VALUES (p_pid, p_banner_id, v_card_id, TRUE, v_shard_refund);

            INSERT INTO temp_gacha_session VALUES (
                v_counter, v_card_id, v_card_name, v_card_rarity,
                'DUPLIKAT (Shards Refund)', v_shard_refund
            );
        ELSE
            INSERT INTO player_cards (player_id, card_id, rarity)
            VALUES (p_pid, v_card_id, v_card_rarity);

            INSERT INTO gacha_logs (player_id, banner_id, card_id, is_duplicate, shards_gained)
            VALUES (p_pid, p_banner_id, v_card_id, FALSE, 0);

            INSERT INTO temp_gacha_session VALUES (
                v_counter, v_card_id, v_card_name, v_card_rarity,
                'BARU (Ditambahkan)', 0
            );
        END IF;

        SET v_counter = v_counter + 1;
    END WHILE;

    COMMIT;

    SELECT
        draw_no,
        card_id,
        card_name,
        rarity,
        status_perolehan,
        shards_didapat,
        v_final_cost AS total_gems_terpakai
    FROM temp_gacha_session
    ORDER BY draw_no ASC;
END $$

DROP PROCEDURE IF EXISTS sp_get_gacha_history $$
CREATE PROCEDURE sp_get_gacha_history(
    IN p_pid INT,
    IN p_limit INT
)
BEGIN
    DECLARE v_exists INT;
    DECLARE v_max_rows INT;

    SELECT COUNT(*) INTO v_exists
    FROM v_player_profile
    WHERE player_id = p_pid;

    IF v_exists = 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = '[ERR_PLAYER_NOT_FOUND] Akun pemain tidak ditemukan!';
    END IF;

    SET v_max_rows = IFNULL(p_limit, 20);
    IF v_max_rows <= 0 THEN
        SET v_max_rows = 20;
    END IF;

    SELECT
        log_id,
        player_id,
        username,
        banner_id,
        banner_name,
        card_id,
        card_name,
        rarity,
        is_duplicate,
        shards_gained,
        DATE_FORMAT(created_at, '%Y-%m-%d %H:%i:%s') AS waktu_gacha
    FROM v_gacha_history
    WHERE player_id = p_pid
    ORDER BY created_at DESC, log_id DESC
    LIMIT v_max_rows;
END $$

DROP PROCEDURE IF EXISTS sp_get_shop_catalog $$
CREATE PROCEDURE sp_get_shop_catalog()
BEGIN
    SELECT
        shop_id,
        card_id,
        card_name,
        rarity,
        power,
        shard_price,
        stock_limit,
        is_active
    FROM v_shop_catalog
    WHERE stock_limit > 0
    ORDER BY shard_price DESC;
END $$

DROP PROCEDURE IF EXISTS sp_beli_di_toko $$
CREATE PROCEDURE sp_beli_di_toko(
    IN p_pid INT,
    IN p_shop_id INT
)
BEGIN
    DECLARE v_stock INT;
    DECLARE v_price INT;
    DECLARE v_card_id INT;
    DECLARE v_card_rarity ENUM('R', 'SR', 'SSR');
    DECLARE v_player_shards INT;
    DECLARE v_is_duplicate INT;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    SELECT stock_limit, shard_price, card_id, rarity
    INTO v_stock, v_price, v_card_id, v_card_rarity
    FROM v_shop_catalog
    WHERE shop_id = p_shop_id;

    IF v_stock IS NULL THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = '[ERR_SHOP_ITEM_INVALID] Barang toko tidak ditemukan atau non-aktif!';
    END IF;

    IF v_stock <= 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = '[ERR_SHOP_OUT_OF_STOCK] Gagal, stok kartu di toko telah habis!';
    END IF;

    SELECT COUNT(*) INTO v_is_duplicate
    FROM v_player_collection
    WHERE player_id = p_pid AND card_id = v_card_id;

    IF v_is_duplicate > 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = '[ERR_ALREADY_OWNED] Gagal, kartu ini sudah ada di dalam koleksi Anda!';
    END IF;

    SELECT shards INTO v_player_shards
    FROM v_player_profile
    WHERE player_id = p_pid
    FOR UPDATE;

    IF v_player_shards < v_price THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = '[ERR_INSUFFICIENT_SHARDS] Gagal, saldo Shards tidak mencukupi!';
    END IF;

    UPDATE shard_shop
    SET stock_limit = stock_limit - 1
    WHERE shop_id = p_shop_id;

    UPDATE players
    SET shards = shards - v_price
    WHERE player_id = p_pid;

    INSERT INTO player_cards (player_id, card_id, rarity)
    VALUES (p_pid, v_card_id, v_card_rarity);

    COMMIT;

    SELECT
        p_shop_id AS shop_id,
        v_card_id AS card_id,
        v_price AS shards_terpotong,
        (v_stock - 1) AS sisa_stok_toko,
        (v_player_shards - v_price) AS sisa_saldo_shards,
        'Pembelian kartu di toko berhasil!' AS status_message;
END $$

DROP PROCEDURE IF EXISTS sp_dismantle_card $$
CREATE PROCEDURE sp_dismantle_card(
    IN p_pid INT,
    IN p_card_id INT
)
BEGIN
    DECLARE v_shard_refund INT;
    DECLARE v_card_name VARCHAR(255);

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    SELECT card_name INTO v_card_name
    FROM v_player_collection
    WHERE player_id = p_pid AND card_id = p_card_id;

    IF v_card_name IS NULL THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = '[ERR_CARD_NOT_FOUND] Gagal, kartu tidak ditemukan di koleksi Anda!';
    END IF;

    SELECT shard_refund INTO v_shard_refund
    FROM v_cards
    WHERE card_id = p_card_id;

    DELETE FROM player_cards 
    WHERE player_id = p_pid AND card_id = p_card_id;

    UPDATE players 
    SET shards = shards + v_shard_refund
    WHERE player_id = p_pid;

    COMMIT;

    SELECT 
        p_pid AS player_id,
        p_card_id AS card_id,
        v_card_name AS card_name,
        v_shard_refund AS shards_diperoleh,
        'Kartu berhasil dilebur (dismantle) menjadi Shards!' AS status_message;
END $$

DROP PROCEDURE IF EXISTS sp_get_leaderboard $$
CREATE PROCEDURE sp_get_leaderboard(
    IN p_limit INT
)
BEGIN
    DECLARE v_max_rows INT;

    SET v_max_rows = IFNULL(p_limit, 10);
    IF v_max_rows <= 0 THEN
        SET v_max_rows = 10;
    END IF;

    SELECT
        RANK() OVER (ORDER BY IFNULL(SUM(vc.power), 0) DESC, p.player_id ASC) AS rank_posisi,
        p.player_id,
        p.username,
        IFNULL(SUM(vc.power), 0) AS total_power,
        COUNT(vc.card_id) AS total_kartu
    FROM v_player_profile p
    LEFT JOIN v_player_collection vc ON p.player_id = vc.player_id
    GROUP BY p.player_id, p.username
    ORDER BY total_power DESC, p.player_id ASC
    LIMIT v_max_rows;
END $$

DROP PROCEDURE IF EXISTS sp_active_shop $
CREATE PROCEDURE sp_active_shop(
    IN p_shop_id INT,
    IN p_is_active BOOLEAN
)
BEGIN
    DECLARE v_is_active BOOLEAN;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    IF p_is_active IS NULL THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = '[ERR_INVALID_STATUS] Status aktif wajib diisi (TRUE/FALSE)!';
    END IF;

    START TRANSACTION;

    SELECT is_active INTO v_is_active
    FROM v_shard_shop
    WHERE shop_id = p_shop_id
    FOR UPDATE;

    IF v_is_active IS NULL THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = '[ERR_SHOP_NOT_FOUND] Item toko tidak ditemukan!';
    END IF;

    IF v_is_active = p_is_active THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = '[ERR_NO_CHANGE] Status item toko sudah sesuai dengan nilai tersebut!';
    END IF;

    UPDATE shard_shop
    SET is_active = p_is_active
    WHERE shop_id = p_shop_id;

    COMMIT;

    SELECT
        shop_id,
        card_id,
        is_active AS active,
        'Status item toko berhasil diperbarui!' AS status_message
    FROM v_shard_shop
    WHERE shop_id = p_shop_id;
END $



DELIMITER ;

CALL sp_register_player('PlayerBaru', 'e10adc3949ba59abbe56e057f20f883e', 1000);
CALL sp_login_player('PlayerBaru', 'e10adc3949ba59abbe56e057f20f883e');
CALL sp_check_session('PASTE_TOKEN_HERE');
CALL sp_topup_gems(1, 1000);
CALL sp_get_player_balance(1);
CALL sp_get_player_profile(1);
CALL sp_get_player_inventory(1, 'ALL');
CALL sp_get_player_inventory(1, 'SSR');
CALL sp_get_card_detail(1, 17);
CALL sp_get_active_banners();
CALL sp_gacha(1, 1, FALSE);
CALL sp_gacha(1, 1, TRUE);
CALL sp_get_gacha_history(1, 10);
CALL sp_get_shop_catalog();
CALL sp_beli_di_toko(1, 3);
CALL sp_dismantle_card(1, 17);
CALL sp_hapus_kartu(1, 11);
CALL sp_get_leaderboard(10);
