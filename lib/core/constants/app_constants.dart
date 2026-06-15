/// Constantes globales de l'application

class AppConstants {
  // Configuration API
  static const String baseUrl = 'https://gestion-ferme-backend.onrender.com';
  static const String apiPath = '';
  static const String pythonBaseUrl = 'http://10.0.2.2:8002';

  // ── Auth ──────────────────────────────────────────────────────────────────
  static const String loginEndpoint      = '/login';
  static const String utilisateursEndpoint = '/api/utilisateurs';
  static const String utilisateursAdminEndpoint = '/api/admin/utilisateurs';
  static const String rolesAdminEndpoint        = '/api/admin/roles';
  static const String meEndpoint         = '/api/me';
  static const String tachesEndpoint     = '/api/taches';
  static const String typesTachesEndpoint= '/api/types-taches';

  // ── Animaux ───────────────────────────────────────────────────────────────
  static const String animauxEndpoint = '/api/animaux';
  /// Alias conservé pour rétro-compatibilité
  static const String animauxDisponiblesEndpoint = '/api/animaux';
  static const String animauxCountByTypeEndpoint = '/api/animaux/count-by-type';

  // ── Reproductions ─────────────────────────────────────────────────────────
  static const String reproductionsEndpoint = '/api/reproductions';
  static const String reproductionStatsEndpoint = '/api/reproductions/stats';
  static const String reproductionAlertesEndpoint = '/api/reproductions/alertes';

  // ── Pesées ────────────────────────────────────────────────────────────────
  static const String peseesEndpoint = '/api/pesees';

  // ── État de santé ─────────────────────────────────────────────────────────
  static const String etatSanteEndpoint = '/api/etat-sante';

  // ── Soins ─────────────────────────────────────────────────────────────────
  static const String soinsEndpoint = '/api/soins';
  static const String soinsTopConsommateursEndpoint = '/api/soins/top-consommateurs';

  // ── Traitements ───────────────────────────────────────────────────────────
  static const String traitementEndpoint = '/api/traitement';

  // ── Alimentation ──────────────────────────────────────────────────────────
  static const String alimentationsEndpoint = '/api/alimentations';
  static const String rationReferenceEndpoint = '/api/alimentations/ration-reference';
  static const String calculerCoutRationEndpoint = '/api/alimentations/calculer-cout';
  static const String coutsMensuelsEndpoint = '/api/alimentations/statistiques/couts-mensuels';

  // ── Ingrédients ───────────────────────────────────────────────────────────
  static const String ingredientsEndpoint = '/api/ingredients';
  static const String typeAlimentEndpoint = '/api/type-aliment';

  // ── Ventes ────────────────────────────────────────────────────────────────
  static const String createVenteEndpoint = '/api/ventes';
  static const String ventesEndpoint = '/api/ventes';
  static const String typeVentesEndpoint = '/api/typevente';

  // ── Synthèse financière ───────────────────────────────────────────────────
  static const String syntheseEndpoint = '/api/synthese';

  // ── Déplacements ──────────────────────────────────────────────────────────
  static const String deplacementsEndpoint = '/api/deplacements';

  // ── Paramètres éleveur ────────────────────────────────────────────────────
  static const String parametresEleveurEndpoint = '/api/parametres-eleveur';

  // ── Types animaux (référentiel) ───────────────────────────────────────────
  static const String typeAnimauxEndpoint = '/api/type-animaux';

  // ── Bâtiments ─────────────────────────────────────────────────────────────
  static const String batimentsEndpoint = '/api/batiments';

  // ── Boxes ─────────────────────────────────────────────────────────────────
  static const String boxesEndpoint = '/api/boxes';

  // ── Endpoints Python — Dépenses ───────────────────────────────────────────
  static const String typeDepensesEndpoint = '/expenses/types/list';
  static const String createDepenseEndpoint = '/expenses/';
  static const String depensesEndpoint = '/expenses/';
  static const String depensesStatsEndpoint = '/expenses/stats/summary';

  // ── Endpoints Python — Prédictions prix porcs ─────────────────────────────
  static const String predictPonctuelleEndpoint = '/api/predict';
  static const String predictFutureEndpoint = '/api/predict/future';

  // ── Endpoints Python — Prédictions aliments ───────────────────────────────
  // prefix "/api" ajouté dans main.py du backend Python
  static const String predictAlimentEndpoint = '/api/predict/aliment';
  static const String predictAlimentFutureEndpoint = '/api/predict/aliment/future';
  static const String alimentCategoriesEndpoint = '/api/aliments/categories';
  static const String alimentsRecentEndpoint = '/api/aliments/recent';

  // ── Endpoints Python — Alertes & KPIs ─────────────────────────────────────
  // prefix "/api" ajouté dans main.py du backend Python
  static const String advisorAlertsEndpoint  = '/api/advisor/alerts';
  static const String kpiQuestionEndpoint    = '/api/kpi/question';
  static const String kpiRawEndpoint = '/api/kpi/raw';
  static const String statsEndpoint = '/api/stats';
  static const String trendsEndpoint = '/api/trends';
  static const String opportunitesEndpoint = '/api/opportunities';

  // ── Clés de stockage ──────────────────────────────────────────────────────
  static const String tokenKey = 'auth_token';
  static const String roleKey = 'user_role';
  static const String usernameKey = 'username';

  // ── Timeouts ──────────────────────────────────────────────────────────────
  static const Duration apiTimeout = Duration(seconds: 120);
  static const Duration tokenRefreshInterval = Duration(minutes: 50);

  // ── Messages ──────────────────────────────────────────────────────────────
  static const String loginErrorMessage = 'Email ou mot de passe incorrect';
  static const String networkErrorMessage = 'Erreur de connexion au serveur';
  static const String unknownErrorMessage =
      'Une erreur inconnue s\'est produite';
}
