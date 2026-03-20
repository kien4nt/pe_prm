import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../db/db_helper.dart';
import '../models/product.dart';
import './shared_prefs_provider.dart';

part 'product_notifier.g.dart';

@Riverpod(keepAlive: true)
class ProductNotifier extends _$ProductNotifier {
  final _dbHelper = DatabaseHelper.instance;
  static const _sessionKey = 'logged_in_id';

  @override
  Future<List<Product>> build() async {
    final prefs = ref.read(sharedPreferencesProvider);
    final int? userId = prefs.getInt(_sessionKey);
    return userId != null ? await _dbHelper.getProductList() : <Product>[];
  }

  Future<Product?> getOne(int id) async {
    return await _dbHelper.getProductById(id);
  }

  Future<Product?> insert(Product product) async {
    final savedProduct = await _dbHelper.insertProduct(product);
    ref.invalidateSelf();
    await future;
    return savedProduct;
  }

  Future<bool> delete(int id) async {
    bool success = await _dbHelper.deleteProduct(id);
    ref.invalidateSelf();
    await future;
    return success;
  }

  Future<Product?> edit(Product product) async {
    final savedProduct = await _dbHelper.updateProduct(product);
    ref.invalidateSelf();
    await future;
    return savedProduct;
  }
}
