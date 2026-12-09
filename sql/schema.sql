-- =====================================================================
-- PC방 통합 관리 시스템 - DB 스키마 및 초기 데이터
-- 실행: mysql -u root -p < sql/schema.sql
-- 주의: yuls DB의 기존 테이블을 삭제하고 새로 만듭니다.
-- =====================================================================

CREATE DATABASE IF NOT EXISTS yuls
    DEFAULT CHARACTER SET utf8mb4
    DEFAULT COLLATE utf8mb4_general_ci;
USE yuls;

DROP TABLE IF EXISTS orders;
DROP TABLE IF EXISTS log;
DROP TABLE IF EXISTS seat;
DROP TABLE IF EXISTS food;
DROP TABLE IF EXISTS time_menu;
DROP TABLE IF EXISTS member;

-- ---------------------------------------------------------------------
-- 회원
--   mem_pass  : BCrypt 해시 (60자)
--   mem_time  : 잔여 시간 (분 단위)
--   mem_admin : 0 = 사용자, 1 = 관리자
-- ---------------------------------------------------------------------
CREATE TABLE member (
    mem_idx    INT          NOT NULL AUTO_INCREMENT,
    mem_id     VARCHAR(50)  NOT NULL,
    mem_pass   VARCHAR(100) NOT NULL,
    mem_name   VARCHAR(50)  NOT NULL,
    mem_age    INT          NOT NULL DEFAULT 0,
    mem_time   INT          NOT NULL DEFAULT 0,
    mem_money  INT          NOT NULL DEFAULT 0,
    mem_admin  TINYINT      NOT NULL DEFAULT 0,
    PRIMARY KEY (mem_idx),
    UNIQUE KEY uk_member_id (mem_id)
);

-- ---------------------------------------------------------------------
-- 좌석 (5 x 10 = 50석)
--   status : 0 = 빈좌석, 1 = 사용중, 2 = 수리중
--   mem_name, mem_age : 관리자 좌석 현황 표시용 (착석 시 member 에서 복사)
-- ---------------------------------------------------------------------
CREATE TABLE seat (
    seat_idx  INT         NOT NULL,
    mem_idx   INT         NULL,
    mem_name  VARCHAR(50) NULL,
    mem_age   INT         NULL,
    status    TINYINT     NOT NULL DEFAULT 0,
    PRIMARY KEY (seat_idx),
    CONSTRAINT fk_seat_member FOREIGN KEY (mem_idx)
        REFERENCES member (mem_idx) ON DELETE SET NULL
);

-- ---------------------------------------------------------------------
-- 음식 메뉴
-- ---------------------------------------------------------------------
CREATE TABLE food (
    food_idx    INT         NOT NULL AUTO_INCREMENT,
    food_name   VARCHAR(50) NOT NULL,
    food_price  INT         NOT NULL,
    food_stock  INT         NOT NULL DEFAULT 0,
    PRIMARY KEY (food_idx)
);

-- ---------------------------------------------------------------------
-- 음식 주문
--   회원 삭제 시 주문 기록은 남기고 mem_idx 만 NULL 처리
-- ---------------------------------------------------------------------
CREATE TABLE orders (
    od_idx    INT      NOT NULL AUTO_INCREMENT,
    mem_idx   INT      NULL,
    seat_idx  INT      NOT NULL,
    food_idx  INT      NOT NULL,
    od_qty    INT      NOT NULL,
    od_date   DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (od_idx),
    CONSTRAINT fk_orders_member FOREIGN KEY (mem_idx)
        REFERENCES member (mem_idx) ON DELETE SET NULL,
    CONSTRAINT fk_orders_seat FOREIGN KEY (seat_idx)
        REFERENCES seat (seat_idx),
    CONSTRAINT fk_orders_food FOREIGN KEY (food_idx)
        REFERENCES food (food_idx) ON DELETE CASCADE
);

-- ---------------------------------------------------------------------
-- 시간 요금제
--   hour : 충전 시간(시간 단위), price : 가격(원)
-- ---------------------------------------------------------------------
CREATE TABLE time_menu (
    hour   INT NOT NULL,
    price  INT NOT NULL,
    PRIMARY KEY (hour)
);

-- ---------------------------------------------------------------------
-- 결제 로그 (매출 집계 기준)
--   log_type : 1 = PC 요금(시간 충전), 2 = 음식 주문
--   회원 삭제 시 매출 통계를 위해 기록은 남기고 mem_idx 만 NULL 처리
-- ---------------------------------------------------------------------
CREATE TABLE log (
    log_idx     INT      NOT NULL AUTO_INCREMENT,
    log_type    TINYINT  NOT NULL,
    mem_idx     INT      NULL,
    log_amount  INT      NOT NULL,
    log_date    DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (log_idx),
    KEY idx_log_date (log_date),
    CONSTRAINT fk_log_member FOREIGN KEY (mem_idx)
        REFERENCES member (mem_idx) ON DELETE SET NULL
);

-- =====================================================================
-- 초기 데이터
-- =====================================================================

-- 테스트 계정 (비밀번호는 BCrypt 해시로 저장)
--   admin / admin1234  : 관리자
--   user1 / user1234   : 일반 회원 (성인, 2시간 / 10,000원 보유)
--   user2 / user1234   : 일반 회원 (미성년자, 좌석 색상 구분 확인용)
INSERT INTO member (mem_id, mem_pass, mem_name, mem_age, mem_time, mem_money, mem_admin) VALUES
('admin', '$2a$10$qQJuFq5at6Gf11jTJK9KeujocHpwPgb6UZ0.Aw8b2Ne4r2GNgvU/2', '사장님', 40,   0,     0, 1),
('user1', '$2a$10$0zvEj5jbjgCq.vPSjDRoUeT9PXm.40YtBIkfH0lgk1DaQi6japlKK', '김철수', 25, 120, 10000, 0),
('user2', '$2a$10$0zvEj5jbjgCq.vPSjDRoUeT9PXm.40YtBIkfH0lgk1DaQi6japlKK', '이영희', 17,  60,  5000, 0);

-- 좌석 1 ~ 50번 (모두 빈좌석)
INSERT INTO seat (seat_idx, status)
WITH RECURSIVE n AS (
    SELECT 1 AS i
    UNION ALL
    SELECT i + 1 FROM n WHERE i < 50
)
SELECT i, 0 FROM n;

-- 시간 요금제
INSERT INTO time_menu (hour, price) VALUES
(1, 1000),
(2, 2000),
(3, 3000),
(5, 5000),
(10, 10000);

-- 음식 메뉴
INSERT INTO food (food_name, food_price, food_stock) VALUES
('라면',         3500, 30),
('치즈라면',     4000, 30),
('김치볶음밥',   5500, 20),
('떡볶이',       4500, 20),
('핫도그',       2500, 25),
('콜라',         1500, 50),
('사이다',       1500, 50),
('아이스아메리카노', 2000, 40);
