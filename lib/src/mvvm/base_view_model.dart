import 'package:flutter/foundation.dart';

import 'view_state.dart';

/// Minimal ChangeNotifier ViewModel with a typed [ViewState].
abstract class BaseViewModel<T> extends ChangeNotifier {
  ViewState<T> _state = const ViewState.loading();

  ViewState<T> get state => _state;

  @protected
  void setState(ViewState<T> next) {
    _state = next;
    notifyListeners();
  }

  @protected
  void setReady(T data) => setState(ViewState.ready(data));

  @protected
  void setLoading() => setState(const ViewState.loading());

  @protected
  void setError(String message) => setState(ViewState.error(message));
}
