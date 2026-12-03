# GoalPro
## Architecture
- State management: Flutter BLoC only (events/states); no Cubit, Provider package, or Riverpod.
- Feature flow: Presentation -> Domain Use Cases / Repository Contract -> Data Repository / Data Source.
- GetIt is dependency injection only; GoRouter handles navigation.

## Mock authentication
Run:
```bash
flutter run --dart-define=USE_MOCK_AUTH=true
```
Demo login:
- Phone: `01000000000`
- Password: `GoalPro123!`

Registration:
- Complete the registration form with any valid Egyptian phone.
- Use OTP: `123456`.
- Use the password entered in registration for subsequent login.

Mock mode is in-memory, makes no network calls, and is disabled automatically for production flavor. It is for local UI/flow testing only.

## Real API
Run without `USE_MOCK_AUTH=true` to use the configured dev/staging/production API.