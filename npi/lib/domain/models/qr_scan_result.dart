class QrScanResult {
  final String rawValue;
  final String? format;
  final DateTime scannedAt;

  QrScanResult({
    required this.rawValue,
    this.format,
    DateTime? scannedAt,
  }) : scannedAt = scannedAt ?? DateTime.now();

  @override
  String toString() => 'QrScanResult(rawValue: $rawValue, format: $format)';
}