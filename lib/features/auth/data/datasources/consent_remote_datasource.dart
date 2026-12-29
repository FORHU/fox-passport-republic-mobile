import 'package:flutter_template/core/constants/api_endpoints.dart';
import 'package:flutter_template/core/services/api_service.dart';
import 'package:flutter_template/features/auth/data/models/consent_document_model.dart';

class ConsentRemoteDataSource {
  const ConsentRemoteDataSource(this._api);

  final ApiService _api;

  Future<List<ConsentDocumentModel>> registrationDocuments() async {
    final response = await _api.get(
      ApiEndpoints.consentCurrent,
      query: const {'context': 'registration'},
    );
    final data = response is Map ? response['data'] : null;
    final rows = data is Map ? data['documents'] : null;
    if (rows is! List) {
      throw const FormatException('The consent document list is unavailable.');
    }

    final latestByType = <String, ConsentDocumentModel>{};
    for (final row in rows) {
      if (row is! Map) continue;
      final document = ConsentDocumentModel.fromJson(
        row.cast<String, dynamic>(),
      );
      if ((document.type == 'terms' || document.type == 'privacy') &&
          document.status != 'retired') {
        latestByType.putIfAbsent(document.type, () => document);
      }
    }
    return [
      if (latestByType['terms'] case final terms?) terms,
      if (latestByType['privacy'] case final privacy?) privacy,
    ];
  }

  Future<void> recordRegistrationAcceptance({
    required String userId,
    required List<ConsentDocumentModel> documents,
  }) async {
    if (documents.length != 2 ||
        !documents.any((document) => document.type == 'terms') ||
        !documents.any((document) => document.type == 'privacy')) {
      throw const FormatException(
        'Current Terms and Privacy document versions are required.',
      );
    }
    await _api.post(ApiEndpoints.consentAcceptances, {
      'context': 'registration',
      'acceptances': [
        for (final document in documents)
          {
            'type': document.type,
            'version': document.version,
            'sha256': document.sha256,
            'accepted': true,
            'idempotencyKey': 'registration-$userId-${document.type}',
          },
      ],
    });
  }
}
