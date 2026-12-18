# REBS HRMS — Offline-Capable Employee Workspace

A Flutter assignment implementation for a single preconfigured employee. It includes a dashboard, GPS attendance, locally persisted attendance queue, manual sync, and leave application.

## Run the app

1. Install Flutter stable and an Android emulator/device.
2. This archive contains the Dart application source and Android permission manifest. To generate the remaining platform runner files for your installed Flutter version, run `flutter create --platforms=android .` from the extracted project root (keep the existing `lib/`, `test/`, and `pubspec.yaml`).
3. From the project root:
   ```bash
   flutter pub get
   dart run mock_api/server.dart
   ```
4. In another terminal:
   ```bash
   flutter run
   ```
   Android emulator uses `https://speed-outpost-moodiness.ngrok-free.dev #http://192.168.1.10:8080`. For a physical device, run with your computer's LAN IP:
   ```bash
   flutter run --dart-define=API_BASE_URL=https://speed-outpost-moodiness.ngrok-free.dev #http://192.168.1.10:8080
   ```
5. Run tests:
   ```bash
   flutter test
   flutter analyze
   ```

## Included API routes

| Method | Endpoint | Purpose |
|---|---|---|
| GET | `/employee/me` | Employee and office configuration |
| GET | `/attendance?month=YYYY-MM` | Attendance history |
| POST | `/attendance/events` | Submit a check-in or check-out event |
| GET | `/leave/balance` | Available leave balance |
| GET | `/leave/requests` | Existing leave requests |
| POST | `/leave/requests` | Submit a leave application |

## Mock scenarios

The mock server accepts `?scenario=` on each request. Change the base URL in `HrmsApi` to append a scenario query string for a route, or use a reverse proxy to apply it to all calls.

- `success`: normal response (default)
- `slow`: delays response by five seconds
- `timeout`: delays response beyond the app's eight-second HTTP timeout
- `server_error`: returns HTTP 500
- `duplicate`: returns HTTP 409 for attendance submission
- `leave_reject`: returns HTTP 422 for leave submission

For a quick deterministic duplicate/leave rejection test, append `?scenario=duplicate` or `?scenario=leave_reject` to the relevant route in `HrmsApi`.

## Architecture and decisions

- **Provider + ChangeNotifier:** small dependency footprint and a straightforward observable controller. Widgets render state; validation and workflows live in `HrmsRepository`.
- **HTTP:** `package:http` isolates API access in `HrmsApi`. Widgets never return hardcoded API data.
- **Persistence:** `shared_preferences` stores JSON snapshots for the single-employee assignment: employee profile, cached attendance, leave balance/requests, and pending event queue. For a production HRMS with larger histories and concurrent writes, use SQLite/Drift with transactions and migrations.
- **Offline behavior:** cached dashboard and records remain visible; check-in/out events are persisted before any network attempt. `Sync Now` replays pending events chronologically.
- **Idempotency:** each event gets a UUID once, persisted with the event and sent as `Idempotency-Key`. A timeout retains the same ID; the server must enforce a unique constraint on employee + idempotency key and return the original result for retries. Never generate a new ID on retry.
- **Conflict handling:** HTTP 409 marks an event Rejected; timeout/5xx leaves it Pending and stops the queue to preserve ordering.
- **Location:** GPS is requested through `geolocator`; distance is measured from configurable employee office coordinates and a 200 m radius.
- **Leave:** inclusive calendar-day calculation and local validation for dates, reason length, balance, and overlap. Submission requires the API to be reachable; server validation errors are shown to the user.

## Reviewer location simulation

The default office is configured in the mock employee response at latitude `10.8505`, longitude `76.2711`. For manual testing, temporarily change those coordinates in `mock_api/server.dart` and use an emulator location set to the same point (Android Emulator: Extended controls → Location). A point more than 200 m away should be rejected. Do not ship simulated coordinates in production.

## Production server checks

Client checks are only UX safeguards. The server must repeat employee authentication/authorization, company timezone and work-date calculation, one check-in/out session per employee per day, check-out-after-check-in ordering, event idempotency, event timestamp plausibility, GPS accuracy and geofence policy, leave balance, date range, overlap, and leave policy checks. The server is authoritative; client time and coordinates can be spoofed.

## Known limitations / trade-offs

- Single preconfigured employee; no login.
- One session per day; no overnight shifts.
- The app currently uses device local time. A production implementation must convert using the configured company timezone on both client and server.
- Pending queue is persisted locally, but no OS background task runs after termination; foreground/manual sync is in scope.
- `shared_preferences` is appropriate for this small assignment but not a transactional queue at scale.
- The mock server is an in-memory development tool; data resets when the server restarts.
- Connectivity auto-detection is not wired to an automatic retry listener yet; manual Sync Now is always available, and refresh attempts happen when loading.
- Location permission messages cover denied, permanently denied, and disabled/unavailable GPS.

## GitHub submission

Initialize and push:
```bash
git init
git add .
git commit -m "Build offline-capable REBS HRMS workspace"
git branch -M main
git remote add origin https://github.com/<your-username>/<repository>.git
git push -u origin main
```
