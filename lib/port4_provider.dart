// ignore_for_file: avoid_print, use_build_context_synchronously

import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:ns3dr_automation/provider.dart';
import 'package:provider/provider.dart';

class Port4Provider extends ChangeNotifier {
  Port4Provider() {
    _init();
  }
  final controller = PythonGcodeController();

  void notify() {
    notifyListeners();
  }

  List<String>? homeCode;
  List<String>? a1Code;
  List<String>? a2Code;
  List<String>? a3Code;
  List<String>? a4Code;

  // Constructor: on Provider init, auto-connect first port5 if available
  void _init() async {
    homeCode = await loadAsset('home_stepper');
    a1Code = await loadAsset('A1');
    a2Code = await loadAsset('A2');
    a3Code = await loadAsset('A3');
    a4Code = await loadAsset('A4');
    debugPrint('A1 Code: $a1Code');
    notifyListeners();
  }

  Future<List<String>> loadAsset(String fileName) async {
    return (await File(
      'assets/codes/$fileName.txt',
    ).readAsString()).split('\n');
  }

  // List<String> ports = [];
  // SerialPort? port4;
  // SerialPortReader? reader4;
  bool isConnected = false;
  // bool isSending = false;
  int currentLine4Index = 0;
  String buffer4 = "";
  String log = "";
  Timer? timer;

  // ---- G-code streaming core ----
  Future<void> _send4GcodeLines(
    List<String> lines,
    BuildContext context,
  ) async {
    currentLine4Index = 0;
    List<String> toSend = lines.where((s) => s.trim().isNotEmpty).toList();

    await controller.startPython(true, (String response) async {
      await Future.delayed(Duration(milliseconds: 10));
      print('Port4 Response: $response');
      if (response.contains('StepperDone')) {
        if (context.read<MainProvider>().positionIndex.isNotEmpty) {
          context.read<MainProvider>()
            ..changeMachineRunning(true)
            ..isPlaceRunning = false
            ..isQrScannig = false
            ..runPlaceProcess(context);
        } else {
          context.read<MainProvider>()
            ..changeMachineRunning(false)
            ..isPlaceRunning = false
            ..isQrScannig = false
            ..notify();
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Machine stopped'),
              backgroundColor: Colors.red,
            ),
          );
        }
        notifyListeners();
      } else if (response.contains('StepperHomeDone')) {
        changeHome(false);
      }
    });
    String code = toSend.map((e) => e.replaceAll('\n', '').trim()).join(' - ');

    controller.sendGcode("$code - ");
  }

  int selectedBox = -1;
  void changeSelectedBox(int index) {
    selectedBox = index;
    notifyListeners();
  }

  Future<void> placePacket(BuildContext context) async {
    if (selectedBox == -1) {
      return;
    }
    _send4GcodeLines(switch (selectedBox) {
      0 => a1Code!,
      1 => a2Code!,
      2 => a3Code!,
      3 => a4Code!,
      _ => [],
    }, context);
    context.read<MainProvider>()
      ..changeMachineRunning(true)
      ..isQrScannig = true
      ..notify();
    notifyListeners();
  }

  bool isHomeRunning = false;
  void changeHome(bool value) {
    isHomeRunning = value;
    notifyListeners();
  }

  Future<void> home(BuildContext context) async {
    _send4GcodeLines(homeCode ?? [], context);
    changeHome(true);
    notifyListeners();
  }
}
