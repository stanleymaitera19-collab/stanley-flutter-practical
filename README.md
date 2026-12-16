# Stanley (Flutter practical)

Flutter app with mocked data (no backend). Run on an Android device:

    flutter pub get
    flutter run

## Done
- Design tokens and light/dark theme (lib/theme/app_theme.dart), Poppins bundled
- Dashboard: loading skeletons, error state with retry, pull to refresh, hide balance, 1,000 seeded activity items in a lazy list
- Repository interface with a mock implementation (simulated 1.5s delay), Provider for state
- Debug switches (bug icon, top right) to force the dashboard to fail

## Not finished
- Add to wallet flow
- Identity verification flow
- Unit tests (the default counter test is outdated)

## Assumptions
- The brief text I received ended mid-way through the typography table, so I added a Caption style (13/18 Regular).
- Customer name and amounts are invented mock data in assets/data/dashboard.json.
- Activity items are generated with Random(42), so they are identical on every run.

## Accessibility
Palette contrast checked against WCAG AA (text 4.5:1, borders 3:1) in both themes.
