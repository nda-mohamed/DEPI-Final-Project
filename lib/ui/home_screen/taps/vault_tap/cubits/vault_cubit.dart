import 'package:depi_final_project/data/learning/learning_language.dart';
import 'package:depi_final_project/data/saved_words.dart';
import 'package:depi_final_project/ui/home_screen/taps/vault_tap/cubits/vault_state.dart';
import 'package:depi_final_project/ui/home_screen/taps/vault_tap/data/word_progress.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_tts/flutter_tts.dart';

class VaultCubit extends Cubit<VaultState> {
  final FlutterTts _tts = FlutterTts();

  VaultCubit()
      : super(VaultState(
          words: SavedWords.words.value,
          progress: WordProgressStore.progress.value,
        )) {
    SavedWords.words.addListener(_onChanged);
    WordProgressStore.progress.addListener(_onChanged);
    WordProgressStore.load();
  }

  void _onChanged() {
    emit(state.copyWith(
      words: SavedWords.words.value,
      progress: WordProgressStore.progress.value,
    ));
  }

  void changeFilter(VaultFilter filiter) =>
      emit(state.copyWith(filiter: filiter));

  /// Language being learned (es / en / fr), for pronunciation.
  String languageCode = 'es';

  Future<void> speak(String word) async {
    await _tts.setLanguage(ttsLocale(languageCode));
    await _tts.speak(word);
  }

  @override
  Future<void> close() {
    SavedWords.words.removeListener(_onChanged);
    WordProgressStore.progress.removeListener(_onChanged);
    _tts.stop();
    return super.close();
  }
}