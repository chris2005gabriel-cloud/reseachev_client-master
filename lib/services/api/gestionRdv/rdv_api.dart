import 'dart:convert';
import 'dart:async';

import 'package:http/http.dart' as http;
import 'package:reseachev_client/models/reservation.dart';
import 'package:reseachev_client/services/api/config.dart';
import 'package:reseachev_client/services/gestion_token/token.dart';

//classe permettant de gérer les appels à l'API pour les rendez-vous (réservations)

class RdvApi {
  // Récupère la liste des réservations de l'utilisateur connecté
  // Lève une exception si l'utilisateur n'est pas connecté ou si l'API répond en erreur
  static Future<List<Reservation>> rechercherReservations() async {
    final token = await GestionToken.getToken();
    if (token == null || token.isEmpty) {
      throw Exception('Veuillez vous connecter pour voir vos rendez-vous.');
    }

    final response = await http
        .get(
          Uri.parse('${AppConfig.apiBaseUrl}/mobile/me/reservations'),
          headers: {
            'accept': 'application/json',
            'Authorization': 'Bearer $token',
          },
        )
        .timeout(const Duration(seconds: 45));

    if (response.statusCode == 401) {
      throw Exception('Session expirée, veuillez vous reconnecter.');
    }
    if (response.statusCode != 200) {
      throw Exception('Erreur serveur (${response.statusCode})');
    }

    final raw = jsonDecode(response.body);
    // L'API peut renvoyer la liste directement ou dans 'reservations' / 'data'
    final liste = raw is List
        ? raw
        : (raw is Map<String, dynamic>
              ? (raw['reservations'] ?? raw['data'] ?? [])
              : []);
    if (liste is! List) return [];

    return liste
        .whereType<Map<String, dynamic>>()
        .map(Reservation.fromJson)
        .toList();
  }
}
