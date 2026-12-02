import '../../../../core/util/result.dart';
import '../../../model/account/account_model.dart';

abstract class AccountRepository {
  Future<Result<AccountModel>> getAccount();
}
