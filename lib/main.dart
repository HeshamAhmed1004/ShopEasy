import 'package:flutter/material.dart';
import 'package:hive_flutter/adapters.dart';
import 'package:shop_easy/features/wishlist/data/datasources/wishlist_local_data_source.dart';
import 'package:shop_easy/shop_easy_app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  await Hive.openBox(WishlistLocalDataSource.boxName);
  runApp(const ShopEasyApp());
}
