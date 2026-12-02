import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/util/result.dart';
import '../../../data/model/passcard/pass_card_model.dart';
import '../../mypage/mypage_riverpod.dart';

/// Android `PassCardStorageContract.State`에 대응.
class PassCardStorageState {
  const PassCardStorageState({
    this.passCards = const [],
    this.isLoaded = false,
    this.isError = false,
  });

  final List<PassCardStorageModel> passCards;
  final bool isLoaded;
  final bool isError;

  bool get isEmpty => isLoaded && !isError && passCards.isEmpty;
}

/// Android `PassCardStorageViewModel.kt`에 대응.
class PassCardStorageNotifier
    extends AutoDisposeNotifier<PassCardStorageState> {
  var _request = 0;

  var _disposed = false;

  @override
  PassCardStorageState build() {
    ref.onDispose(() => _disposed = true);
    Future.microtask(fetchPassCards);
    return const PassCardStorageState();
  }

  Future<void> fetchPassCards() async {
    final request = ++_request;
    final result = await ref
        .read(passCardRepositoryProvider)
        .getPassCardStorage();
    if (_disposed || request != _request) return;

    switch (result) {
      case Ok(:final value):
        state = PassCardStorageState(passCards: value, isLoaded: true);
      case Err():
        state = PassCardStorageState(
          passCards: state.passCards,
          isLoaded: true,
          isError: !state.isLoaded || state.isError,
        );
    }
  }
}

final passCardStorageProvider =
    NotifierProvider.autoDispose<PassCardStorageNotifier, PassCardStorageState>(
      PassCardStorageNotifier.new,
    );
