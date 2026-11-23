import 'package:flutter/material.dart';
import 'package:reseachev_client/screens/gestion_utilisateur/log_user.dart';
import 'package:reseachev_client/screens/main_app/accueil_app.dart';
import 'package:reseachev_client/screens/main_app/affichage_rdv.dart';
import 'package:reseachev_client/screens/main_app/param_app.dart';
import 'package:reseachev_client/services/gestion_token/token.dart';
import 'package:reseachev_client/widgets/app_bar.dart';
import 'package:reseachev_client/widgets/bottom_bar.dart';

class PageLogP extends StatefulWidget {
  const PageLogP({super.key});

  @override
  State<PageLogP> createState() => _PageLogPState();
}

class _PageLogPState extends State<PageLogP> {
  // Index pour la navigation
  int currentPageIndex = 0;
  Widget? currentBody;

  @override
  void initState() {
    super.initState();
    currentBody = Accueil(onNavigate: afficherNouvellePage);
  }

  void afficherNouvellePage(Widget nouvellePage) {
    setState(() {
      currentBody = nouvellePage;
    });
  }

  // Méthode pour empecher de visuallier les pages si l'utilisateur n'est pas connecté
  Future<void> _onDestinationSelected(int index) async {
    /*if (index == 1) {
      final autorise = await GestionToken.isLogged();
      if (!autorise && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Veuillez vous connecter pour accéder à l'application."),
          ),
        );
        return;
      }
    }*/
    // Mise à jour du corps de la page
    setState(() {
      currentPageIndex = index;
      switch (index) {
        case 0:
          currentBody = Accueil(onNavigate: afficherNouvellePage);
          break;
        case 1:
          currentBody = AffichageRdv(onNavigate: afficherNouvellePage);
          break;
        case 2:
          currentBody = const ParamApp();
          break;
        default:
          currentBody = const Center(child: Text('Page introuvable'));
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Appel de l'AppBar personnalisée
      appBar: AppBarPrincipal(
        actions: <Widget>[
          FutureBuilder<bool>(
            future: GestionToken.isLogged(),
            builder: (context, snapshot) {
              // Empêche un affichage temporaire
              if (snapshot.connectionState == ConnectionState.waiting) {
                return Container();
              }
              // Affiche le bouton de déconnexion si l'utilisateur est connecté
              if (snapshot.data == true) {
                return IconButton(
                  icon: const Icon(Icons.logout),
                  onPressed: () {
                    GestionToken.logout();
                    setState(() {});
                  },
                );
              }
              // Affiche le bouton de connexion si l'utilisateur n'est pas connecté
              return IconButton(
                icon: const Icon(Icons.perm_identity),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => LoginUtilisateur()),
                  );
                },
              );
            },
          ),
        ],
      ),

      // Affichage du corps de la page
      body: SafeArea(
        child: currentBody ?? const Center(child: Text('Page introuvable')),
      ),
      // Appel de la barre de navigation en bas personnalisée
      bottomNavigationBar: BottomNavbar(
        currentIndex: currentPageIndex,
        onDestinationSelected: _onDestinationSelected,
      ),
    );
  }
}
