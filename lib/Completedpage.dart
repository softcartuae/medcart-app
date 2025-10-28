import 'package:armaan_mini_market/constants/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:lottie/lottie.dart';
import 'package:intl/intl.dart';
import 'package:armaan_mini_market/presentation/bottomnav/page/bottom_nav.dart';

class Completedpage extends StatelessWidget {
  final String? orderId;
  final String? orderDate;
  const Completedpage({super.key, this.orderId, this.orderDate});

  @override
  Widget build(BuildContext context) {
    String _formatOrderDate(String raw) {
      try {
        // Try ISO or common formats
        DateTime? parsed = DateTime.tryParse(raw);
        if (parsed == null) {
          // Fallback: if raw contains space 'YYYY-MM-DD HH:mm', take date part
          final datePart = raw.split(' ').first;
          parsed = DateTime.tryParse(datePart);
        }
        if (parsed != null) {
          return DateFormat('dd MMM yyyy').format(parsed.toLocal());
        }
      } catch (_) {}
      // Last fallback: take first 10 chars if it looks like a date
      return raw.length >= 10 ? raw.substring(0, 10) : raw;
    }

    String _formatOrderTime(String raw) {
      try {
        DateTime? parsed = DateTime.tryParse(raw);
        if (parsed == null) {
          // Try combining date and time if split
          final parts = raw.split(' ');
          if (parts.length >= 2) {
            parsed = DateTime.tryParse('${parts[0]}T${parts[1]}');
          }
        }
        if (parsed != null) {
          return DateFormat('hh:mm a').format(parsed.toLocal());
        }
      } catch (_) {}
      return '';
    }

    return WillPopScope(
      onWillPop: () async {
        GetStorage().write('status', '0');
        Get.offAll(CustomBottomNavBar());
        return false;
      },
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () {
              GetStorage().write('status', '0');
              Get.offAll(CustomBottomNavBar());
            },
          ),
          title: const Text(''),
          backgroundColor: Colors.white,
          elevation: 0,
        ),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox(
                width: 250.w,
                height: 220.h,
                child: Lottie.asset(
                  'assets/ordeerlotty.json',
                  fit: BoxFit.contain,
                  repeat: true,
                  animate: true,
                  errorBuilder: (context, error, stackTrace) {
                    return const Icon(Icons.error, color: AppColors.primary);
                  },
                ),
              )
                  .animate()
                  .fadeIn(duration: 600.ms)
                  .slideY(begin: 1, end: 0, duration: 800.ms),
              const SizedBox(height: 30),
              const Text(
                'Order Confirmed!',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Colors.green,
                ),
              ).animate().fadeIn(duration: 800.ms, delay: 200.ms),
              const SizedBox(height: 10),
              const Text(
                'Thank you for your purchase. Your order has been successfully placed.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16, color: Colors.black54),
              ).animate().fadeIn(duration: 900.ms, delay: 400.ms),
              if (orderId != null) ...[
                const SizedBox(height: 12),
                Text(
                  'Order ID: \#$orderId',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                ).animate().fadeIn(duration: 900.ms, delay: 500.ms),
              ],
              if (orderDate != null) ...[
                const SizedBox(height: 6),
                Text(
                  'Order Date : ${_formatOrderDate(orderDate!)} ${_formatOrderTime(orderDate!)}',
                  style: const TextStyle(
                    fontSize: 14,
                    color: Colors.black54,
                  ),
                ).animate().fadeIn(duration: 900.ms, delay: 600.ms),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
