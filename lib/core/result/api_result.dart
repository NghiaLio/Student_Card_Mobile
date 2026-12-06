class ApiResult<T> {
  const ApiResult.success(T this.data)
    : errorMessage = null,
      errorCode = null,
      isSuccess = true;

  const ApiResult.failure(
    String message, {
    String? code,
  }) : data = null,
       errorMessage = message,
       errorCode = code,
       isSuccess = false;

  final T? data;
  final String? errorMessage;
  final String? errorCode;
  final bool isSuccess;
}
