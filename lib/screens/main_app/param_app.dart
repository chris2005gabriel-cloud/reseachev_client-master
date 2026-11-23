import 'package:flutter/material.dart';
import 'package:reseachev_client/models/usr.dart';
import 'package:reseachev_client/screens/gestion_utilisateur/modification_info_user.dart';
import 'package:reseachev_client/services/api/gestionUsr/usr_api.dart';
import 'package:reseachev_client/utils/gestion_theme.dart';
import 'package:reseachev_client/widgets/info_user/user_infocard.dart';


// Ecran de paramètres de l'application
class ParamApp extends StatefulWidget {
  const ParamApp({super.key});

  @override
  State<ParamApp> createState() => _ParamAppState();
}

class _ParamAppState extends State<ParamApp> {
   User? me;
   bool _chargement = true;
   bool light = false;

  @override
  void initState() {
    super.initState();
    light = themeController.value == ThemeMode.light;
    _chargerUtilisateur();
  }

  // Récupère les infos de l'utilisateur connecté via l'API (/mobile/me)
  Future<void> _chargerUtilisateur() async {
    User? user;
    try {
      user = await UsrApi.rechercherInfoUsr();
    } catch (_) {
      user = null;
    }
    if (!mounted) return;
    setState(() {
      me = user;
      _chargement = false;
    });
  }

  // Ouvre l'écran de modification puis met à jour l'affichage
  Future<void> _modifierUtilisateur() async {
    if (me == null) return;
    final User? modifie = await Navigator.push<User>(
      context,
      MaterialPageRoute(builder: (_) => MajInfoUsr(user: me!)),
    );
    if (modifie != null && mounted) {
      setState(() => me = modifie);
    }
  }

  Widget _carteUtilisateur() {
    if (_chargement) {
      return const Padding(
        padding: EdgeInsets.all(24),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    if (me == null) {
      return Card(
        margin: const EdgeInsets.all(12),
        child: ListTile(
          leading: const Icon(Icons.error_outline),
          title: const Text('Impossible de récupérer vos informations'),
          trailing: IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              setState(() => _chargement = true);
              _chargerUtilisateur();
            },
          ),
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.all(12),
      child: UserInfoCard(user: me!, onEdit: _modifierUtilisateur),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: double.infinity,
      child: Column(
        children: <Widget>[          
          Expanded(
            child: ListView(
              children: [
                 _carteUtilisateur(),
                 Card(
                  margin: EdgeInsets.all(12),
                  child: 
                  Padding(
                    padding: EdgeInsets.all(16),
                    child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                        Text('Gestion des paramètres de l\'application',
                        style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),),
                        SizedBox(height: 8),

                        
                    ],
                    ),
                  ),
                ),      
                Card(
                  margin: EdgeInsets.all(12),
                  child: 
                  Padding(
                    padding: EdgeInsets.all(16),
                    child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                        Text(light ? 'Passer en mode sombre' : 'Passer en mode clair',
                        style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),),
                        SizedBox(height: 8),
                        
                           Switch(
                            value: light, 
                            onChanged: (bool value) {
                              setState(() {
                                light = value;
                              });
                              // Appelle le contrôleur de thème pour changer le thème
                              themeController.toggleTheme();
                            },
                          ),
                        
                    ],
                    ),
                  ),
                ),
                    
              ],
            ),
          ),
          
        ],
      ),
    );
  }
}