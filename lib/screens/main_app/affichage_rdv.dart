import 'package:flutter/material.dart';
import 'package:reseachev_client/models/reservation.dart';
import 'package:reseachev_client/services/api/gestionRdv/rdv_api.dart';

// Ecran affichant la liste des rendez-vous de l'utilisateur
class AffichageRdv extends StatefulWidget {
  final void Function(Widget)? onNavigate;
  const AffichageRdv({super.key, this.onNavigate});

  @override
  State<AffichageRdv> createState() => _AffichageRdvState();
}

class _AffichageRdvState extends State<AffichageRdv> {
  late Future<List<Reservation>> _reservations;

  // 1. Moved to state level so they can be modified and trigger rebuilds
  int _filtreRdv = 0; // 0 = tous, 1 = aujourd'hui, 2 = à venir, 3 = passés
  String _rechercheAct = '';
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _reservations = RdvApi.rechercherReservations();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Reservation> _filtrerEtTrier(List<Reservation> reservations) {
    if (reservations.isEmpty) return [];

    final maintenant = DateTime.now();
    final nowOnly = DateTime(maintenant.year, maintenant.month, maintenant.day);

    // Filtrage
    final filtrees = reservations.where((reservation) {
      final date = reservation.datedebut;
      if (date == null) return false;

      final dateOnly = DateTime(date.year, date.month, date.day);

      // Correspondance recherche
      final correspondRecherche = (reservation.prestation ?? '')
          .toLowerCase()
          .contains(_rechercheAct.toLowerCase());

      // Correspondance filtre date
      bool correspondFiltreDate;
      switch (_filtreRdv) {
        case 1: // Aujourd'hui
          correspondFiltreDate = dateOnly == nowOnly;
          break;
        case 2: // À venir
          correspondFiltreDate = dateOnly.isAfter(nowOnly);
          break;
        case 3: // Passés
          correspondFiltreDate = dateOnly.isBefore(nowOnly);
          break;
        case 0:
        default: // Tous
          correspondFiltreDate = true;
      }

      return correspondFiltreDate && correspondRecherche;
    }).toList();

    // Tri (date puis heure)
    filtrees.sort((a, b) {
      final da = a.datedebut, db = b.datedebut;
      if (da == null && db == null) return 0;
      if (da == null) return 1;
      if (db == null) return -1;
      final c = da.compareTo(db);
      if (c != 0) return c;
      final ha = a.heuredebut, hb = b.heuredebut;
      if (ha == null || hb == null) return 0;
      return ha.compareTo(hb);
    });

    return filtrees;
  }

  Future<void> _rafraichir() async {
    final futur = RdvApi.rechercherReservations();
    setState(() => _reservations = futur);
    try {
      await futur;
    } catch (_) {}
  }

  Widget _message(IconData icone, String texte) {
    return ListView(
      children: [
        const SizedBox(height: 80),
        Icon(icone, size: 48, color: Colors.grey),
        const SizedBox(height: 12),
        Center(child: Text(texte, textAlign: TextAlign.center)),
        const SizedBox(height: 12),
        Center(
          child: TextButton.icon(
            onPressed: _rafraichir,
            icon: const Icon(Icons.refresh),
            label: const Text('Réessayer'),
          ),
        ),
      ],
    );
  }

  Widget _carteReservation(Reservation r) {
    final colors = Theme.of(context).colorScheme;
    final client = r.utilisateur;
    final nomClient = client == null
        ? null
        : '${client.prenom ?? ''} ${client.nom ?? ''}'.trim();

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: colors.primaryContainer,
          foregroundColor: colors.onPrimaryContainer,
          child: const Icon(Icons.event),
        ),
        title: Text(
          r.prestation ?? 'Prestation non renseignée',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${r.dateTexte} à ${r.heureTexte}'),
            if (nomClient != null && nomClient.isNotEmpty) Text(nomClient),
          ],
        ),
        trailing: Tooltip(
          message: r.presenceValidee
              ? 'Présence validée'
              : 'Présence non validée',
          child: Icon(
            r.presenceValidee ? Icons.check_circle : Icons.schedule,
            color: r.presenceValidee ? Colors.green : colors.outline,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Text(
            'Mes rendez-vous',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
        ),

        // --- Barre de recherche ---
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: TextField(
            controller: _searchController,
            decoration: InputDecoration(
              hintText: 'Rechercher une prestation...',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _rechercheAct.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        setState(() {
                          _searchController.clear();
                          _rechercheAct = '';
                        });
                      },
                    )
                  : null,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              isDense: true,
            ),
            onChanged: (value) {
              setState(() {
                _rechercheAct = value;
              });
            },
          ),
        ),

        // --- Filtres (Chips) ---
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: Row(
            children: [
              ChoiceChip(
                label: const Text('Tous'),
                selected: _filtreRdv == 0,
                onSelected: (selected) => setState(() => _filtreRdv = 0),
              ),
              const SizedBox(width: 8),
              ChoiceChip(
                label: const Text("Aujourd'hui"),
                selected: _filtreRdv == 1,
                onSelected: (selected) => setState(() => _filtreRdv = 1),
              ),
              const SizedBox(width: 8),
              ChoiceChip(
                label: const Text('À venir'),
                selected: _filtreRdv == 2,
                onSelected: (selected) => setState(() => _filtreRdv = 2),
              ),
              const SizedBox(width: 8),
              ChoiceChip(
                label: const Text('Passés'),
                selected: _filtreRdv == 9,
                onSelected: (selected) => setState(() => _filtreRdv = 3),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),

        // --- Liste des éléments ---
        Expanded(
          child: RefreshIndicator(
            onRefresh: _rafraichir,
            child: FutureBuilder<List<Reservation>>(
              future: _reservations,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  final msg = snapshot.error.toString().replaceFirst(
                    'Exception: ',
                    '',
                  );
                  return _message(Icons.error_outline, msg);
                }

                // Application du filtrage et du tri
                final liste = _filtrerEtTrier(snapshot.data ?? []);

                if (liste.isEmpty) {
                  return _message(
                    Icons.event_busy,
                    'Aucun rendez-vous ne correspond à vos critères.',
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.only(bottom: 12),
                  itemCount: liste.length,
                  itemBuilder: (context, index) {
                    final reservation = liste[index];
                    return _carteReservation(reservation);
                  },
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}
