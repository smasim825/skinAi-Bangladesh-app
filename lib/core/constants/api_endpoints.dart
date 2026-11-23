/// Backend REST API endpoints exposed by SkinAI Bangladesh.
class ApiEndpoints {
  const ApiEndpoints._();

  // Live on main branch deployment
  static const String health = '/health';
  static const String cases = '/api/cases';
  static String caseStatus(String caseId) => '/api/cases/$caseId';

  // Defined on split-frontend branch (webhook/api.py)
  static const String analyze = '/api/analyze';
  static const String chat = '/api/chat';
  static const String hospitals = '/api/hospitals';
  static const String referralPdf = '/api/referral-pdf';
}
