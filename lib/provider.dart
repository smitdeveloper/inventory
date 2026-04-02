// ignore_for_file: avoid_print, use_build_context_synchronously

import 'dart:convert';
import 'dart:io';
import 'package:animated_custom_dropdown/custom_dropdown.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/services.dart';
import 'package:flutter_libserialport/flutter_libserialport.dart';
import 'package:ns3dr_automation/models.dart';
import 'package:flutter/material.dart';
import 'package:excel/excel.dart';
import 'package:ns3dr_automation/port4_provider.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import 'package:provider/provider.dart';

class MainProvider extends ChangeNotifier {
  MainProvider() {
    readExcelData(File('assets/location/location.xlsx').readAsBytesSync());
    readA4ExcelData(File('assets/location/locationA4.xlsx').readAsBytesSync());
    _init();
  }
  final controller = PythonGcodeController();

  Future<String> loadAsset(String fileName) async {
    return (await File('assets/codes/$fileName.txt').readAsString());
  }

  Future<List<String>> loadHomeAsset(String fileName) async {
    return (await File(
      'assets/codes/$fileName.txt',
    ).readAsString()).split('\n');
  }

  void _init() async {
    pickCode = await loadAsset('pick');
    placeCode = await loadAsset('place');
    homeCode = await loadHomeAsset('home_main');
    notifyListeners();
  }

  String? pickCode;
  List<String>? homeCode;
  String? placeCode;

  List<String>? pickCodeList(num x, num y, num z, num z1, num z2) {
    return pickCode
        ?.replaceAll('[X]', x.toString())
        .replaceAll('[Y]', y.toString())
        .replaceAll('[Z]', z.toString())
        .replaceAll('[Z1]', z1.toString())
        .replaceAll('[Z2]', z2.toString())
        .split('\n');
  }

  List<String>? placeCodeList(num x, num y, num z, num z1, num z2) {
    return placeCode
        ?.replaceAll('[X]', x.toString())
        .replaceAll('[Y]', y.toString())
        .replaceAll('[Z]', z.toString())
        .replaceAll('[Z1]', z1.toString())
        .replaceAll('[Z2]', z2.toString())
        .split('\n');
  }

  void notify() => notifyListeners();

  void readExcelData(List<int> bytes) {
    final excel = Excel.decodeBytes(bytes);

    for (var row in excel.tables[excel.tables.keys.first]!.rows) {
      final list = row.map((e) => e?.value.toString() ?? '').toList();
      positionList.add(
        PositionModel(
          x: list.isNotEmpty ? list[0] : '',
          y: list.length > 1 ? list[1] : '',
          z: list.length > 2 ? list[2] : '',
          x1: list.length > 3 ? list[3] : '',
          y1: list.length > 4 ? list[4] : '',
          z1: list.length > 5 ? list[5] : '',
          z2: list.length > 6 ? list[6] : '',
        ),
      );
    }
    notifyListeners();
  }

  void readA4ExcelData(List<int> bytes) {
    final excel = Excel.decodeBytes(bytes);

    for (var row in excel.tables[excel.tables.keys.first]!.rows) {
      final list = row.map((e) => e?.value.toString() ?? '').toList();
      positionA4List.add(
        PositionModel(
          x: list.isNotEmpty ? list[0] : '',
          y: list.length > 1 ? list[1] : '',
          z: list.length > 2 ? list[2] : '',
          x1: list.length > 3 ? list[3] : '',
          y1: list.length > 4 ? list[4] : '',
          z1: list.length > 5 ? list[5] : '',
          z2: list.length > 6 ? list[6] : '',
        ),
      );
    }
    notifyListeners();
  }

  bool isEmergencyStop = false;
  void changeEmergency(bool value) {
    isEmergencyStop = value;
    notifyListeners();
  }

  bool isPlaceRunning = false;
  bool isQrScannig = false;
  bool isMachineRunning = false;
  void changeMachineRunning(bool value) {
    isMachineRunning = value;
    notifyListeners();
  }

  bool isHomeRunning = false;
  void changeHome(bool value) {
    isHomeRunning = value;
    notifyListeners();
  }

