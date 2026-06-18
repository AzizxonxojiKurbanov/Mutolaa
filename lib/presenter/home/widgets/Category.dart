import 'package:flutter/material.dart';
import 'package:mutolaa/presenter/home/widgets/CategoryUI.dart';
import 'package:mutolaa/utils/AppColors.dart';

class Category extends StatelessWidget {
  final bool isSelected;
  final CategoryUI categoryUI;

  const Category({
    super.key,
    required this.categoryUI,
    required this.isSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 16),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? MyCol.primary : Colors.grey,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              categoryUI.title,
              style: TextStyle(color: Colors.white, fontSize: 14),
            ),
          ],
        ),
      ),
    );
  }
}
