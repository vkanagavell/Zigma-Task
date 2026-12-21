# Zigma – Flutter app (Employee Management, role based)

Flutter + PHP REST API + MySQL + JWT (access + refresh token) + BLoC + SQFlite.

## 1. Run the backend (XAMPP)
1. Copy the `zigma` backend folder to `C:\xampp\htdocs\zigma` and start **Apache + MySQL**.
2. phpMyAdmin > Import > `zigma/database.sql` (creates DB, roles, permissions, 3 demo users).
3. Check in the browser: `http://localhost/zigma/` shows the website login.

## 2. Create the Flutter project (one time)
```bash
flutter create --project-name zigma_app zigma_app
# copy these from this zip INTO the new zigma_app folder (replace when asked):
#   lib/   pubspec.yaml   analysis_options.yaml   tool/
# delete the default test:  zigma_app/test/widget_test.dart
cd zigma_app
flutter pub get
dart run tool/setup_android.dart      # INTERNET permission, http allowed, minSdk 23
```

## 3. Run
| Where | Command |
|---|---|
| Android emulator | `flutter run` (uses `http://10.0.2.2/zigma/api/`) |
| Real phone, same Wi-Fi | `flutter run --dart-define=BASE_URL=http://192.168.1.5/zigma/api/` |
| Release APK | `flutter build apk --release --dart-define=BASE_URL=http://192.168.1.5/zigma/api/` |

Use your PC's IP from `ipconfig` (IPv4). Allow Apache (port 80) in Windows Firewall.
The APK is in `build/app/outputs/flutter-apk/app-release.apk`.

Demo logins (tap the chips on the login screen):
Super Admin `admin@gmail.com / Admin@123`, Manager `manager@gmail.com / Manager@123`,
Employee `employee@gmail.com / Employee@123`.

## 4. How each requirement is done
| Requirement | Where |
|---|---|
| 3 roles, **dynamic permissions, no hardcoding** | The app never checks a role name. `home_shell.dart` builds the tabs and every button from the permission codes sent by the API (`core/constants/permissions.dart`). A new role created by the Super Admin works at once. |
| Backend permission validation | PHP `auth.php` (`require_permission`, `list_scope`) on every API. The app also shows 403 messages. |
| Secure JWT | Access token 15 min + rotating refresh token 7 days (`core/network/auth_interceptor.dart`). Tokens are kept only in `flutter_secure_storage` (`core/storage/token_storage.dart`). On 401 the app refreshes once and repeats the request. If refresh fails the user is logged out. |
| Offline + SQFlite | `data/local_data_source/local_data_source.dart`: every list is cached, so screens open offline ("Saved data" note + orange offline bar). Leave requests and task status changes made offline are queued (`pending_actions`) and sent automatically when the network returns (`syncPending`). A `client_uuid` stops duplicates. |
| State management | BLoC, same structure as the reference: event / state / bloc per feature in `presentation/bloc/`, `NetworkBloc` singleton, `DioApiClient`, `RemoteDataSource`, `UserRepository`. |

## 5. What each role sees (all from permissions)
- **Super Admin**: dashboard, all tasks, all leave, all employees (create/edit/delete, set role + manager), Roles & permissions screen (create role, tick permissions), Reports, Activity.
- **Manager**: dashboard with team stats, team tasks (assign, delete), leave approvals, team employees, team activity.
- **Employee**: own dashboard, own tasks (update status), apply and track leave.

## 6. Demo ideas for the interview
1. Log in as Employee, switch phone to airplane mode, apply for leave, turn Wi-Fi on: the request syncs.
2. Log in as Super Admin, open a role, remove a permission, log in as that role: the tab is gone.
3. Show the JWT refresh: wait 15 minutes (or set `ACCESS_TOKEN_TTL` to 30 in `jwt.php`) and keep using the app.

## 7. Troubleshooting
- "No internet connection or the server is not reachable": wrong `BASE_URL`, Apache stopped, or firewall. Open the URL in the phone browser to test.
- Login works but every API gives 401: Apache is not passing the `Authorization` header. Check `zigma/.htaccess` is present and `AllowOverride All` is on.
- `flutter pub get` fails on a version: run `flutter pub upgrade --major-versions`.
