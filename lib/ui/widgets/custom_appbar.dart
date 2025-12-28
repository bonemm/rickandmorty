import 'package:flutter/material.dart';
import 'package:rickandmorty_test/di/dependencies_scope.dart';

class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  const CustomAppBar({super.key, required this.title, this.leading});
  final String title;
  final Widget? leading;
  @override
  Widget build(BuildContext context) {
    var themeService = DependenciesScope.of(context).themeService;
    return AppBar(
      actionsPadding: EdgeInsets.only(right: 6),
      leading: leading,
      actions: [
        IconButton(
          onPressed: () => themeService.toggleTheme(),
          icon: Image.asset(
            'assets/night-mode.png',
            height: 35,
            width: 35,
            color: Theme.of(context).brightness == Brightness.dark ? Colors.white : Colors.black,
          ),
        ),
      ],
      centerTitle: true,
      title: Text(title),
    );
  }

  @override
  Size get preferredSize => Size.fromHeight(60);
}
