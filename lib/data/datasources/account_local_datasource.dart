import 'package:hive/hive.dart';
import 'package:account_manager/domain/entities/account_entity.dart';

abstract class AccountLocalDataSource {
  Future<List<AccountEntity>> getAccounts();
  Future<void> saveAccounts(List<AccountEntity> accounts);
  Future<void> clearAccounts();
}

class AccountLocalDataSourceImpl implements AccountLocalDataSource {
  final Box<AccountEntity> accountBox;

  AccountLocalDataSourceImpl(this.accountBox);

  @override
  Future<List<AccountEntity>> getAccounts() async {
    return accountBox.values.toList();
  }

  @override
  Future<void> saveAccounts(List<AccountEntity> accounts) async {
    await accountBox.clear();
    await accountBox.addAll(accounts);
  }

  @override
  Future<void> clearAccounts() async {
    await accountBox.clear();
  }
}


