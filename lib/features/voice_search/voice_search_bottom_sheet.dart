import 'package:damarota_new/core/theming/colors.dart';
import 'package:flutter/material.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;

import '../../core/theming/styles.dart';
import '../../core/widgets/app_text_booton.dart';
import '../../generated/assets.dart';

class VoiceSearchBottomSheet extends StatefulWidget {
  const VoiceSearchBottomSheet({super.key});

  @override
  State<VoiceSearchBottomSheet> createState() => _VoiceSearchBottomSheetState();
}

class _VoiceSearchBottomSheetState extends State<VoiceSearchBottomSheet> {
  late stt.SpeechToText _speech;
  bool _isListening = false;
  String _spokenText = "Tap the microphone to start talking...";

  @override
  void initState() {
    super.initState();
    _speech = stt.SpeechToText();
  }

  void _startListening() async {
    bool available = await _speech.initialize(
      onStatus: (status) => print("Status: $status"),
      onError: (error) => print("Error: $error"),
    );
    if (available) {
      setState(() {
        _isListening = true;
      });
      _speech.listen(
        onResult: (result) {
          setState(() {
            _spokenText = result.recognizedWords;
          });
        },
      );
    } else {
      setState(() {
        _isListening = false;
      });
      print("Speech recognition is not available on this device.");
    }
  }

  void _stopListening() {
    setState(() {
      _isListening = false;
    });
    _speech.stop();
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      child: Image.asset(
        Assets.search_icon,
        height: 30,
        width: 30,
      ),
      onTap: () {
        showModalBottomSheet(
          context: context,
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
          ),
          builder: (BuildContext context) {
            return Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    "Voice Search",
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _spokenText,
                    style: const TextStyle(fontSize: 16, color: Colors.grey),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  GestureDetector(
                    onTap: _isListening ? _stopListening : _startListening,
                    child: Image.asset(
                      _isListening
                          ? Assets.imagesVoiceSearch
                          : Assets.imagesVoiceSearch,
                      color: ColorsManager.primaryText(context),
                      height: 200,
                      width: 200,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: AppTextButton(
                          backgroundColor: Colors.black,
                          buttonText: "Clear Filters",
                          textStyle: TextStyles.font16WhiteSemiBold(context),
                          onPressed: () {
                            setState(() {
                              _spokenText =
                                  "Tap the microphone to start talking...";
                            });
                          },
                        ),
                      ),
                      const SizedBox(width: 2),
                      Expanded(
                        child: AppTextButton(
                          backgroundColor: Colors.black,
                          buttonText: "Show Results (0)",
                          textStyle: TextStyles.font16WhiteSemiBold(context),
                          onPressed: () {
                            // Handle search results based on _spokenText
                            print("Search Query: $_spokenText");
                          },
                        ),
                      )
                    ],
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
