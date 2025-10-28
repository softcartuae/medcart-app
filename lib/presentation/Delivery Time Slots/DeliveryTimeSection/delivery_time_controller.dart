import 'package:armaan_mini_market/constants/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../Cart/cart_controller.dart';
import '../PaymentSection/Payment_Section.dart';

class DeliveryTimeController extends GetxController {
  var selectedIndex = 0.obs;
  var todayCheckedList = List.filled(25, false).obs;
  var tomorrowCheckedList = List.filled(24, false).obs;
  var showPaymentSection = false.obs;
  var selectedTimeSlot = ''.obs;
  var selectedDay = ''.obs;

  // Date and Time Picker Variables
  var selectedDate = Rxn<DateTime>();
  var selectedTime = Rxn<TimeOfDay>();
  var dateTimeText = ''.obs;

  @override
  void onInit() {
    super.onInit();
    // Set default values for "Delivery Now"
    updateSelectedIndex(0);
  }

  String getFormattedDate(DateTime date) {
    return DateFormat('dd/MM/yyyy').format(date);
  }

  String get today => getFormattedDate(DateTime.now());
  String get tomorrow =>
      getFormattedDate(DateTime.now().add(Duration(days: 1)));

  final CartController cartController = Get.put(CartController());

  void updateSelectedIndex(int index) {
    selectedIndex.value = index;
    selectedDay.value = selectedIndex.value == 0 ? 'Delivery Now' : 'Schedule';

    if (selectedIndex.value == 0) {
      // Automatically set today's date and current time for "Delivery Now"
      selectedDate.value = DateTime.now();
      final TimeOfDay now = TimeOfDay.now();
      selectedTime.value = now;

      // Calculate the time range (e.g., 10 AM - 11 AM)
      final TimeOfDay endTime =
          TimeOfDay(hour: now.hour + 1, minute: now.minute);
      selectedTimeSlot.value =
          '${now.format(Get.context!)} - ${endTime.format(Get.context!)}';

      // Update dateTimeText to show current date and time
      dateTimeText.value =
          '${getFormattedDate(selectedDate.value!)} ${now.format(Get.context!)} - ${endTime.format(Get.context!)}';
    } else {
      // Reset for "Schedule"
      selectedDate.value = null;
      selectedTime.value = null;
      selectedTimeSlot.value = '';
      dateTimeText.value = '';
    }
  }

  Future<void> selectDateTime(BuildContext context) async {
    final DateTime now = DateTime.now();
    final DateTime tomorrow = now.add(Duration(days: 1));

    final DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: now, // Restrict to today
      lastDate: tomorrow, // Restrict to tomorrow
    );

    if (pickedDate != null) {
      final TimeOfDay? pickedTime = await showTimePicker(
        context: context,
        initialTime: TimeOfDay.now(),
      );

      if (pickedTime != null) {
        selectedDate.value = DateTime(
          pickedDate.year,
          pickedDate.month,
          pickedDate.day,
          pickedTime.hour,
          pickedTime.minute,
        );
        selectedTime.value = pickedTime;
        updateDateTimeText(context);
      }
    }
  }

  void updateDateTimeText(BuildContext context) {
    if (selectedDate.value != null && selectedTime.value != null) {
      final TimeOfDay startTime = selectedTime.value!;
      final TimeOfDay endTime = startTime.hour == 23
          ? TimeOfDay(hour: 23, minute: 59)
          : TimeOfDay(hour: startTime.hour + 1, minute: startTime.minute);

      final String timeRange =
          '${startTime.format(context)} - ${endTime.format(context)}';
      dateTimeText.value =
          '${getFormattedDate(selectedDate.value!)} $timeRange';
    } else if (selectedDate.value != null) {
      dateTimeText.value = '${getFormattedDate(selectedDate.value!)}';
    } else if (selectedTime.value != null) {
      final TimeOfDay startTime = selectedTime.value!;
      final TimeOfDay endTime = startTime.hour == 23
          ? TimeOfDay(hour: 23, minute: 59)
          : TimeOfDay(hour: startTime.hour + 1, minute: startTime.minute);
      dateTimeText.value =
          '${startTime.format(context)} - ${endTime.format(context)}';
    } else {
      dateTimeText.value = '';
    }
  }

  void backToDeliveryTime() {
    showPaymentSection.value = false;
  }

  void goToPaymentSection(BuildContext context) {
    if (selectedIndex.value == 0) {
      selectedDate.value = DateTime.now();
      final TimeOfDay now = TimeOfDay.now();
      final TimeOfDay endTime =
          TimeOfDay(hour: now.hour + 1, minute: now.minute);
      selectedTimeSlot.value =
          '${now.format(context)} - ${endTime.format(context)}';
      selectedDay.value = 'Delivery Now';
      print('SUCCESS: Selected delivery day: ${selectedDay.value}');
      print('SUCCESS: Selected time: ${selectedTimeSlot.value}');
      showPaymentSection.value = true;
    } else {
      // For "Schedule", ensure both date and time are selected
      if (selectedDate.value != null && selectedTime.value != null) {
        final TimeOfDay startTime = selectedTime.value!;
        final TimeOfDay endTime =
            TimeOfDay(hour: startTime.hour + 1, minute: startTime.minute);
        selectedTimeSlot.value =
            '${startTime.format(context)} - ${endTime.format(context)}';
        selectedDay.value = 'Schedule';

        print('SUCCESS: Selected delivery day: ${selectedDay.value}');
        print('SUCCESS: Selected time: ${selectedTimeSlot.value}');

        showPaymentSection.value = true;
      } else {
        print('ERROR: Please select both date and time before proceeding.');
        Get.snackbar(
          'Error',
          'Please select both a date and a time slot',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: AppColors.primary,
          colorText: Colors.white,
        );
      }
    }
  }

  void saveSelectedDeliveryTime() {
    selectedDay.value = selectedIndex.value == 0 ? 'Delivery Now' : 'Schedule';

    if (selectedIndex.value == 0) {
      selectedDate.value = DateTime.now();
    }

    if (selectedTimeSlot.value.isEmpty) {
    } else {
      print('SUCCESS: Selected delivery day: ${selectedDay.value}');
      print('SUCCESS: Selected time: ${selectedTimeSlot.value}');
    }
  }
}