  // List<String> ports = [];
  // SerialPort? port5;
  SerialPortReader? reader5;
  bool isConnected = false;
  bool isSending = false;
  num currentLineIndex = 0;
  String buffer5 = "";
  String log = "";

  // // Constructor: on Provider init, auto-connect first port5 if available
  // void _init() {
  //   ports = SerialPort.availablePorts;
  //   if (ports.isNotEmpty) {
  //     // connectPort();
  //   } else {
  //     log = 'No ports detected';
  //   }
  //   notifyListeners();
  // }

  // void connectPort() {
  //   if (isConnected) return;
  //   try {
  //     print("=======>> Available Ports: $ports");
  //     final index5 = ports.indexWhere((e) => e == "COM");
  //     if (index5 != -1) {
  //       port5 = SerialPort(ports[index5]);
  //       port5!.config = SerialPortConfig()
  //         ..baudRate = 115200
  //         ..bits = 8
  //         ..stopBits = 1
  //         ..parity = SerialPortParity.none;
  //       reader5 = SerialPortReader(port5!);
  //       reader5!.stream.listen(_onDataReceived);
  //     }

  //     isConnected = true;
  //   } catch (e) {
  //     log = 'Error opening port5: $e';
  //     isConnected = false;
  //   }
  //   notifyListeners();
  // }

  // void disconnectPort() {
  //   if (!isConnected) return;
  //   try {
  //     reader5?.close();
  //     port5?.close();
  //   } catch (_) {}
  //   isConnected = false;
  //   isSending = false;
  //   log = 'Port disconnected';
  //   notifyListeners();
  // }

  // ---- Start G-code Process (fixed cycle) ----
  // Future<void> runStartProcess(BuildContext context) async {
  //   if (!isConnected || isSending) return;
  //   final gcodeLines = ['G28 Z', 'G28 X Y', 'G00 X500 Y800 Z50'];
  //   await _send5GcodeLines(gcodeLines, context);
  // }

  // ---- Pick Process ----
  Future<void> runPickProcess(int index, BuildContext context) async {
    // if (!isConnected || isSending) return;
    final pos = commonPositionList(context)[index];
    final x = num.tryParse(pos.x) ?? 0;
    final y = num.tryParse(pos.y) ?? 0;
    final z = num.tryParse(pos.z) ?? 0;
    final z1 = num.tryParse(pos.z1) ?? 0;
    final z2 = num.tryParse(pos.z2) ?? 0;
    // final gcodeLines = [
    //   'G91',
    //   'G00 X500 Y800 Z50',
    //   'G00 Z$z',
    //   'G00 X$x Y$y',
    //   'G00 Z${z + 10}',
    //   'M220 P0 S255',
    //   'G00 Z${z - 10}',
    //   'M400',
    //   'M118 P0 Packet picked',
    //   'G00 X800 Y800',
    //   'G00 Z500',
    //   'M220 P0 S0',
    //   'G00 X500 Y800 Z50',
    //   'M400',
    //   'M118 P0 Packet picked Done',
    // ];
    await _send5GcodeLines(pickCodeList(x, y, z, z1, z2) ?? [], context);
  }

  // ---- Place Process ----
  Future<void> runPlaceProcess(BuildContext context) async {
    print("====>>> here run place called");
    isPlaceRunning = true;
    isQrScannig = false;
    notifyListeners();
    // if (!isConnected || isSending) return;
    final pos = commonPositionList(context)[positionIndex[0] - 1];
    final x = num.tryParse(pos.x) ?? 0;
    final y = num.tryParse(pos.y) ?? 0;
    final z = num.tryParse(pos.z) ?? 0;
    final z1 = num.tryParse(pos.z1) ?? 0;
    final z2 = num.tryParse(pos.z2) ?? 0;
    print("====>>> here posintion x$x == y$y == z$z === z1=$z1");
    // final gcodeLines = [
    //   'G91',
    //   'G00 Z1500',
    //   'G00 X300 Y900',
    //   'G00 Z1550',
    //   'M220 P0 S0',
    //   'G00 Z1500',
    //   'G00 Z$z',
    //   'G00 X$x Y$y',
    //   'G00 Z${z + 10}',
    //   'M220 P0 S255',
    //   'G00 Z${z - 10}',
    //   'M220 P0 S0',
    //   'M400',
    //   'M118 P0 Packet placed',
    //   'G00 X500 Y800',
    //   'G00 Z50',
    //   'M400',
    //   'M118 P0 Packet placed Done',
    // ];
    await _send5GcodeLines(placeCodeList(x, y, z, z1, z2) ?? [], context);
  }

