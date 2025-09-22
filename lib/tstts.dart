import 'dart:io';

import 'package:flutter/material.dart';

class PrinterSelectionPage extends StatefulWidget {
  @override
  _PrinterSelectionPageState createState() => _PrinterSelectionPageState();
}

class _PrinterSelectionPageState extends State<PrinterSelectionPage> {
  List<String> availablePrinters = [];
  bool isScanning = false;

  @override
  void initState() {
    super.initState();
    scanForPrinters(); // Start scanning when the page opens
  }

  Future<void> scanForPrinters() async {
    setState(() {
      isScanning = true;
      availablePrinters.clear();
    });

    String? localIp = await _getLocalIp();
    if (localIp == null) {
      print("Failed to get local IP");
      setState(() => isScanning = false);
      return;
    }

    String subnet = localIp.substring(0, localIp.lastIndexOf('.'));
    List<Future<void>> scanFutures = [];

    for (int i = 1; i < 255; i++) {
      String ip = '$subnet.$i';
      scanFutures.add(_checkPrinter(ip));
    }

    await Future.wait(scanFutures);
    setState(() => isScanning = false);
  }

  Future<String?> _getLocalIp() async {
    for (var interface in await NetworkInterface.list()) {
      for (var addr in interface.addresses) {
        if (addr.address.startsWith('192.') || addr.address.startsWith('10.')) {
          return addr.address;
        }
      }
    }
    return null;
  }

  Future<void> _checkPrinter(String ip) async {
    try {
      final socket = await Socket.connect(ip, 9100, timeout: Duration(milliseconds: 500));
      socket.destroy();
      setState(() {
        availablePrinters.add(ip);
      });
    } catch (e) {
print("Printer not connected");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Select a WiFi Printer")),
      body: isScanning
          ? Center(child: CircularProgressIndicator())
          : ListView.builder(
        itemCount: availablePrinters.length,
        itemBuilder: (context, index) {
          return ListTile(
            title: Text("Printer ${index + 1} - ${availablePrinters[index]}"),
            onTap: () => Navigator.pop(context, availablePrinters[index]),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: scanForPrinters,
        child: Icon(Icons.refresh),
      ),
    );
  }
}
