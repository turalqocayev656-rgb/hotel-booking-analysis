-- ===== 01_load.sql: xam datani PostgreSQL-e yuklemek =====
-- Menbe: Kaggle, Hotel Booking (mojtaba142/hotel-booking), hotel_booking.csv
-- Butun sutunlar evvelce TEXT kimi yuklenir, tipler 02_clean.sql-de cevrilir.

DROP TABLE IF EXISTS raw_bookings;

CREATE TABLE raw_bookings (
  hotel TEXT,
  is_canceled TEXT,
  lead_time TEXT,
  arrival_date_year TEXT,
  arrival_date_month TEXT,
  arrival_date_week_number TEXT,
  arrival_date_day_of_month TEXT,
  stays_in_weekend_nights TEXT,
  stays_in_week_nights TEXT,
  adults TEXT,
  children TEXT,
  babies TEXT,
  meal TEXT,
  country TEXT,
  market_segment TEXT,
  distribution_channel TEXT,
  is_repeated_guest TEXT,
  previous_cancellations TEXT,
  previous_bookings_not_canceled TEXT,
  reserved_room_type TEXT,
  assigned_room_type TEXT,
  booking_changes TEXT,
  deposit_type TEXT,
  agent TEXT,
  company TEXT,
  days_in_waiting_list TEXT,
  customer_type TEXT,
  adr TEXT,
  required_car_parking_spaces TEXT,
  total_of_special_requests TEXT,
  reservation_status TEXT,
  reservation_status_date TEXT,
  name TEXT,
  email TEXT,
  "phone-number" TEXT,
  credit_card TEXT
);

-- CSV pgAdmin-de Import/Export ile yuklendi (Header: Yes, Delimiter: ,).
-- psql ile eyni emeliyyat:
-- \copy raw_bookings FROM 'hotel_booking.csv' WITH (FORMAT csv, HEADER true);

-- yoxlama: 119 390 setir olmalidir
SELECT COUNT(*) FROM raw_bookings;
