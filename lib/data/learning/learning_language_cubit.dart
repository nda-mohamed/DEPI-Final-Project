import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LearningLanguageCubit extends Cubit<String> {
  LearningLanguageCubit() : super('es');
  static const _key = 'learning_language';

  Future<void> load() async {
    final p = await SharedPreferences.getInstance();
    emit(p.getString(_key) ?? 'es');
  }

  Future<void> select(String code) async {
    final p = await SharedPreferences.getInstance();
    await p.setString(_key, code);
    emit(code);
  }
}