import '../../../../core/util/result.dart';
import '../../../../core/util/run_catching.dart';
import '../../../mapper/passcertification/pass_certification_mapper.dart';
import '../../../model/passcertification/pass_certification_model.dart';
import '../../../remote/datasource/api/passcertification/pass_certification_data_source.dart';
import '../../api/passcertification/pass_certification_repository.dart';

class PassCertificationRepositoryImpl implements PassCertificationRepository {
  const PassCertificationRepositoryImpl(this._dataSource);

  final PassCertificationDataSource _dataSource;

  @override
  Future<Result<List<PassCertificationModel>>> getRejectedCertifications() =>
      runCatchingAsync(() async {
        final response = await _dataSource.getVerificationSummary();
        return response.checkData().toRejectedModels();
      });

  @override
  Future<Result<PassCertificationDetailModel>> getCertificationDetail(
    int registrationId,
  ) => runCatchingAsync(() async {
    final response = await _dataSource.getVerificationSummary();
    final item = response.checkData().items.firstWhere(
      (item) => item.registrationId == registrationId,
      orElse: () => throw StateError('반려 내역을 찾을 수 없어요.'),
    );
    return item.toDetailModel();
  });

  @override
  Future<Result<void>> putVerificationImages(
    int registrationId,
    List<int> imageIds,
  ) => runCatchingAsync(() async {
    final response = await _dataSource.putVerificationImages(
      registrationId,
      imageIds,
    );
    response.checkNullData();
  });
}
