String? validateEmail(String? value) {
  final email = value?.trim() ?? '';
  if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
    return 'Enter a valid email address.';
  }
  return null;
}

String? validateAge(String? value) {
  final age = int.tryParse(value?.trim() ?? '');
  if (age == null || age < 1) {
    return 'Enter a valid age.';
  }
  return null;
}

String? validatePhoneNumber(String? value) {
  final phone = value?.trim() ?? '';
  final digits = phone.replaceAll(RegExp(r'\D'), '');
  if (!RegExp(r'^\+?[0-9\s().-]+$').hasMatch(phone) ||
      digits.length < 7 ||
      digits.length > 15) {
    return 'Enter a valid phone number.';
  }
  return null;
}
