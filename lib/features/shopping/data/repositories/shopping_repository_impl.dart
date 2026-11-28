import 'package:grocer_mate/core/storage/local_storage.dart';

import '../../domain/repositories/shopping_repository.dart';
import '../models/shopping_data.dart';

class const ShoppingRepositoryImpl(final LocalStorage _storage)
    implements ShoppingRepository {
  static const _key = 'shopping_v1';

  @override
  Future<ShoppingData> read() async {
    final json = await _storage.read(_key);
    return json == null ? const ShoppingData() : ShoppingData.fromJson(json);
  }

  @override
  Future<void> write(ShoppingData data) => _storage.write(_key, data.toJson());
}
