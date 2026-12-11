import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shop_easy/core/theme.dart';
import 'package:shop_easy/features/cart/presentation/cubit/cart_cubit.dart';
import 'package:shop_easy/features/products/data/datasources/product_remote_data_source.dart';
import 'package:shop_easy/features/products/data/repositories/product_repository_impl.dart';
import 'package:shop_easy/features/products/presentation/cubit/products_cubit.dart';
import 'package:shop_easy/features/wishlist/data/datasources/wishlist_local_data_source.dart';
import 'package:shop_easy/features/wishlist/data/repositories/wishlist_repository_impl.dart';
import 'package:shop_easy/features/wishlist/presentation/cubit/wishlist_cubit.dart';
import 'package:shop_easy/splash_screen.dart';

class ShopEasyApp extends StatelessWidget {
  const ShopEasyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          // Manual wiring, same as the Day 1 test — but now the result
          // is given to the whole app instead of a few print() calls:
          //   data source (Dio) -> repository impl -> Cubit.
          // The cascade `..loadFirstPage()` starts the first fetch the
          // moment the Cubit is created, before HomeScreen even builds.
          create:
              (_) =>
                  ProductsCubit(
                      repository: ProductRepositoryImpl(
                        remoteDataSource: ProductRemoteDataSource(),
                      ),
                    )
                    ..loadFirstPage()
                    ..loadCategories(),
        ),
        // The cart needs no wiring: no API, no database — just a
        // Cubit holding a list in memory (Day 7). If persistence
        // ever arrives, it gets wired here the same way.
        BlocProvider(create: (_) => CartCubit()),
        // The wishlist DOES have a data layer (Day 8): Hive. So it
        // is wired like ProductsCubit — data source -> repository
        // -> Cubit — and the Cubit loads its saved items itself
        // the moment it is created (see wishlist_cubit.dart).
        BlocProvider(
          create:
              (_) => WishlistCubit(
                repository: WishlistRepositoryImpl(
                  localDataSource: WishlistLocalDataSource(),
                ),
              ),
        ),
      ],
      child: ScreenUtilInit(
        designSize: const Size(375, 812),
        minTextAdapt: true,
        // Landscape fix (found by Hesham, 2026-12-09): without this,
        // ScreenUtil scales fonts by the landscape WIDTH (~2.4x the
        // 375 design width), so text explodes and chips get clipped.
        // splitScreenMode caps that width-based scaling.
        splitScreenMode: true,
        builder:
            (context, child) => MaterialApp(
              title: 'ShopEasy',
              debugShowCheckedModeBanner: false,
              theme: AppTheme.light(),
          home: const SplashScreen(),
            ),
      ),
    );
  }
}
