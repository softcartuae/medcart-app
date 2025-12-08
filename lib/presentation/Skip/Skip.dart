import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:armaan_mini_market/constants/app_colors.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_map_location_marker/flutter_map_location_marker.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:armaan_mini_market/presentation/Skip/SkipController.dart';

import '../../widgets/button/button.dart';

class SkipPage extends StatelessWidget {
  SkipPage({super.key});
  final SkipController controller = Get.put(SkipController());
  final MapController mapController = MapController();

  @override
  Widget build(BuildContext context) {
    final TextEditingController NumberController = TextEditingController();
    final TextEditingController addressController = TextEditingController();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      // await controller.getCurrentLocation();
      mapController.move(controller.currentLocation.value,
          13.0); // Move map to current location
    });
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        leading: IconButton(
          icon: Container(
              height: 22.h,
              width: 26.w,
              decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(30.r)),
              child: Center(
                  child: Icon(
                Icons.arrow_back_ios_rounded,
                color: AppColors.primary,
                size: 20.sp,
              ))),
          onPressed: () {
            Get.back();
          },
        ),
        title: const Text(
          "Skip Login",
          style: TextStyle(
            color: Colors.white,
          ),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(
            16.0), // Add some padding around the text fields
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // First TextField
              const SizedBox(
                height: 30,
              ),
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: TextField(
                  controller: controller.addressController,
                  maxLines: 3,
                  decoration: InputDecoration(
                    prefixIcon:
                        const Icon(Icons.location_on, color: AppColors.primary),
                    labelText: 'Address',
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12.r)),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12.r),
                      borderSide:
                          const BorderSide(color: AppColors.primary, width: 2),
                    ),
                    hintText: 'Enter your full address here',
                  ),
                ),
              ),
              const SizedBox(height: 20), // Add space between the text fields
              Obx(() => controller.isLoading.value
                  ? const Center(
                      child:
                          CircularProgressIndicator(color: AppColors.primary))
                  : Button(
                      color: AppColors.primary,
                      ontap: () async {
                        await controller.fetchCoordinates(
                            controller.addressController.text);
                        mapController.move(
                            controller.currentLocation.value, 15.0);
                      },
                      text: const Text('Search Address',
                          style: TextStyle(color: Colors.white)),
                    )),
              SizedBox(height: 10.h),
              SizedBox(
                height: 200.h,
                child: Obx(() {
                  return FlutterMap(
                    mapController: mapController,
                    options: MapOptions(
                      initialCenter:
                          controller.currentLocation.value, // Use initialCenter
                      initialZoom: 15,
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
                            child: const Icon(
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
              ),
              Obx(() {
                print(controller.currentLocation.value.latitude);
                print(controller.currentLocation.value.longitude);
                return Text(
                  'Latitude: ${controller.currentLocation.value.latitude}, '
                  'Longitude: ${controller.currentLocation.value.longitude}',
                  style: TextStyle(fontSize: 10.sp, color: Colors.black),
                );
              }),
              SizedBox(
                height: 10.h,
              ),
              const SizedBox(height: 20),
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: TextField(
                  controller: controller.numberController,
                  keyboardType: const TextInputType.numberWithOptions(),
                  decoration: InputDecoration(
                    prefixIcon:
                        const Icon(Icons.phone, color: AppColors.primary),
                    labelText: 'Phone number',
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12.r)),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12.r),
                      borderSide:
                          const BorderSide(color: AppColors.primary, width: 2),
                    ),
                    hintText: 'Enter your full number here',
                  ),
                ),
              ),
              Button(
                color: AppColors.primary,
                ontap: () async {
                  controller.postAddress(context);
                },
                text: const Text('Submit Address',
                    style: TextStyle(color: Colors.white)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
