class CrackAttempt {
  final int attempt;
  final String username;
  final String password;
  final bool success;

  const CrackAttempt({
    required this.attempt,
    required this.username,
    required this.password,
    required this.success,
  });
}
