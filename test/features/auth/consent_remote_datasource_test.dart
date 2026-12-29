import 'package:flutter_template/core/constants/api_endpoints.dart';
import 'package:flutter_template/core/services/api_service.dart';
import 'package:flutter_template/features/auth/data/datasources/consent_remote_datasource.dart';
import 'package:flutter_template/features/auth/data/models/consent_document_model.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockApiService extends Mock implements ApiService {}

void main() {
  late _MockApiService api;
  late ConsentRemoteDataSource source;

  setUp(() {
    api = _MockApiService();
    source = ConsentRemoteDataSource(api);
  });

  test('loads the latest registration Terms and Privacy versions', () async {
    when(
      () => api.get(
        ApiEndpoints.consentCurrent,
        query: const {'context': 'registration'},
      ),
    ).thenAnswer(
      (_) async => {
        'data': {
          'enforcementEnabled': false,
          'documents': [
            {
              'type': 'terms',
              'version': 'draft-2',
              'sha256': List.filled(64, 'a').join(),
              'status': 'draft',
              'canonicalMarkdown': 'test terms body',
            },
            {
              'type': 'terms',
              'version': 'draft-1',
              'sha256': List.filled(64, 'b').join(),
              'status': 'retired',
              'canonicalMarkdown': 'retired test body',
            },
            {
              'type': 'privacy',
              'version': 'draft-4',
              'sha256': List.filled(64, 'c').join(),
              'status': 'draft',
              'canonicalMarkdown': 'test privacy body',
            },
          ],
        },
      },
    );

    final documents = await source.registrationDocuments();

    expect(documents.map((document) => document.type), ['terms', 'privacy']);
    expect(documents.map((document) => document.version), [
      'draft-2',
      'draft-4',
    ]);
  });

  test(
    'records session-authenticated acceptance with stable idempotency keys',
    () async {
      when(
        () => api.post(ApiEndpoints.consentAcceptances, any()),
      ).thenAnswer(
        (_) async => {
          'success': true,
          'data': <Object>[],
        },
      );
      final documents = <Map<String, dynamic>>[
        {
          'type': 'terms',
          'version': 'draft-2',
          'sha256': List.filled(64, 'a').join(),
          'status': 'draft',
          'canonicalMarkdown': 'test terms body',
        },
        {
          'type': 'privacy',
          'version': 'draft-4',
          'sha256': List.filled(64, 'c').join(),
          'status': 'draft',
          'canonicalMarkdown': 'test privacy body',
        },
      ].map(ConsentDocumentModel.fromJson).toList();

      await source.recordRegistrationAcceptance(
        userId: 'user-id',
        documents: documents,
      );
      await source.recordRegistrationAcceptance(
        userId: 'user-id',
        documents: documents,
      );

      final captured = verify(
        () => api.post(ApiEndpoints.consentAcceptances, captureAny()),
      ).captured;
      expect(captured, hasLength(2));
      final payload = captured.first as Map<String, dynamic>;
      expect(payload['context'], 'registration');
      expect(payload['acceptances'], [
        {
          'type': 'terms',
          'version': 'draft-2',
          'sha256': 'a' * 64,
          'accepted': true,
          'idempotencyKey': 'registration-user-id-terms',
        },
        {
          'type': 'privacy',
          'version': 'draft-4',
          'sha256': 'c' * 64,
          'accepted': true,
          'idempotencyKey': 'registration-user-id-privacy',
        },
      ]);
    },
  );

  test('does not submit a partial required document set', () async {
    final terms = ConsentDocumentModel.fromJson({
      'type': 'terms',
      'version': 'draft-2',
      'sha256': List.filled(64, 'a').join(),
      'status': 'draft',
      'canonicalMarkdown': 'test terms body',
    });

    await expectLater(
      source.recordRegistrationAcceptance(
        userId: 'user-id',
        documents: [terms],
      ),
      throwsFormatException,
    );
    verifyNever(() => api.post(ApiEndpoints.consentAcceptances, any()));
  });
}
