# ShopEasy 🛒

A Flutter e-commerce app built as a portfolio project, using the
[DummyJSON](https://dummyjson.com) products API (194 products).

## Screenshots

| Home | Product Details | Cart |
| --- | --- | --- |
| <img src="screenshots/home.png" width="250"> | <img src="screenshots/details.png" width="250"> | <img src="screenshots/cart.png" width="250"> |

| Wishlist | Checkout Summary |
| --- | --- |
| <img src="screenshots/wishlist.png" width="250"> | <img src="screenshots/checkout.png" width="250"> |

## Features

- Product grid with infinite-scroll pagination, categories, search, sorting, and price-range filtering
- Product details with image gallery and Hero animation
- Cart with quantity controls, live badge, and subtotal
- Wishlist saved locally with Hive (survives app restart)
- Checkout summary: subtotal, total discount, delivery fee (free ≥ $50), grand total
- Loading / error (with Retry) / empty states on every screen
- Responsive layout with flutter\_screenutil

## Tech & architecture

- **Flutter / Dart**
- **Clean Architecture** (feature-based: data / domain / presentation)
- **Cubit** (flutter\_bloc) for state management
- **Dio** for networking, **Hive** for local storage
- Money is rounded to cents at the unit price, so displayed prices and
  totals always agree (a bug I caught while testing the cart)

## How to run

```bash
flutter pub get
flutter run
```

No API key needed — DummyJSON is free.

## What I learned

- Why shared state (cart, wishlist) lives above the screens in MultiBlocProvider
- Deriving totals from state instead of storing them, so numbers can't disagree
- Translating Dio exceptions into friendly error messages in the repository — and why the data source must not wrap them in a generic `Exception` first, or the translation never runs (caught in testing: the raw "Failed host lookup" text reached the screen). One layer translates errors, the other just passes them up
- Exhaustive `switch` on enums: when a newer Dio added `transformTimeout`, Dart refused to compile until the new case was handled — the compiler forcing a decision
- Responsive sizing pitfalls (landscape scaling) and how splitScreenMode fixes them
- Making an order-confirmation dialog non-dismissible (`barrierDismissible: false` + `PopScope`), after testing showed a dismissible one let the same cart place a second order