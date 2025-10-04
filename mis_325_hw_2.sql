--Drops all tables, starting with child tables then parent tables
--Nathan Chen, nc28494
DROP TABLE location_features_linking;

DROP TABLE reservation_details;

DROP TABLE reservation;

DROP TABLE customer_payment;

DROP TABLE room;

DROP TABLE customer;

DROP TABLE location;

DROP TABLE features;

--Drops primary key sequences
--Nathan Chen, nc28494
DROP SEQUENCE payment_id_seq;
DROP SEQUENCE reservation_id_seq;
DROP SEQUENCE room_id_seq;
DROP SEQUENCE location_id_seq;
DROP SEQUENCE feature_id_seq;
DROP SEQUENCE customer_id_seq;

--Creates primary key sequences for auto incrementing
--Nathan Chen, nc28494
CREATE SEQUENCE payment_id_seq;
CREATE SEQUENCE reservation_id_seq;
CREATE SEQUENCE room_id_seq;
CREATE SEQUENCE location_id_seq;
CREATE SEQUENCE feature_id_seq;
CREATE SEQUENCE customer_id_seq START WITH 100001;

--Creates all tables based on HW1 ERD; parent tables first, then child tables.
--PK, FK, and all other constraints are included.
--Nathan Chen, nc28494
CREATE TABLE customer (
    customer_id         NUMBER DEFAULT customer_id_seq.NEXTVAL PRIMARY KEY,
    first_name          VARCHAR(50) NOT NULL,
    last_name           VARCHAR(50) NOT NULL,
    email               VARCHAR(100) NOT NULL UNIQUE,
    phone               CHAR(12) NOT NULL,
    address_line_1      VARCHAR(100) NOT NULL,
    address_line_2      VARCHAR(100),
    city                VARCHAR(100) NOT NULL,
    state               CHAR(2) NOT NULL,
    zip                 CHAR(5) NOT NULL,
    birthdate           DATE,
    stay_credits_earned NUMBER DEFAULT 0,
    stay_credits_used   NUMBER DEFAULT 0,
    CONSTRAINT used_less_earned CHECK ( stay_credits_used < stay_credits_earned ),
    CONSTRAINT email_length_check CHECK ( length(email) >= 7 )
);

CREATE TABLE customer_payment (
    payment_id            NUMBER DEFAULT payment_id_seq.NEXTVAL PRIMARY KEY,
    customer_id           NUMBER UNIQUE
        REFERENCES customer ( customer_id ),
    cardholder_first_name VARCHAR(50) NOT NULL,
    cardholder_mid_name   VARCHAR(50),
    cardholder_last_name  VARCHAR(50) NOT NULL,
    card_type             CHAR(4) NOT NULL,
    card_number           VARCHAR(16) NOT NULL,
    expiration_date       DATE NOT NULL,
    cc_id                 VARCHAR(4) NOT NULL,
    billing_address       VARCHAR(100) NOT NULL,
    billing_city          VARCHAR(100) NOT NULL,
    billing_state         CHAR(2) NOT NULL,
    billing_zip           CHAR(5) NOT NULL
);

CREATE TABLE location (
    location_id   NUMBER DEFAULT location_id_seq.NEXTVAL PRIMARY KEY,
    location_name VARCHAR(100) UNIQUE NOT NULL,
    address       VARCHAR(100) NOT NULL,
    city          VARCHAR(100) NOT NULL,
    state         CHAR(2) NOT NULL,
    zip           CHAR(5) NOT NULL,
    phone         CHAR(12) NOT NULL,
    url           VARCHAR(200) NOT NULL
);

CREATE TABLE features (
    feature_id   NUMBER DEFAULT feature_id_seq.NEXTVAL PRIMARY KEY,
    feature_name VARCHAR(100) UNIQUE NOT NULL
);

CREATE TABLE room (
    room_id        NUMBER DEFAULT room_id_seq.NEXTVAL PRIMARY KEY,
    location_id    NUMBER
        REFERENCES location ( location_id ),
    room_number    NUMBER NOT NULL,
    floor          NUMBER NOT NULL,
    room_type      CHAR(1) NOT NULL,
    square_footage NUMBER NOT NULL,
    max_people     NUMBER NOT NULL,
    weekday_rate   NUMBER NOT NULL,
    weekend_rate   NUMBER NOT NULL,
    CONSTRAINT location_room_unique UNIQUE ( room_id,
                                             location_id ),
    CONSTRAINT type_check
        CHECK ( room_type IN ( 'D', 'Q', 'K', 'S', 'C' ) )
);

CREATE TABLE location_features_linking (
    location_id NUMBER
        REFERENCES location ( location_id ),
    feature_id  NUMBER
        REFERENCES features ( feature_id ),
    CONSTRAINT location_features_pk PRIMARY KEY ( location_id,
                                                  feature_id )
);

CREATE TABLE reservation (
    reservation_id    NUMBER DEFAULT reservation_id_seq.NEXTVAL PRIMARY KEY,
    customer_id       NUMBER
        REFERENCES customer ( customer_id ),
    location_id       NUMBER
        REFERENCES location ( location_id ),
    confirmation_nbr  CHAR(8) NOT NULL UNIQUE,
    date_created      DATE DEFAULT sysdate,
    check_in_date     DATE NOT NULL,
    check_out_date    DATE,
    status            CHAR(1) NOT NULL,
    number_of_guests  NUMBER NOT NULL,
    reservation_total NUMBER NOT NULL,
    discount_code     VARCHAR(50),
    customer_rating   NUMBER,
    notes             VARCHAR(1000),
    CONSTRAINT status_check
        CHECK ( status IN ( 'U', 'I', 'C', 'N', 'R' ) )
);

