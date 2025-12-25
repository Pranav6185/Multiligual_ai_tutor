// Mock API client for future backend integration
// All methods return mock data for offline-first development

class MockApiClient {
  // POST /session/start - Handled by SessionManager
  // GET /chapters - Handled by CurriculumService (offline)
  
  // POST /progress/sync
  Future<Map<String, dynamic>> syncProgress(List<Map<String, dynamic>> progressData) async {
    // Simulate network delay
    await Future.delayed(const Duration(milliseconds: 500));
    
    // Mock successful sync
    return {
      'success': true,
      'syncedCount': progressData.length,
      'timestamp': DateTime.now().toIso8601String(),
    };
  }

  // POST /doubt/resolve
  Future<Map<String, dynamic>> resolveDoubt(String doubtText, String studentId) async {
    // Online-only endpoint - returns error when offline
    throw Exception('Doubt resolution requires network connection');
  }

  // POST /language/map
  Future<Map<String, dynamic>> mapLanguage(String hindiTerm, String context) async {
    // Mock language mapping
    await Future.delayed(const Duration(milliseconds: 300));
    
    return {
      'hindiTerm': hindiTerm,
      'englishTerm': 'English equivalent',
      'context': context,
    };
  }
}

