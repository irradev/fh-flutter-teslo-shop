class WrongCredentialsException implements Exception {}

class InvalidTokenException implements Exception {}

class ConnectionTimeoutException implements Exception {}

class CustomException implements Exception {
  final String message;
  // final int errorCode;

  CustomException(this.message);
}
