enum MitmFlowKind { request, credential, injected, dnsSpoof, dropped }

class MitmFlow {
  final DateTime time;
  final MitmFlowKind kind;
  final String summary;

  MitmFlow({required this.time, required this.kind, required this.summary});
}
