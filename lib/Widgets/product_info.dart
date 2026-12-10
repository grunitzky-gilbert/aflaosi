import 'package:aflaosi/Widgets/ProductAvailabilityTag.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class ProductInfo extends StatelessWidget {
  const ProductInfo({
    super.key,
    required this.title,
    required this.brand,
    required this.description,
    required this.rating,
    required this.quantity,
    required this.numOfReviews,
    required this.isAvailable,
    required this.color,
    required this.condtion,
    required this.cylinder,
    required this.engine,
    required this.horsePo,
    required this.DriveTrain,
    required this.fuel,
    required this.seats,
    required this.transition,
    required this.year,
    required this.screenSize,
    required this.features,
    required this.battery,
    required this.storage,
    required this.ram,
    required this.resolution,
    required this.cardSlot,
    required this.sim,
    required this.fc,
    required this.mc,
    required this.os,
  });

  final String title, brand, description;
  final String color,
      condtion,
      cylinder,
      engine,
      horsePo,
      DriveTrain,
      fuel,
      seats,
      transition,
      year,
      screenSize,
      features,
      battery,
      storage,
      ram,
      resolution,
      cardSlot,
      sim,
      fc,
      mc,
      os;
  final double rating;
  final int numOfReviews, quantity;
  final bool isAvailable;

  @override
  Widget build(BuildContext context) {
    return Container(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          Row(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  ProductAvailabilityTag(
                      isAvailable: quantity < 1 ? false : true),
                  const SizedBox(width: 12 / 4),
                  quantity != 0
                      ? Text(
                          " $quantity".toUpperCase(),
                          style: const TextStyle(
                              fontSize: 12, color: Colors.black),
                        )
                      : const SizedBox.shrink(),
                ],
              ),
              const Spacer(),
              SvgPicture.asset("assets/icon/Star_filled.svg"),
              const SizedBox(width: 12 / 4),
              Text(
                "$rating ",
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              Text("($numOfReviews Reviews)")
            ],
          ),
          const SizedBox(height: 12),
          Text(
            brand.toUpperCase(),
            style: const TextStyle(fontSize: 20, color: Colors.black),
          ),
          const SizedBox(height: 12 / 2),
          Text(
            title.trim(),
            maxLines: 2,
            style: const TextStyle(fontSize: 20, color: Colors.black),
          ),
          const SizedBox(height: 12),
          color != ""
              ? Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.color_lens,
                      color: Colors.deepPurple,
                    ),
                    Text(
                      color.toUpperCase(),
                      style: const TextStyle(fontSize: 12, color: Colors.black),
                    ),
                  ],
                )
              : const SizedBox.shrink(),
          condtion != ""
              ? Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.local_fire_department_outlined,
                      color: Colors.red,
                    ),
                    Expanded(
                        child: Text(
                      condtion.toUpperCase(),
                      style: const TextStyle(fontSize: 12, color: Colors.black),
                    )),
                  ],
                )
              : const SizedBox.shrink(),
          engine != ""
              ? Row(
                  children: [
                    const Icon(
                      Icons.engineering,
                      color: Colors.deepPurple,
                    ),
                    Expanded(
                        child: Text(
                      engine.toUpperCase(),
                      style: const TextStyle(fontSize: 12, color: Colors.black),
                    )),
                  ],
                )
              : const SizedBox.shrink(),
          horsePo != ""
              ? Row(
                  children: [
                    const Icon(
                      Icons.heat_pump_outlined,
                      color: Colors.deepPurple,
                    ),
                    Expanded(
                        child: Text(
                      horsePo.toUpperCase(),
                      style: const TextStyle(fontSize: 12, color: Colors.black),
                    )),
                  ],
                )
              : const SizedBox.shrink(),
          DriveTrain != ""
              ? Row(
                  children: [
                    const Icon(
                      Icons.train,
                      color: Colors.deepPurple,
                    ),
                    Expanded(
                        child: Text(
                      DriveTrain.toUpperCase(),
                      style: const TextStyle(fontSize: 12, color: Colors.black),
                    )),
                  ],
                )
              : const SizedBox.shrink(),
          fuel != ""
              ? Row(
                  children: [
                    const Icon(
                      Icons.oil_barrel,
                      color: Colors.deepPurple,
                    ),
                    Expanded(
                        child: Text(
                      fuel.toUpperCase(),
                      style: const TextStyle(fontSize: 12, color: Colors.black),
                    )),
                  ],
                )
              : const SizedBox.shrink(),
          seats != ""
              ? Row(
                  children: [
                    const Icon(
                      Icons.event_seat,
                      color: Colors.deepPurple,
                    ),
                    Expanded(
                        child: Text(
                      seats.toUpperCase(),
                      style: const TextStyle(fontSize: 12, color: Colors.black),
                    )),
                  ],
                )
              : const SizedBox.shrink(),
          transition != ""
              ? Row(
                  children: [
                    const Icon(
                      Icons.transit_enterexit,
                      color: Colors.deepPurple,
                    ),
                    Expanded(
                        child: Text(
                      transition.toUpperCase(),
                      style: const TextStyle(fontSize: 12, color: Colors.black),
                    )),
                  ],
                )
              : const SizedBox.shrink(),
          year != ""
              ? Row(
                  children: [
                    const Icon(
                      Icons.calendar_today,
                      color: Colors.deepPurple,
                    ),
                    Expanded(
                        child: Text(
                      year.toUpperCase(),
                      style: const TextStyle(fontSize: 12, color: Colors.black),
                    )),
                  ],
                )
              : const SizedBox.shrink(),
          screenSize != ""
              ? Row(
                  children: [
                    const Icon(
                      Icons.photo_size_select_actual,
                      color: Colors.deepPurple,
                    ),
                    Expanded(
                        child: Text(
                      screenSize.toUpperCase(),
                      style: const TextStyle(fontSize: 12, color: Colors.black),
                    )),
                  ],
                )
              : const SizedBox.shrink(),
          features != ""
              ? Row(
                  children: [
                    const Icon(
                      Icons.arrow_drop_down_circle,
                      color: Colors.deepPurple,
                    ),
                    Expanded(
                        child: Text(
                      features.toUpperCase(),
                      style: const TextStyle(fontSize: 12, color: Colors.black),
                    )),
                  ],
                )
              : const SizedBox.shrink(),
          battery != ""
              ? Row(
                  children: [
                    const Icon(
                      Icons.battery_std,
                      color: Colors.deepPurple,
                    ),
                    Expanded(
                        child: Text(
                      battery.toUpperCase(),
                      style: const TextStyle(fontSize: 12, color: Colors.black),
                    )),
                  ],
                )
              : const SizedBox.shrink(),
          storage != ""
              ? Row(
                  children: [
                    const Icon(
                      Icons.storage,
                      color: Colors.deepPurple,
                    ),
                    Expanded(
                        child: Text(
                      storage.toUpperCase(),
                      style: const TextStyle(fontSize: 12, color: Colors.black),
                    )),
                  ],
                )
              : const SizedBox.shrink(),
          ram != ""
              ? Row(
                  children: [
                    const Icon(
                      Icons.speed_sharp,
                      color: Colors.deepPurple,
                    ),
                    Expanded(
                        child: Text(
                      ram.toUpperCase(),
                      style: const TextStyle(fontSize: 12, color: Colors.black),
                    )),
                  ],
                )
              : const SizedBox.shrink(),
          resolution != ""
              ? Row(
                  children: [
                    const Icon(
                      Icons.settings_display,
                      color: Colors.deepPurple,
                    ),
                    Expanded(
                        child: Text(
                      resolution.toUpperCase(),
                      style: const TextStyle(fontSize: 12, color: Colors.black),
                    )),
                  ],
                )
              : const SizedBox.shrink(),
          cardSlot != ""
              ? Row(
                  children: [
                    const Icon(
                      Icons.sd_card,
                      color: Colors.deepPurple,
                    ),
                    Expanded(
                        child: Text(
                      cardSlot.toUpperCase(),
                      style: const TextStyle(fontSize: 12, color: Colors.black),
                    )),
                  ],
                )
              : const SizedBox.shrink(),
          sim != ""
              ? Row(
                  children: [
                    const Icon(
                      Icons.sim_card_rounded,
                      color: Colors.deepPurple,
                    ),
                    Expanded(
                        child: Text(
                      sim.toUpperCase(),
                      style: const TextStyle(fontSize: 12, color: Colors.black),
                    )),
                  ],
                )
              : const SizedBox.shrink(),
          fc != ""
              ? Row(
                  children: [
                    const Icon(
                      Icons.camera_front,
                      color: Colors.deepPurple,
                    ),
                    Expanded(
                        child: Text(
                      fc.toUpperCase(),
                      style: const TextStyle(fontSize: 12, color: Colors.black),
                    )),
                  ],
                )
              : const SizedBox.shrink(),
          mc != ""
              ? Row(
                  children: [
                    const Icon(
                      Icons.camera_rear,
                      color: Colors.deepPurple,
                    ),
                    Expanded(
                        child: Text(
                      mc.toUpperCase(),
                      style: const TextStyle(fontSize: 12, color: Colors.black),
                    )),
                  ],
                )
              : const SizedBox.shrink(),
          os != ""
              ? Row(
                  children: [
                    const Icon(
                      Icons.phone_iphone_rounded,
                      color: Colors.deepPurple,
                    ),
                    Expanded(
                        child: Text(
                      os.toUpperCase(),
                      style: const TextStyle(fontSize: 12, color: Colors.black),
                    )),
                  ],
                )
              : const SizedBox.shrink(),
          const SizedBox(height: 12),
          const Text(
            "DESCRIPTION",
            style: TextStyle(fontSize: 20, color: Colors.black),
          ),
          const SizedBox(height: 12 / 2),
          Text(
            description,
            style:
                const TextStyle(height: 1.4, fontSize: 18, color: Colors.black),
          ),
          const SizedBox(height: 12 / 2),
        ],
      ),
    );
  }
}
