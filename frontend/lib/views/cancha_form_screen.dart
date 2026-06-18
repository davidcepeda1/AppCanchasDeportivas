import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../models/cancha.dart';
import '../viewmodels/cancha_viewmodel.dart';

class CanchaFormScreen extends StatefulWidget {
  final Cancha? cancha;

  const CanchaFormScreen({super.key, this.cancha});

  @override
  State<CanchaFormScreen> createState() => _CanchaFormScreenState();
}

class _CanchaFormScreenState extends State<CanchaFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nombreCtrl;
  late TextEditingController _tipoCtrl;
  late TextEditingController _precioCtrl;
  late TextEditingController _imagenCtrl;
  late bool _estaDisponible;

  bool get _isEditing => widget.cancha != null;

  @override
  void initState() {
    super.initState();
    _nombreCtrl = TextEditingController(text: widget.cancha?.nombre ?? '');
    _tipoCtrl = TextEditingController(text: widget.cancha?.tipo ?? '');
    _precioCtrl = TextEditingController(
      text: widget.cancha != null ? widget.cancha!.precioPorHora.toString() : '',
    );
    _imagenCtrl = TextEditingController(text: widget.cancha?.imagenUrl ?? '');
    _estaDisponible = widget.cancha?.estaDisponible ?? true;
  }

  @override
  void dispose() {
    _nombreCtrl.dispose();
    _tipoCtrl.dispose();
    _precioCtrl.dispose();
    _imagenCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final data = {
      'nombre': _nombreCtrl.text.trim(),
      'tipo': _tipoCtrl.text.trim(),
      'precio_por_hora': double.parse(_precioCtrl.text.trim()),
      'imagen_url': _imagenCtrl.text.trim(),
      'esta_disponible': _estaDisponible,
    };

    final vm = context.read<CanchaViewModel>();
    bool ok;

    if (_isEditing) {
      ok = await vm.updateCancha(widget.cancha!.id, data);
    } else {
      ok = await vm.createCancha(data);
    }

    if (ok && mounted) {
      Navigator.pop(context, true);
    } else if (vm.errorMessage != null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(vm.errorMessage!, style: GoogleFonts.poppins()),
          backgroundColor: Colors.red[700],
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          margin: const EdgeInsets.all(16),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _isEditing ? 'Editar Cancha' : 'Nueva Cancha',
          style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color(0xFF1B5E20),
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              _buildField(
                controller: _nombreCtrl,
                label: 'Nombre de la cancha',
                icon: Icons.stadium,
                validator: (v) => v == null || v.trim().isEmpty ? 'Ingresa el nombre' : null,
              ),
              const SizedBox(height: 16),
              _buildField(
                controller: _tipoCtrl,
                label: 'Tipo (Fútbol, Tenis, etc.)',
                icon: Icons.sports,
                validator: (v) => v == null || v.trim().isEmpty ? 'Ingresa el tipo' : null,
              ),
              const SizedBox(height: 16),
              _buildField(
                controller: _precioCtrl,
                label: 'Precio por hora (S/.)',
                icon: Icons.attach_money,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return 'Ingresa el precio';
                  final parsed = double.tryParse(v.trim());
                  if (parsed == null || parsed <= 0) return 'Precio inválido (debe ser mayor a 0)';
                  return null;
                },
              ),
              const SizedBox(height: 16),
              _buildField(
                controller: _imagenCtrl,
                label: 'URL de imagen (opcional)',
                icon: Icons.image,
                keyboardType: TextInputType.url,
              ),
              const SizedBox(height: 16),
              Card(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                child: SwitchListTile(
                  title: Text('Disponible', style: GoogleFonts.poppins(fontWeight: FontWeight.w500)),
                  subtitle: Text(
                    _estaDisponible ? 'La cancha está activa' : 'En mantenimiento',
                    style: GoogleFonts.poppins(fontSize: 12),
                  ),
                  value: _estaDisponible,
                  onChanged: (v) => setState(() => _estaDisponible = v),
                  activeThumbColor: const Color(0xFF2E7D32),
                  secondary: Icon(
                    _estaDisponible ? Icons.check_circle : Icons.cancel,
                    color: _estaDisponible ? Colors.green[700] : Colors.orange[800],
                  ),
                ),
              ),
              const SizedBox(height: 28),
              Consumer<CanchaViewModel>(
                builder: (context, vm, _) => SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: FilledButton(
                    onPressed: vm.isLoading ? null : _submit,
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFF2E7D32),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: vm.isLoading
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                          )
                        : Text(
                            _isEditing ? 'Guardar cambios' : 'Crear cancha',
                            style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w600),
                          ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      validator: validator,
      style: GoogleFonts.poppins(),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: GoogleFonts.poppins(),
        prefixIcon: Icon(icon, color: const Color(0xFF2E7D32)),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey[400]!),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFF2E7D32), width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.red, width: 2),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.red, width: 2),
        ),
        filled: true,
        fillColor: Colors.grey[50],
      ),
    );
  }
}
