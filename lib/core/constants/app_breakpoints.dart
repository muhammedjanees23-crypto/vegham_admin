class AppBreakpoints {
  AppBreakpoints._();

  static const double tablet = 768;
  static const double desktop = 1024;
  static const double largeDesktop = 1440;

  static bool isMobile(double width) {
    return width < tablet;
  }

  static bool isTablet(double width) {
    return width >= tablet && width < desktop;
  }

  static bool isDesktop(double width) {
    return width >= desktop;
  }

  static bool isLargeDesktop(double width) {
    return width >= largeDesktop;
  }
}