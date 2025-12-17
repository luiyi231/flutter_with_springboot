class Invoice {
  final int? id;
  final int? clienteId;
  final int? pedidoId;
  final DateTime fecha;
  final double total;
  final Map<String, dynamic>? cliente; 

  Invoice({
    this.id,
    this.clienteId,
    this.pedidoId,
    required this.fecha,
    required this.total,
    this.cliente,
  });

  factory Invoice.fromJson(Map<String, dynamic> json) {
    return Invoice(
      id: json['id'],
      clienteId: json['clienteId'],
      pedidoId: json['pedidoId'],
      fecha: json['fecha'] != null ? DateTime.parse(json['fecha']) : DateTime.now(),
      total: (json['total'] ?? 0).toDouble(),
      cliente: json['cliente'],
    );
  }
}
