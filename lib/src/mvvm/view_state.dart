enum ViewStatus { loading, ready, error }

class ViewState<T> {
  const ViewState({
    this.status = ViewStatus.ready,
    this.data,
    this.errorMessage,
  });

  const ViewState.loading() : this(status: ViewStatus.loading);
  const ViewState.ready(T data) : this(status: ViewStatus.ready, data: data);
  const ViewState.error(String message)
      : this(status: ViewStatus.error, errorMessage: message);

  final ViewStatus status;
  final T? data;
  final String? errorMessage;

  bool get isLoading => status == ViewStatus.loading;
  bool get isReady => status == ViewStatus.ready;
  bool get isError => status == ViewStatus.error;
}
