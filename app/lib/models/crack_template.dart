class CrackTemplate {
  final String loginUrl;
  final String userField;
  final String passField;
  final String successType; // "contains" | "status" | "redirect"
  final String successValue;

  const CrackTemplate({
    required this.loginUrl,
    this.userField = 'username',
    this.passField = 'password',
    this.successType = 'contains',
    this.successValue = '',
  });

  Map<String, dynamic> toJson() => {
    'user_field': userField,
    'pass_field': passField,
    'success_type': successType,
    'success_value': successValue,
  };
}
