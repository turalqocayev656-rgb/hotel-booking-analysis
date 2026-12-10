# Hotel Booking: ləğvlər niyə olur və otelə nəyə başa gəlir?

**Müəllif:** Tural · **Sektor:** otel rezervasiyalarının ləğvi · **Müddət:** 1 aylıq layihə (4 həftə)

## Biznes sualı

Portuqaliyadakı iki otel (City Hotel və Resort Hotel) rezervasiyaların böyük hissəsini ləğv nəticəsində itirir. Layihədə dörd suala cavab axtarılır:

1. Rezervasiyaların neçə faizi ləğv olunur və hansı rezervasiyalar daha risklidir?
2. Orta gecəlik qiymət nə qədərdir və mövsümə görə necə dəyişir?
3. Ləğvlər otelə nə qədər potensial gəlir itkisinə səbəb olur?
4. Depozit və ya overbooking siyasəti ilə itkini necə azaltmaq olar?

## Data

- **Mənbə:** Kaggle, [Hotel Booking](https://www.kaggle.com/datasets/mojtaba142/hotel-booking) (`hotel_booking.csv`)
- 119 390 sətir, 36 sütun; gəliş tarixləri 2015-ci ilin iyulundan 2017-ci ilin avqustuna qədərdir.
- Xam CSV bu repoya yüklənməyib: içində süni yaradılmış şəxsi sütunlar var (ad, e-poçt, telefon, kart nömrəsi). Faylı Kaggle-dan yükləmək olar.

## Əsas nəticələr

Əsas rəqəmlər bütün data ilə (119 208 rezervasiya) verilir. Təkrarsız variant (87 228) yoxlama kimi göstərilir.

| Metrika | City Hotel | Resort Hotel | Cəmi |
|---|---|---|---|
| Ləğv faizi | 41,8% | 27,8% | **37,1%** (təkrarsız: 27,5%) |
| Orta gecəlik qiymət, gələn qonaqlar | 106,04 € | 90,83 € | **100,17 €** |
| Potensial itki, 2016 (Non Refund çıxılıb) | 3,54 mln € | 2,03 mln € | **5,57 mln €** |

- **Lead time ləğvlə ən güclü əlaqəsi olan göstəricidir.** 0–7 gün əvvəl edilən rezervasiyaların 9,6%-i, bir ildən çox əvvəl edilənlərin 67,7%-i ləğv olunur. Mann-Whitney testinə görə fərq əhəmiyyətlidir (p < 0,001, r = 0,38).
- **Seqment:** qrup rezervasiyaları ən çox ləğv olunur (City 68,9%, Resort 42,4%). Onlayn agentliklərdə bu göstərici 35–38%, birbaşa gələn qonaqlarda 13–17%-dir.
- **Depozit paradoksu:** Non Refund rezervasiyaların 99,4%-i ləğv olunur. 14 586 belə sətirdən yalnız 1 037-si unikaldır, onların da 95%-i Portuqaliyadan, 64%-i qrup seqmentindən gəlir. Bunlar turoperatorların blok rezervasiyalarıdır, ona görə depoziti ləğvin səbəbi saymaq olmaz.
- **Pul:** 2016-da potensial itki rübdə orta hesabla 1,4 mln €-dur. Ən böyük itki III rübdədir (2,36 mln €). İyul–avqust 1,77 mln € itki verir. Potensial itkinin 79%-i onlayn agentliklərin rezervasiyalarından gəlir.

## Təkliflər

1. **90 gündən tez edilən rezervasiyalar üçün qismən depozit.** 2016-dakı potensial itkinin 48,6%-i (2,7 mln €) bu rezervasiyalardan gəlir. Onların ləğvi 20% azalsa, ildə təxminən 540 min € qənaət olar.
2. **Qonaqları birbaşa kanala yönəltmək.** Otelin saytında bonus vermək və rezervasiyadan sonra qonaqdan istəklərini soruşmaq olar. Xüsusi istək yazan qonaqlar 2 dəfədən çox az ləğv edir (21,8% və 47,8%).
3. **Seqment və mövsümə görə ehtiyatlı overbooking.** Overbooking yay aylarında, ən riskli seqmentlərdə (City qrupları, onlayn agentliklər) kiçik faizlə başlamalı və nəticələri izlənilməlidir.

## Metodologiya

| Həftə | İş | Fayllar |
|---|---|---|
| 1 | Datanın yoxlanması, PostgreSQL-ə yükləmə, təmizləmə, ER diaqram, SQL analiz | `excel/`, `sql/01–03` |
| 2 | EDA: paylanmalar, Spearman korrelyasiyası, 3 fərziyyə testi (Chi-kvadrat, Mann-Whitney U) | `notebooks/week2_eda.ipynb` |
| 3 | Biznes metrikləri (M1–M5), SQL və Python nəticələrinin müqayisəsi | `sql/04_metrics.sql`, `notebooks/week3_metrics.ipynb` |
| 4 | Tableau dashboard və təqdimat | `sql/05_tableau.sql`, `tableau/`, `slides/` |

**Təmizləmə qərarları**

- 182 açıq səhv silindi: mənfi qiymət, 5 400 €-luq qiymət və qonaq sayı 0 olan sətirlər.
- 31 980 eyni görünən sətir silinmədi, `is_duplicate = 1` kimi işarələndi. Datada rezervasiya ID-si yoxdur və bu sətirlərin çoxu eyni qrupun ayrı-ayrı rezervasiyalarıdır.
- Boş `agent` və `company` dəyərləri "yoxdur" ilə əvəz olundu.
- No-Show statusu ləğv sayıldı.
- `reservation_status`, `required_car_parking_spaces`, `assigned_room_type` səbəb kimi istifadə olunmadı. Bu sütunlar qonaq gələndən sonra doldurulur, yəni data sızması yaradır.
- Data 3 cədvələ bölündü: `bookings`, `guests`, `channels`. Əlaqələr foreign key ilə qurulub.

**"Potensial itki"** = qiymət × gecə sayı. Yalnız ləğv olunan və Non Refund olmayan rezervasiyalar götürülür. Hesablama yalnız 2016 üçün aparılıb, çünki datada tam olan yeganə il budur. Ləğv olunan otağın bir hissəsi sonradan başqa qonağa satıla bildiyi üçün bu rəqəm yuxarı hədd kimi oxunmalıdır.

## Repo strukturu

```
excel/      hotel_booking_week1.xlsx   1-ci həftə: data problemləri, sütunların izahı
sql/        01_load.sql                xam datanın yüklənməsi
            02_clean.sql               təmizləmə və 3 cədvəl (bookings, guests, channels)
            03_analysis.sql            11 analiz sorğusu (JOIN, CTE, LAG, RANK, SUM OVER, FILTER)
            04_metrics.sql             biznes metrikləri M1–M5 və yoxlama sorğuları
            05_tableau.sql             Tableau üçün düz cədvəl
notebooks/  week2_eda.ipynb            EDA, korrelyasiya, fərziyyə testləri
            week3_metrics.ipynb        metriklər, SQL ilə müqayisə, təkliflər
data/       tableau_dataset.csv        05_tableau.sql-in nəticəsi (şəxsi məlumat yoxdur)
tableau/    hotel_booking_dashboard.twbx
slides/     təqdimat (PDF)
```

## Necə işə salmaq olar

1. PostgreSQL-də `hotelbooking` adlı baza yaradın.
2. `sql/01_load.sql` → CSV-ni import edin → `sql/02_clean.sql` faylını işə salın. Yoxlama nəticəsi belə olmalıdır: 119 208 | 119 208 | 1 126 | 31 980.
3. Notebook-larda `pandas`, `sqlalchemy`, `psycopg2`, `scipy`, `matplotlib` lazımdır. Parol `getpass` ilə soruşulur, kodda saxlanmır.
4. Dashboard-u açmaq üçün `tableau/hotel_booking_dashboard.twbx` faylını Tableau Desktop və ya Tableau Reader ilə açın.

## Tableau dashboard

Dashboard-da KPI-lar yuxarıdadır: ləğv faizi, orta qiymət, potensial itki və rezervasiya sayı. Altında lead time, seqment, depozit və aylar üzrə potensial itki qrafikləri yerləşir. Otel, seqment və tarix filtrləri, həmçinin "Data varianti" parametri var. Parametr "butun data" və "tekrarsiz" variantları arasında keçid edir.

Tableau Desktop-un pulsuz lisenziyasında "Save to Tableau Public" funksiyası aktiv deyildi. Ona görə dashboard paketlənmiş `.twbx` faylı kimi yüklənib.

## Məhdudiyyətlər

- Datada rezervasiya ID-si yoxdur, ona görə təkrarları dəqiq ayırmaq mümkün deyil.
- Otaq sayı yoxdur, ona görə overbooking üçün dəqiq hədd hesablanmır.
- 2015 və 2017 natamam illərdir.
- Data yalnız Portuqaliyadakı 2 otelə və 2015–2017-ci illərə aiddir.
