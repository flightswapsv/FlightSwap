import 'package:flutter/material.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';

class ThemeCubit extends HydratedCubit<ThemeMode> {
  ThemeCubit() : super(ThemeMode.system);
  void setTheme(ThemeMode mode) => emit(mode);
  void toggle() =>
      emit(state == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark);
  @override
  ThemeMode? fromJson(Map<String, dynamic> json) {
    final value = json['theme'] as String?;
    if (value == null) return null;
    for (final mode in ThemeMode.values) {
      if (mode.name == value) return mode;
    }
    return null;
  }

  @override
  Map<String, dynamic>? toJson(ThemeMode state) => {'theme': state.name};
}
