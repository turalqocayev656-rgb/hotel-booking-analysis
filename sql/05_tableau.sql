-- ===== 05_tableau.sql: Tableau ucun bir duz cedvel =====
-- Neticesi data/tableau_dataset.csv kimi ixrac olunub (pgAdmin, Data Output -> Download).
-- Esas variant butun datadir; is_duplicate sutunu Tableau-da "Data varianti" parametri ile filtr ucundur.

SELECT b.booking_id,
       b.hotel,
       b.is_canceled,
       b.reservation_status,
       b.arrival_date,
       b.lead_time,
       CASE
         WHEN b.lead_time <= 7   THEN '1) 0-7 gun'
         WHEN b.lead_time <= 30  THEN '2) 8-30 gun'
         WHEN b.lead_time <= 90  THEN '3) 31-90 gun'
         WHEN b.lead_time <= 180 THEN '4) 91-180 gun'
         WHEN b.lead_time <= 365 THEN '5) 181-365 gun'
         ELSE '6) 365+ gun'
       END AS lead_qrupu,
       b.stays_in_weekend_nights + b.stays_in_week_nights AS geceler,
       b.adr,
       b.adr * (b.stays_in_weekend_nights + b.stays_in_week_nights) AS gelir,
       CASE WHEN b.is_canceled = 1 AND b.deposit_type <> 'Non Refund'
            THEN b.adr * (b.stays_in_weekend_nights + b.stays_in_week_nights)
            ELSE 0 END AS potensial_itki,
       b.deposit_type,
       c.market_segment,
       c.distribution_channel,
       g.country,
       g.is_repeated_guest,
       b.total_of_special_requests,
       b.is_duplicate
FROM bookings b
JOIN channels c ON b.channel_id = c.channel_id
JOIN guests   g ON b.guest_id   = g.guest_id
ORDER BY b.booking_id;
