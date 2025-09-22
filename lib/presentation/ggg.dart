import 'dart:convert';
import 'package:flutter/material.dart';
// import 'package:blue_thermal_printer/blue_thermal_printer.dart';
import 'package:esc_pos_printer/esc_pos_printer.dart';
import 'package:esc_pos_utils/esc_pos_utils.dart';

class PrinterPage extends StatefulWidget {
  @override
  _PrinterPageState createState() => _PrinterPageState();
}

class _PrinterPageState extends State<PrinterPage> {
  // BlueThermalPrinter printerBluetooth = BlueThermalPrinter.instance;
  late NetworkPrinter printerWiFi; // Declare printerWiFi but initialize later
  // List<BluetoothDevice> devices = [];
  bool isConnectedBluetooth = false;
  bool isConnectedWiFi = false;

  @override
  void initState() {
    super.initState();
    _initializeWiFiPrinter();
    // _getBondedDevices();
  }

  // Initialize Wi-Fi printer
  Future<void> _initializeWiFiPrinter() async {
    final profile = await CapabilityProfile.load();
    printerWiFi = NetworkPrinter(PaperSize.mm80, profile);
  }

  // Get the list of bonded Bluetooth devices
  // Future<void> _getBondedDevices() async {
  //   List<BluetoothDevice> _devices = await printerBluetooth.getBondedDevices();
  //   setState(() {
  //     devices = _devices;
  //   });
  // }

  // Attempt to connect to a Bluetooth device and print a test page
  // Future<void> _printReceiptBluetooth() async {
  //   if (devices.isEmpty) {
  //     print("No paired devices found");
  //     return;
  //   }
  //
  //   // Find the Bluetooth device with the given MAC address
  //   BluetoothDevice targetDevice = devices.firstWhere(
  //         (device) => device.address == "00:13:7B:09:DC:E7", // Using the provided MAC address
  //     orElse: () => throw Exception("Device not found"),
  //   );
  //
  //   bool connectionResult = await printerBluetooth.connect(targetDevice);
  //
  //   if (connectionResult) {
  //     setState(() {
  //       isConnectedBluetooth = true;
  //     });
  //
  //     // Print some text using the correct method
  //     printerBluetooth.writeBytes(utf8.encode("Hello World from Bluetooth\nThis is a Bluetooth printer test!\n"));
  //
  //     // Cut the paper
  //     printerBluetooth.paperCut();
  //
  //     // Disconnect the printer
  //     printerBluetooth.disconnect();
  //     setState(() {
  //       isConnectedBluetooth = false;
  //     });
  //   } else {
  //     print("Failed to connect to the Bluetooth printer");
  //   }
  // }

  // Attempt to connect to a Wi-Fi printer and print a test page
  Future<void> _printReceiptWiFi() async {
    String printerAddress = '192.168.1.87'; // Corrected printer IP
    int printerPort = 9100; // Confirmed port from the receipt

    // Attempt to connect to the Wi-Fi printer
    final result = await printerWiFi.connect(printerAddress, port: printerPort);

    if (result == PosPrintResult.success) {
      setState(() {
        isConnectedWiFi = true;
      });

      // Print some text using the Wi-Fi printer
      printerWiFi.text("Hello World from Wi-Fi Printer");
      printerWiFi.text("This is a Wi-Fi printer test!");

      // Cut the paper
      printerWiFi.cut();

      // Disconnect the printer
      printerWiFi.disconnect();
      setState(() {
        isConnectedWiFi = false;
      });
    } else {
      print("Failed to connect to the Wi-Fi printer");
    }
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Printer Example'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Column(
            children: [
              // if (devices.isEmpty)
              //   Text("No paired Bluetooth devices found.")
              // else
              //   Column(
              //     crossAxisAlignment: CrossAxisAlignment.start,
              //     children: [
              //       Text("Paired Bluetooth Devices:"),
              //       ...devices.map((device) => ListTile(
              //         title: Text(device.name ?? 'Unknown Device'),
              //         subtitle: Text("${device.address}"),
              //       )),
              //       SizedBox(height: 20),
              //       ElevatedButton(
              //         onPressed: _printReceiptBluetooth,
              //         child: Text(isConnectedBluetooth ? "Printing..." : "Print Receipt (Bluetooth)"),
              //       ),
              //     ],
              //   ),
              SizedBox(height: 20),
              ElevatedButton(
                onPressed: _printReceiptWiFi,
                child: Text(isConnectedWiFi ? "Printing..." : "Print Receipt (Wi-Fi)"),
              ),
              if (isConnectedBluetooth || isConnectedWiFi) CircularProgressIndicator(),
            ],
          ),
        ),
      ),
    );
  }
}
