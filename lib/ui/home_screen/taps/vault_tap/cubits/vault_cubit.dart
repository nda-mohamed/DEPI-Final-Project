import 'package:depi_final_project/data/learning/learning_language.dart';
import 'package:depi_final_project/data/models/chat_message.dart';
import 'package:depi_final_project/data/saved_words.dart';
import 'package:depi_final_project/ui/home_screen/taps/vault_tap/cubits/vault_state.dart';
import 'package:depi_final_project/ui/home_screen/taps/vault_tap/data/word_progress.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_tts/flutter_tts.dart';

/// The Vault of ONE language: only the words saved while learning
/// [languageCode] (plus words saved before the Vault was split by language).
class VaultCubit extends Cubit<VaultState> {
  VaultCubit(this.languageCode)
      : super(VaultState(
          words: _wordsOf(languageCode),
          progress: WordProgressStore.progress.value,
        )) {
    SavedWords.words.addListener(_onChanged);
    WordProgressStore.progress.addListener(_onChanged);
  }

  /// Language being learned (es / en / fr).
  final String languageCode;
  final FlutterTts _tts = FlutterTts();

  static List<WordDefinition> _wordsOf(String code) => SavedWords.words.value
      .where((w) => w.language == code || w.language.isEmpty)
      .toList();

  void _onChanged() {
    emit(state.copyWith(
      words: _wordsOf(languageCode),
      progress: WordProgressStore.progress.value,
    ));
  }

  void changeFilter(VaultFilter filiter) =>
      emit(state.copyWith(filiter: filiter));

  /// Pronounces a word with the voice of the language being learned.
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
