/// API endpoint constants.
class ApiEndpoints {
  ApiEndpoints._();

  static const String baseUrl = 'http://localhost:8080';

  // Tasks
  static const String tasks = '/api/tasks/';
  static const String tasksToday = '/api/tasks/today';
  static const String tasksWeek = '/api/tasks/week';
  static String tasksDate(String date) => '/api/tasks/date/$date';
  static String taskById(String id) => '/api/tasks/$id';
  static String taskStatus(String id) => '/api/tasks/$id/status';
  static String taskOrder(String id) => '/api/tasks/$id/order';

  // Categories
  static const String categories = '/api/categories/';
  static String categoryById(String id) => '/api/categories/$id';

  // Analytics
  static String analyticsDaily(String date) => '/api/analytics/daily/$date';
  static const String analyticsWeekly = '/api/analytics/weekly';
  static String analyticsMonthly(int year, int month) => '/api/analytics/monthly/$year/$month';
  static const String analyticsTrends = '/api/analytics/trends';
  static String analyticsRecalculate(String date) => '/api/analytics/recalculate/$date';
}
