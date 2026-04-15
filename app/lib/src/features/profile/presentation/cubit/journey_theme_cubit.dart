import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:margalia_app/src/core/theme/journey_theme.dart';
import 'package:shared_preferences/shared_preferences.dart';

class JourneyThemeCubit extends Cubit<JourneyTheme> {
  JourneyThemeCubit({required SharedPreferences prefs})
      : _prefs = prefs,
        super(JourneyTheme.byId(prefs.getString(_key)));

  final SharedPreferences _prefs;
  static const _key = 'journey_theme_id';

  void selectTheme(JourneyTheme theme) {
    _prefs.setString(_key, theme.id);
    emit(theme);
  }
}
