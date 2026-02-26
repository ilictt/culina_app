import 'package:flutter/material.dart';
import 'package:culina_app/models/category.dart';

class CategoryGridItem extends StatelessWidget {
  CategoryGridItem({
    super.key,
    required this.category,
    required this.onSelectCategory,
    required this.height,
  });

  final Category category;
  final void Function() onSelectCategory;
  final double height;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onSelectCategory,
      splashColor: Theme.of(context).primaryColor,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        height: height,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: LinearGradient(
            //pokusaj gradienta
            colors: [
              category.color.withAlpha(128),
              category.color.withAlpha(230),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Text(
          category.title,
          style: Theme.of(context).textTheme.titleLarge!.copyWith(
            color: Theme.of(context).colorScheme.onSurface,
            fontSize: 18,
          ),
        ),
      ),
    );
  }
}
