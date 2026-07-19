/// API base URL and optional staff key (for staff-only tooling).
///
/// Member login uses `POST /api/users/login` (no key). Signed-in users send
/// `Authorization: Bearer <token>` for branches/bookings.
///
/// `flutter run --dart-define=API_BASE_URL=http://10.0.2.2:4000/api/`
/// iOS simulator often needs `http://127.0.0.1:4000/api/`.
class StaffApiConfig {
  StaffApiConfig._();

  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://api.ignition.pk/api/',
    // defaultValue: 'http://10.0.2.2:4000/api/',
  );

  /// Optional: only needed if you call booking/branch APIs without a user session.
  static const String apiKey = String.fromEnvironment(
    'STAFF_API_KEY',
    defaultValue: 'teywve36563737@%^&25627GSsPK&^@*',
  );
}
