-- ===== 02_clean.sql =====
-- kohne cedvelleri sil (raw_bookings-e toxunmuruq)
DROP TABLE IF EXISTS bookings, guests, channels, clean_bookings;

-- 1. temizlenmis cedvel: tekrarlar silinmir, isarelenir
CREATE TABLE clean_bookings AS
WITH t AS (
  SELECT
    hotel,
    is_canceled::int,
    lead_time::int,
    make_date(arrival_date_year::int,
              EXTRACT(MONTH FROM to_date(arrival_date_month, 'FMMonth'))::int,
              arrival_date_day_of_month::int) AS arrival_date,
    stays_in_weekend_nights::int,
    stays_in_week_nights::int,
    adults::int,
    COALESCE(NULLIF(children, '')::numeric::int, 0) AS children,
    babies::int,
    CASE WHEN meal = 'Undefined' THEN 'SC' ELSE meal END AS meal,
    COALESCE(NULLIF(country, ''), 'Unknown') AS country,
    market_segment,
    distribution_channel,
    is_repeated_guest::int,
    previous_cancellations::int,
    previous_bookings_not_canceled::int,
    reserved_room_type,
    assigned_room_type,
    booking_changes::int,
    deposit_type,
    COALESCE(NULLIF(agent, '')::numeric::int::text, 'yoxdur') AS agent,
    COALESCE(NULLIF(company, '')::numeric::int::text, 'yoxdur') AS company,
    days_in_waiting_list::int,
    customer_type,
    adr::numeric(10,2),
    required_car_parking_spaces::int,
    total_of_special_requests::int,
    reservation_status,
    reservation_status_date::date
  FROM raw_bookings
  -- aciq sehvler silinir: menfi qiymet, 5400 euro, 0 qonaq
  WHERE adr::numeric BETWEEN 0 AND 1000
    AND adults::int + COALESCE(NULLIF(children, '')::numeric::int, 0) + babies::int > 0
)
SELECT
  ROW_NUMBER() OVER () AS booking_id,
  t.*,
  CASE WHEN ROW_NUMBER() OVER (PARTITION BY t::text) > 1 THEN 1 ELSE 0 END AS is_duplicate
FROM t;
ALTER TABLE clean_bookings ADD PRIMARY KEY (booking_id);

-- 2. satis kanallari
CREATE TABLE channels AS
SELECT
  ROW_NUMBER() OVER (ORDER BY market_segment, distribution_channel, agent, company) AS channel_id,
  market_segment, distribution_channel, agent, company
FROM (
  SELECT DISTINCT market_segment, distribution_channel, agent, company
  FROM clean_bookings
) t;
ALTER TABLE channels ADD PRIMARY KEY (channel_id);

-- 3. qonaqlar
CREATE TABLE guests AS
SELECT
  booking_id AS guest_id,
  country, adults, children, babies, customer_type,
  is_repeated_guest, previous_cancellations, previous_bookings_not_canceled
FROM clean_bookings;
ALTER TABLE guests ADD PRIMARY KEY (guest_id);

-- 4. rezervasiyalar
CREATE TABLE bookings AS
SELECT
  b.booking_id,
  b.booking_id AS guest_id,
  c.channel_id,
  b.hotel, b.is_canceled, b.reservation_status, b.reservation_status_date,
  b.arrival_date, b.lead_time, b.stays_in_weekend_nights, b.stays_in_week_nights,
  b.reserved_room_type, b.assigned_room_type, b.meal, b.deposit_type, b.adr,
  b.booking_changes, b.days_in_waiting_list,
  b.required_car_parking_spaces, b.total_of_special_requests,
  b.is_duplicate
FROM clean_bookings b
JOIN channels c
  ON  b.market_segment       = c.market_segment
  AND b.distribution_channel = c.distribution_channel
  AND b.agent                = c.agent
  AND b.company              = c.company;
ALTER TABLE bookings ADD PRIMARY KEY (booking_id);
ALTER TABLE bookings ADD FOREIGN KEY (guest_id)   REFERENCES guests(guest_id);
ALTER TABLE bookings ADD FOREIGN KEY (channel_id) REFERENCES channels(channel_id);

-- yoxlama
SELECT
  (SELECT COUNT(*) FROM bookings)          AS bookings_sayi,
  (SELECT COUNT(*) FROM guests)            AS guests_sayi,
  (SELECT COUNT(*) FROM channels)          AS channels_sayi,
  (SELECT SUM(is_duplicate) FROM bookings) AS tekrar_sayi;