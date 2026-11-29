class AssistantRouteNames {
  static const String home = 'assistant';
  static const String sessions = 'assistant/sessions';
  static const String sessionDetails = 'assistant/sessions/:sessionId';
  static const String scan = 'assistant/scan';
  static const String sync = 'assistant/sync';
  static const String attendance = 'assistant/attendance';
  static const String attendanceList = 'assistant/sessions/:sessionId/attendance';
  static const String manualAttendance =
      'assistant/sessions/:sessionId/manual-attendance';
}
