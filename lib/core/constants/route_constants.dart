// lib/core/constants/route_constants.dart

class RouteConstants {
  RouteConstants._();

  static const String home = '/';

  // --- Rute Plants ---
  static const String plants = '/plants';
  static const String plantsAdd = '/plants/add';

  /// UUID sebagai path parameter
  /// Contoh: /plants/550e8400-e29b-41d4-a716-446655440000
  static String plantsDetail(String id) => '/plants/$id';
  static String plantsEdit(String id) => '/plants/$id/edit';

  // --- Tambahan Rute Novels ---
  static const String novels = '/novels';
  static const String novelsAdd = '/novels/add';

  /// UUID sebagai path parameter untuk novel
  /// Contoh: /novels/550e8400-e29b-41d4-a716-446655440000
  static String novelsDetail(String id) => '/novels/$id';
  static String novelsEdit(String id) => '/novels/$id/edit';
  // -----------------------------

  static const String profile = '/profile';
}