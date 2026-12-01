# Research: Vietnamese food data, calories and Cal Scanner UX

Research date: 2026-11-30
Target branch: `viet-hoa`

This is a research and implementation decision record. It is not a claim that the datasets have already been imported or that a production model has been trained.

## Project policy: free and non-commercial

Cal Scanner VN is intended to be free of charge and non-commercial. The project does not plan to monetize downloads, features or AI access, show ads, or offer in-app purchases. This does not waive dataset, image, model or software licenses. Non-commercial datasets may be considered only after reviewing whether their terms permit the intended training, adaptation and distribution of derived model artifacts. CC BY-NC-SA and other ShareAlike terms need a separate compatibility review. Keep per-image provenance and attribution; exclude material with unclear or incompatible rights from public releases.

## 1. Vietnamese food image datasets

| Source | Reported size / coverage | License / caveat | Recommended use |
|---|---:|---|---|
| [HoagMin Vietnamese Street Food](https://huggingface.co/datasets/HoagMin/Vietnamese_StreetFood_Dataset) | ~3,500 real-world images, 14 dishes, train/validation/test | CC BY 4.0, attribution required | Best first dataset for a permissively licensed Vietnamese baseline |
| [FoodLensVN](https://huggingface.co/datasets/Tamir39/foodlensvn) | 5,572 image-question-answer rows, 20 dishes, 299 source images plus augmentations | CC BY-SA 4.0; image source licenses are recorded per row and should be checked before redistribution | Vietnamese-language VQA / dish-name and attribute experiments; not a large independent image-classification corpus |
| [Vietnamese Food Images](https://huggingface.co/datasets/ThanThoai9x/vietnamese-food-images) | 34,104 images, 1,989 places, 33 labels | CC BY-NC 4.0; Google Maps review images remain owned by their authors and Google Maps terms apply | Research/benchmark only; do not train a public commercial model or redistribute images without permissions |
| [VN Food Combined 2026](https://huggingface.co/datasets/jeandeanny/vn-food-combined-2026) | 40,432 images, 103 classes, deduplicated split | CC BY-NC-SA 4.0 | Research comparison only unless additional commercial permission is obtained |
| [VietFood67 / FoodDetector](https://github.com/nvhnam/FoodDetector) | Project reports 33k images and 68 classes (including face class); YOLOv10 detector | Project README says research/education use with citation; commercial use and redistribution not permitted | Valuable research baseline and class taxonomy; request written permission for commercial/public distribution |

### Data strategy

1. Train the first public model only on datasets whose licenses permit the intended distribution, starting with HoagMin CC BY 4.0 and preserving attribution.
2. Because this project is non-commercial, evaluate CC BY-NC datasets individually for permitted research/training and model distribution. Keep them isolated until legal review confirms the exact intended use. CC BY-NC-SA datasets need an additional ShareAlike compatibility review; never assume a free app alone satisfies the license.
3. Build a class taxonomy with Vietnamese canonical names, regional aliases, dish variants and confidence thresholds. Keep an explicit `unknown/other` class so the app can abstain.
4. Expand using original photos collected with consent and a signed data release. Record source, creator, license, region, capture date, split and image hash for every image.
5. Prevent data leakage by splitting by original image / photographer / source, not by augmented copy.


| [UIT-TASTET21](https://doi.org/10.37569/DalatUniversity.14.3.989) | >77,000 images, 18 traditional Vietnamese Lunar New Year dishes | The research paper is CC BY-NC 4.0, but that does not independently establish the dataset image license or public access terms | High-priority lead for Tet dishes; obtain official dataset and verify image-level rights before use |
| [VinaFood21](https://github.com/mucithane-uyz/uit-together-dataset/blob/main/VinaFood21.md) | 21 dishes; repository describes >30,000 collected images | Registration required; images collected from social networks and search engines, and reuse terms need confirmation | Request access and written clarification from maintainers |
| [TuyenTrungLe Vietnamese Food Images](https://huggingface.co/datasets/TuyenTrungLe/vietnamese_food_images) | 25,136 rows, 30 classes, 4.5 GB | Dataset card README is empty and no license is declared | Do not use until the author clarifies image and model rights |
| [30VNFoods cleaned split](https://huggingface.co/datasets/jeandeanny/30vn-food-clean) | 24,673 images, 30 dishes, deduplicated split | Derivative card claims inherited MIT, but the upstream repository's code license does not by itself prove rights to every web-sourced photograph | Potentially valuable; verify upstream image rights and dataset terms before training or publishing weights |

## 2. Calorie and nutrient data

### Preferred sources

| Source | What it provides | Reuse / quality notes |
|---|---|---|
| [Vietnamese Food Composition Table 2017](https://www.fao.org/food-composition/tables-and-databases/detail/%28viet-nam--2017%29-vietnamese-food-composition-table/en) | Ministry of Health, Viet Nam; published by Ministry of Health, Hanoi, 302 pages | Highest-priority local reference. FAO catalog confirms publication metadata, but the catalog page does not provide a downloadable structured dataset or grant a reuse license. Obtain the book/data and verify permissions before digitizing or shipping it. |
| [FAO/INFOODS Vietnam tables](https://www.fao.org/infoods/infoods/tables-and-databases/vietnam/en/) | Catalogs national sources including the 1995 National Institute of Nutrition book | Useful for provenance and obtaining original references. |
| [SMILING Food Composition Table for Vietnam (2013)](https://www.fao.org/infoods/infoods/tables-and-databases/asia/en/) | 162 foods with references at value level and quality assessment at value level | Useful supplementary scientific data; validate coverage and reuse terms before incorporation. |
| [USDA FoodData Central](https://fdc.nal.usda.gov/download-datasets.html) | Ingredient-level food composition data | Foundation / SR Legacy data are CC0. Use for raw ingredients and gaps, not as a substitute for Vietnamese cooked-dish recipes. |
| [DLPL nutrition dishes catalogue](https://api.dulieuphapluat.vn/tai-lieu/bo-du-lieu/nutrition-dishes) | Its page advertises 818 Vietnamese dishes consolidated from 1,250 National Institute of Nutrition records, kcal per 100 g and nutrient fields | Third-party API with bearer authentication. Treat as a lead only: independently verify provenance, terms, data completeness and field definitions before relying on or redistributing it. |
| [RiceCal Vietnam dish examples](https://ricecal.app/vn/food) | Portion-level example values for common local dishes | Commercial app catalogue, not an open dataset. Useful as a plausibility cross-check only, not for copying. |

### Important nutrition modelling rule

Do not assign one universal calorie number to a dish name. A bowl of pho or a plate of cơm tấm varies by serving weight, cut of meat, oil, toppings, broth and recipe.

Store at least:
- energy (kcal), protein, carbohydrate, total fat, saturated fat, fibre, sugar and sodium;
- reference basis (per 100 g / 100 ml / serving);
- cooked/uncooked state, edible portion and serving gram weight;
- recipe ingredients and yield where available;
- region/style and variant (e.g. phở bò tái vs. phở bò chín);
- source, source version, date, confidence and whether measured, calculated or estimated.

For recipe-based meals, calculate nutrients from ingredient weights and cooking yield. For a camera estimate, expose the estimated portion in grams and let the user correct it. Show a range or "ước tính" label when portion size is uncertain. Keep image recognition confidence separate from nutrition-data confidence.

### Suggested initial Vietnamese catalogue

Start with high-frequency dishes and regional variants, not hundreds of guessed calorie entries:
- Phở bò (tái, chín, nạm, gầu), phở gà
- Bún bò Huế, bún chả, bún riêu, bún thịt nướng, bún đậu mắm tôm
- Cơm tấm sườn, cơm tấm sườn bì chả, cơm rang, cơm gà
- Bánh mì thịt, bánh cuốn, bánh xèo, bánh bèo, bánh giò
- Gỏi cuốn, nem rán/chả giò, nem nướng
- Mì Quảng, cao lầu, hủ tiếu, bánh canh
- Cháo gà, cháo lòng, xôi
- Chè and common Vietnamese drinks

These are taxonomy priorities, not nutrition values. Populate nutrient values only from traceable references or a documented recipe calculation.

## 3. UI/UX references and award research

Awards are useful quality signals, not proof that a design can be copied or that every winning interaction fits Cal Scanner. Use them to derive principles and create original screens.

### Award references

- [Apple Design Awards 2025](https://developer.apple.com/design/awards/2025/): official categories include Delight and Fun, Inclusivity, Interaction, Social Impact, and Visuals and Graphics. Relevant app examples include CapWords (camera-first delight), Speechify (accessibility and lower cognitive load), Mela (recipe workflow and contextual controls), and Lumy (calm information hierarchy).
- [NomNow — 2025 MUSE Design Awards Gold, UX/UI/Interaction](https://design.museaward.com/winners-info.php?id=29581): AI calorie tracker winner entry. Its described approach reduces logging friction with photo, voice and text entry, portion interpretation and a personalized food history.
- [COCO — 2025 C2A UX Design winner](https://www.c2award.com/winners/c2a/2025/6054/): health assistant for older adults; useful for readable visual insights, calm language and reducing information overload.
- [Xircle — 2026 London Design Awards, Health/Fitness/Wellness UX Silver](https://thelondondesignawards.com/cn/winner-info.php?id=9507): combines sleep, nutrition, movement and body composition into a unified daily view. Use as a reference for glanceable health summaries, not to copy its proprietary visuals.

### Open-source repositories worth studying

| Repository | Why it is relevant | License / caution |
|---|---|---|
| [OpenNutriTracker](https://github.com/simonoppowa/OpenNutriTracker) | Strongest direct reference: Flutter, ~3k stars, polished home/diary/trends/food-detail screens, macro and micronutrient tracking, accessibility, local encrypted data, recent UI overhaul | GPL-3.0. Study ideas and architecture; do not copy code into this app without accepting GPL obligations and reviewing compatibility. |
| [OpenNutriTracker Backend](https://github.com/simonoppowa/OpenNutriTracker-Backend) | Excellent normalized food schema and import pipeline: canonical nutrients, portions, translations, multi-source ingestion and provenance | Separate repo; inspect its licenses/source attribution before reusing data or code. |
| [FitBook](https://github.com/brandonp2412/FitBook) | Flutter, MIT, offline-first, >7,000 foods, barcode/search, macro charts, screenshots for diary, trends and food edit flows | Good candidate for reusable patterns after code review. Its foods are not a Vietnamese dish database. |
| [Dietry](https://github.com/tcriess/dietry) | Flutter, MIT, food diary, macro/calorie summaries, TDEE goals, charts, water and body metrics | Its architecture is more backend-centric (PostgreSQL/PostgREST); borrow interaction ideas, not its cloud assumptions. |
| [FoodDetector](https://github.com/nvhnam/FoodDetector) | Vietnamese food recognition, YOLOv10, nutrition feedback, reported VietFood67 data and research publications | README explicitly restricts use to research/education and disallows commercial use / redistribution. Do not import its model or dataset into the public APK without permission. |
| [MealSense](https://github.com/ermtew95/mealsense) | Small Flutter learning project for offline meal diary and nutrition UI | Portfolio/learning project; assess maturity and license before reuse. |

## 4. Proposed Cal Scanner VN design direction

Create an original design system, not a clone of a single app:

- **Visual language:** warm ivory / rice-paper background, deep herb green as the primary action, restrained citrus-orange for calories and highlights, real Vietnamese food photography, soft rounded cards and subtle elevation. Avoid excessive gradients, glass blur and decorative animation that compete with food photos.
- **Home:** one clear daily calorie progress ring or arc; protein/carbs/fat progress; meal timeline; one dominant camera action; compact water entry.
- **Camera:** full-screen camera preview, clear framing guide, flash/gallery controls and a visible privacy cue ("Ảnh được phân tích trên thiết bị").
- **Scan result:** hero food photo, Vietnamese dish name and regional variant, editable portion grams, kcal range/estimate, macro breakdown, confidence and source transparency. Confirm before saving.
- **Diary:** breakfast/lunch/dinner/snacks, date strip, add again, edit quantity, duplicate and undo.
- **Food search:** Vietnamese aliases, regional spelling, recent/favourite foods and serving-size chips.
- **Insights:** calm weekly trends and actionable observations; avoid guilt-inducing streaks, red warning overload or unsupported medical claims.
- **Accessibility:** dynamic text, contrast, screen-reader labels, large touch targets, reduced-motion option and a fully usable light/dark theme.

### Suggested implementation order

1. Design tokens, typography, spacing, buttons, cards, charts and navigation shell.
2. Redesign Home and Scan Result first because they are the main product loop.
3. Add camera, food search, diary and food-detail consistency.
4. Add empty/loading/error/offline states and accessibility review.
5. Only then apply motion and decorative polish.

## 5. Decisions before importing external material

- Do not import GPL-3.0 OpenNutriTracker code into Cal Scanner unless the project intentionally adopts compatible GPL distribution obligations.
- Do not use any dataset or model in a public release until its license permits the intended non-commercial training and distribution. Review CC BY-NC and especially CC BY-NC-SA terms individually; free distribution alone is not sufficient.
- Keep attribution and per-record source metadata in the app's food database.
- Verify the 2017 Vietnamese Food Composition Table's actual contents and reuse permissions before digitization.
- Never present third-party dish calorie values as official NIN values unless the exact record can be traced to the original publication.
