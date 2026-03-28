import 'package:armaan_mini_market/constants/app_colors.dart';
import 'package:armaan_mini_market/presentation/Cart/cart_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class _InstructionChipData {
  final String apiValue;
  final IconData icon;
  final String label;

  const _InstructionChipData(this.apiValue, this.icon, this.label);
}

const List<_InstructionChipData> _kInstructionChips = [
  _InstructionChipData(
    CartController.instructionLeaveAtDoor,
    Icons.door_front_door_outlined,
    'Leave at\ndoor',
  ),
  _InstructionChipData(
    CartController.instructionAvoidCalling,
    Icons.phone_disabled_outlined,
    'Avoid\ncalling',
  ),
  _InstructionChipData(
    CartController.instructionDontRingBell,
    Icons.notifications_off_outlined,
    'Don\'t ring\nbell',
  ),
];

/// Delivery instruction chips. Selection state lives in [instructionsNotifier]
/// (`ValueNotifier<Set<String>>`); tap [onToggleInstruction] with the chip API id.
class DeliveryInstructionsSection extends StatelessWidget {
  const DeliveryInstructionsSection({
    super.key,
    required this.instructionsNotifier,
    required this.onToggleInstruction,
  });

  final ValueNotifier<Set<String>> instructionsNotifier;
  final ValueChanged<String> onToggleInstruction;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'ADD DELIVERY INSTRUCTIONS',
          style: TextStyle(
            fontWeight: FontWeight.w600,
            color: Colors.grey.shade600,
            fontSize: 12.sp,
            letterSpacing: 0.6,
          ),
        ),
        SizedBox(height: 10.h),
        SizedBox(
          height: 100.h,
          child: ValueListenableBuilder<Set<String>>(
            valueListenable: instructionsNotifier,
            builder: (context, selected, _) {
              return ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: _kInstructionChips.length,
                separatorBuilder: (_, __) => SizedBox(width: 12.w),
                itemBuilder: (context, index) {
                  final item = _kInstructionChips[index];
                  final isSelected = selected.contains(item.apiValue);
                  return GestureDetector(
                    onTap: () => onToggleInstruction(item.apiValue),
                    child: Container(
                      width: 100.w,
                      padding:
                          EdgeInsets.symmetric(horizontal: 8.w, vertical: 8.h),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14.r),
                        border: Border.all(
                          color: isSelected
                              ? AppColors.primary
                              : Colors.transparent,
                          width: 2,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.06),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            item.icon,
                            size: 26.sp,
                            color: Colors.grey.shade800,
                          ),
                          SizedBox(height: 6.h),
                          Text(
                            item.label,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 11.sp,
                              fontWeight: FontWeight.w500,
                              color: Colors.grey.shade800,
                              height: 1.2,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}
