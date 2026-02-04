import 'package:flutter/material.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:flutter_tts/flutter_tts.dart';
import 'package:translator/translator.dart';
import 'package:permission_handler/permission_handler.dart';

// ---------------------------------------------------------------------------
// DATA MODEL
// ---------------------------------------------------------------------------
class LanguageOption {
  final String name;
  final String flag;
  final String sttId;   // Speech-to-Text Locale
  final String ttsId;   // Text-to-Speech Locale
  final String transId; // Translator Code

  LanguageOption(this.name, this.flag, this.sttId, this.ttsId, this.transId);
}

final List<LanguageOption> supportedLanguages = [
  // --- GLOBAL MAJORS ---
  LanguageOption("English (US)", "🇺🇸", "en_US", "en-US", "en"),
  LanguageOption("English (UK)", "🇬🇧", "en_GB", "en-GB", "en"),
  LanguageOption("Spanish", "🇪🇸", "es_ES", "es-ES", "es"),
  LanguageOption("French", "🇫🇷", "fr_FR", "fr-FR", "fr"),
  LanguageOption("German", "🇩🇪", "de_DE", "de-DE", "de"),
  LanguageOption("Italian", "🇮🇹", "it_IT", "it-IT", "it"),
  LanguageOption("Portuguese", "🇵🇹", "pt_PT", "pt-PT", "pt"),
  LanguageOption("Russian", "🇷🇺", "ru_RU", "ru-RU", "ru"),
  LanguageOption("Chinese (Mandarin)", "🇨🇳", "zh_CN", "zh-CN", "zh-cn"),
  LanguageOption("Japanese", "🇯🇵", "ja_JP", "ja-JP", "ja"),
  LanguageOption("Korean", "🇰🇷", "ko_KR", "ko-KR", "ko"),
  LanguageOption("Arabic", "🇸🇦", "ar_SA", "ar-SA", "ar"),

  // --- INDIAN LANGUAGES ---
  LanguageOption("Hindi", "🇮🇳", "hi_IN", "hi-IN", "hi"),
  LanguageOption("Bengali", "🇮🇳", "bn_IN", "bn-IN", "bn"),
  LanguageOption("Tamil", "🇮🇳", "ta_IN", "ta-IN", "ta"),
  LanguageOption("Telugu", "🇮🇳", "te_IN", "te-IN", "te"),
  LanguageOption("Marathi", "🇮🇳", "mr_IN", "mr-IN", "mr"),
  LanguageOption("Gujarati", "🇮🇳", "gu_IN", "gu-IN", "gu"),
  LanguageOption("Kannada", "🇮🇳", "kn_IN", "kn-IN", "kn"),
  LanguageOption("Malayalam", "🇮🇳", "ml_IN", "ml-IN", "ml"),
  LanguageOption("Urdu", "🇵🇰", "ur_PK", "ur-PK", "ur"),

  // --- EUROPEAN ---
  LanguageOption("Dutch", "🇳🇱", "nl_NL", "nl-NL", "nl"),
  LanguageOption("Polish", "🇵🇱", "pl_PL", "pl-PL", "pl"),
  LanguageOption("Turkish", "🇹🇷", "tr_TR", "tr-TR", "tr"),
  LanguageOption("Greek", "🇬🇷", "el_GR", "el-GR", "el"),
  LanguageOption("Swedish", "🇸🇪", "sv_SE", "sv-SE", "sv"),
  LanguageOption("Danish", "🇩🇰", "da_DK", "da-DK", "da"),
  LanguageOption("Finnish", "🇫🇮", "fi_FI", "fi-FI", "fi"),
  LanguageOption("Norwegian", "🇳🇴", "nb_NO", "nb-NO", "no"),
  LanguageOption("Czech", "🇨🇿", "cs_CZ", "cs-CZ", "cs"),
  LanguageOption("Hungarian", "🇭🇺", "hu_HU", "hu-HU", "hu"),
  LanguageOption("Romanian", "🇷🇴", "ro_RO", "ro-RO", "ro"),
  LanguageOption("Ukrainian", "🇺🇦", "uk_UA", "uk-UA", "uk"),

  // --- ASIAN / PACIFIC ---
  LanguageOption("Thai", "🇹🇭", "th_TH", "th-TH", "th"),
  LanguageOption("Vietnamese", "🇻🇳", "vi_VN", "vi-VN", "vi"),
  LanguageOption("Indonesian", "🇮🇩", "id_ID", "id-ID", "id"),
  LanguageOption("Malay", "🇲🇾", "ms_MY", "ms-MY", "ms"),
  LanguageOption("Filipino", "🇵🇭", "fil_PH", "fil-PH", "tl"),

  // --- MIDDLE EAST / AFRICA ---
  LanguageOption("Hebrew", "🇮🇱", "he_IL", "he-IL", "iw"),
  LanguageOption("Swahili", "🇰🇪", "sw_KE", "sw-KE", "sw"),
  LanguageOption("Persian (Farsi)", "🇮🇷", "fa_IR", "fa-IR", "fa"),
];

class MultiLanguageTranslator extends StatefulWidget {
  const MultiLanguageTranslator({super.key});

  @override
  State<MultiLanguageTranslator> createState() => _MultiLanguageTranslatorState();
}

class _MultiLanguageTranslatorState extends State<MultiLanguageTranslator> {
  late stt.SpeechToText _speech;
  late FlutterTts _flutterTts;
  final GoogleTranslator _translator = GoogleTranslator();

  LanguageOption _langA = supportedLanguages[0]; // English
  LanguageOption _langB = supportedLanguages[1]; // Hindi
  bool _isListening = false;
  String _originalText = "Press and hold button to speak";
  String _translatedText = "...";
  LanguageOption? _activeSpeaker;

