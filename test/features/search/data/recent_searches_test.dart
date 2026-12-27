import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_template/core/services/storage_service.dart';
import 'package:flutter_template/features/auth/presentation/controllers/auth_controller.dart';
import 'package:flutter_template/features/search/data/search_suggestions.dart';
import 'package:flutter_template/shared/catalog/catalog_item.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Who is signed in, switchable from a test.
class _Account extends Notifier<String?> {
  @override
  String? build() => 'ana';

  String? get account => state;
  set account(String? id) => state = id;
}

final _account = NotifierProvider<_Account, String?>(_Account.new);

// mobile#804: recent searches belong to the account, not the phone.
void main() {
  late SharedPreferences prefs;
  late ProviderContainer container;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
    container = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        currentUserIdProvider.overrideWith((ref) => ref.watch(_account)),
      ],
    );
    addTearDown(container.dispose);
  });

  List<String> recents() =>
      [for (final s in container.read(recentSearchesProvider)) s.query];

  test('signing out clears them, so the next account starts empty', () async {
    container
        .read(recentSearchesProvider.notifier)
        .add(const SearchSuggestion(query: 'Baguio', kind: CatalogKind.venues));
    expect(recents(), ['Baguio']);

    await StorageService(prefs).clearSession();
    container.read(_account.notifier).account = 'ben';

    expect(recents(), isEmpty);
    expect(
      prefs.getKeys().where((k) => k.startsWith('search_recent_')),
      isEmpty,
    );
  });

  test('the same account keeps its searches while signed in', () {
    container
        .read(recentSearchesProvider.notifier)
        .add(const SearchSuggestion(query: 'Cebu', kind: CatalogKind.venues));

    expect(recents(), ['Cebu']);
    expect(prefs.getStringList('search_recent_v1'), ['venues|Cebu']);
  });

  test('signing out leaves what describes the phone', () async {
    await prefs.setBool('welcome_seen', true);
    await prefs.setStringList('search_recent_v1', ['venues|Iloilo']);

    await StorageService(prefs).clearSession();

    expect(prefs.getBool('welcome_seen'), isTrue);
    expect(prefs.getStringList('search_recent_v1'), isNull);
  });
}
