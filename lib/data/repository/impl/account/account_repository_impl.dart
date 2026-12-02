import '../../../../core/util/result.dart';
import '../../../../core/util/run_catching.dart';
import '../../../model/account/account_model.dart';
import '../../../remote/service/mypage_service.dart';
import '../../api/account/account_repository.dart';

class AccountRepositoryImpl implements AccountRepository {
  const AccountRepositoryImpl(this._service);
  final MyPageService _service;

  @override
  Future<Result<AccountModel>> getAccount() => runCatchingAsync(() async {
    final response = await _service.getAccount();
    return response.checkData().toModel();
  });
}
