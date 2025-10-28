import 'dart:async';

import 'package:armaan_mini_market/constants/app_colors.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:armaan_mini_market/Completedpage.dart';

class PromotionTimer extends StatefulWidget {
  final DateTime endDate;

  PromotionTimer({required this.endDate});

  @override
  _PromotionTimerState createState() => _PromotionTimerState();
}

class _PromotionTimerState extends State<PromotionTimer> {
  late Timer _timer;
  late Duration _remainingTime;

  @override
  void initState() {
    super.initState();
    _remainingTime = widget.endDate.difference(DateTime.now());
    _startTimer();
  }

  void _startTimer() {
    _timer = Timer.periodic(Duration(seconds: 1), (timer) {
      final now = DateTime.now();
      if (widget.endDate.isBefore(now)) {
        _timer.cancel();
        setState(() {
          _remainingTime = Duration.zero;
        });
      } else {
        setState(() {
          _remainingTime = widget.endDate.difference(now);
        });
      }
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_remainingTime.isNegative) {
      return const Text(
        'Expired',
        style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold),
      );
    }

    final days = _remainingTime.inDays;
    final hours = _remainingTime.inHours % 24;
    final minutes = _remainingTime.inMinutes % 60;
    final seconds = _remainingTime.inSeconds % 60;

    return Text(
      'Ends in: ${days}d ${hours}h ${minutes}m ${seconds}s',
      style: TextStyle(
        fontSize: 15.sp,
        fontWeight: FontWeight.w700,
        color: Colors.white,
      ),
      textAlign: TextAlign.center,
    );
  }
}