  // ---- G-code streaming core ----
  Future<void> _send5GcodeLines(
    List<String> lines,
    BuildContext context,
  ) async {
    isSending = true;
    notifyListeners();

    currentLineIndex = 0;
    List<String> toSend = lines.where((s) => s.trim().isNotEmpty).toList();

    await controller.startPython(false, (String response) async {
      print("place response: $response");
      final trimmed = response;
      if (trimmed.contains('PacketPlaced')) {
        /// add inventory after place process complete
        print("addInventory done");
        changeMachineRunning(false);
        addInventory(positionIndex[0].toString(), context);
        positionIndex.removeAt(0);
        if (!isEmergencyStop) {
          context.read<Port4Provider>().placePacket(context);
        }
      } else if (trimmed.contains('PacketPicked')) {
        /// pick inventory after pick process complete
        pick(context, barcodeList[0]);
      } else if (response.contains('HomeMainDone')) {
        changeHome(false);
      }
    });
    String code = toSend.map((e) => e.replaceAll('\n', '').trim()).join(' - ');

    controller.sendGcode("$code - ");

    // while (currentLineIndex < toSend.length && isConnected) {
    //   print("=====? resp === 1");
    //   String line = toSend[currentLineIndex];
    //   final bytes = Uint8List.fromList(('$line\n').codeUnits);
    //   port5!.write(bytes);
    //   log += '\nSent: $line';
    //   notifyListeners();
    //   print("=====? resp === 2");
    //   bool gotOk = false;
    //   while (!gotOk && isConnected) {
    //   }
    //   currentLineIndex++;
    // }
    isSending = false;
    notifyListeners();
  }

  // void _onDataReceived(Uint8List data) {
  //   print("=====? resp === 3");
  //   buffer5 += String.fromCharCodes(data);
  //   notifyListeners();
  // }

  List<HistoryModel> historyList = [];
  List<InventoryModel> inventoryList = [];
  List<PositionModel> positionList = [];
  List<PositionModel> positionA4List = [];
  List<PositionModel> commonPositionList(BuildContext context) =>
      context.read<Port4Provider>().selectedBox == 3
      ? positionA4List
      : positionList;
  Map<String, dynamic> inventoryData = {};

  void addInventory(String index, BuildContext context) {
    addStore(qr: qrController.text, gCode: index, context: context);
    qrController.clear();
    notifyListeners();
  }

  List<int> positionIndex = [];

  void onQrScan(BuildContext context) {
    for (int i = 0; i < commonPositionList(context).length; i++) {
      if (inventoryList.any((e) => e.index == '${i + 1}')) {
        continue;
      } else {
        if (!isEmergencyStop) {
          // context.read<Port4Provider>().placePacket(context);
          positionIndex.add(i + 1);
          // if (!isPlaceRunning) {
          //   runPlaceProcess(context);
          // }
        }
        notifyListeners();
        break;
      }
    }
  }

  String extension = 'gcode';
  TextEditingController qrController = TextEditingController();
  TextEditingController searchController = TextEditingController();
  late File jsonFile;
  bool fileExists = false;

  List<String> gCodeList = [];
  FocusNode qrFocus = FocusNode();

  List<InventoryModel> dummyStockList = [];

  List<EmployeeModel> empIdList = [];
  String? selectedEmpId;
  MultiSelectController<String> barcodeController =
      MultiSelectController<String>([]);

  void changeEmpId(String value) {
    selectedEmpId = value;
    notifyListeners();
  }

  bool isPlace = true;
  void changeScreen(bool value) {
    if (!isMachineRunning) {
      isPlace = value;
      notifyListeners();
    }
  }

  String inventoryString = 'Inventory';
  void changeIsInventory(String value) {
    inventoryString = value;
    notifyListeners();
  }

