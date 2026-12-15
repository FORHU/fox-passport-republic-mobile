import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/constants/api_endpoints.dart';
import 'package:flutter_template/core/services/api_service.dart';
import 'package:flutter_template/features/auth/presentation/controllers/auth_controller.dart';
import 'package:flutter_template/features/my_qr/domain/personal_code.dart';

/// The signed-in citizen's own personal code (api#605).
class MyQrRepository {
  MyQrRepository(this._api);

  final ApiService _api;

  Future<PersonalCode> load() async =>
      PersonalCode.fromJson(await _api.get(ApiEndpoints.personalCodeMe));

  /// A new code; the old one stops working at once.
  Future<PersonalCode> replace() async =>
      PersonalCode.fromJson(await _api.post(ApiEndpoints.personalCodeReplace));
}

final myQrRepositoryProvider = Provider<MyQrRepository>(
  (ref) => MyQrRepository(ref.watch(apiServiceProvider)),
);
