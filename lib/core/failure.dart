/// A user-friendly error (Day 10 polish).
///
/// Until today the app showed Dio's raw exception on the error
/// screen — Hesham saw it himself on Day 2: "Failed host lookup:
/// 'dummyjson.com'". That is a developer message, not a user
/// message. Real apps translate technical errors into one short
/// sentence the user can act on.
///
/// How it works with zero Cubit changes: ProductsCubit already
/// stores `e.toString()` as the error text. So if the repository
/// throws a [Failure] instead of letting the DioException escape,
/// `toString()` returns the friendly [message] and the existing
/// error screen shows it automatically.
///
/// This class lives in `core/` and imports nothing — no Dio, no
/// Flutter. The translation from DioException -> Failure happens
/// in the data layer (product_repository_impl.dart), which is the
/// only layer allowed to know Dio exists.
class Failure implements Exception {
  const Failure(this.message);

  /// The sentence shown to the user. Short, honest, actionable.
  final String message;

  @override
  String toString() => message;
}
