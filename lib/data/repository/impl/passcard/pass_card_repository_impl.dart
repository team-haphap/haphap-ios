import '../../../../core/util/result.dart';
import '../../../../core/util/run_catching.dart';
import '../../../mapper/passcard/pass_card_mapper.dart';
import '../../../model/passcard/pass_card_model.dart';
import '../../../remote/datasource/api/passcard/pass_card_data_source.dart';
import '../../api/passcard/pass_card_repository.dart';

const _pageSize = 50;

class PassCardRepositoryImpl implements PassCardRepository {
  const PassCardRepositoryImpl(this._dataSource);

  final PassCardDataSource _dataSource;

  @override
  Future<Result<List<PassCardStorageModel>>> getPassCardStorage() =>
      runCatchingAsync(() async {
        final cards = <PassCardStorageModel>[];
        // 서버가 마지막 페이지라고 알려줄 때까지 모두 읽는다.
        for (var page = 0; ; page++) {
          final response = await _dataSource.getPassCardStorage(
            page: page,
            size: _pageSize,
          );
          final data = response.checkData();
          cards.addAll(data.cards.map((dto) => dto.toModel()));
          if (data.isLast || data.cards.isEmpty) break;
        }
        return cards;
      });

  @override
  Future<Result<PassCardDetailModel>> getPassCardDetail(int registrationId) =>
      runCatchingAsync(() async {
        final response = await _dataSource.getPassCardDetail(registrationId);
        return response.checkData().toModel();
      });

  @override
  Future<Result<List<PassCardUnconfirmedModel>>> getUnconfirmedPassCards() =>
      runCatchingAsync(() async {
        final response = await _dataSource.getUnconfirmedPassCards();
        return [
          for (final item in response.checkData())
            if (item.approvedAt case final approvedAt?
                when item.registrationId > 0)
              PassCardUnconfirmedModel(
                registrationId: item.registrationId,
                approvedAt: approvedAt,
                confirmed: item.confirmed,
              ),
        ];
      });

  @override
  Future<Result<void>> patchPassCardConfirm(int registrationId) =>
      runCatchingAsync(() => _dataSource.patchPassCardConfirm(registrationId));
}
