class Failure {
  final String message;
  final int? statusCode;
  final Map<String, dynamic> data;
  final bool retryable;

  Failure(this.message, this.statusCode, this.data, {this.retryable = false});

  @override
  String toString() {
    return 'Failure(message: $message, statusCode: $statusCode, data: $data)';
  }
}
