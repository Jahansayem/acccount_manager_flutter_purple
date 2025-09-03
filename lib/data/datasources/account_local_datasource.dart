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
    print('🗄️ HIVE_GET: Getting accounts from Hive...');
    final accounts = accountBox.values.toList();
    print('🗄️ HIVE_GET: Found ${accounts.length} accounts in Hive');
    for (var account in accounts) {
      print('   - ${account.email} (${account.id}) - ${account.accountType}');
    }
    return accounts;
  }

  @override
  Future<void> saveAccounts(List<AccountEntity> accounts) async {
    print('💾 HIVE_SAVE: Saving ${accounts.length} accounts to Hive...');
    for (var account in accounts) {
      print('   - ${account.email} (${account.id}) - ${account.accountType}');
    }
    await accountBox.clear();
    print('💾 HIVE_SAVE: Cleared existing accounts');
    await accountBox.addAll(accounts);
    print('✅ HIVE_SAVE: Saved ${accounts.length} accounts to Hive');
  }

  @override
  Future<void> clearAccounts() async {
    await accountBox.clear();
  }
}


