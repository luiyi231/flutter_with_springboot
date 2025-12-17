class Order {
  final int? id;
  final int? clienteId;
  final String estado;
  final DateTime fecha;
  final double total;
  final Map<String, dynamic>? cliente;

  Order({
    this.id,
    this.clienteId,
    required this.estado,
    required this.fecha,
    required this.total,
    this.cliente,
  });

  factory Order.fromJson(Map<String, dynamic> json) {
    return Order(
      id: json['id'],
      clienteId: json['clienteId'] ?? json['cliente']?['id'],
      estado: json['estado'] ?? 'PENDIENTE',
      fecha: json['fecha'] != null ? DateTime.parse(json['fecha']) : DateTime.now(),
      total: (json['total'] ?? 0).toDouble(),
      cliente: json['cliente'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'clienteId': clienteId,
      'estado': estado,
      'fecha': fecha.toIso8601String(),
      'total': total,
    };
  }
}
