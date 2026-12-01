<div align="center">

<img src="docs/banner.png" alt="Kurs — O‘zbekiston Markaziy banki valyuta kurslari" width="100%"/>

<br/>

# Kurs

**O‘zbekiston Markaziy banki rasmiy valyuta kurslari — tez, chiroyli, oflayn ham ishlaydi.**

<p>
  <img src="https://img.shields.io/badge/Flutter-3.47-02569B?style=flat-square&logo=flutter&logoColor=white" alt="Flutter"/>
  <img src="https://img.shields.io/badge/Dart-3.13-0175C2?style=flat-square&logo=dart&logoColor=white" alt="Dart"/>
  <img src="https://img.shields.io/badge/State-BLoC%20%2F%20Cubit-6E56CF?style=flat-square" alt="BLoC"/>
  <img src="https://img.shields.io/badge/Architecture-Clean-2E2E2E?style=flat-square" alt="Clean Architecture"/>
  <img src="https://img.shields.io/badge/Platform-Android%20%7C%20iOS-3DDC84?style=flat-square&logo=android&logoColor=white" alt="Platform"/>
  <img src="https://img.shields.io/badge/tests-11%20passing-success?style=flat-square" alt="Tests"/>
</p>

[Imkoniyatlar](#-imkoniyatlar) •
[Demo](#-demo) •
[Arxitektura](#-arxitektura) •
[API](#-api) •
[Ishga tushirish](#-ishga-tushirish) •
[Release](#-release-build)

</div>

---

## ✨ Haqida

**Kurs** — [cbu.uz](https://cbu.uz) ochiq API’si asosida qurilgan valyuta kurslari ilovasi. 74 ta valyutaning bugungi kursi, tarixiy grafiklar, konvertor va istalgan sanadagi arxiv — bitta, sokin monoxrom interfeysda.

Dizayn tamoyili — **“Globe”**: ko‘mir rangli fon, yagona oq aksent, orqada sekin aylanayotgan 3D globus va shisha (glassmorphism) kartalar. Ortiqcha rang yo‘q, ortiqcha ikonka yo‘q — faqat raqamlar.

## 🚀 Imkoniyatlar

| | |
|---|---|
| 📈 **Bugungi kurslar** | 74 valyuta, kunlik o‘zgarish (▲/▼ %), qidiruv, pull-to-refresh |
| 🌍 **Jonli 3D globus** | Natural Earth xaritasidan `CustomPainter` bilan chiziladigan, relyefli, sekin aylanuvchi globus |
| 📊 **Interaktiv grafik** | 7 kun · 1 oy · 3 oy · 1 yil; barmoq bilan surib, istalgan kunning kursini ko‘rish; Min / O‘rtacha / Max |
| 🔁 **Konvertor** | Har qanday ikki valyuta (UZS bilan ham), o‘z klaviaturasi, tezkor summalar, bir tegishda almashtirish |
| 🗓 **Arxiv** | 2000-yildan beri istalgan sana, hafta bo‘yicha navigatsiya, bugungi kurs bilan solishtirish |
| ⭐ **Asosiy valyuta** | Bosh ekrandagi katta kartani istalgan valyutaga almashtirish (kartani uzoq bosib turing) |
| 📴 **Oflayn rejim** | Oxirgi yuklangan kurslar keshda saqlanadi — internetsiz ham ochiladi |
| ♿ **Accessibility** | Tizimdagi “animatsiyalarni kamaytirish” sozlamasi hurmat qilinadi — globus to‘xtaydi |
| 📱 **Edge-to-edge** | Shaffof status va navigation bar, glass navigatsiya paneli |

## 🎬 Demo

<div align="center">

| Splash | Kurslar va grafik | Konvertor | Arxiv |
|:---:|:---:|:---:|:---:|
| <img src="docs/gifs/splash.gif" width="200"/> | <img src="docs/gifs/rates.gif" width="200"/> | <img src="docs/gifs/converter.gif" width="200"/> | <img src="docs/gifs/archive.gif" width="200"/> |

</div>

## 📸 Ekranlar

<div align="center">
<img src="docs/screens.png" alt="Ilova ekranlari" width="100%"/>

<br/><br/>

| Bosh sahifa | Valyuta tafsiloti | Konvertor | Arxiv | Sozlamalar |
|:---:|:---:|:---:|:---:|:---:|
| <img src="docs/screenshots/home.png" width="160"/> | <img src="docs/screenshots/detail.png" width="160"/> | <img src="docs/screenshots/converter.png" width="160"/> | <img src="docs/screenshots/archive.png" width="160"/> | <img src="docs/screenshots/settings.png" width="160"/> |

</div>

## 🏛 Arxitektura

Loyiha **Clean Architecture** tamoyillari asosida uch qatlamga bo‘lingan. Bog‘liqlik faqat ichkariga qarab yo‘naladi: `presentation → domain ← data`.

```mermaid
flowchart LR
    subgraph P[Presentation]
        UI[Screens & Widgets]
        B[Bloc / Cubit]
    end
    subgraph D[Domain]
        R[[CurrencyRepository<br/>abstract interface]]
        M[Models]
    end
    subgraph DA[Data]
        RI[CurrencyRepositoryImpl]
        API[CurrencyApi · Dio]
        C[CurrencyCache · SharedPreferences]
        DTO[CurrencyResponse DTO]
    end
    UI --> B --> R
    RI -. implements .-> R
    RI --> API --> DTO
    RI --> C
    DTO -- toModel --> M
    API <--> CBU[(cbu.uz)]
```

| Qatlam | Vazifasi |
|---|---|
| **domain/repository** | Kontrakt — `abstract interface class CurrencyRepository` |
| **domain/model** | UI uchun toza data class’lar: `Currency`, `RatePoint`, `ChartRange`, `TodayRates` |
| **data/source/remote** | `CurrencyApi` (Dio) va javob DTO’si; `toModel()` nominalni 1 birlikka normallashtiradi |
| **data/source/local** | `CurrencyCache` — oflayn rejim uchun bugungi kurslar |
| **data/repository** | `CurrencyRepositoryImpl` — tarmoq → kesh fallback, xotiradagi memo-kesh, tarix uchun parallel so‘rovlar |
| **presentation** | Har bir ekran o‘z Bloc/Cubit’i bilan; umumiy widget’lar alohida |

> Use case qatlami ataylab qo‘shilmagan: biznes mantiq repository’dan oshmaydi, ortiqcha qatlam faqat shovqin bo‘lardi.

### Loyiha tuzilmasi

```
lib/
├── core/
│   ├── theme/          # AppColors, AppTheme, AppText
│   └── utils/          # Fmt — o‘zbekcha raqam va sana formatlari
├── domain/
│   ├── model/          # Currency, RatePoint, ChartRange, TodayRates
│   └── repository/     # CurrencyRepository (kontrakt)
├── data/
│   ├── repository/     # CurrencyRepositoryImpl
│   └── source/
│       ├── local/      # CurrencyCache
│       └── remote/
│           ├── api/        # CurrencyApi
│           └── response/   # CurrencyResponse (DTO)
├── presentation/
│   ├── screens/        # splash · shell · home · detail · converter · archive · settings
│   └── widgets/        # globe, glass, rate_chart, flag_avatar, currency_tile, ...
└── main.dart
```

## 🔌 API

Ma’lumotlar manbai — **O‘zbekiston Respublikasi Markaziy banki** ochiq API’si. Kalit (API key) talab qilinmaydi.

| Endpoint | Tavsif |
|---|---|
| `GET /uz/arkhiv-kursov-valyut/json/` | Bugungi barcha kurslar |
| `GET /uz/arkhiv-kursov-valyut/json/all/{YYYY-MM-DD}/` | Berilgan sanadagi barcha kurslar |
| `GET /uz/arkhiv-kursov-valyut/json/{CCY}/{YYYY-MM-DD}/` | Bitta valyutaning berilgan sanadagi kursi |

Bayroqlar: [flagsapi.com](https://flagsapi.com) — `https://flagsapi.com/{CC}/flat/64.png` (EUR va SDR ilovaning o‘zida chiziladi).

<details>
<summary><b>API bilan ishlashdagi nozik jihatlar</b></summary>

- **Nominal.** IDR, IRR, VND kabi valyutalar 10 birlik uchun beriladi — `toModel()` barcha kurslarni 1 birlikka keltiradi.
- **Dam olish kunlari.** API so‘ralgan sana o‘rniga oxirgi ish kunini qaytaradi — arxiv buni foydalanuvchiga aniq ko‘rsatadi, grafikda takror sanalar olib tashlanadi.
- **Tarix.** API’da diapazon endpoint’i yo‘q, shuning uchun grafik nuqtalari 6 talik parallel paketlarda olinadi va xotirada keshlanadi.

</details>

## 🧰 Texnologiyalar

| Paket | Nima uchun |
|---|---|
| [`flutter_bloc`](https://pub.dev/packages/flutter_bloc) | Holat boshqaruvi — Bloc (bosh sahifa) va Cubit (qolgan ekranlar) |
| [`dio`](https://pub.dev/packages/dio) | HTTP mijoz, timeout’lar |
| [`shared_preferences`](https://pub.dev/packages/shared_preferences) | Oflayn kesh va sozlamalar |
| [`cached_network_image`](https://pub.dev/packages/cached_network_image) | Bayroqlarni keshlash |
| [`google_fonts`](https://pub.dev/packages/google_fonts) | Inter shrifti |
| [`flutter_launcher_icons`](https://pub.dev/packages/flutter_launcher_icons) | Adaptiv ilova ikonkasi |

Grafik, globus, klaviatura va glass effektlari — uchinchi tomon kutubxonasiz, `CustomPainter` va `BackdropFilter` bilan yozilgan.

## 🛠 Ishga tushirish

**Talablar:** Flutter `3.47+`, Dart `3.13+`, Android SDK (yoki Xcode — iOS uchun).

```bash
git clone <repo-url>
cd currency_app
flutter pub get
flutter run
```

### Testlar

```bash
flutter analyze
flutter test
```

Testlar formatlash (`Fmt`), DTO → model normallashtirish va konvertor mantiqini qamrab oladi.

## 📦 Release build

```bash
# Barcha arxitekturalar uchun bitta APK
flutter build apk --release

# Har bir protsessor uchun alohida, kichikroq APK’lar
flutter build apk --release --split-per-abi

# Google Play uchun
flutter build appbundle --release
```

Natija: `build/app/outputs/flutter-apk/` va `build/app/outputs/bundle/release/`.

> [!IMPORTANT]
> Hozir release build debug kalit bilan imzolanadi va `applicationId` — `com.example.currency_app`. Google Play’ga yuklashdan oldin o‘z upload keystore’ingizni ([qo‘llanma](https://docs.flutter.dev/deployment/android#signing-the-app)) va noyob paket nomini sozlang.

## 🗺 Rejalar

- [ ] Kurs o‘zgarganda push-bildirishnoma
- [ ] Home screen widget
- [ ] Yorug‘ mavzu
- [ ] Rus va ingliz tillari
- [ ] Tijorat banklari kurslari bilan solishtirish

## 🙏 Minnatdorchilik

- [O‘zbekiston Respublikasi Markaziy banki](https://cbu.uz) — ochiq kurslar API’si
- [flagsapi.com](https://flagsapi.com) — bayroqlar
- [Natural Earth](https://www.naturalearthdata.com) — globus uchun xarita ma’lumotlari (public domain)

<div align="center">
<br/>
<sub>Ilova ma’lumot uchun mo‘ljallangan. Rasmiy kurslar — <a href="https://cbu.uz">cbu.uz</a>.</sub>
</div>