  String filterString = 'All';
  void changeFilter(String value) {
    filterString = value;
    notifyListeners();
  }

  /// this function is user to check gCode file is exist or not
  Future<bool> assetExists(String path) async {
    try {
      await rootBundle.load(path);
      return true;
    } catch (e) {
      return false;
    }
  }

  /// to get json file from application directory
  Future<File> _getJsonFile() async {
    final dir = await getApplicationSupportDirectory();
    return File(p.join(dir.path, "inventory.json"));
  }

  Future<void> loadInventory() async {
    jsonFile = await _getJsonFile();
    final fileExists = await jsonFile.exists();

    /// to get empId list
    final excel = Excel.decodeBytes(
      File('assets/data/employee.xlsx').readAsBytesSync(),
    );
    final dummyEmpList = <EmployeeModel>[];
    for (var row in excel.tables[excel.tables.keys.first]!.rows) {
      final list = row.map((e) => e?.value.toString() ?? '').toList();
      dummyEmpList.add(
        EmployeeModel(
          empId: list[0].toString(),
          name: list.length > 1 ? list[1].toString() : '',
          mobile: list.lastOrNull?.toString(),
        ),
      );
    }
    empIdList = dummyEmpList;
    notifyListeners();

    if (fileExists) {
      /// get data from inventory json file
      final data = json.decode(await jsonFile.readAsString());

      inventoryData = data;

      /// get inventory list
      if (data['inventory'] is List) {
        for (var data in data['inventory']) {
          inventoryList.add(InventoryModel.fromJson(data));
        }
      }

      /// get history list
      if (data['history'] is List) {
        for (var data in data['history']) {
          historyList.add(HistoryModel.fromJson(data));
        }
      }
      notifyListeners();
    } else {
      /// iof json file is not there then crete new jso file
      inventoryData = {'inventory': [], 'history': []};
      await _saveInventory();
    }
  }

  /// to create or update json file
  Future<void> _saveInventory() async {
    await jsonFile.writeAsString(json.encode(inventoryData));
  }

  /// to add data in store table and edit in history table
  Future<void> addStore({
    required String qr,
    required String gCode,
    required BuildContext context,
  }) async {
    // Fill box data
    inventoryList.add(
      InventoryModel(
        barcode: qr,
        index: gCode,
        date: DateTime.now().toIso8601String(),
        empId: selectedEmpId ?? '',
        storedBox: "A${context.read<Port4Provider>().selectedBox + 1}",
        empName: empIdList
            .firstWhere(
              (element) => element.empId == selectedEmpId,
              orElse: () => EmployeeModel(empId: '', name: '', mobile: ''),
            )
            .name,
      ),
    );
    inventoryData['inventory'] = inventoryList.map((e) => e.toJson()).toList();

    /// update history data
    for (var i = 0; i < historyList.length; i++) {
      if (historyList[i].barcode == qr) {
        historyList[i].isStored = true;
        historyList[i].storeDate = DateTime.now().toIso8601String();
        historyList[i].storeEmpId = selectedEmpId;
        historyList[i].storeEmpName = empIdList
            .firstWhere(
              (element) => element.empId == selectedEmpId,
              orElse: () => EmployeeModel(empId: '', name: '', mobile: ''),
            )
            .name;
      }
    }
    inventoryData['history'] = historyList.map((e) => e.toJson()).toList();

    await _saveInventory();

    // ScaffoldMessenger.of(
    //   context,
    // ).showSnackBar(SnackBar(content: Text("Stored in box")));
    notifyListeners();
  }

  /// to pickup packet from inventory and add data in history data
  /// and remove from inventory
  List<String> barcodeList = [];

  void getBarcodeList(List<String> list) {
    barcodeList = list;
    notifyListeners();
  }

