import 'package:armaan_mini_market/constants/app_colors.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_map_location_marker/flutter_map_location_marker.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_state_manager/src/rx_flutter/rx_obx_widget.dart';

import 'SkipController.dart';

class Skipmap extends StatelessWidget {
  Skipmap({super.key});
  final SkipController controller = Get.put(SkipController());
  final MapController mapController = MapController();
  @override
  Widget build(BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await controller.getCurrentLocation();
      mapController.move(controller.currentLocation.value,
          15.0); // Move map to current location
    });
    return SizedBox(
      height: 350.h,
      child: Obx(() {
        return FlutterMap(
          mapController: mapController,
          options: MapOptions(
            initialCenter:
                controller.currentLocation.value, // Use initialCenter
            initialZoom: 15.0, // Use initialZoom
            onTap: (tapPosition, point) async {
              controller.currentLocation.value = point;
              await controller.reverseGeocode(point);
            },
          ),
          children: [
            TileLayer(
              urlTemplate:
                  'https://mt{s}.google.com/vt/lyrs=m&x={x}&y={y}&z={z}',
              subdomains: const ['0', '1', '2', '3'],
            ),
            CurrentLocationLayer(),
            MarkerLayer(
              markers: [
                Marker(
                  point: controller.currentLocation.value,
                  width: 40.w,
                  height: 40.h,
                  child: Icon(
                    Icons.location_pin,
                    size: 40,
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
          ],
        );
      }),
    );
  }
}
