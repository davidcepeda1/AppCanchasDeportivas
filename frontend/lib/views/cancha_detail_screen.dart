import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../models/cancha.dart';
import '../viewmodels/cancha_viewmodel.dart';
import '../viewmodels/reserva_viewmodel.dart';
import '../widgets/reserva_card.dart';
import 'cancha_form_screen.dart';
import 'reserva_form_screen.dart';

class CanchaDetailScreen extends StatefulWidget {
  final Cancha cancha;

  const CanchaDetailScreen({super.key, required this.cancha});

  @override
  State<CanchaDetailScreen> createState() => _CanchaDetailScreenState();
}

class _CanchaDetailScreenState extends State<CanchaDetailScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ReservaViewModel>().loadReservasByCancha(widget.cancha.id);
    });
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: GoogleFonts.poppins()),
        backgroundColor: Colors.red[700],
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context) async {
    final vm = context.read<CanchaViewModel>();
    final nav = Navigator.of(context);

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text('Eliminar cancha', style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
        content: Text(
          '¿Estás seguro de eliminar "${widget.cancha.nombre}"? También se eliminarán todas sus reservas.',
          style: GoogleFonts.poppins(),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text('Eliminar', style: GoogleFonts.poppins(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      final ok = await vm.deleteCancha(widget.cancha.id);
      if (ok) nav.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final cancha = widget.cancha;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 280,
            pinned: true,
            stretch: true,
            backgroundColor: const Color(0xFF1B5E20),
            foregroundColor: Colors.white,
            iconTheme: const IconThemeData(color: Colors.white),
            actionsIconTheme: const IconThemeData(color: Colors.white),
            flexibleSpace: FlexibleSpaceBar(
              title: Text(
                cancha.nombre,
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                  color: Colors.white,
                  shadows: [const Shadow(blurRadius: 4, color: Colors.black54)],
                ),
              ),
              background: _buildHeader(cancha),
              stretchModes: const [StretchMode.zoomBackground, StretchMode.blurBackground],
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.edit, color: Colors.white),
                tooltip: 'Editar cancha',
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => CanchaFormScreen(cancha: cancha)),
                ).then((_) => setState(() {})),
              ),
              IconButton(
                icon: const Icon(Icons.delete, color: Colors.white),
                tooltip: 'Eliminar cancha',
                onPressed: () => _confirmDelete(context),
              ),
            ],
          ),
          SliverToBoxAdapter(
            child: _buildInfoCard(cancha),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Row(
                children: [
                  Text(
                    'Reservas',
                    style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const Spacer(),
                  FilledButton.icon(
                    onPressed: () async {
                      final vm = context.read<ReservaViewModel>();
                      final ok = await Navigator.push<bool>(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ReservaFormScreen(canchaId: cancha.id),
                        ),
                      );
                      if (ok == true && mounted) {
                        vm.loadReservasByCancha(cancha.id);
                      }
                    },
                    icon: const Icon(Icons.add, size: 18),
                    label: Text('Reservar', style: GoogleFonts.poppins(fontSize: 13)),
                    style: FilledButton.styleFrom(backgroundColor: const Color(0xFF2E7D32)),
                  ),
                ],
              ),
            ),
          ),
          Consumer<ReservaViewModel>(
            builder: (context, vm, child) {
              if (vm.errorMessage != null) {
                final msg = vm.errorMessage!;
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  _showError(msg);
                  vm.clearError();
                });
              }

              if (vm.isLoading) {
                return const SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.all(32),
                    child: Center(child: CircularProgressIndicator()),
                  ),
                );
              }

              if (vm.reservas.isEmpty) {
                return SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(32),
                    child: Center(
                      child: Text(
                        'No hay reservas aún.\n¡Sé el primero en reservar!',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.poppins(color: Colors.grey[500], fontSize: 14),
                      ),
                    ),
                  ),
                );
              }

              return SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) => ReservaCard(
                    reserva: vm.reservas[index],
                    onDelete: () async {
                      final ok = await vm.deleteReserva(vm.reservas[index].id);
                      if (!ok && mounted) _showError(vm.errorMessage ?? 'Error al eliminar');
                    },
                  ),
                  childCount: vm.reservas.length,
                ),
              );
            },
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 32)),
        ],
      ),
    );
  }

  Widget _buildHeader(Cancha cancha) {
    return Stack(
      fit: StackFit.expand,
      children: [
        if (cancha.imagenUrl.isNotEmpty)
          CachedNetworkImage(
            imageUrl: cancha.imagenUrl,
            fit: BoxFit.cover,
            errorWidget: (ctx, url, err) => _gradientBg(cancha),
            placeholder: (ctx, url) => _gradientBg(cancha),
          )
        else
          _gradientBg(cancha),
        Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Colors.transparent, Colors.black54],
            ),
          ),
        ),
      ],
    );
  }

  Widget _gradientBg(Cancha cancha) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF1B5E20), Color(0xFF4CAF50)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: const Center(
        child: Icon(Icons.sports_soccer, size: 80, color: Colors.white38),
      ),
    );
  }

  Widget _buildInfoCard(Cancha cancha) {
    return Card(
      margin: const EdgeInsets.all(16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 3,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _infoRow(Icons.sports, 'Tipo', cancha.tipo),
            const Divider(height: 20),
            _infoRow(
              Icons.attach_money,
              'Precio por hora',
              'S/. ${cancha.precioPorHora.toStringAsFixed(2)}',
            ),
            const Divider(height: 20),
            _infoRow(
              cancha.estaDisponible ? Icons.check_circle : Icons.cancel,
              'Estado',
              cancha.estaDisponible ? 'Disponible' : 'En mantenimiento',
              valueColor: cancha.estaDisponible ? Colors.green[700] : Colors.orange[800],
            ),
          ],
        ),
      ),
    );
  }

  Widget _infoRow(IconData icon, String label, String value, {Color? valueColor}) {
    return Row(
      children: [
        Icon(icon, color: const Color(0xFF2E7D32), size: 20),
        const SizedBox(width: 12),
        Text(label, style: GoogleFonts.poppins(color: Colors.grey[600], fontSize: 13)),
        const Spacer(),
        Text(
          value,
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w600,
            fontSize: 13,
            color: valueColor,
          ),
        ),
      ],
    );
  }
}
