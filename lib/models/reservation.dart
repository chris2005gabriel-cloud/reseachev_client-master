//dataclass Reservation

import 'package:reseachev_client/models/usr.dart';

class Reservation {
  final String idreservation;
  final DateTime? datedebut;
  final DateTime? heuredebut;
  final dynamic validationpresence;
  final String? prestation;
  final User? utilisateur;

  Reservation({
    required this.idreservation,
    required this.datedebut,
    required this.heuredebut,
    required this.validationpresence,
    required this.prestation,
    required this.utilisateur,
  });

  factory Reservation.fromJson(Map<String, dynamic> json) {
    DateTime? parseDateFr(dynamic value) {
      if (value == null) return null;
      final raw = value.toString().trim();
      if (raw.isEmpty) return null;

      final parts = raw.split('/');
      if (parts.length != 3) return DateTime.tryParse(raw);

      final jour = int.tryParse(parts[0]);
      final mois = int.tryParse(parts[1]);
      final annee = int.tryParse(parts[2]);
      if (jour == null || mois == null || annee == null) return null;
      return DateTime(annee, mois, jour);
    }

    DateTime? parseHeure(dynamic value) {
      if (value == null) return null;
      final raw = value.toString().trim();
      if (raw.isEmpty) return null;

      final parts = raw.split(':');
      if (parts.length < 2) return DateTime.tryParse(raw);

      final heure = int.tryParse(parts[0]);
      final minute = int.tryParse(parts[1]);
      if (heure == null || minute == null) return null;
      return DateTime(2000, 1, 1, heure, minute);
    }

    final utilisateurOuClient = json['utilisateur'] ?? json['client'];

    return Reservation(
      idreservation: (json['idreservation'] ?? '').toString(),
      datedebut: parseDateFr(json['datedebut']),
      heuredebut: parseHeure(json['heuredebut']),
      validationpresence: json['validationpresence'],
      prestation: json['prestation']?.toString(),
      utilisateur: utilisateurOuClient is Map<String, dynamic>
          ? User.fromJson(utilisateurOuClient)
          : null,
    );
  }

  // Indique si la présence a été validée (l'API peut renvoyer bool, int ou String)
  bool get presenceValidee {
    final v = validationpresence;
    if (v is bool) return v;
    if (v is num) return v != 0;
    if (v is String) {
      final s = v.trim().toLowerCase();
      return s == '1' || s == 'true' || s == 'oui';
    }
    return false;
  }

  // Formatage de la date au format jj/mm/aaaa
  String get dateTexte {
    final d = datedebut;
    if (d == null) return 'Date inconnue';
    String deux(int n) => n.toString().padLeft(2, '0');
    return '${deux(d.day)}/${deux(d.month)}/${d.year}';
  }

  // Formatage de l'heure au format hh:mm
  String get heureTexte {
    final h = heuredebut;
    if (h == null) return '--:--';
    String deux(int n) => n.toString().padLeft(2, '0');
    return '${deux(h.hour)}:${deux(h.minute)}';
  }
}
