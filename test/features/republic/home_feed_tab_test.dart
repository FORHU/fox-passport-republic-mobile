import 'package:flutter_template/core/constants/api_endpoints.dart';
import 'package:flutter_template/core/services/api_service.dart';
import 'package:flutter_template/features/republic/data/republic_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

/// mobile#748, api#871: Home's narrowed grid is its own feed, filtered on the
/// server by category and words.

class _MockApi extends Mock implements ApiService {}

void main() {
  test('nothing narrowing it is the plain feed', () {
    expect(RepublicRepository.homeTab(), isNull);
    expect(RepublicRepository.homeTab(search: '  '), isNull);
  });

  test('categories and words become the feed query, not a tab', () async {
    final api = _MockApi();
    when(() => api.get(any(), query: any(named: 'query'))).thenAnswer(
      (_) async => {'data': <Object>[], 'nextCursor': null},
    );
    final tab = RepublicRepository.homeTab(
      categories: ['mc', 'dj'],
      search: ' kids party & more ',
    );
    await RepublicRepository(api).feed(tab: tab, search: 'ignored');

    final query = verify(
      () => api.get(ApiEndpoints.feed, query: captureAny(named: 'query')),
    ).captured.single as Map<String, dynamic>;
    expect(query['categories'], 'mc,dj');
    expect(query['search'], 'kids party & more');
    expect(query.containsKey('tab'), isFalse);
  });
}
