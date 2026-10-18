# Store listing: APKPure (and Google Play)

Everything needed to list Abbabiyo on APKPure. The same assets fit Google Play.

| File | Size | Use |
|---|---|---|
| `graphics/icon-512x512.png` | 512 × 512, 32-bit PNG | App icon (store page) |
| `graphics/icon-1024x1024.png` | 1024 × 1024 | Hi-res icon, for stores or a website that ask for one |
| `graphics/feature-graphic-1024x500.png` | 1024 × 500, 24-bit PNG (no alpha) | Feature graphic / banner |
| `graphics/feature-graphic-1024x500.jpg` | 1024 × 500, JPEG | Same, for forms that only take JPEG |
| `screenshots/01-home.png` … `07-login.png` | 1080 × 1920 (9:16), 24-bit PNG | Phone screenshots, numbered in upload order |

The icon is the launcher's gold "A" on a full-bleed navy square, without the wordmark (text is unreadable at icon size). It has no rounded corners, because stores apply their own mask. It was rebuilt from the 1254 px logo master in the React Native project (`assets/images/playstore.png`), not from the 432 px launcher foreground.

To change the feature graphic, edit `source/feature-graphic.html` (the phones use `source/screens/`), then run:

```powershell
powershell -ExecutionPolicy Bypass -File store-listing/source/render.ps1
```

The screenshots come from the 720 × 1560 captures in `dist/theme-preview/`. Those are taller than Play's limit (the long side may be at most twice the short side). `source/pad_screenshots.py` scales them to 1920 px tall and widens them to 1080 px by continuing each row's edge color, so the added strips blend into the app background. To redo them with new captures (needs Pillow and numpy):

```bash
python store-listing/source/pad_screenshots.py store-listing/screenshots <capture.png> ...
```

Widening only works when nothing touches the left or right edge. On the weather screen, the hourly forecast runs off the right edge, so that capture was cropped to rows 16–1296 (exactly 9:16, without the 14-day forecast) before scaling.

## App details

| Field | Value |
|---|---|
| App name | `Abbabiyo` (the name inside the APK) |
| Store title, if the form has one (max 30) | `Abbabiyo: AI Farm Assistant` |
| Package name | `com.abdulaki.Abbabiyo` |
| Category | Productivity (Education is the alternative). Use the same as the Play listing. |
| Price | Free, no ads, no in-app purchases |
| Requires | Android 7.0 (API 24) or later, internet connection |
| Languages | Afaan Oromoo, Amharic, English |
| Age / audience | Adults (18+), the same as Play. Content rating: no objectionable content; users interact (community). |
| Privacy policy | https://abbabiyo-backe.abdulaki.com/privacy |
| Terms of use | https://abbabiyo-backe.abdulaki.com/terms |
| Account deletion | https://abbabiyo-backe.abdulaki.com/delete-account (in the app: Profile → Delete account) |
| Support email | *your support address* |
| Tags | farming, agriculture, Ethiopia, crop disease, plant doctor, maize, AI assistant, weather, Afaan Oromoo, Amharic |

## Short description (80 characters max)

```text
Crop disease check, AI farm advice and local weather for Ethiopian farmers.
```

## Full description (English)

Plain text: APKPure and Play show `**bold**` literally.

```text
Abbabiyo is a free AI farming assistant for Ethiopian farmers. Use it in Afaan Oromoo, Amharic or English.

CROP DOCTOR
• Take a photo of a sick maize leaf and find out what is wrong.
• Detects common rust, gray leaf spot and northern leaf blight, or tells you that the leaf looks healthy.
• Get recommended treatments, how to use them, and safety warnings.
• Your past checks are saved, so you can look at them again.

AI FARMING ASSISTANT
• Ask about crops, pests, diseases, soil, weather or livestock, in your own language.
• Your conversations are saved.
• Ask about a diagnosis or a medicine with one tap.

WEATHER FOR YOUR FARM
• Save your farms with GPS or by entering the coordinates.
• Current weather, the next 24 hours and a 14-day forecast for each farm.
• Alerts for heavy rain, heat, frost and strong wind.
• Tips for the current season: Bega, Belg, Kiremt or Meher.
• AI farming recommendations for your active farm.

FARMER COMMUNITY
• Share questions, tips and photos with other farmers.
• Like and comment on posts.
• Report or block posts and users that break the community rules.

MADE FOR ETHIOPIA
• Afaan Oromoo, Amharic and English.
• Ethiopian or Gregorian calendar.
• Sign up with your phone number, and choose your region, zone and woreda.
• Light and dark mode.

GOOD TO KNOW
• Abbabiyo needs an internet connection.
• The crop doctor currently supports maize leaves only.
• AI answers can be wrong. Confirm important decisions with your local extension officer.
• Free, with no ads.
• You can delete your account and your data at any time: Profile → Delete account.

Weather data: Open-Meteo.com
Privacy policy: https://abbabiyo-backe.abdulaki.com/privacy
Terms of use: https://abbabiyo-backe.abdulaki.com/terms
```