CREATE TABLE reservation_details (
    reservation_id NUMBER
        REFERENCES reservation ( reservation_id ),
    room_id        NUMBER
        REFERENCES room ( room_id ),
    CONSTRAINT reservation_details_pk PRIMARY KEY ( reservation_id,
                                                    room_id )
);

--Create indexes for standalone FKs and for check_in_date and check_out_date
--check_in_date and check_out_date were chosen because they will frequently 
--need to be searched for in the database
--Nathan Chen, nc28494
CREATE INDEX room_location_id_ix
    ON room (location_id);
    
CREATE INDEX reservation_customer_id_ix
    ON reservation (customer_id);
    
CREATE INDEX reservation_location_id_ix
    ON reservation (location_id);
    
CREATE INDEX check_in_date_ix
    ON reservation (check_in_date);

CREATE INDEX check_out_date_ix
    ON reservation (check_out_date);
    
COMMIT;

--Insert location data for the three locations
--Nathan Chen, nc28494
INSERT INTO location
VALUES (location_id_seq.NEXTVAL, 'Sour Apple Hotel', '8887 South Congress', 'Austin', 
'TX', '78705', '832-555-9898', 'sourapple.com');

INSERT INTO location
VALUES (location_id_seq.NEXTVAL, 'East 7th Lofts', '547 E 7th Street', 'Austin', 
'TX', '78705', '469-888-9934', 'east7thlofts.com');

INSERT INTO location
VALUES (location_id_seq.NEXTVAL, 'Balcones Canyonlands', '6487 Snow Drive', 'Marble Falls', 
'TX', '65498', '214-478-0657', 'balconescanyonlands.com');

COMMIT;

--Insert room data
--Nathan Chen, nc28494
INSERT INTO room
VALUES (room_id_seq.NEXTVAL, 1, 677, 6, 'D', 600, 5, 100, 200);

INSERT INTO room
VALUES (room_id_seq.NEXTVAL, 1, 328, 3, 'S', 1000, 8, 200, 300);

INSERT INTO room
VALUES (room_id_seq.NEXTVAL, 2, 128, 1, 'Q', 700, 4, 150, 250);

INSERT INTO room
VALUES (room_id_seq.NEXTVAL, 2, 234, 2, 'C', 300, 2, 75, 100);

INSERT INTO room
VALUES (room_id_seq.NEXTVAL, 3, 912, 9, 'D', 600, 5, 100, 200);

INSERT INTO room
VALUES (room_id_seq.NEXTVAL, 3, 870, 8, 'S', 900, 6, 150, 300);

COMMIT;

--Insert customer data and attach a payment method to each customer
--Nathan Chen, nc28494
INSERT INTO customer
VALUES (customer_id_seq.NEXTVAL, 'Nathan', 'Chen', 'nc28494@my.utexas.edu', '281-355-6368',
'6789 Snyder Lane', NULL, 'Richmond', 'TX', 77469, '30-SEP-2005', 200, 10);

INSERT INTO customer
VALUES (DEFAULT, 'Robin', 'Chen', 'robin7@gmail.com', '713-098-4589',
'8989 Jolly Rd', NULL, 'Austin', 'TX', 78705, '17-MAY-2003', 40, 5);

INSERT INTO customer_payment
VALUES (1, 100001, 'Nathan', NULL, 'Chen', 'VISA', '4242424242424242', '1-DEC-2032',
123, '6789 Snyder Lane', 'Richmond', 'TX', 77469);

INSERT INTO customer_payment
VALUES (2, 100002, 'Robin', 'Austin', 'Chen', 'AMEX', '378282246310005', '1-DEC-2030',
123, '8989 Jolly Rd', 'Austin', 'TX', 78705);

COMMIT;

--Insert reservation data for each customer and link number of rooms they booked
--in the reservation_details linking table
--Nathan Chen, nc28494
INSERT INTO reservation
VALUES (reservation_id_seq.NEXTVAL, 100001, 1, 08080808, DEFAULT, '01-OCT-2025', NULL, 'U', 1, 125, NULL, NULL, NULL);

INSERT INTO reservation_details
VALUES (1, 2);

INSERT INTO reservation
VALUES (DEFAULT, 100002, 2, 87878787, DEFAULT, '02-NOV-2025', NULL, 'U', 2, 200, NULL, NULL, NULL);

INSERT INTO reservation_details
VALUES (2, 3);

INSERT INTO reservation_details
VALUES (2, 4);

COMMIT;

--Insert features data and assign them to locations through linking table
--Nathan Chen, nc28494
INSERT INTO features
VALUES (feature_id_seq.NEXTVAL, 'Pool');

INSERT INTO features
VALUES (feature_id_seq.NEXTVAL, 'Gym');

INSERT INTO features
VALUES (feature_id_seq.NEXTVAL, 'Rooftop');

INSERT INTO location_features_linking
VALUES (1, 1);

INSERT INTO location_features_linking
VALUES (1, 2);

INSERT INTO location_features_linking
VALUES (2, 1);

INSERT INTO location_features_linking
VALUES (3, 3);

COMMIT;