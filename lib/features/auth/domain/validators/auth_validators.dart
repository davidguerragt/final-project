class AuthValidators {
  AuthValidators._();

  static final RegExp _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
  static final RegExp _passwordPattern = RegExp(r'^(?=.*[A-Za-z])(?=.*\d).+$');

  static bool isEmailValid(String email) =>
      _emailPattern.hasMatch(email.trim());

  static bool isPasswordValid(String password) =>
      password.length >= 8 && _passwordPattern.hasMatch(password);
}