## Afaan Oromoo and Amharic

For forms that accept translated listings. These lines are the app's own reviewed translations (`lib/l10n/app_om.arb`, `app_am.arb`), not new text.

**Afaan Oromoo** short description:

```text
Gorsa AI qonnaan bultoota Itoophiyaaf, afaan keetiin.
```

Full description:

```text
AbbAbiyo qonnaan bultoota Itoophiyaa dhukkuba midhaanii akka adda baasan, gorsa qonnaa AI akka argatanii fi haala qilleensaa irratti hundaa'anii akka karoorfatan gargaara.

• Dhukkuba midhaanii suuraa irraa adda baasi
• Gargaaraa qonnaa AI waan kamiyyuu gaafadhu
• Haala qilleensaa naannoo fi gorsa qonnaa
```

**Amharic** short description:

```text
ለኢትዮጵያ ገበሬዎች የAI ምክር፣ በራስዎ ቋንቋ።
```

Full description:

```text
አባቢዮ የኢትዮጵያ ገበሬዎች የሰብል በሽታዎችን እንዲለዩ፣ የAI የግብርና ምክር እንዲያገኙና በአየር ሁኔታ መሰረት እንዲያቅዱ ይረዳል።

• የሰብል በሽታዎችን ከፎቶ ይለዩ
• የAI የግብርና ረዳቱን ማንኛውንም ነገር ይጠይቁ
• የአካባቢ የአየር ሁኔታና የእርሻ ምክር
```

## What's new (2.1)

```text
• Fertilizer & seed calculator: Urea, NPS and seed for your field, in hectares or timad, from Ministry of Agriculture rates
• Home screen widget: today's weather and alerts for your farm, without opening the app
• Share a diagnosis, treatment or AI answer to Telegram, WhatsApp or SMS, as text or a picture
```

## What's new (2.0)

```text
Abbabiyo 2.0 is rebuilt from the ground up:
• New design, with light and dark mode
• Crop doctor with treatment advice and safety warnings
• Saved AI chats
• Farm weather with a 14-day forecast and alerts
• Community with photos, reporting and blocking
• Ethiopian calendar
```

## Permissions (shown on the APKPure page)

| Permission | Why |
|---|---|
| Internet | Everything: sign-in, AI, weather, community |
| Location (approximate and precise) | Only while you add a farm and tap "Use my current location", to fill in its coordinates |
| Network state, run at startup, prevent sleeping | Since 2.1, added by Android's WorkManager for the home screen widget: it refreshes the farm's weather in the background, only when online, and keeps doing so after a restart |

There is no camera or storage permission: photos are taken with the phone's camera app or picked from the gallery.

## Publishing on APKPure

1. Create a developer account at https://developer.apkpure.com (name, email, website).
2. Add the app: *Add application*, name `Abbabiyo`, package `com.abdulaki.Abbabiyo`. If APKPure already lists the package (it copies some Play apps), use *Claim apps* instead; APKPure emails a verification code.
3. Fill in the listing from this file: icon, feature graphic, screenshots, descriptions, category.
4. *Manage versions* → upload the APK (see below). APKPure reads the version, icon and permissions from it.
5. *Submit for review*. APKPure's guide says 24–48 hours; its developer page says to check its guidelines if the app is not approved within 3 business days.

### Which APK to upload

Upload the **Play-signed universal APK**, not one you build yourself: Play Console → *Test and release* → *App bundle explorer* → pick the version → *Downloads* → *Signed, universal APK*. It is available once the AAB is uploaded to any track, internal testing included.

Why: Android only installs an update signed with the same key as the installed app. Play signs its copies with Google's app signing key, while `flutter build apk` signs with the upload key (docs/RELEASE.md, section 2). With the Play-signed APK on APKPure, users can switch between Play and APKPure without uninstalling. A self-built APK would block that, and APKPure may reject an update whose signature differs from what it already has.

### Before you upload

- **Rebuild first.** `dist/2.0.0+18` was built on 2026-10-09, before the current design (the pastel theme in the screenshots). Bump `pubspec.yaml` to `2.0.1+19`, build the AAB as in docs/RELEASE.md section 4, upload it to Play, then download the signed universal APK.
- **Screenshots.** Upload the ones in `screenshots/`, not raw phone captures: Play rejects captures from 20:9 phones (720 × 1560, 1080 × 2400) because the long side is more than twice the short side.
- **Update button.** The app's "Update" button opens `APP_UPDATE_URL`, which defaults to the Play listing. While Play is in closed testing, APKPure users can't open it. Until Play production, consider setting `APP_UPDATE_URL` on the backend to the APKPure page. It is one value for everyone, so Play testers will see APKPure too.
- **Review account.** If APKPure asks for test access, give it the same reviewer account as Play (docs/RELEASE.md, section 5).
