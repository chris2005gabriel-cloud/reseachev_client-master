import "package:flutter/material.dart";
import "package:reseachev_client/models/usr.dart";
import "package:reseachev_client/services/api/gestionUsr/usr_api.dart";

class MajInfoUsr extends StatefulWidget {
  final User user;
  const MajInfoUsr({super.key, required this.user});

  @override
  State<MajInfoUsr> createState() => _MajInfoUsrState();
}

class _MajInfoUsrState extends State<MajInfoUsr> {
  late final TextEditingController _nomModifUser;

  Future<void> _save() async {
    try {
      final result = await UsrApi.updateProfile(
        nomUsr: _nomModifUser.text.trim(),
      );

      if (!mounted) return;
      if (result == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Échec de la mise à jour du profil')),
        );
        return;
      }
      Navigator.pop(context, result);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur lors de la mise à jour du profil: $e')),
      );
    }
  }

  @override
  void initState() {
    super.initState();
    _nomModifUser = TextEditingController(text: widget.user.nom);
  }

  @override
  void dispose() {
    _nomModifUser.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Modifier les informations utilisateur'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    TextFormField(
                      controller: _nomModifUser,
                      decoration: const InputDecoration(
                        border: OutlineInputBorder(),
                        labelText: 'Nom',
                        hintText: 'Entrez votre nom',
                      ),
                    ),
                    const SizedBox(height: 6),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),
            FilledButton(onPressed: _save, child: const Text('Enregistrer')),
          ],
        ),
      ),
    );
  }
}
