# Fertilizer and seed rates

The fertilizer and seed calculator (`lib/features/calculator/`) uses only the Ministry of Agriculture's (MoA) published general recommendations. A wrong amount costs farmers money, so:

- Every number in `cropGuides` (`lib/features/calculator/models/input_rates.dart`) must come from an official MoA document listed below.
- To change a number, update `input_rates.dart`, the table in `test/features/calculator/calculator_test.dart` and this file together, quoting the new source.
- The app tells farmers that these are general rates for areas without a local recommendation. A woreda soil-test recommendation, or rates given by their extension officer, take precedence. The MoA documents themselves say this.

The documents are on moa.gov.et. They are linked here through the Internet Archive, because the ministry's site is often unreachable from outside Ethiopia. The quotes are the original Amharic text.

## Sources

| Crop | Document | Date |
|---|---|---|
| Teff | የጤፍ አመራረት ፓኬጅ (Teff production package): [archive](http://web.archive.org/web/20250413100045/https://www.moa.gov.et/wp-content/uploads/2024/08/%E1%8B%A8%E1%8C%A4%E1%8D%8D-Tef-Eragrostis-tef-Zucc.-Trotter-%E1%8A%A0%E1%88%98%E1%88%AB%E1%88%A8%E1%89%B5-%E1%8D%93%E1%8A%AC%E1%8C%85.pdf). Same rates in the revised version: [archive](http://web.archive.org/web/20250414201353/https://www.moa.gov.et/wp-content/uploads/2024/12/Tef-production-package_2016-revised-final.pdf) | የካቲት 2016 ዓ.ም. (Feb 2024) |
| Maize | በዝናብ ና በመስኖ የበቆሎ ሰብል አመራረት ፓኬጅ (rain-fed and irrigated maize production package): [archive](http://web.archive.org/web/20250124123642/https://www.moa.gov.et/wp-content/uploads/2024/08/%E1%89%A0%E1%8B%9D%E1%8A%93%E1%89%A5-%E1%8A%93-%E1%89%A0%E1%88%98%E1%88%B5%E1%8A%96-%E1%8B%A8%E1%89%A0%E1%89%86%E1%88%8E-%E1%88%B0%E1%89%A5%E1%88%8D-%E1%8A%A0%E1%88%98%E1%88%AB%E1%88%A8%E1%89%B5-%E1%8D%93%E1%8A%AC%E1%8C%85.pdf) | መስከረም 2016 ዓ.ም. (Sept 2023) |
| Sorghum | የማሽላ አመራረት ማንዋል (sorghum production manual): [archive](http://web.archive.org/web/20250413094407/https://www.moa.gov.et/wp-content/uploads/2024/08/%E1%8B%A8%E1%88%9B%E1%88%BD%E1%88%8B-%E1%8A%A0%E1%88%98%E1%88%AB%E1%88%A8%E1%89%B5-%E1%88%9B%E1%8A%95%E1%8B%8B%E1%88%8D.pdf). The sorghum package of the same date gives the same rates: [archive](http://web.archive.org/web/20250413081258/https://www.moa.gov.et/wp-content/uploads/2024/12/Sorghum-Package-Final-Feb.-2016-E.C.pdf) | የካቲት 2016 ዓ.ም. (Feb 2024) |
| Faba bean, field pea, chickpea, lentil, haricot bean | የጥራጥሬ ሰብሎች አመራረት ፓኬጅ (pulse crops production package): [archive](http://web.archive.org/web/20250124133519/https://www.moa.gov.et/wp-content/uploads/2024/08/%E1%8B%A8%E1%8C%A5%E1%88%AB%E1%8C%A5%E1%88%AC-%E1%88%B0%E1%89%A5%E1%88%8E%E1%89%BD-%E1%8A%A0%E1%88%98%E1%88%AB%E1%88%A8%E1%89%B5-%E1%8D%93%E1%8A%AC%E1%8C%85.pdf) | የካቲት 2016 ዓ.ም. (Feb 2024) |
| Wheat (rain-fed) | የሰብል አመራረት ፓኬጅ (crop production package), Ministry of Agriculture and Livestock Resources: [archive](http://web.archive.org/web/20250410050720/https://www.moa.gov.et/wp-content/uploads/2024/11/201806_Crop-Production-package_Amharic-compressed-1.pdf) | ሰኔ 2010 ዓ.ም. (June 2018) |

Rain-fed wheat uses the 2018 package because MoA's 2024 wheat package covers irrigated wheat only. It is the newest national rain-fed wheat recommendation found on the ministry's site.

## Rates (per hectare)

### Teff (§5.4.2, §6.2)

| Choice in the app | Seed | NPS | Urea |
|---|---|---|---|
| Broadcast or hand row-sowing | 10–15 kg | | |
| Row planter machine | 3–5 kg | | |
| Black (koticha) or alluvial soil | | 100–150 kg | 100–150 kg |
| Red or gombore soil | | 100 kg | 50–100 kg |
| After a pulse crop, stubble left in the field | | 100 kg | 50 kg |

> በሄክታር የሚፈለገው ትክክለኛው የጤፍ ዘር መጠን ከ10-15ኪ/ግ ሲሆን … ትክክለኛ የመስመር መዝሪያ ማሽን ከተገኘ ግን … ከ10-15 ኪ/ግ የዘር መጠን ወደ 3-5 ኪግ ዝቅ ማድረግ ይቻላል፡፡

> የአፈር ልምላሜ ይዘት ምርመራ ውጤት ወይም ለአካባቢው የወጣ የቅርብ ጊዜ መረጃ ከሌለ ለኮትቻና ደለላማ የአፈር አይነት 100-150 ኪ/ግ NPS እና 100-150 ኪ/ግ ዩሪያ በሄ/ር መጠቀም ይመከራል፡፡ ለቀይ እና ገምቦሬ አፈር ዓይነት ደግሞ 100ኪ/ግ NPS እና 50-100 ኪ/ግ ዩሪያ በሄ/ር በቂ ነው፡፡

> በጥራጥሬ ሰብል ተሸፍኖ በነበረ ማሳ ላይ ለሚዘራ ጤፍ … (100ኪ/ግ NPS እና 50 ኪ.ግ. ዩሪያ በሄ/ር በቂ) … ቃርሚያውም በማሳው ውስጥ እንዲቀር ሲደረግ ነው፡፡

Timing: NPS at sowing in the furrow; urea 50% 15–18 days after emergence (after the first weeding), 50% 35–40 days after emergence.

### Maize (§4.6, table 2)

Seed: 25–30 kg, row-planted (`የሚያስፈልገው የዘር መጠን በአማክይ ከ25-30 ኪ/ግ በሄ/ር ነው`).

| Agro-ecology (table 2, "ሰንጠረዥ 2. የዩሪያና ዳፕ/ኤንፒኤስ አጠቃቀም በስነ-ምህዳር") | NPS | Urea |
|---|---|---|
| Mid-altitude with enough rain, Oromia and the southern regions (former SNNPR), wet weyna dega and kolla | 150 kg | 250 kg |
| Mid-altitude with enough rain, Amhara, wet weyna dega and kolla | 200 kg | 300 kg |
| Moisture-stressed areas (ዝናብ አጠር አካባቢዎች) | 100 kg | 150 kg |

Timing: all NPS at sowing beside the seed. Medium and late varieties (130–160 days): ⅓ of the urea 20–25 days after sowing, ⅔ at 40–45 days (very late or highland: third split at 55–60 days). Early varieties in dry areas: 50% at 20–25 days, 50% at 40–45 days. Weed before adding urea, and only add it to moist soil.

### Sorghum (§1.8.1, §1.10)

Seed: 10–12 kg, row-planted (`ማሽላ በመስመር ሲዘራ ከ10-12 ኪ/ግ በሄ/ር መጠቀም ይቻላል`). NPS 121 kg and urea 100 kg, in both moisture-stressed lowlands and weyna dega/highlands:

> ለእርጥበት አጠር ቆላማ አካባቢዎች NPS 121ኪ.ግ በዘር ወቀት እንዲሁም ዩሪያ ማዳበሪያ 100 ኪ.ግ በሄክታር … 1/2ኛውን በዘር ወቅት ቀሪውን 1/2ኛ ከሁለተኛ አረም በኋላ ከ35-40 … በወይና ደጋና ደጋማ አካባቢዎች ደግሞ በተመሳሳይ ሁኔታ NPS 121ኪ.ግ እንዲሁም ዩሪያ ማዳበሪያ 100 ኪ.ግ በሄክታር

### Pulses (pulses package §6–10)

NPS 121 kg at sowing for every pulse. For field pea, chickpea and lentil the package gives this rate for low-fertility soils (`የለምነት ይዘታቸው አነስተኛ በሆነባቸው የአፈር ዓይነቶች ላይ 121 ኪሎ ግራም ኤን.ፒ.ኤስ በሄክታር`), and the app says so. No urea by default.

| Crop | Seed | NPS | Optional urea |
|---|---|---|---|
| Faba bean | small seeds 175 kg; medium–large 200–250 kg | 121 kg; acidic soils such as Welmera and Debre Markos 181 kg (69 kg P₂O₅) | 25 kg at the first cultivation (week 4) on very poor soil if the crop looks weak |
| Field pea | 125–150 kg | 121 kg | |
| Chickpea | 120–150 kg | 121 kg | |
| Lentil | small 50–60 kg, medium 60–80 kg, large 80–120 kg | 121 kg | |
| Haricot bean | small 80–90 kg, large 100–110 kg (one seed per hole) | 121 kg | 50 kg 15–21 days after sowing on very poor soil without inoculant, if leaves yellow |

> በዘር ወቅት ኤን.ፒ.ኤስ. /NPS/ ማዳበሪያ 121 ኪ.ግ./ሄር … ለምነቱ በጣም አነስተኛ በሆነ አፈርና የሰብሉን አቋም በማየት እንደአስፈላጊነቱ በተጨማሪ 25 ኪ.ግ ዩሪያ በሄ/ር በኩትኳቶ ወቅት (ወይንም ሰብሉ በበቀለ በአራተኛው ሳምንት) … በወልመራ ደብረማርቆስ ባሉ አካባቢዎች 69 P2O5 ኪ.ግ በሄክታር (181 ኪ.ግ ኤን ፒ ኤስ በሄክታር)

### Wheat, rain-fed (2018 package, table 6)

| Soil | Seed | NPS | Urea |
|---|---|---|---|
| Black (koticha), broad beds | 100–120 kg | 100 kg | 250 kg |
| Red (light), row sowing | 100 kg | 100 kg | 200 kg |

Timing: NPS at sowing; ⅓ of the urea at sowing and ⅔ 30–35 days after sowing, after weeding. The package itself says to use a local research centre's result where one exists.

## Not included

- **Barley.** The 2018 package gives food barley NPS 100–150 kg and urea 50–100 kg, and malt barley NPS 100 kg and urea 100 kg. MoA published a newer barley manual in February 2024 ([archive](http://web.archive.org/web/20250413101332/https://www.moa.gov.et/wp-content/uploads/2024/12/barley-manual-2016-1.pdf)). Its numbers differ: it seems to give food barley NPS 120–180 kg and urea 130 kg, and malt barley NPS 180 kg and urea 80–120 kg. The PDF's Amharic text uses a font that isn't embedded, so it could not be read reliably. Add barley once someone has read the current manual.
- **Irrigated crops.** The calculator covers rain-fed production.

## Units

- **Timad** is counted as ¼ hectare, the usual extension figure. Local timad sizes vary, so the screen says so and suggests entering hectares instead. There is no official national conversion.
- Fertilizer amounts are also shown in 50 kg bags, the size fertilizer is sold in.
