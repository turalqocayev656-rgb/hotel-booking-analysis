-- ===== 03_analysis.sql: 1-ci hefte, kesfiyyat sorgulari =====
-- 1. Her otelde legv faizi
SELECT hotel,
       COUNT(*) AS rezervasiya,
       ROUND(AVG(is_canceled) * 100, 1) AS legv_faizi
FROM bookings
GROUP BY hotel;

-- 2. Hansi bazar seqmenti daha cox legv edir ve orta qiymet nedir? (JOIN)
SELECT c.market_segment,
       COUNT(*) AS rezervasiya,
       ROUND(AVG(b.is_canceled) * 100, 1) AS legv_faizi,
       ROUND(AVG(b.adr), 2) AS orta_qiymet
FROM bookings b
JOIN channels c ON b.channel_id = c.channel_id
GROUP BY c.market_segment
ORDER BY legv_faizi DESC;


-- 3. En cox rezervasiya gelen 10 olke ve onlarin legv faizi (JOIN)
SELECT g.country,
       COUNT(*) AS rezervasiya,
       ROUND(AVG(b.is_canceled) * 100, 1) AS legv_faizi
FROM bookings b
JOIN guests g ON b.guest_id = g.guest_id
GROUP BY g.country
ORDER BY rezervasiya DESC
LIMIT 10;

-- 4. Ayliq rezervasiya sayi ve legv faizi
SELECT DATE_TRUNC('month', arrival_date)::date AS ay,
       COUNT(*) AS rezervasiya,
       ROUND(AVG(is_canceled) * 100, 1) AS legv_faizi
FROM bookings
GROUP BY ay
ORDER BY ay;

-- 5. Legv faizi evvelki aya gore nece deyisib? (CTE + LAG)
WITH ayliq AS (
  SELECT DATE_TRUNC('month', arrival_date)::date AS ay,
         ROUND(AVG(is_canceled) * 100, 1) AS legv_faizi
  FROM bookings
  GROUP BY ay
)
SELECT ay,
       legv_faizi,
       LAG(legv_faizi) OVER (ORDER BY ay) AS evvelki_ay,
       legv_faizi - LAG(legv_faizi) OVER (ORDER BY ay) AS ferq
FROM ayliq
ORDER BY ay;


-- 6. Her otel ucun orta qiymeti en yuksek 3 ay (CTE + RANK)
WITH ay_qiymet AS (
  SELECT hotel,
         EXTRACT(MONTH FROM arrival_date) AS ay,
         ROUND(AVG(adr), 2) AS orta_qiymet
  FROM bookings
  WHERE is_canceled = 0
  GROUP BY hotel, ay
),
siralama AS (
  SELECT *, RANK() OVER (PARTITION BY hotel ORDER BY orta_qiymet DESC) AS yer
  FROM ay_qiymet
)
SELECT * FROM siralama
WHERE yer <= 3
ORDER BY hotel, yer;



-- 7. Rezervasiya ne qeder evvel edilibse, legv ehtimali o qeder yuksekdir? (CTE + CASE)
WITH qruplar AS (
  SELECT is_canceled,
         CASE
           WHEN lead_time <= 7   THEN '1) 0-7 gun'
           WHEN lead_time <= 30  THEN '2) 8-30 gun'
           WHEN lead_time <= 90  THEN '3) 31-90 gun'
           WHEN lead_time <= 180 THEN '4) 91-180 gun'
           WHEN lead_time <= 365 THEN '5) 181-365 gun'
           ELSE '6) 365+ gun'
         END AS lead_qrupu
  FROM bookings
)
SELECT lead_qrupu,
       COUNT(*) AS rezervasiya,
       ROUND(AVG(is_canceled) * 100, 1) AS legv_faizi
FROM qruplar
GROUP BY lead_qrupu
ORDER BY lead_qrupu;

-- 8. Legvlerden itirilen gelir rubler uzre (CTE)
--    Ilkin baxis: butun iller ve Non Refund daxil. Deqiq metrika (2016, Non Refund cixilib) 04_metrics.sql M3-dedir.
WITH itki AS (
  SELECT DATE_TRUNC('quarter', arrival_date)::date AS rub,
         adr * (stays_in_weekend_nights + stays_in_week_nights) AS gelir
  FROM bookings
  WHERE is_canceled = 1
)
SELECT rub,
       ROUND(SUM(gelir)) AS itirilen_gelir_euro
FROM itki
GROUP BY rub
ORDER BY rub;


-- 9. Tekrar gelen qonaqlar yenilerden az legv edirmi? (JOIN + CASE)
SELECT CASE WHEN g.is_repeated_guest = 1 THEN 'tekrar qonaq' ELSE 'yeni qonaq' END AS qonaq_tipi,
       COUNT(*) AS rezervasiya,
       ROUND(AVG(b.is_canceled) * 100, 1) AS legv_faizi
FROM bookings b
JOIN guests g ON b.guest_id = g.guest_id
GROUP BY qonaq_tipi;



-- 10. Her otelin ayliq gelirinin kumulyativ cemi (CTE + SUM OVER)
WITH ayliq_gelir AS (
  SELECT hotel,
         DATE_TRUNC('month', arrival_date)::date AS ay,
         SUM(adr * (stays_in_weekend_nights + stays_in_week_nights)) AS gelir
  FROM bookings
  WHERE is_canceled = 0
  GROUP BY hotel, ay
)
SELECT hotel,
       ay,
       ROUND(gelir) AS ayliq_gelir,
       ROUND(SUM(gelir) OVER (PARTITION BY hotel ORDER BY ay)) AS kumulyativ_gelir
FROM ayliq_gelir
ORDER BY hotel, ay;

-- 11. Tekrarlarla ve tekrarsiz: legv faizi nece deyisir? (muellimin istediyi)
SELECT
  hotel,
  COUNT(*) AS hamisi,
  COUNT(*) FILTER (WHERE is_duplicate = 0) AS tekrarsiz,
  ROUND(AVG(is_canceled) * 100, 1) AS legv_hamisi,
  ROUND(AVG(is_canceled) FILTER (WHERE is_duplicate = 0) * 100, 1) AS legv_tekrarsiz
FROM bookings
GROUP BY hotel

UNION ALL

SELECT
  'CEMI',
  COUNT(*),
  COUNT(*) FILTER (WHERE is_duplicate = 0),
  ROUND(AVG(is_canceled) * 100, 1),
  ROUND(AVG(is_canceled) FILTER (WHERE is_duplicate = 0) * 100, 1)
FROM bookings;
