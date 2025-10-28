import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:omra_track/providers/auth_provider.dart';
import 'package:omra_track/widgets/custom_card.dart';
import 'package:omra_track/widgets/qr_scanner_dialog.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Omra Track'),
        actions: [
          Consumer<AuthProvider>(
            builder: (context, authProvider, child) {
              if (authProvider.currentUser?.isAdmin == true) {
                return IconButton(
                  icon: const Icon(Icons.admin_panel_settings),
                  onPressed: () {
                    Navigator.pushNamed(context, '/admin');
                  },
                );
              }
              return const SizedBox.shrink();
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              final authProvider = Provider.of<AuthProvider>(context, listen: false);
              await authProvider.signOut();
              Navigator.pushReplacementNamed(context, '/login');
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Logo et présentation
            Center(
              child: Column(
                children: [
                  Container(
                    width: 120,
                    height: 120,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(60),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 10,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(60),
                      child: Image.asset(
                        'assets/images/logo.png',
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'Bienvenue sur Omra Track',
                    style: Theme.of(context).textTheme.headlineMedium,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Votre compagnon de voyage pour un pèlerinage en toute sécurité',
                    style: Theme.of(context).textTheme.bodyMedium,
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 40),
            
            // Section Circuits disponibles
            Text(
              'Circuits disponibles',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 16),
            CustomCard(
              child: ListTile(
                leading: const Icon(Icons.flight_takeoff, size: 32),
                title: const Text('Circuit Omra Premium'),
                subtitle: const Text('15 jours - Médine et La Mecque'),
                trailing: const Icon(Icons.arrow_forward_ios),
                onTap: () {
                  // Navigation vers les détails du circuit
                },
              ),
            ),
            CustomCard(
              child: ListTile(
                leading: const Icon(Icons.location_city, size: 32),
                title: const Text('Circuit Omra Classique'),
                subtitle: const Text('10 jours - La Mecque'),
                trailing: const Icon(Icons.arrow_forward_ios),
                onTap: () {
                  // Navigation vers les détails du circuit
                },
              ),
            ),
            
            const SizedBox(height: 30),
            
            // Actions principales
            Text(
              'Actions rapides',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 16),
            
            // Bouton Trouver mon groupe
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  _showGroupJoinOptions(context);
                },
                icon: const Icon(Icons.group_add),
                label: const Text('Trouver mon groupe'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
              ),
            ),
            
            const SizedBox(height: 16),
            
            // Bouton Numéros utiles
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () {
                  Navigator.pushNamed(context, '/contacts');
                },
                icon: const Icon(Icons.phone),
                label: const Text('Numéros utiles'),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
              ),
            ),
            
            const SizedBox(height: 30),
            
            // Informations de l'agence
            CustomCard(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'À propos de notre agence',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Nous organisons des voyages spirituels depuis plus de 15 ans. '
                      'Notre équipe expérimentée vous accompagne pour un pèlerinage '
                      'inoubliable en toute sécurité.',
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        const Icon(Icons.verified, color: Colors.green),
                        const SizedBox(width: 8),
                        const Text('Agence certifiée'),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Icon(Icons.support_agent, color: Colors.blue),
                        const SizedBox(width: 8),
                        const Text('Support 24h/24'),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showGroupJoinOptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Rejoindre un groupe',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 24),
            
            // Option Scanner QR
            CustomCard(
              onTap: () {
                Navigator.pop(context);
                _showQRScanner(context);
              },
              child: const ListTile(
                leading: Icon(Icons.qr_code_scanner, size: 32),
                title: Text('Scanner le QR Code'),
                subtitle: Text('Scannez le code fourni par votre guide'),
              ),
            ),
            
            const Divider(),
            
            // Option Code manuel
            CustomCard(
              onTap: () {
                Navigator.pop(context);
                _showManualCodeEntry(context);
              },
              child: const ListTile(
                leading: Icon(Icons.keyboard, size: 32),
                title: Text('Saisir le code'),
                subtitle: Text('Saisissez le code de votre groupe manuellement'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showQRScanner(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => const QRScannerDialog(),
    );
  }

  void _showManualCodeEntry(BuildContext context) {
    final TextEditingController codeController = TextEditingController();
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Code du groupe'),
        content: TextField(
          controller: codeController,
          decoration: const InputDecoration(
            labelText: 'Code du groupe',
            hintText: 'Entrez le code fourni par votre guide',
          ),
          textCapitalization: TextCapitalization.characters,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () {
              if (codeController.text.isNotEmpty) {
                Navigator.pop(context);
                _joinGroup(context, codeController.text);
              }
            },
            child: const Text('Rejoindre'),
          ),
        ],
      ),
    );
  }

  void _joinGroup(BuildContext context, String groupCode) {
    // TODO: Implémenter la logique de rejoindre un groupe
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Tentative de rejoindre le groupe: $groupCode'),
        backgroundColor: Colors.green,
      ),
    );
    
    // Rediriger vers la carte après avoir rejoint le groupe
    Navigator.pushNamed(context, '/map');
  }
}

