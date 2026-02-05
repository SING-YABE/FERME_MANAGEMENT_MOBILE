/// Constantes globales de l'application

class AppConstants {
  // Configuration API
  static const String baseUrl = 'http://10.0.2.2:8080';
  static const String apiPath = '';
  static const String pythonBaseUrl = 'http://10.0.2.2:8000';

  // Endpoints
  static const String loginEndpoint = '/login';
  static const String reproductionStatsEndpoint = '/api/reproductions/stats';

  // Ventes
  static const String createVenteEndpoint = '/api/ventes';
  static const String typeVentesEndpoint = '/api/typevente';
  static const String animauxDisponiblesEndpoint = '/api/animaux';

  // Endpoints Python
  static const String typeDepensesEndpoint = '/expenses/types/list';
  static const String createDepenseEndpoint = '/expenses/';

  // Endpoints Prédictions
  static const String predictPonctuelleEndpoint = '/api/predict';
  static const String predictFutureEndpoint = '/api/predict/future';

  // Clés de stockage
  static const String tokenKey = 'auth_token';
  static const String roleKey = 'user_role';
  static const String usernameKey = 'username';

  // Timeouts
  static const Duration apiTimeout = Duration(seconds: 30);
  static const Duration tokenRefreshInterval = Duration(minutes: 50);

  // Messages
  static const String loginErrorMessage = 'Email ou mot de passe incorrect';
  static const String networkErrorMessage = 'Erreur de connexion au serveur';
  static const String unknownErrorMessage =
      'Une erreur inconnue s\'est produite';
}
