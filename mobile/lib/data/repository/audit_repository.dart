import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/audit_model.dart';
import '../remote/api_service.dart';
import 'auth_repository.dart';

final auditRepositoryProvider = Provider<AuditRepository>((ref) {
  return AuditRepository(ref.read(apiServiceProvider));
});

class AuditRepository {
  final ApiService _api;

  AuditRepository(this._api);

  Future<List<AuditSessionModel>> getSessions({int page = 0}) =>
      _api.getAuditSessions(page: page);

  Future<AuditSessionModel> getSession(String id) => _api.getAuditSession(id);

  Future<AuditSessionModel> createSession(Map<String, dynamic> data) =>
      _api.createAuditSession(data);

  Future<AuditSessionModel> recordCount(
          String sessionId, Map<String, dynamic> data) =>
      _api.recordAuditCount(sessionId, data);

  Future<AuditSessionModel> submitForReview(String sessionId) =>
      _api.submitAuditForReview(sessionId);

  Future<AuditSessionModel> approveSession(String sessionId) =>
      _api.approveAuditSession(sessionId);
}
