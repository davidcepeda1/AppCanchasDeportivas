import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../viewmodels/cancha_viewmodel.dart';
import '../widgets/cancha_card.dart';
import 'cancha_detail_screen.dart';
import 'cancha_form_screen.dart';

class CanchasScreen extends StatefulWidget {
  const CanchasScreen({super.key});

  @override
  State<CanchasScreen> createState() => _CanchasScreenState();
}

class _CanchasScreenState extends State<CanchasScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CanchaViewModel>().loadCanchas();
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF1B5E20), Color(0xFF388E3C)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        title: Text(
          'Canchas Deportivas',
          style: GoogleFonts.poppins(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Colors.transparent,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          final vm = context.read<CanchaViewModel>();
          final created = await Navigator.push<bool>(
            context,
            MaterialPageRoute(builder: (_) => const CanchaFormScreen()),
          );
          if (created == true && mounted) {
            vm.loadCanchas();
          }
        },
        icon: const Icon(Icons.add),
        label: Text('Nueva Cancha', style: GoogleFonts.poppins()),
        backgroundColor: const Color(0xFF2E7D32),
        foregroundColor: Colors.white,
      ),
      body: Consumer<CanchaViewModel>(
        builder: (context, vm, _) {
          if (vm.errorMessage != null) {
            final msg = vm.errorMessage!;
            WidgetsBinding.instance.addPostFrameCallback((_) {
              _showError(msg);
              vm.clearError();
            });
          }

          if (vm.isLoading && vm.canchas.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          if (vm.canchas.isEmpty) {
            return _buildEmptyState();
          }

          return RefreshIndicator(
            onRefresh: vm.loadCanchas,
            child: GridView.builder(
              padding: const EdgeInsets.all(16),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 0.82,
              ),
              itemCount: vm.canchas.length,
              itemBuilder: (context, index) {
                final cancha = vm.canchas[index];
                return CanchaCard(
                  cancha: cancha,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => CanchaDetailScreen(cancha: cancha),
                    ),
                  ).then((_) => vm.loadCanchas()),
                );
              },
            ),
          );
        },
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.sports_soccer, size: 72, color: Colors.grey[400]),
          const SizedBox(height: 16),
          Text(
            'No hay canchas registradas',
            style: GoogleFonts.poppins(fontSize: 16, color: Colors.grey[600]),
          ),
          const SizedBox(height: 8),
          Text(
            'Presiona + para agregar una',
            style: GoogleFonts.poppins(fontSize: 13, color: Colors.grey[400]),
          ),
        ],
      ),
    );
  }
}
