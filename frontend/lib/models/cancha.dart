class Cancha {
  final int id;
  final String nombre;
  final String tipo;
  final double precioPorHora;
  final String imagenUrl;
  final bool estaDisponible;

  const Cancha({
    required this.id,
    required this.nombre,
    required this.tipo,
    required this.precioPorHora,
    required this.imagenUrl,
    required this.estaDisponible,
  });

  factory Cancha.fromJson(Map<String, dynamic> json) => Cancha(
        id: json['id'] as int,
        nombre: json['nombre'] as String,
        tipo: json['tipo'] as String,
        precioPorHora: (json['precio_por_hora'] as num).toDouble(),
        imagenUrl: json['imagen_url'] as String? ?? '',
        estaDisponible: json['esta_disponible'] as bool? ?? true,
      );

  Map<String, dynamic> toJson() => {
        'nombre': nombre,
        'tipo': tipo,
        'precio_por_hora': precioPorHora,
        'imagen_url': imagenUrl,
        'esta_disponible': estaDisponible,
      };
}
