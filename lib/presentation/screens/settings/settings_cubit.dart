import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsState {
  const SettingsState({this.heroCode = 'USD'});

  final String heroCode;

  SettingsState copyWith({String? heroCode}) =>
      SettingsState(heroCode: heroCode ?? this.heroCode);
}

class SettingsCubit extends Cubit<SettingsState> {
  SettingsCubit(this._prefs)
    : super(SettingsState(heroCode: _prefs.getString(_heroKey) ?? 'USD'));

  final SharedPreferences _prefs;

  static const _heroKey = 'settings.heroCode';

  void setHeroCode(String code) {
    _prefs.setString(_heroKey, code);
    emit(state.copyWith(heroCode: code));
  }
}
