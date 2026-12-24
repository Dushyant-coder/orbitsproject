/// Address of the Air Curtain server. This is the only place to change it.
///
/// It can also be set for a single build, without editing this file:
/// flutter build apk --dart-define=API_BASE_URL=http://203.0.113.10
const String apiBaseUrl = String.fromEnvironment(
  'API_BASE_URL',
  defaultValue: 'http://16.4.104.166',
);
