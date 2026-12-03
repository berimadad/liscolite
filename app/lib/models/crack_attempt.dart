class CrackAttempt {
  final int attempt;
  final String username;
  final String password;
  final bool success;
  final String? error;

  const CrackAttempt({
    required this.attempt,
    required this.username,
    required this.password,
    required this.success,
    this.error,
  });

  factory CrackAttempt.fromJson(Map<String, dynamic> j) => CrackAttempt(
    attempt: j['attempt'] as int? ?? 0,
    username: j['username'] as String? ?? '',
    password: j['password'] as String? ?? '',
    success: j['success'] as bool? ?? false,
    error: j['error'] as String?,
  );
}
