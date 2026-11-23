import 'package:flutter/material.dart';
import 'package:reseachev_client/models/usr.dart';
import 'package:reseachev_client/widgets/info_user/info_ligne_user.dart';

class UserInfoCard extends StatelessWidget {
  final User user;
  final Future<void> Function() onEdit;
  const UserInfoCard({super.key, required this.user, required this.onEdit});

    String get _initials {
    final p = (user.prenom != null && user.prenom!.isNotEmpty) ? user.prenom!.substring(0, 1) : '';
    final n = (user.nom != null && user.nom!.isNotEmpty) ? user.nom!.substring(0, 1) : '';
    return (p + n).toUpperCase();
    }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
      return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                FilledButton.tonalIcon(
                onPressed: () {
                   onEdit();
                  },
                icon: const Icon(Icons.edit_outlined),
                label: const Text('Modifier'),
                ),
              ],
            ),
            CircleAvatar(
              radius: 36,
              backgroundColor: colors.primary,
              foregroundColor: colors.onPrimary,
              child: Text(_initials, style: const TextStyle(fontSize: 24)),
            ),
            const SizedBox(height: 12),
            InfoLigneUser(icone: Icons.person, label: 'Prénom', valeur: user.prenom ?? ''),
            InfoLigneUser( label: 'Nom', valeur: user.nom ?? ''),
            const Divider(height: 24),
            InfoLigneUser(icone: Icons.email_outlined, label: 'Email', valeur: user.email ?? ''),            
          ],
        ),
      ),
    );
  }
}