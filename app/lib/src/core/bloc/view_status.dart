enum ViewStatus {
  initial,
  loading,
  success,
  failure;

  bool get isLoading => this == ViewStatus.loading;
}
