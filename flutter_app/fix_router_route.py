import re

with open("lib/core/router/app_router.dart", "r") as f:
    content = f.read()

content = content.replace("static const String profile = '/settings/profile';", "static const String profile = '/settings/profile';\n  static const String paywallSuccess = '/paywall/success';")

with open("lib/core/router/app_router.dart", "w") as f:
    f.write(content)
