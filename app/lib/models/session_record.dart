class SessionRecord {
  final String id;
  final String target;
  final DateTime created;
  final String status; // active / closed
  final int findingsCount;
  final int credentialsCount;

  const SessionRecord({
    required this.id,
    required this.target,
    required this.created,
    required this.status,
    required this.findingsCount,
    required this.credentialsCount,
  });
}
