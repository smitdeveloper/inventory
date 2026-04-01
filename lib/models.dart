class InventoryModel {
  final String empId;
  final String? empName;
  final String index;
  final String date;
  final String barcode;
  final String storedBox;

  InventoryModel({
    required this.barcode,
    required this.index,
    required this.date,
    required this.empId,
    required this.storedBox,
    this.empName,
  });

  factory InventoryModel.fromJson(Map<String, dynamic> json) {
    return InventoryModel(
      barcode: json['barcode'],
      index: json['index'],
      date: json['date'],
      empId: json['empId'],
      storedBox: json['storedBox'],
      empName: json['empName'] ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
    'barcode': barcode,
    'index': index,
    'date': date,
    'empId': empId,
    'storedBox': storedBox,
    'empName': empName,
  };
}

class HistoryModel {
  final String index;
  String? storeEmpId;
  String? storeEmpName;
  String? storeDate;
  final String pickDate;
  final String storedBox;
  final String pickupEmpId;
  final String? pickupEmpName;
  final String barcode;
  bool isStored;

  HistoryModel({
    required this.barcode,
    required this.storedBox,
    required this.index,
    this.storeDate,
    this.storeEmpId,
    required this.pickDate,
    required this.pickupEmpId,
    required this.isStored,
    this.storeEmpName,
    this.pickupEmpName,
  });

  factory HistoryModel.fromJson(Map<String, dynamic> json) {
    return HistoryModel(
      barcode: json['barcode'],
      storedBox: json['storedBox'],
      index: json['index'] ?? '',
      storeDate: json['storeDate'],
      storeEmpId: json['storeEmpId'],
      pickDate: json['pickDate'],
      pickupEmpId: json['pickupEmpId'],
      isStored: json['isStored'],
      storeEmpName: json['storeEmpName'],
      pickupEmpName: json['pickupEmpName'],
    );
  }

  Map<String, dynamic> toJson() => {
    'barcode': barcode,
    'index': index,
    'storeDate': storeDate,
    'storeEmpId': storeEmpId,
    'pickDate': pickDate,
    'pickupEmpId': pickupEmpId,
    'isStored': isStored,
    'storedBox': storedBox,
    'storeEmpName': storeEmpName,
    'pickupEmpName': pickupEmpName,
  };
}

class PositionModel {
  final String x;
  final String y;
  final String z;
  final String x1;
  final String y1;
  final String z1;
  final String z2;

  PositionModel({
    required this.x,
    required this.y,
    required this.z,
    required this.x1,
    required this.y1,
    required this.z1,
    required this.z2,
  });

  factory PositionModel.fromJson(Map<String, dynamic> json) {
    return PositionModel(
      x: json['x'],
      y: json['y'],
      z: json['z'],
      x1: json['x1'] ?? "0",
      y1: json['y1'] ?? "0",
      z1: json['z1'] ?? "0",
      z2: json['z2'] ?? "0",
    );
  }

  Map<String, dynamic> toJson() => {
    'x': x,
    'y': y,
    'z': z,
    'x1': x1,
    'y1': y1,
    'z1': z1,
    'z2': z2,
  };
}

class EmployeeModel {
  final String empId;
  final String? name;
  final String? mobile;

  EmployeeModel({required this.empId, this.name, this.mobile});

  factory EmployeeModel.fromJson(Map<String, dynamic> json) {
    return EmployeeModel(
      empId: json['empId'],
      name: json['name'] ?? '',
      mobile: json['mobile'] ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
    'empId': empId,
    'name': name,
    'mobile': mobile,
  };
}
