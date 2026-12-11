import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shop_easy/features/wishlist/presentation/cubit/wishlist_cubit.dart';
import 'package:shop_easy/features/wishlist/presentation/cubit/wishlist_state.dart';
import 'package:shop_easy/features/wishlist/presentation/screens/wishlist_screen.dart';

import 'features/cart/presentation/cubit/cart_cubit.dart';
import 'features/cart/presentation/cubit/cart_state.dart';
import 'features/cart/presentation/screens/cart_screen.dart';
import 'features/products/presentation/screens/home_screen.dart';

/// The app's shell (Day 7): a bottom navigation bar with the main
/// tabs, and the current tab's screen above it.
///
/// Today there are two tabs — Home and Cart. The Wishlist tab
/// joins them on Day 8 (blueprint: Home | Cart | Wishlist); it is
/// not here yet because the Wishlist screen does not exist yet.
///
/// Two ideas to notice:
/// - [IndexedStack] keeps BOTH screens alive and just shows one.
///   Switch from Home (scrolled halfway through the grid) to Cart
///   and back, and Home is exactly where you left it — scroll
///   position, search text, everything. A plain `body: screens[i]`
///   would destroy and rebuild the hidden screen every switch.
/// - The badge on the Cart icon is a [BlocBuilder] on [CartCubit]:
///   it rebuilds by itself whenever the cart changes, even though
///   the change happened on a different screen (Product Details).
///   That only works because the Cubit lives above this shell,
///   in main.dart — see EXPLAIN-day7.md.
class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;

  // Both screens are created once and kept in the stack.
  List<Widget> get _screens => [
      const HomeScreen(),
      CartScreen(
        onContinueShopping: () => setState(() => _currentIndex = 0),
      ),
      const WishlistScreen(),
    ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _currentIndex, children: _screens),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (index) => setState(() => _currentIndex = index),
        destinations: [
          const NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),
          NavigationDestination(
            // The badge shows how many products are in the cart
            // (counting quantities). It hides itself at zero —
            // an empty cart does not need a red "0" shouting at
            // the user.
            icon: BlocBuilder<CartCubit, CartState>(
              builder: (context, state) {
                return Badge(
                  isLabelVisible: state.totalItems > 0,
                  label: Text('${state.totalItems}'),
                  child: const Icon(Icons.shopping_cart_outlined),
                );
              },
            ),
            selectedIcon: BlocBuilder<CartCubit, CartState>(
              builder: (context, state) {
                return Badge(
                  isLabelVisible: state.totalItems > 0,
                  label: Text('${state.totalItems}'),
                  child: const Icon(Icons.shopping_cart),
                );
              },
            ),
            label: 'Cart',
          ),
          NavigationDestination(
            // Same badge idea as the cart: it shows how many
            // products are saved, and hides itself at zero.
            icon: BlocBuilder<WishlistCubit, WishlistState>(
              builder: (context, state) {
                return Badge(
                  isLabelVisible: state.count > 0,
                  label: Text('${state.count}'),
                  child: const Icon(Icons.favorite_border),
                );
              },
            ),
            selectedIcon: BlocBuilder<WishlistCubit, WishlistState>(
              builder: (context, state) {
                return Badge(
                  isLabelVisible: state.count > 0,
                  label: Text('${state.count}'),
                  child: const Icon(Icons.favorite),
                );
              },
            ),
            label: 'Wishlist',
          ),
        ],
      ),
    );
  }
}
