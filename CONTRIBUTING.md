# Contributing to Tuma'ninah (طمأنينة)

Thank you for your interest in contributing to **Tuma'ninah**! Every improvement — whether a bug fix, Tajweed enhancement, audio caching, localization, or UI polish — helps Muslims around the world read the Quran and remember Allah calmly.

## How to Contribute

1. **Fork** the repository and clone your fork locally.
2. Create a descriptive feature branch:
   ```bash
   git checkout -b feat/your-feature-name
   ```
3. Run the app locally:
   ```bash
   cd app
   flutter pub get
   flutter run -d chrome
   ```
4. Make sure your changes pass static analysis and unit tests before opening a Pull Request:
   ```bash
   cd app
   flutter analyze
   flutter test
   ```
5. Open a **Pull Request** explaining what you changed and why (screenshots or short recordings for UI changes are very welcome!).

## Roadmap Ideas (Good First Issues)
- Offline MP3 audio download manager per Surah / Juz
- Word-by-word synced audio highlighting using EveryAyah timings
- Native iOS / Android Home Screen Widgets (`home_widget`)
- Parent-Child cloud sync & Friends Study Circles (Phase 2 / v2)
- Additional languages (French, Urdu, Indonesian, Turkish)

## Code & UX Guidelines
- **Calm, Distraction-Free UX:** Respect `prefers-reduced-motion` on all animations.
- **RTL & LTR Parity:** Test every new screen in both Arabic (`ar`) and English (`en`), and in both Light and Dark modes.
- **Zero Forced Login:** Keep core Quran reading and Adhkar accessible offline with zero friction.