  @override
  void initState() {
    super.initState();
    _speech = stt.SpeechToText();
    _flutterTts = FlutterTts();
    _initSystem();
  }

  Future<void> _initSystem() async {
    await Permission.microphone.request();
    await _flutterTts.setSharedInstance(true);
    await _flutterTts.setIosAudioCategory(
        IosTextToSpeechAudioCategory.playback,
        [
          IosTextToSpeechAudioCategoryOptions.allowBluetooth,
          IosTextToSpeechAudioCategoryOptions.allowBluetoothA2DP,
          IosTextToSpeechAudioCategoryOptions.mixWithOthers
        ],
        IosTextToSpeechAudioMode.voicePrompt
    );
  }

  // --- LOGIC ---
  void _startListening(LanguageOption lang) async {
    bool available = await _speech.initialize(
      onError: (val) => debugPrint('STT ERROR: ${val.errorMsg}'),
      onStatus: (val) => debugPrint('STT STATUS: $val'),
    );

    if (available) {
      setState(() {
        _isListening = true;
        _activeSpeaker = lang;
        _originalText = "Listening (${lang.name})...";
        _translatedText = "";
      });

      _speech.listen(
        localeId: lang.sttId,
        onResult: (val) {
          setState(() {
            _originalText = val.recognizedWords;
          });
        },
      );
    }
  }

  void _stopListening() async {
    setState(() => _isListening = false);
    await _speech.stop();
    await Future.delayed(const Duration(milliseconds: 500));

    if (_originalText.isNotEmpty && !_originalText.startsWith("Listening")) {
      _processTranslation();
    }
  }

  Future<void> _processTranslation() async {
    if (_activeSpeaker == null) return;
    LanguageOption target = (_activeSpeaker == _langA) ? _langB : _langA;

    try {
      var translation = await _translator.translate(
        _originalText,
        from: _activeSpeaker!.transId,
        to: target.transId,
      );

      setState(() {
        _translatedText = translation.text;
      });

      await _flutterTts.setLanguage(target.ttsId);
      await _flutterTts.speak(translation.text);
    } catch (e) {
      setState(() => _translatedText = "Error: $e");
    }
  }

  // --- UI ---
  // ... inside _MultiLanguageTranslatorState ...

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text("Voice Translator", style: TextStyle(color: Colors.black)),
        backgroundColor: Colors.white,
        elevation: 0,
        leading: const BackButton(color: Colors.black),
      ),
      body: Column(
        children: [
          // A. LANGUAGE SELECTORS (FIXED OVERFLOW)
          Container(
            padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
            color: Colors.white,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // 1. Wrap in Expanded
                Expanded(
                  child: _buildDropdown(
                      selected: _langA,
                      onChanged: (val) => setState(() => _langA = val!)
                  ),
                ),

                // Icon in the middle
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 8.0),
                  child: Icon(Icons.swap_horiz, color: Colors.grey),
                ),

                // 2. Wrap in Expanded
                Expanded(
                  child: _buildDropdown(
                      selected: _langB,
                      onChanged: (val) => setState(() => _langB = val!)
                  ),
                ),
              ],
            ),
          ),

          // ... (Rest of the body remains the same: Text Display, Mic Buttons)
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text("ORIGINAL (${_activeSpeaker?.name ?? 'Waiting'})",
                      style: TextStyle(color: Colors.grey[600], fontSize: 12)),
                  const SizedBox(height: 10),
                  Text(_originalText,
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w500)),
                  const SizedBox(height: 40),
                  const Divider(),
                  const SizedBox(height: 40),
                  Text("TRANSLATION",
                      style: TextStyle(color: Colors.grey[600], fontSize: 12)),
                  const SizedBox(height: 10),
                  Text(_translatedText,
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: Colors.blueAccent)),
                ],
              ),
            ),
          ),

          Container(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 40),
            decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
                boxShadow: [BoxShadow(blurRadius: 20, color: Colors.black12)]
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildMicButton(_langA, Colors.indigo),
                _buildMicButton(_langB, Colors.pink),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // --- UPDATED DROPDOWN HELPER ---
  Widget _buildDropdown({required LanguageOption selected, required Function(LanguageOption?) onChanged}) {
    return DropdownButton<LanguageOption>(
      value: selected,
      isExpanded: true, // IMPORTANT: Allows the dropdown to fill the Expanded widget
      underline: Container(), // Removes the default underline
      icon: const Icon(Icons.keyboard_arrow_down),
      onChanged: onChanged,
      items: supportedLanguages.map((lang) {
        return DropdownMenuItem(
          value: lang,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(lang.flag, style: const TextStyle(fontSize: 20)),
              const SizedBox(width: 8),
              // Use Flexible to handle long text (e.g., "Chinese (Mandarin)")
              Flexible(
                child: Text(
                  lang.name,
                  overflow: TextOverflow.ellipsis, // Adds "..." if too long
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _buildMicButton(LanguageOption lang, Color color) {
    bool isActive = _isListening && _activeSpeaker == lang;
    return GestureDetector(
      onLongPressStart: (_) => _startListening(lang),
      onLongPressEnd: (_) => _stopListening(),
      child: Column(
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            height: isActive ? 80 : 70,
            width: isActive ? 80 : 70,
            decoration: BoxDecoration(
                color: isActive ? color.withOpacity(0.2) : color.withOpacity(0.05),
                shape: BoxShape.circle,
                border: Border.all(color: isActive ? color : Colors.transparent, width: 3)
            ),
            child: Icon(Icons.mic, color: color, size: 32),
          ),
          const SizedBox(height: 8),
          Text("Hold to Speak", style: TextStyle(color: Colors.grey[500], fontSize: 10)),
          Text(lang.name, style: TextStyle(color: color, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}