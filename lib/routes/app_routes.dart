import 'package:flutter/material.dart';
import '../presentation/cost_calculator_screen/hpp_calculator_screen.dart';

class AppRoutes {
  static const String hppCalculator = '/';

  static Map<String, WidgetBuilder> routes = {
    hppCalculator: (context) => const HppCalculatorScreen(),
  };
}
