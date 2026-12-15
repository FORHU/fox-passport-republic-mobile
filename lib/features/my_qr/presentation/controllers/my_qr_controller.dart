import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/features/my_qr/data/my_qr_repository.dart';
import 'package:flutter_template/features/my_qr/domain/personal_code.dart';

/// The citizen's own code. Replacing swaps it in place, so the screen shows
/// the new QR the moment the API has made it.
class MyQrController extends AsyncNotifier<PersonalCode> {
  @override
  Future<PersonalCode> build() => ref.watch(myQrRepositoryProvider).load();

  /// Whether a new code was made; the old QR is dead only when it was.
  Future<bool> replace() async {
    try {
      final fresh = await ref.read(myQrRepositoryProvider).replace();
      state = AsyncData(fresh);
      return true;
    } on Object {
      return false;
    }
  }
}

final AsyncNotifierProvider<MyQrController, PersonalCode>
    myQrControllerProvider =
    AsyncNotifierProvider.autoDispose<MyQrController, PersonalCode>(
  MyQrController.new,
);
