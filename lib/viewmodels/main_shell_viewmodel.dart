import 'package:material_ui/material_ui.dart';

/// The four main page buttons in the floating bottom navigation bar.
enum NavTab {
  home(0, 'Home'),
  chats(1, 'Chats'),
  report(2, 'Report'),
  myReports(3, 'My Reports'),
  cicsMap(4, 'CICS Map');

  final int tabIndex;
  final String label;
  const NavTab(this.tabIndex, this.label);
}

/// ViewModel coordinating the active destination in the main authenticated shell.
class MainShellViewModel extends ChangeNotifier {
  NavTab _currentTab;

  MainShellViewModel({NavTab initialTab = NavTab.home})
      : _currentTab = initialTab;

  NavTab get currentTab => _currentTab;
  int get currentIndex => _currentTab.tabIndex;

  void selectTab(NavTab tab) {
    if (_currentTab == tab) return;
    _currentTab = tab;
    notifyListeners();
  }

  void selectIndex(int index) {
    if (index < 0 || index >= NavTab.values.length) return;
    selectTab(NavTab.values[index]);
  }
}