  Future<void> pickPacket(
    BuildContext context, {
    bool fromReCall = false,
  }) async {
    qrController.clear();
    if (barcodeList.isEmpty) {
      if (fromReCall) {
        barcodeController.clear();
      } else {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text("Please enter qr code")));
      }
      return;
    }

    final dataIndex = inventoryList.indexWhere(
      (e) => e.barcode == barcodeList[0],
    );
    if (dataIndex == -1) {
      barcodeList.removeAt(0);
      notifyListeners();
      pickPacket(context, fromReCall: true);
    } else {
      changeMachineRunning(true);
      context.read<Port4Provider>()
        ..selectedBox =
            ((int.tryParse(
                  inventoryList[dataIndex].storedBox.replaceAll('A', ''),
                ) ??
                1) -
            1)
        ..notify();
      await runPickProcess(
        int.parse(inventoryList[dataIndex].index) - 1,
        context,
      );
    }
    notifyListeners();
  }

  /// pick data after machine complete function
  void pick(BuildContext context, String qr) async {
    final data = inventoryList.firstWhere((e) => e.barcode == qr);

    historyList.add(
      HistoryModel(
        barcode: qr,
        index: data.index,
        storeDate: null,
        storeEmpId: null,
        pickDate: DateTime.now().toIso8601String(),
        pickupEmpId: selectedEmpId ?? '',
        isStored: false,
        storedBox: data.storedBox,
        pickupEmpName: empIdList
            .firstWhere(
              (element) => element.empId == selectedEmpId,
              orElse: () => EmployeeModel(empId: '', name: '', mobile: ''),
            )
            .name,
      ),
    );
    List<InventoryModel> dummyList = [...inventoryList];
    dummyList.removeWhere((element) => element.barcode == qr);
    inventoryList = dummyList;
    inventoryData['inventory'] = inventoryList;
    inventoryData['history'] = historyList;
    await _saveInventory();
    List<String> dummy = [...barcodeList];
    dummy.removeAt(0);
    barcodeList = dummy;

    changeMachineRunning(false);
    if (barcodeList.isNotEmpty) {
      if (!isEmergencyStop) {
        Future.delayed(Duration(seconds: 2), () {
          pickPacket(context, fromReCall: true);
        });
      }
    } else {
      barcodeController.clear();
    }
    notifyListeners();
  }

  Future<void> pickQrFile() async {
    if (isMachineRunning) return;
    final pickedFile = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['xlsx'],
      allowMultiple: false,
    );
    if (pickedFile?.files.firstOrNull?.path?.isNotEmpty ?? false) {
      final excel = Excel.decodeBytes(
        File(pickedFile?.files.firstOrNull?.path ?? '').readAsBytesSync(),
      );

      barcodeController.clear();
      barcodeList.clear();

      for (var row in excel.tables[excel.tables.keys.first]!.rows) {
        final list = row.map((e) => e?.value.toString() ?? '').toList();
        if (inventoryList.any((e) => e.barcode == list[0])) {
          barcodeController.add(list[0]);
        }
      }
      notifyListeners();
    }
  }

  Future<void> exportJsonToExcel(BuildContext context) async {
    try {
      // Create Excel object
      final excel = Excel.createExcel();
      final Sheet sheetObject = excel['Sheet1'];
      final Sheet sheetA1Object = excel['A1'];
      final Sheet sheetA2Object = excel['A2'];
      final Sheet sheetA3Object = excel['A3'];
      final Sheet sheetA4Object = excel['A4'];

      // Add headers
      final headers = [
        TextCellValue('Barcode'),
        TextCellValue('Index'),
        TextCellValue('Date'),
        TextCellValue('Emp ID'),
        TextCellValue('Emp Name'),
        TextCellValue('Stored Box'),
        TextCellValue(''),
        TextCellValue('Total'),
      ];
      sheetObject.appendRow(headers);
      sheetA1Object.appendRow(headers);
      sheetA2Object.appendRow(headers);
      sheetA3Object.appendRow(headers);
      sheetA4Object.appendRow(headers);

      // Add rows from JSON
      for (var item in inventoryList.map((e) => e.toJson())) {
        final list = [
          TextCellValue(item["barcode"].toString()),
          TextCellValue(item["index"].toString()),
          TextCellValue(item["date"].toString()),
          TextCellValue(item["empId"].toString()),
          TextCellValue(item["empName"].toString()),
          TextCellValue(item["storedBox"].toString()),
        ];
        sheetObject.appendRow(list);
        if (item["storedBox"] == "A1") {
          sheetA1Object.appendRow(list);
        } else if (item["storedBox"] == "A2") {
          sheetA2Object.appendRow(list);
        } else if (item["storedBox"] == "A3") {
          sheetA3Object.appendRow(list);
        } else if (item["storedBox"] == "A4") {
          sheetA4Object.appendRow(list);
        }
      }
      sheetObject.updateCell(
        CellIndex.indexByColumnRow(columnIndex: 7, rowIndex: 1),
        TextCellValue(inventoryList.length.toString()),
      );
      sheetA1Object.updateCell(
        CellIndex.indexByColumnRow(columnIndex: 7, rowIndex: 1),
        TextCellValue(
          inventoryList.where((e) => e.storedBox == "A1").length.toString(),
        ),
      );
      sheetA2Object.updateCell(
        CellIndex.indexByColumnRow(columnIndex: 7, rowIndex: 1),
        TextCellValue(
          inventoryList.where((e) => e.storedBox == "A2").length.toString(),
        ),
      );
      sheetA3Object.updateCell(
        CellIndex.indexByColumnRow(columnIndex: 7, rowIndex: 1),
        TextCellValue(
          inventoryList.where((e) => e.storedBox == "A3").length.toString(),
        ),
      );
      sheetA4Object.updateCell(
        CellIndex.indexByColumnRow(columnIndex: 7, rowIndex: 1),
        TextCellValue(
          inventoryList.where((e) => e.storedBox == "A4").length.toString(),
        ),
      );

      // Get Desktop path
      Directory? desktopDir;
      desktopDir = Directory(
        "${Platform.environment['USERPROFILE']}\\Desktop\\data",
      );

      // Create folder if not exists
      if (!await desktopDir.exists()) {
        await desktopDir.create(recursive: true);
      }

      // Save file
      final filePath = "${desktopDir.path}/EmployeeData.xlsx";
      final fileBytes = excel.save();
      if (fileBytes != null) {
        File(filePath)
          ..createSync(recursive: true)
          ..writeAsBytesSync(fileBytes);
      }

      print("Excel saved at: $filePath");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Exported to Desktop/data folder")),
      );
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Error exporting to Excel: $e")));
    }
  }

  Future<void> home(BuildContext context) async {
    _send5GcodeLines(homeCode ?? [], context);
    changeHome(true);
    notifyListeners();
  }
}

