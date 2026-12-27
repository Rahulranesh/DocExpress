import re

with open("lib/core/router/app_router.dart", "r") as f:
    content = f.read()

content = content.replace("static const String profile = '/profile';", "static const String profile = '/profile';\n  static const String paywallSuccess = '/paywall/success';")
content = content.replace("import '../../screens/settings/settings_screen.dart';", "import '../../screens/settings/settings_screen.dart';\nimport '../../screens/paywall_success_screen.dart';")

route_code = """
      // Paywall Success
      GoRoute(
        path: AppRoutes.paywallSuccess,
        builder: (context, state) => const PaywallSuccessScreen(),
      ),
"""
content = content.replace("      // Profile", route_code + "      // Profile")

with open("lib/core/router/app_router.dart", "w") as f:
    f.write(content)
