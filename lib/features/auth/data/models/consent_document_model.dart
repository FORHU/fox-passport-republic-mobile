class ConsentDocumentModel {
  const ConsentDocumentModel({
    required this.type,
    required this.version,
    required this.sha256,
    required this.status,
    required this.canonicalMarkdown,
  });

  factory ConsentDocumentModel.fromJson(Map<String, dynamic> json) {
    final type = json['type'];
    final version = json['version'];
    final sha256 = json['sha256'];
    final status = json['status'];
    final canonicalMarkdown = json['canonicalMarkdown'];
    if (type is! String ||
        version is! String ||
        sha256 is! String ||
        status is! String ||
        canonicalMarkdown is! String) {
      throw const FormatException('The consent document is incomplete.');
    }
    return ConsentDocumentModel(
      type: type,
      version: version,
      sha256: sha256,
      status: status,
      canonicalMarkdown: canonicalMarkdown,
    );
  }

  final String type;
  final String version;
  final String sha256;
  final String status;
  final String canonicalMarkdown;
}
