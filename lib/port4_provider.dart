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

  // void connectPort() async {
  //   if (isConnected) return;
  //   try {
  //     final index4 = ports.indexWhere((e) => e == "COM6");

  //     if (index4 != -1) {
  //       port4 = SerialPort(ports[index4]);
  //       port4!.openReadWrite();
  //       print(" =====>>  ${port4!.openReadWrite()}");
  //       port4!.config = SerialPortConfig()
  //         ..baudRate = 9600
  //         ..bits = 8
  //         ..stopBits = 1
  //         ..setFlowControl(1)
  //         ..parity = SerialPortParity.none;
  //       // port4!.p();
  //       reader4 = SerialPortReader(port4!);
  //       reader4!.stream.listen(_onPot4Received);

  //       // --- Marlin Initialization ---
  //       // // Query firmware info
  //       // sendCommand("M115");

  //       // // Enable motors
  //       // sendCommand("M17");
  //     }

  //     isConnected = true;
  //   } catch (e) {
  //     log = 'Error opening port5: $e';
  //     isConnected = false;
  //   }
  //   notifyListeners();
  // }

  // void sendCommand(String cmd) {
  //   if (port4 == null || !port4!.isOpen) {
  //     print("❌ Port not open");
  //     return;
  //   }
  //   final data = utf8.encode("$cmd\r\n");
  //   port4!.write(data);
  //   print("➡️ Sent: $cmd");
  // }

  // Future<String> _readResponse({
  //   Duration timeout = const Duration(seconds: 1),
  // }) async {
  //   if (port4 == null) return "";

  //   final end = DateTime.now().add(timeout);
  //   final buffer = StringBuffer();

  //   while (DateTime.now().isBefore(end)) {
  //     final available = port4!.bytesAvailable;
  //     if (available > 0) {
  //       final data = port4!.read(available);
  //       buffer.write(utf8.decode(data));
  //       if (buffer.toString().contains("ok") ||
  //           buffer.toString().contains("error")) {
  //         break;
  //       }
  //     }
  //     await Future.delayed(Duration(milliseconds: 50));
  //   }
  //   return buffer.toString();
  // }

  // void disconnectPort() {
  //   if (!isConnected) return;
  //   try {
  //     reader4?.close();
  //     port4?.close();
  //   } catch (_) {}
  //   isConnected = false;
  //   log = 'Port disconnected';
  //   notifyListeners();
  // }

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
        // timer ??= Timer.periodic(Duration(seconds: 15), (time) {
        //   context.read<MainProvider>().changeMachineRunning(false);
        //   isSending = false;
        //   timer?.cancel();
        //   timer = null;
        //   notifyListeners();
        // });
        notifyListeners();
      } else if (response.contains('StepperHomeDone')) {
        changeHome(false);
      }
    });
    String code = toSend.map((e) => e.replaceAll('\n', '').trim()).join(' - ');

    controller.sendGcode("$code - ");
    // controller.sendGcode("${toSend.join(" - ")} - ");
    // while (currentLine4Index < toSend.length && isConnected) {
    //   String line = toSend[currentLine4Index];
    //   final bytes = Uint8List.fromList(('$line\n').codeUnits);
    //   print('Port4 Response: 2 $bytes');
    //   port4!.write(bytes);
    //   notifyListeners();

    //   bool gotOk = false;
    //   while (!gotOk && isConnected) {}
    //   currentLine4Index++;
    // }
  }

  int selectedBox = -1;
  void changeSelectedBox(int index) {
    selectedBox = index;
    notifyListeners();
  }

  // ///
  // void _onPot4Received(Uint8List data) {
  //   print('Port4 Response: $data');
  //   buffer4 += String.fromCharCodes(data);
  //   notifyListeners();
  // }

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
