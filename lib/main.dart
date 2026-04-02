import 'package:flutter/material.dart';
import 'package:ns3dr_automation/home_screen.dart';
import 'package:ns3dr_automation/port4_provider.dart';
import 'package:ns3dr_automation/provider.dart';
import 'package:provider/provider.dart';

import 'dart:io';
import 'dart:convert';


void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  FlutterError.onError = (FlutterErrorDetails details) {
    FlutterError.presentError(details);
    // Show error details in a widget or dialog here if needed
  };

  ErrorWidget.builder = (FlutterErrorDetails details) {
    return Material(
      child: Center(
        child: Text(
          'Error: ${details.exceptionAsString()}',
          style: TextStyle(color: Colors.red, fontSize: 18),
        ),
      ),
    );
  };
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (context) => MainProvider()),
        ChangeNotifierProvider(create: (context) => Port4Provider()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    try {
      return MaterialApp(debugShowCheckedModeBanner: false, home: HomeScreen());
    } catch (e, stack) {
      return Center(child: Text('Build error: $e == $stack'));
    }
  }
}

// import 'package:flutter/material.dart';
// import 'package:flutter_libserialport/flutter_libserialport.dart';
// import 'dart:typed_data';

// void main() => runApp(MaterialApp(home: CncConnectionAndSend()));

// class CncConnectionAndSend extends StatefulWidget {
//   @override
//   _CncConnectionAndSendState createState() => _CncConnectionAndSendState();
// }

// class _CncConnectionAndSendState extends State<CncConnectionAndSend> {
//   List<String> ports = [];
//   SerialPort? port;
//   SerialPortReader? reader;
//   bool isConnected = false;
//   bool isSending = false;
//   int currentLineIndex = 0;
//   String log = "";
//   String buffer = "";

//   String multilineGcode = '''
// G0 X50
// G0 X-20
// G0 X50
// G0 X-150
// G0 X10
// G0 X-50
// ''';

//   late List<String> gcodeLines;

//   @override
//   void initState() {
//     super.initState();
//     ports = SerialPort.availablePorts;
//     gcodeLines = multilineGcode
//         .split(RegExp(r'[\r\n]+'))
//         .map((s) => s.trim())
//         .where((s) => s.isNotEmpty)
//         .toList();
//   }

//   void appendLog(String message) {
//     setState(() {
//       log += message + '\n';
//     });
//   }

//   void connectPort() {
//     if (port == null) {
//       appendLog('Select a port first');
//       return;
//     }
//     if (isConnected) {
//       appendLog('Port already connected');
//       return;
//     }
//     try {
//       port!.openReadWrite();
//       port!.config = SerialPortConfig()
//         ..baudRate = 115200
//         ..bits = 8
//         ..stopBits = 1
//         ..parity = SerialPortParity.none;

//       reader = SerialPortReader(port!);
//       reader!.stream.listen(onDataReceived);

//       setState(() {
//         isConnected = true;
//       });
//       appendLog('Port opened successfully');
//     } catch (e) {
//       appendLog('Error opening port: $e');
//     }
//   }

//   void disconnectPort() {
//     if (!isConnected) return;
//     try {
//       reader?.close();
//       port?.close();
//     } catch (e) {
//       // ignore
//     }
//     setState(() {
//       isConnected = false;
//       isSending = false;
//     });
//     appendLog('Port disconnected');
//   }

//   void sendNextLine() {
//     if (currentLineIndex >= gcodeLines.length) {
//       appendLog('All G-code lines sent.');
//       setState(() {
//         isSending = false;
//       });
//       return;
//     }
//     String line = gcodeLines[currentLineIndex];
//     final lineToSend = line + '\n';
//     port!.write(Uint8List.fromList(lineToSend.codeUnits));
//     appendLog('Sent: $line');
//     currentLineIndex++;
//   }

//   void startSending() {
//     if (!isConnected) {
//       appendLog('Connect port before sending commands.');
//       return;
//     }
//     if (isSending) {
//       appendLog('Already sending commands.');
//       return;
//     }
//     gcodeLines = multilineGcode
//         .split(RegExp(r'[\r\n]+'))
//         .map((e) => e.trim())
//         .where((e) => e.isNotEmpty)
//         .toList();
//     currentLineIndex = 0;
//     setState(() {
//       isSending = true;
//     });
//     appendLog('Starting to send G-code commands...');
//     sendNextLine();
//   }

//   void onDataReceived(Uint8List data) {
//     String received = String.fromCharCodes(data);
//     buffer += received;

//     List<String> lines = buffer.split(RegExp(r'[\r\n]+'));
//     buffer = lines.removeLast();

//     for (var line in lines) {
//       String trimmed = line.trim().toLowerCase();
//       if (trimmed.isEmpty) continue;

//       appendLog('Received: $trimmed');

//       if (trimmed == 'ok' && isSending) {
//         sendNextLine();
//       }
//       // Ignore other messages or add handling as needed
//     }
//   }

//   @override
//   void dispose() {
//     disconnectPort();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(title: Text('CNC Connection and G-code Sender')),
//       body: Padding(
//         padding: EdgeInsets.all(12),
//         child: Column(
//           children: [
//             DropdownButton<String>(
//               hint: Text('Select Serial Port'),
//               value: port?.name,
//               items: ports
//                   .map((p) => DropdownMenuItem(value: p, child: Text(p)))
//                   .toList(),
//               onChanged: (val) {
//                 if (isSending) {
//                   appendLog('Stop sending before changing port');
//                   return;
//                 }
//                 if (val != null) {
//                   if (isConnected) disconnectPort();
//                   setState(() {
//                     port = SerialPort(val);
//                     log = "";
//                     isConnected = false;
//                   });
//                 }
//               },
//             ),
//             SizedBox(height: 12),
//             Row(
//               children: [
//                 ElevatedButton(
//                   onPressed: isConnected ? null : connectPort,
//                   child: Text('Connect Port'),
//                 ),
//                 SizedBox(width: 10),
//                 ElevatedButton(
//                   onPressed: isConnected && !isSending ? startSending : null,
//                   child: Text('Send G-code'),
//                 ),
//                 SizedBox(width: 10),
//                 ElevatedButton(
//                   onPressed: isConnected ? disconnectPort : null,
//                   child: Text('Disconnect'),
//                 ),
//               ],
//             ),
//             SizedBox(height: 20),
//             Expanded(
//               child: Container(
//                 padding: EdgeInsets.all(8),
//                 decoration: BoxDecoration(
//                   border: Border.all(color: Colors.black45),
//                 ),
//                 child: SingleChildScrollView(
//                   child: Text(log, style: TextStyle(fontFamily: 'Courier')),
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
