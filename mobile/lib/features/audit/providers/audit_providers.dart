import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/models/audit_model.dart';
import '../../../data/repository/audit_repository.dart';

final auditSessionListProvider =
    FutureProvider.autoDispose<List<AuditSessionModel>>((ref) async {
  final repo = ref.read(auditRepositoryProvider);
  return repo.getSessions();
});

final auditSessionDetailProvider = FutureProvider.autoDispose
    .family<AuditSessionModel, String>((ref, id) async {
  final repo = ref.read(auditRepositoryProvider);
  return repo.getSession(id);
});
