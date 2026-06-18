class Reserva {
  final int id;
  final int canchaId;
  final String fecha;
  final String horaInicio;
  final String horaFin;
  final String nombreCliente;
  final double? total;

  const Reserva({
    required this.id,
    required this.canchaId,
    required this.fecha,
    required this.horaInicio,
    required this.horaFin,
    required this.nombreCliente,
    this.total,
  });

  factory Reserva.fromJson(Map<String, dynamic> json) => Reserva(
        id: json['id'] as int,
        canchaId: json['cancha_id'] as int,
        fecha: json['fecha'] as String,
        horaInicio: json['hora_inicio'] as String,
        horaFin: json['hora_fin'] as String,
        nombreCliente: json['nombre_cliente'] as String,
        total: json['total'] != null ? (json['total'] as num).toDouble() : null,
      );

  Map<String, dynamic> toJson() => {
        'cancha_id': canchaId,
        'fecha': fecha,
        'hora_inicio': horaInicio,
        'hora_fin': horaFin,
        'nombre_cliente': nombreCliente,
      };
}
