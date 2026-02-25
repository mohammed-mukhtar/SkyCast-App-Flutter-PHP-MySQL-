class AlertModel {
  final String headline;
  final String msgType;
  final String severity;
  final String urgency;
  final String areas;
  final String event;
  final String description;
  final String instruction;
  final String effective;
  final String expires;

  AlertModel({
    required this.headline,
    required this.msgType,
    required this.severity,
    required this.urgency,
    required this.areas,
    required this.event,
    required this.description,
    required this.instruction,
    required this.effective,
    required this.expires,
  });

  factory AlertModel.fromJson(Map<String, dynamic> json) {
    return AlertModel(
      headline: json['headline'] ?? '',
      msgType: json['msgType'] ?? '',
      severity: json['severity'] ?? '',
      urgency: json['urgency'] ?? '',
      areas: json['areas'] ?? '',
      event: json['event'] ?? '',
      description: json['desc'] ?? '', // API uses 'desc'
      instruction: json['instruction'] ?? '',
      effective: json['effective'] ?? '',
      expires: json['expires'] ?? '',
    );
  }
}
