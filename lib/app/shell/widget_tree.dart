import 'package:flutter/material.dart';
import 'package:later/app/shell/selected_page.dart';
import 'package:later/features/history/history_page.dart';
import 'package:later/features/map/map_page.dart';
import 'package:later/features/messages/messages_page.dart';
import 'package:later/features/profile/profile_page.dart';
import 'package:later/app/shell/navbar_widget.dart';
import 'package:later/app/shell/tab_stack.dart';
import 'package:later/core/theme/app_motion.dart';
import 'package:later/core/theme/app_palette.dart';
import 'package:later/shared/widgets/system_bar_fade.dart';

List<Widget> pages = [
  const MapPage(),
  const HistoryPage(),
  const MessagesPage(),
  const ProfilePage(),
];

class WidgetTree extends StatelessWidget {
  const WidgetTree({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: selectedPageNotifier,
      builder: (context, selectedPage, child) {
        final typing =
            (ModalRoute.isCurrentOf(context) ?? true) &&
            MediaQuery.viewInsetsOf(context).bottom > 0;
        return Scaffold(
          backgroundColor: context.palette.background,
          // Only a keyboard of the tabs' own fields resizes them: one opened
          // by a card on top (a quick reply) left the map and its buttons
          // jumping about behind the scrim.
          resizeToAvoidBottomInset: ModalRoute.isCurrentOf(context) ?? true,
          body: Stack(
            children: [
              TabStack(index: selectedPage, children: pages),
              const Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: SystemBarFade(),
              ),
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                // Gone while a keyboard of the tabs' own fields is open
                // (owner, 12 Dec: the bar hovered over the keyboard).
                child: IgnorePointer(
                  ignoring: typing,
                  child: AnimatedOpacity(
                    opacity: typing ? 0 : 1,
                    duration: AppMotion.of(context, AppMotion.fast),
                    child: SafeArea(
                      child: NavbarWidget(
                        selectedIndex: selectedPage,
                        onItemTapped: (index) {
                          // The History icon always shows its first page.
                          if (index == AppTabs.history) HistoryPage.showHome();
                          selectedPageNotifier.value = index;
                        },
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
