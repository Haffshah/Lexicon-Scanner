import 'package:contact_scanner/ui/utils/const/app_enums.dart';

/// Base UI state model used by all ChangeNotifier controllers.
class UIState<T> {
  final LoadingState loadingState;
  final T? data;
  final String? errorMessage;

  const UIState({
    this.loadingState = LoadingState.idle,
    this.data,
    this.errorMessage,
  });

  bool get isLoading  => loadingState == LoadingState.loading;
  bool get isSuccess  => loadingState == LoadingState.success;
  bool get isError    => loadingState == LoadingState.error;
  bool get isIdle     => loadingState == LoadingState.idle;

  UIState<T> copyWith({
    LoadingState? loadingState,
    T? data,
    String? errorMessage,
  }) {
    return UIState<T>(
      loadingState: loadingState ?? this.loadingState,
      data: data ?? this.data,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  // ─── Named constructors ───────────────────────────────────────────────────────
  UIState<T> get loading  => copyWith(loadingState: LoadingState.loading);
  UIState<T> success(T data) =>
      copyWith(loadingState: LoadingState.success, data: data);
  UIState<T> failure(String message) =>
      UIState<T>(loadingState: LoadingState.error, errorMessage: message);
}
