import 'package:flutter/widgets.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';

class LocaleCubit extends HydratedCubit<Locale> {
  LocaleCubit() : super(const Locale('en'));
  void setLocale(String code) => emit(Locale(code));
  @override
  Locale? fromJson(Map<String, dynamic> json) {
    final code = json['locale'] as String?;
    return code == null ? null : Locale(code);
  }

  @override
  Map<String, dynamic>? toJson(Locale state) => {'locale': state.languageCode};
}
