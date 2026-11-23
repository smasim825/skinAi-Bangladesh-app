/// Backend REST API endpoints exposed by SkinAI Bangladesh.
class ApiEndpoints {
  const ApiEndpoints._();

  static const String health = '/health';
  static const String cases = '/api/cases';
  static String caseStatus(String caseId) => '/api/cases/$caseId';
}