Future<void> runPythonCode(String code) async {
  var process = await Process.start('python', ['-i']);

  // Listen for output from python
  process.stdout.transform(utf8.decoder).listen((data) {
    print('From Python: $data');
  });

  process.stderr.transform(utf8.decoder).listen((data) {
    print('Python error: $data');
  });

  // Send python code string followed by newline and flush
  process.stdin.writeln(code);
  await process.stdin.flush();

  // Optionally send exit
  // process.stdin.writeln('exit()');

  // Wait or close stdin if needed
  // await process.stdin.close();
}

class PythonGcodeController {
  Process? _pythonProcess;

  Future<void> startPython(bool isStepper, Function(String res) func) async {
    _pythonProcess = await Process.start('python', [
      isStepper ? 'stepper.py' : 'main_motor.py',
    ]);
    _pythonProcess!.stderr.transform(utf8.decoder).listen((data) {
      print('Python error: $data');
    });
    _pythonProcess!.stdout.transform(utf8.decoder).listen((output) {
      output.split('\n').forEach((line) {
        if (line.startsWith('Received:')) {
          String data = line.substring(9).trim(); // Extract actual data
          print('Machine Response: $data');
          func(data.replaceAll(" -", '').trim());
          // Perform Flutter tasks based on response here
        } else {
          print('Python output: $line');
        }
      });
    });
  }

  void sendGcode(String gcode) {
    if (_pythonProcess != null) {
      _pythonProcess!.stdin.writeln(gcode);
      _pythonProcess!.stdin.flush();
      print('Sent G-code to Python: $gcode');
    } else {
      print('Python process not started');
    }
  }

  Future<void> stopPython() async {
    if (_pythonProcess != null) {
      _pythonProcess!.stdin.writeln('exit');
      await _pythonProcess!.exitCode;
      _pythonProcess = null;
    }
  }
}
