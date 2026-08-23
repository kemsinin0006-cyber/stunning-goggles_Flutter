import 'package:flutter/material.dart';

/// Polaris Code Language localization utility class
class PolarisCodeLanguage {
  static String currentLanguage = 'en';

  static final Map<String, Map<String, String>> _localizedValues = {
    'en': {
      'home_title': 'Dashboard Overview',
      'search_placeholder': 'Search features, analytics, or users...',
      'nav_home': 'Home Overview',
      'nav_analytics': 'Analytics & Reports',
      'nav_messages': 'Messages & Alerts',
      'nav_settings': 'System Settings',
      'nav_profile': 'User Profile',
      'nav_logout': 'Sign Out',
      'filter_title': 'Filter Dashboard Data',
      'quick_actions': 'Quick Actions',
      'active_projects': 'Active Projects',
      'revenue_growth': 'Monthly Revenue',
      'team_members': 'Team Members',
      'system_status': 'System Status: Operational',
      'refresh_success': 'Dashboard refreshed successfully',
      'apply_filters': 'Apply Filters',
      'reset_filters': 'Reset Filters',
    },
    'es': {
      'home_title': 'Visión General del Panel',
      'search_placeholder': 'Buscar funciones, análisis o usuarios...',
      'nav_home': 'Inicio',
      'nav_analytics': 'Análisis y Reportes',
      'nav_messages': 'Mensajes y Alertas',
      'nav_settings': 'Configuración del Sistema',
      'nav_profile': 'Perfil de Usuario',
      'nav_logout': 'Cerrar Sesión',
      'filter_title': 'Filtrar Datos del Panel',
      'quick_actions': 'Acciones Rápidas',
      'active_projects': 'Proyectos Activos',
      'revenue_growth': 'Ingresos Mensuales',
      'team_members': 'Miembros del Equipo',
      'system_status': 'Estado del Sistema: Operativo',
      'refresh_success': 'Panel actualizado con éxito',
      'apply_filters': 'Aplicar Filtros',
      'reset_filters': 'Restablecer Filtros',
    },
  };

  /// Translate a key to current language string
  static String get(String key) {
    final Map<String, String>? langMap = _localizedValues[currentLanguage];
    if (langMap != null && langMap.containsKey(key)) {
      return langMap[key]!;
    }
    return _localizedValues['en']?[key] ?? key;
  }
}
