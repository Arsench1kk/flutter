final _emailPattern = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');

String? validateEmail(String? input) {
  final email = input?.trim() ?? '';
  if (email.isEmpty) return 'Enter your email';
  return _emailPattern.hasMatch(email) ? null : 'Enter a valid email';
}
