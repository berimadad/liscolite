class ForgePacketResult {
  final int index;
  final String protocol;
  final int dstPort;
  final bool sent;
  final String? response;

  const ForgePacketResult({
    required this.index,
    required this.protocol,
    required this.dstPort,
    required this.sent,
    this.response,
  });
}
