import 'package:flutter/material.dart';
import 'package:skeletons/skeletons.dart';

class DiscoverCategoriesSkelton extends StatelessWidget {
  const DiscoverCategoriesSkelton({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 50, // Adjust height as needed
      child: ListView.builder(
        shrinkWrap: true,
        scrollDirection: Axis.horizontal, // Make it horizontal
        itemCount: 5, // 5 items in the horizontal list
        itemBuilder: (context, index) => const DiscoverCategorySkelton(),
      ),
    );
  }
}

class DiscoverCategorySkelton extends StatelessWidget {
  const DiscoverCategorySkelton({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
          horizontal: 10.0, vertical: 10.0), // Padding for the skeleton items
      child: Row(
        children: [
          const SkeletonAvatar(
            style: SkeletonAvatarStyle(
              shape: BoxShape.circle,
              width: 50,  // Adjust size as needed
              height: 50,
            ),
          ),
          const SizedBox(width: 10),
          // Expanded(
          //   child: const Skeleton(
          //     height: 20,
          //     width: double.infinity,
          //     radius: 8,
          //   ),
          // ),
        ],
      ),
    );
  }
}
