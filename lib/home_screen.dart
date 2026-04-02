import 'package:animated_custom_dropdown/custom_dropdown.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:ns3dr_automation/models.dart';
import 'package:ns3dr_automation/port4_provider.dart';
import 'package:ns3dr_automation/provider.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  MainProvider get provider => context.read<MainProvider>();
  Port4Provider get port4Provider => context.read<Port4Provider>();
  String directoryPath = '';
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((timeStamp) async {
      provider.loadInventory();
    });
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context).width;
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "NS3DR AUTOMATION",
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        actions: [
          Text("Machine Status: ${provider.isSending ? "Running" : "Idle"}"),
          Padding(
            padding: const EdgeInsets.only(left: 20),
            child: TextButton(
              onPressed: () {
                provider.home(context);
                port4Provider.home(context);
              },
              child: Text("Home", style: TextStyle(color: Colors.green)),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 15),
            child: TextButton(
              onPressed: () {
                provider.changeEmergency(true);
              },
              child: Text(
                "Emergency Stop",
                style: TextStyle(color: Colors.red),
              ),
            ),
          ),
        ],
      ),
      body: Selector2<MainProvider, Port4Provider, (bool, bool, bool)>(
        selector: (p0, p1, p2) =>
            (p1.isPlace, p1.isHomeRunning, p2.isHomeRunning),
        builder: (context, loading, child) {
          return loading.$2 || loading.$3
              ? Center(child: CircularProgressIndicator())
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      size > 400
                          ? Row(
                              mainAxisAlignment: MainAxisAlignment.spaceAround,
                              children: ['Place', 'Pick'].map((e) {
                                final isSelected =
                                    (e == 'Place' && loading.$1) ||
                                    (e == 'Pick' && !loading.$1);
                                return InkWell(
                                  onTap: () =>
                                      provider.changeScreen(e == 'Place'),
                                  child: Container(
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(
                                      color: isSelected
                                          ? Colors.green
                                          : Colors.grey,
                                      borderRadius: BorderRadius.circular(15),
                                    ),
                                    width: size / 2 - 40,
                                    height: 60,
                                    child: Text(
                                      e,
                                      style: TextStyle(
                                        fontSize: 20,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                );
                              }).toList(),
                            )
                          : Column(
                              spacing: 20,
                              children: ['Place', 'Pick'].map((e) {
                                final isSelected =
                                    (e == 'Place' && loading.$1) ||
                                    (e == 'Pick' && !loading.$1);
                                return InkWell(
                                  onTap: () =>
                                      provider.changeScreen(e == 'Place'),
                                  child: Container(
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(
                                      color: isSelected
                                          ? Colors.green
                                          : Colors.grey,
                                      borderRadius: BorderRadius.circular(15),
                                    ),
                                    width: size - 40,
                                    height: 60,
                                    child: Text(
                                      e,
                                      style: TextStyle(
                                        fontSize: 20,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                );
                              }).toList(),
                            ),
                      Padding(
                        padding: const EdgeInsets.only(top: 30, bottom: 7),
                        child: Text(
                          "Select EmpId",
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      Selector<MainProvider, List<EmployeeModel>>(
                        selector: (p0, p1) => p1.empIdList,
                        builder: (context, empList, child) {
                          return CustomDropdown<String>.search(
                            hintText: 'Select job role',
                            items: empList.map((e) => e.empId).toList(),
                            excludeSelected: false,
                            decoration: CustomDropdownDecoration(
                              closedFillColor: Colors.transparent,
                              expandedBorder: Border.all(color: Colors.black38),
                              closedBorder: Border.all(color: Colors.black38),
                            ),
                            onChanged: (value) {
                              if (value?.isNotEmpty ?? false) {
                                provider.changeEmpId(value ?? "");
                                provider.qrFocus.requestFocus();
                              }
                              // log('changing value to: $value');
                            },
                          );
                        },
                      ),

                      if (loading.$1) ...[
                        Padding(
                          padding: const EdgeInsets.only(top: 20, bottom: 6),
                          child: Text(
                            "Select Box",
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        Selector2<
                          Port4Provider,
                          MainProvider,
                          (int, bool, bool)
                        >(
                          selector: (p0, p1, p2) => (
                            p1.selectedBox,
                            p2.isMachineRunning,
                            p2.isSending,
                          ),
                          builder: (context, selectedBox, child) {
                            return Row(
                              children: List.generate(4, (index) {
                                final isSelected = selectedBox.$1 == index;
                                return Expanded(
                                  child: InkWell(
                                    onTap: () {
                                      if (!selectedBox.$2 && !selectedBox.$3) {
                                        port4Provider.changeSelectedBox(index);
                                      }
                                    },
                                    child: Container(
                                      margin: EdgeInsets.only(
                                        right: index == 3 ? 0 : 10,
                                      ),
                                      padding: EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 5,
                                      ),
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(10),
                                        color: isSelected
                                            ? Colors.green
                                            : Colors.transparent,
                                        border: Border.all(
                                          color: isSelected
                                              ? Colors.green
                                              : Colors.black38,
                                        ),
                                      ),
                                      alignment: Alignment.center,
                                      child: Text(
                                        "A${index + 1}",
                                        style: TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  ),
                                );
                              }),
                            );
                          },
                        ),
                      ],
                      Padding(
                        padding: const EdgeInsets.only(top: 20, bottom: 6),
                        child: Text(
                          (loading.$1) ? "Enter Barcode" : "Select barcode",
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      if (loading.$1)
                        TextFormField(
                          controller: provider.qrController,
                          focusNode: provider.qrFocus,
                          cursorColor: Colors.black,
                          decoration: InputDecoration(
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: BorderSide(color: Colors.black38),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: BorderSide(color: Colors.black),
                            ),
                          ),
                          onFieldSubmitted: (value) {
                            provider
                              ..qrFocus.requestFocus()
                              ..onQrScan(context);
                          },
                        ),
                      if (loading.$1)
                        InkWell(
                          onLongPress: () async {
                            final dir = await getApplicationSupportDirectory();
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text("Directory path: ${dir.path}"),
                              ),
                            );
                          },
                          child: Text(
                            "*NOTE: Please focus on this filed whenever you start"
                            " placing packets, Do not write anything else.",
                            style: TextStyle(fontSize: 13, color: Colors.red),
                          ),
                        ),
                      if (!loading.$1)
                        Selector<MainProvider, List<InventoryModel>>(
                          selector: (p0, p1) => p1.inventoryList,
                          builder: (context, inventoryList, child) {
                            return Row(
                              spacing: 20,
                              children: [
                                Expanded(
                                  child:
                                      CustomDropdown<String>.multiSelectSearch(
                                        onListChanged: (p0) =>
                                            provider.getBarcodeList(p0),
                                        hintText: 'Barcode',
                                        multiSelectController:
                                            provider.barcodeController,
                                        items: inventoryList
                                            .map((e) => e.barcode)
                                            .toList(),
                                        decoration: CustomDropdownDecoration(
                                          closedFillColor: Colors.transparent,
                                          expandedBorder: Border.all(
                                            color: Colors.black38,
                                          ),
                                          closedBorder: Border.all(
                                            color: Colors.black38,
                                          ),
                                        ),
                                      ),
                                ),
                                Text("-------  OR  -------"),
                                Expanded(
                                  child: InkWell(
                                    onTap: () => provider.pickQrFile(),
                                    child: Container(
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(10),
                                        border: Border.all(
                                          color: Colors.black38,
                                        ),
                                        color: Colors.transparent,
                                      ),
                                      padding: EdgeInsets.symmetric(
                                        horizontal: 15,
                                        vertical: 15,
                                      ),
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(
                                            "Upload QR Excel File",
                                            style: TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.w600,
                                              color: Colors.black54,
                                            ),
                                          ),
                                          Icon(
                                            Icons.upload_file,
                                            color: Colors.black54,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            );
                          },
                        ),

                      Selector2<
                        Port4Provider,
                        MainProvider,
                        (bool, bool, bool)
                      >(
                        selector: (p0, p1, p2) => (
                          p2.isQrScannig,
                          p2.isMachineRunning,
                          p2.isPlaceRunning,
                        ),
                        builder: (context, loader, child) {
                          return Padding(
                            padding: EdgeInsets.only(top: 40, bottom: 40),
                            child: Center(
                              child: InkWell(
                                onTap: () async {
                                  // port4Provider.placePacket(context);
                                  // provider.runStartProcess(context);
                                  // port4Provider.placePacket(context);
                                  // runPythonScript();
                                  // final controller = PythonGcodeController();
                                  // await controller.startPython();

                                  // // Example: send G00 command to Python script
                                  // List code = [
                                  //   "G91",
                                  //   "G0 X100",
                                  //   "G0 X-100",
                                  //   "G0 X50",
                                  //   "G0 X-50",
                                  //   "G0 X100",
                                  //   "G0 X-100",
                                  //   "G0 X50",
                                  //   "G0 X-50",
                                  //   "G90",
                                  //   "M400",
                                  //   "M118 P0 Port 4 Done",
                                  // ];
                                  // controller.sendGcode("${code.join(" - ")} - ");
                                  // provider.runStartProcess(context);
                                  if (loader.$2) return;
                                  if (provider.selectedEmpId?.isEmpty ?? true) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          "Please select Employee id first",
                                        ),
                                      ),
                                    );
                                    return;
                                  } else {
                                    if (!loading.$1) {
                                      provider.pickPacket(context);
                                    } else {
                                      port4Provider.placePacket(context);
                                      provider.qrFocus.requestFocus();
                                    }
                                  }
                                },
                                child: Container(
                                  width: size > 400 ? 400 : size - 40,
                                  height: 50,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color: loader.$2
                                        ? Colors.grey
                                        : Colors.black,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(
                                    loading.$1
                                        ? loader.$1
                                              ? "QR SCANNING..."
                                              : loader.$3
                                              ? "PLACING..."
                                              : 'PLACE'
                                        : loader.$2
                                        ? "PROCESSING..."
                                        : 'PICK',
                                    style: TextStyle(color: Colors.white),
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                      Consumer<MainProvider>(
                        builder: (context, provider, child) {
                          return Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: ['Inventory', 'History', 'Not Returned'].map((
                              e,
                            ) {
                              final isSelected = provider.inventoryString == e;
                              return InkWell(
                                onTap: () => provider.changeIsInventory(e),
                                child: Container(
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color: Colors.transparent,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  width: size / 3 - 40,
                                  height: 50,
                                  child: Column(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        spacing: 10,
                                        children: [
                                          Text(
                                            e == 'Inventory'
                                                ? '$e (${provider.inventoryList.where((e) => e.storedBox.contains(provider.filterString == 'All' ? '' : provider.filterString)).length})'
                                                : '$e (${e == 'History' ? provider.historyList.length : provider.historyList.where((e) => !e.isStored).toList().length})',
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                              fontSize: 20,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                          if (e == 'Inventory')
                                            InkWell(
                                              onTap: () => provider
                                                  .exportJsonToExcel(context),
                                              child: Icon(
                                                Icons.download_rounded,
                                              ),
                                            ),
                                        ],
                                      ),
                                      Divider(
                                        thickness: 4,
                                        color: isSelected
                                            ? Colors.green
                                            : Colors.transparent,
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            }).toList(),
                          );
                        },
                      ),
                      Consumer<MainProvider>(
                        builder: (context, provider, child) {
                          return provider.inventoryString == 'Inventory'
                              ? Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceAround,
                                  children: ['All', 'A1', 'A2', 'A3', 'A4'].map(
                                    (e) {
                                      final isSelected =
                                          provider.filterString == e;
                                      return InkWell(
                                        onTap: () => provider.changeFilter(e),
                                        child: Container(
                                          alignment: Alignment.center,
                                          decoration: BoxDecoration(
                                            color: Colors.transparent,
                                            borderRadius: BorderRadius.circular(
                                              8,
                                            ),
                                          ),
                                          width: size / 5 - 40,
                                          height: 35,
                                          margin: EdgeInsets.only(top: 5),
                                          child: Column(
                                            mainAxisAlignment:
                                                MainAxisAlignment.spaceBetween,
                                            children: [
                                              Text(
                                                e,
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: TextStyle(
                                                  fontSize: 16,
                                                  fontWeight: FontWeight.w700,
                                                ),
                                              ),
                                              Divider(
                                                thickness: 4,
                                                height: 1,
                                                color: isSelected
                                                    ? Colors.green
                                                    : Colors.transparent,
                                              ),
                                            ],
                                          ),
                                        ),
                                      );
                                    },
                                  ).toList(),
                                )
                              : SizedBox();
                        },
                      ),
                      Consumer<MainProvider>(
                        builder: (context, provider, child) {
                          return Padding(
                            padding: const EdgeInsets.only(top: 10, bottom: 30),
                            child: provider.inventoryString == 'Inventory'
                                ? Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: provider.inventoryList
                                        .where(
                                          (e) => e.storedBox.contains(
                                            provider.filterString == 'All'
                                                ? ''
                                                : provider.filterString,
                                          ),
                                        )
                                        .toList()
                                        .map(
                                          (e) => Padding(
                                            padding: const EdgeInsets.symmetric(
                                              vertical: 8,
                                            ),
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Row(
                                                  children: [
                                                    Expanded(
                                                      child: Text(
                                                        "Barcode: ${e.barcode}",
                                                        style: TextStyle(
                                                          fontSize: 18,
                                                          fontWeight:
                                                              FontWeight.w600,
                                                        ),
                                                      ),
                                                    ),
                                                    Text(
                                                      "Pickup by: ${e.empId}${(e.empName?.isEmpty ?? true) ? '' : ' (${e.empName ?? ''})'}",
                                                      style: TextStyle(
                                                        fontSize: 14,
                                                        fontWeight:
                                                            FontWeight.w400,
                                                        color: Colors.black
                                                            .withValues(
                                                              alpha: .8,
                                                            ),
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                                Row(
                                                  mainAxisAlignment:
                                                      MainAxisAlignment
                                                          .spaceBetween,
                                                  children: [
                                                    Text(
                                                      "Location: ${e.index}   ||   Box: ${e.storedBox}",
                                                      style: TextStyle(
                                                        fontSize: 14,
                                                        fontWeight:
                                                            FontWeight.w400,
                                                        color: Colors.black
                                                            .withValues(
                                                              alpha: .8,
                                                            ),
                                                      ),
                                                    ),
                                                    Text(
                                                      DateFormat(
                                                        'dd MMM, yy, hh:mm a',
                                                      ).format(
                                                        DateTime.tryParse(
                                                              e.date,
                                                            ) ??
                                                            DateTime.now(),
                                                      ),
                                                      style: TextStyle(
                                                        fontSize: 12,
                                                        color: Colors.black54,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ],
                                            ),
                                          ),
                                        )
                                        .toList(),
                                  )
                                : Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children:
                                        (provider.inventoryString == 'History'
                                                ? provider.historyList
                                                : provider.historyList
                                                      .where((e) => !e.isStored)
                                                      .toList())
                                            .map(
                                              (e) => Padding(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                      vertical: 8,
                                                    ),
                                                child: Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    Text(
                                                      "Barcode: ${e.barcode}",
                                                      style: TextStyle(
                                                        fontSize: 18,
                                                        fontWeight:
                                                            FontWeight.w600,
                                                      ),
                                                    ),
                                                    Row(
                                                      mainAxisAlignment:
                                                          MainAxisAlignment
                                                              .spaceBetween,
                                                      children: [
                                                        Text(
                                                          "Pickup by: ${e.pickupEmpId}${(e.pickupEmpName?.isEmpty ?? true) ? '' : ' (${e.pickupEmpName ?? ''})'}",
                                                          style: TextStyle(
                                                            fontSize: 14,
                                                            fontWeight:
                                                                FontWeight.w400,
                                                            color: Colors.black
                                                                .withValues(
                                                                  alpha: .8,
                                                                ),
                                                          ),
                                                        ),
                                                        Text(
                                                          DateFormat(
                                                            'dd MMM, yy, hh:mm a',
                                                          ).format(
                                                            DateTime.tryParse(
                                                                  e.pickDate,
                                                                ) ??
                                                                DateTime.now(),
                                                          ),
                                                          style: TextStyle(
                                                            fontSize: 12,
                                                            color:
                                                                Colors.black54,
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                    if (e.storeEmpId?.isEmpty ??
                                                        true)
                                                      Text(
                                                        "Packet not stored yet",
                                                        style: TextStyle(
                                                          fontSize: 14,
                                                          fontWeight:
                                                              FontWeight.w400,
                                                          color: Colors.black
                                                              .withValues(
                                                                alpha: .8,
                                                              ),
                                                        ),
                                                      )
                                                    else
                                                      Row(
                                                        mainAxisAlignment:
                                                            MainAxisAlignment
                                                                .spaceBetween,
                                                        children: [
                                                          Text(
                                                            "Stored by: ${e.storeEmpId}${(e.storeEmpName?.isEmpty ?? true) ? '' : ' (${e.storeEmpName ?? ''})'}",
                                                            style: TextStyle(
                                                              fontSize: 14,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w400,
                                                              color: Colors
                                                                  .black
                                                                  .withValues(
                                                                    alpha: .8,
                                                                  ),
                                                            ),
                                                          ),
                                                          Text(
                                                            DateFormat(
                                                              'dd MMM, yy, hh:mm a',
                                                            ).format(
                                                              DateTime.tryParse(
                                                                    e.storeDate ??
                                                                        '',
                                                                  ) ??
                                                                  DateTime.now(),
                                                            ),
                                                            style: TextStyle(
                                                              fontSize: 12,
                                                              color: Colors
                                                                  .black54,
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                  ],
                                                ),
                                              ),
                                            )
                                            .toList(),
                                  ),
                          );
                        },
                      ),
                    ],
                  ),
                );
        },
      ),
    );
  }
}
