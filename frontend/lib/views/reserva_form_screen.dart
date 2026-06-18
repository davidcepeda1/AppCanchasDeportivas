import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../viewmodels/reserva_viewmodel.dart';

class ReservaFormScreen extends StatefulWidget {
  final int canchaId;

  const ReservaFormScreen({super.key, required this.canchaId});

  @override
  State<ReservaFormScreen> createState() => _ReservaFormScreenState();
}

class _ReservaFormScreenState extends State<ReservaFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _clienteCtrl = TextEditingController();

  DateTime? _selectedDate;
  TimeOfDay? _horaInicio;
  TimeOfDay? _horaFin;

  final DateFormat _dateFormat = DateFormat('yyyy-MM-dd');

  @override
  void dispose() {
    _clienteCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now().add(const Duration(days: 1)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: const ColorScheme.light(primary: Color(0xFF2E7D32)),
        ),
        child: child!,
      ),
    );
    if (picked != null) setState(() => _selectedDate = picked);
  }

  Future<void> _pickHoraInicio() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: const TimeOfDay(hour: 8, minute: 0),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: const ColorScheme.light(primary: Color(0xFF2E7D32)),
        ),
        child: child!,
      ),
    );
    if (picked != null) setState(() => _horaInicio = picked);
  }

  Future<void> _pickHoraFin() async {
    final initial = _horaInicio != null
        ? TimeOfDay(hour: _horaInicio!.hour + 1, minute: _horaInicio!.minute)
        : const TimeOfDay(hour: 9, minute: 0);
    final picked = await showTimePicker(
      context: context,
      initialTime: initial,
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: const ColorScheme.light(primary: Color(0xFF2E7D32)),
        ),
        child: child!,
      ),
    );
    if (picked != null) setState(() => _horaFin = picked);
  }

  String _formatTime(TimeOfDay t) =>
      '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}:00';

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    if (_selectedDate == null) {
      _showError('Selecciona una fecha');
      return;
    }
    if (_horaInicio == null) {
      _showError('Selecciona la hora de inicio');
      return;
    }
    if (_horaFin == null) {
      _showError('Selecciona la hora de fin');
      return;
    }

    final inicioMinutes = _horaInicio!.hour * 60 + _horaInicio!.minute;
    final finMinutes = _horaFin!.hour * 60 + _horaFin!.minute;
    if (finMinutes <= inicioMinutes) {
      _showError('La hora de fin debe ser posterior a la hora de inicio');
      return;
    }
    if ((finMinutes - inicioMinutes) < 60) {
      _showError('La reserva debe tener al menos 1 hora de duración');
      return;
    }

    final data = {
      'cancha_id': widget.canchaId,
      'fecha': _dateFormat.format(_selectedDate!),
      'hora_inicio': _formatTime(_horaInicio!),
      'hora_fin': _formatTime(_horaFin!),
      'nombre_cliente': _clienteCtrl.text.trim(),
    };

    final vm = context.read<ReservaViewModel>();
    final ok = await vm.createReserva(data);

    if (ok && mounted) {
      Navigator.pop(context, true);
    } else if (vm.errorMessage != null && mounted) {
      _showError(vm.errorMessage!);
      vm.clearError();
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.warning_amber_rounded, color: Colors.white),
            const SizedBox(width: 8),
            Expanded(child: Text(message, style: GoogleFonts.poppins(color: Colors.white))),
          ],
        ),
        backgroundColor: Colors.red[700],
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
        duration: const Duration(seconds: 4),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Nueva Reserva', style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
        backgroundColor: const Color(0xFF1B5E20),
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextFormField(
                controller: _clienteCtrl,
                style: GoogleFonts.poppins(),
                validator: (v) => v == null || v.trim().isEmpty ? 'Ingresa tu nombre' : null,
                decoration: _inputDecoration('Nombre del cliente', Icons.person),
              ),
              const SizedBox(height: 20),
              Text('Fecha de reserva', style: GoogleFonts.poppins(fontWeight: FontWeight.w500, color: Colors.grey[700])),
              const SizedBox(height: 8),
              _pickerTile(
                label: _selectedDate != null
                    ? _dateFormat.format(_selectedDate!)
                    : 'Seleccionar fecha',
                icon: Icons.calendar_today,
                hasValue: _selectedDate != null,
                onTap: _pickDate,
              ),
              const SizedBox(height: 20),
              Text('Horario', style: GoogleFonts.poppins(fontWeight: FontWeight.w500, color: Colors.grey[700])),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: _pickerTile(
                      label: _horaInicio != null ? _horaInicio!.format(context) : 'Hora inicio',
                      icon: Icons.access_time,
                      hasValue: _horaInicio != null,
                      onTap: _pickHoraInicio,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _pickerTile(
                      label: _horaFin != null ? _horaFin!.format(context) : 'Hora fin',
                      icon: Icons.access_time_filled,
                      hasValue: _horaFin != null,
                      onTap: _pickHoraFin,
                    ),
                  ),
                ],
              ),
              if (_horaInicio != null && _horaFin != null) ...[
                const SizedBox(height: 12),
                _buildDuracionInfo(),
              ],
              const SizedBox(height: 32),
              Consumer<ReservaViewModel>(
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
                            'Confirmar reserva',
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

  Widget _buildDuracionInfo() {
    final inicioMin = _horaInicio!.hour * 60 + _horaInicio!.minute;
    final finMin = _horaFin!.hour * 60 + _horaFin!.minute;
    final duracion = finMin - inicioMin;
    final valid = duracion >= 60;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: valid ? Colors.green[50] : Colors.red[50],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: valid ? Colors.green[300]! : Colors.red[300]!),
      ),
      child: Row(
        children: [
          Icon(
            valid ? Icons.info_outline : Icons.warning_amber_outlined,
            size: 16,
            color: valid ? Colors.green[700] : Colors.red[700],
          ),
          const SizedBox(width: 8),
          Text(
            valid
                ? 'Duración: ${duracion ~/ 60}h ${duracion % 60}min'
                : 'Mínimo 1 hora de duración',
            style: GoogleFonts.poppins(
              fontSize: 12,
              color: valid ? Colors.green[700] : Colors.red[700],
            ),
          ),
        ],
      ),
    );
  }

  Widget _pickerTile({
    required String label,
    required IconData icon,
    required bool hasValue,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        decoration: BoxDecoration(
          border: Border.all(
            color: hasValue ? const Color(0xFF2E7D32) : Colors.grey[400]!,
            width: hasValue ? 2 : 1,
          ),
          borderRadius: BorderRadius.circular(12),
          color: hasValue ? Colors.green[50] : Colors.grey[50],
        ),
        child: Row(
          children: [
            Icon(icon, size: 20, color: hasValue ? const Color(0xFF2E7D32) : Colors.grey[600]),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                label,
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  color: hasValue ? const Color(0xFF1B5E20) : Colors.grey[600],
                  fontWeight: hasValue ? FontWeight.w500 : FontWeight.normal,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(String label, IconData icon) => InputDecoration(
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
      );
}
