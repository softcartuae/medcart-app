import 'package:flutter/material.dart';
import 'package:get/get.dart';

class DateAndTimeController extends GetxController {
  var selectedDate = Rxn<DateTime>();
  var selectedTime = Rxn<TimeOfDay>();
  var dateTimeText = ''.obs;

  Future<void> selectDate(BuildContext context) async {
    final DateTime today = DateTime.now();
    final DateTime tomorrow = today.add(Duration(days: 1));

    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: today,
      firstDate: today,
      lastDate: tomorrow,
    );

    if (picked != null) {
      selectedDate.value = picked;
      updateDateTimeText(context);
    }
  }

  Future<void> selectTime(BuildContext context) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );

    if (picked != null) {
      selectedTime.value = picked;
      updateDateTimeText(context);
    }
  }

  void updateDateTimeText(BuildContext context) {
    if (selectedDate.value != null && selectedTime.value != null) {
      final TimeOfDay startTime = selectedTime.value!;
      final TimeOfDay endTime = startTime.hour == 23
          ? TimeOfDay(hour: 23, minute: 59)
          : TimeOfDay(hour: startTime.hour + 1, minute: startTime.minute);

      final String timeRange = '${startTime.format(context)} - ${endTime.format(context)}';
      dateTimeText.value = '${selectedDate.value!.toLocal()}'.split(' ')[0] + ' $timeRange';
    } else if (selectedDate.value != null) {
      dateTimeText.value = '${selectedDate.value!.toLocal()}'.split(' ')[0];
    } else if (selectedTime.value != null) {
      final TimeOfDay startTime = selectedTime.value!;
      final TimeOfDay endTime = startTime.hour == 23
          ? TimeOfDay(hour: 23, minute: 59)
          : TimeOfDay(hour: startTime.hour + 1, minute: startTime.minute);
      dateTimeText.value = '${startTime.format(context)} - ${endTime.format(context)}';
    } else {
      dateTimeText.value = '';
    }
  }
}

class DateAndTimePicker extends StatelessWidget {
  final DateAndTimeController controller = Get.put(DateAndTimeController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Date & Time Picker')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            ElevatedButton(
              onPressed: () => controller.selectDate(context),
              child: Text('Select Date'),
            ),
            SizedBox(height: 20),
            ElevatedButton(
              onPressed: () => controller.selectTime(context),
              child: Text('Select Time'),
            ),
            SizedBox(height: 20),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Obx(() => TextField(
                controller: TextEditingController(text: controller.dateTimeText.value),
                readOnly: true,
                decoration: InputDecoration(
                  labelText: 'Selected Date & Time',
                  border: OutlineInputBorder(),
                ),
              )),
            ),
          ],
        ),
      ),
    );
  }
}
