# HerHealth admin panel

Flutter web app for platform admins: dashboard, categories, doctors, users, appointments, payments, complaints and app settings.
Login is Firebase email/password; the backend only lets accounts with role `ADMIN` in.

```powershell
# Development (backend must be running on http://localhost:8080) → http://localhost:5001
powershell -ExecutionPolicy Bypass -File .\run-admin.ps1

# Production build → upload build/web/ to any static host
flutter build web --release --dart-define=API_BASE_URL=https://api.your-domain
```

**First admin:** log in once (it says "not an admin yet"), run `herhealth-backend/make-admin.ps1 <email>`
(or the SQL in DEPLOYMENT.md step 5), then log in again.

- Checks: `flutter analyze` and `flutter test`

Full guides: [HOW_TO_RUN.md](../HOW_TO_RUN.md), [DEPLOYMENT.md](../DEPLOYMENT.md)
