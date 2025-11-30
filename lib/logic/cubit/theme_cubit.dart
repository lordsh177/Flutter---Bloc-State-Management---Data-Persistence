import 'package:bloc/bloc.dart';
import 'package:meta/meta.dart';
import 'package:hive/hive.dart';
import '../../core/constants.dart';

@immutable
class ThemeState {
  final bool isDark;
  const ThemeState({required this.isDark});
}

class ThemeCubit extends Cubit<ThemeState> {
  final Box _settingsBox;

  ThemeCubit(this._settingsBox)
    : super(
        ThemeState(
          isDark:
              _settingsBox.get(Constants.themeKey, defaultValue: false) as bool,
        ),
      ) {
    // ensure initial read
  }

  Future<void> toggle() async {
    final newVal = !state.isDark;
    await _settingsBox.put(Constants.themeKey, newVal);
    emit(ThemeState(isDark: newVal));
  }
}
