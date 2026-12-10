-- ===== 04_metrics.sql: 3-cu hefte, biznes metrikleri =====
-- Esas variant: butun data (muellimle razilasdirilib).
-- "tekrarsiz" sutunlari yalniz yoxlama ucundur.

-- M1. Legv faizi = legv olunan / butun rezervasiyalar * 100
SELECT COALESCE(hotel, 'CEMI') AS hotel,
       COUNT(*) AS rezervasiya,
       ROUND(AVG(is_canceled) * 100, 1) AS legv_faizi,
       ROUND(AVG(is_canceled) FILTER (WHERE is_duplicate = 0) * 100, 1) AS yoxlama_tekrarsiz
FROM bookings
GROUP BY ROLLUP(hotel);

-- M2. Orta gecelik qiymet (ADR) = gelen qonaqlarin adr ortasi
SELECT COALESCE(hotel, 'CEMI') AS hotel,
       ROUND(AVG(adr) FILTER (WHERE is_canceled = 0), 2) AS orta_qiymet,
       ROUND(AVG(adr) FILTER (WHERE is_canceled = 0 AND is_duplicate = 0), 2) AS yoxlama_tekrarsiz
FROM bookings
GROUP BY ROLLUP(hotel);

-- M3. Potensial itki, 2016 (yegane tam il)
--     itki = adr * gece sayi; Non Refund cixilir, cunki o pul otele qalir
WITH itki AS (
  SELECT hotel,
         EXTRACT(QUARTER FROM arrival_date)::int AS rub,
         adr * (stays_in_weekend_nights + stays_in_week_nights) AS gelir
  FROM bookings
  WHERE is_canceled = 1
    AND deposit_type <> 'Non Refund'
    AND EXTRACT(YEAR FROM arrival_date) = 2016
)
SELECT COALESCE(rub::text, 'CEMI') AS rub,
       ROUND(SUM(gelir) FILTER (WHERE hotel = 'City Hotel'))   AS city_hotel,
       ROUND(SUM(gelir) FILTER (WHERE hotel = 'Resort Hotel')) AS resort_hotel,
       ROUND(SUM(gelir)) AS cemi
FROM itki
GROUP BY ROLLUP(rub)
ORDER BY rub;

-- M3b. Non Refund legvlerinde otelde qalan pul (2016)
SELECT ROUND(SUM(adr * (stays_in_weekend_nights + stays_in_week_nights))) AS otelde_qalan
FROM bookings
WHERE is_canceled = 1
  AND deposit_type = 'Non Refund'
  AND EXTRACT(YEAR FROM arrival_date) = 2016;

-- M4. Movsumilik: her ay ucun legv faizi ve orta qiymet
SELECT hotel,
       EXTRACT(MONTH FROM arrival_date)::int AS ay,
       COUNT(*) AS rezervasiya,
       ROUND(AVG(is_canceled) * 100, 1) AS legv_faizi,
       ROUND(AVG(adr) FILTER (WHERE is_canceled = 0), 1) AS orta_qiymet
FROM bookings
GROUP BY hotel, ay
ORDER BY hotel, ay;

-- M5. Overbooking ucun: seqment uzre gozlenilen legv faizi
SELECT b.hotel,
       c.market_segment,
       COUNT(*) AS rezervasiya,
       ROUND(AVG(b.is_canceled) * 100, 1) AS gozlenilen_legv
FROM bookings b
JOIN channels c ON b.channel_id = c.channel_id
GROUP BY b.hotel, c.market_segment
HAVING COUNT(*) > 200
ORDER BY b.hotel, gozlenilen_legv DESC;

-- YOXLAMA 1: tekrar sayilan setirler hansi seqmentden gelir?
SELECT c.market_segment,
       ROUND(100.0 * COUNT(*) FILTER (WHERE b.is_duplicate = 1)
             / SUM(COUNT(*) FILTER (WHERE b.is_duplicate = 1)) OVER (), 1) AS tekrar_payi,
       ROUND(100.0 * COUNT(*) FILTER (WHERE b.is_duplicate = 0)
             / SUM(COUNT(*) FILTER (WHERE b.is_duplicate = 0)) OVER (), 1) AS unikal_payi
FROM bookings b
JOIN channels c ON b.channel_id = c.channel_id
GROUP BY c.market_segment
ORDER BY tekrar_payi DESC;

-- YOXLAMA 2: tekrar sayilan setirler hansi depozit novunden gelir?
SELECT deposit_type,
       ROUND(100.0 * COUNT(*) FILTER (WHERE is_duplicate = 1)
             / SUM(COUNT(*) FILTER (WHERE is_duplicate = 1)) OVER (), 1) AS tekrar_payi,
       ROUND(100.0 * COUNT(*) FILTER (WHERE is_duplicate = 0)
             / SUM(COUNT(*) FILTER (WHERE is_duplicate = 0)) OVER (), 1) AS unikal_payi
FROM bookings
GROUP BY deposit_type
ORDER BY tekrar_payi DESC;