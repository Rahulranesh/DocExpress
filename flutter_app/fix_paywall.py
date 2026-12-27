import re

with open("lib/screens/paywall_success_screen.dart", "r") as f:
    content = f.read()

content = content.replace("import '../providers/premium_provider.dart';\n", "")
content = content.replace("final primaryColor = theme.colorScheme.primary;\n", "")
content = content.replace(".withOpacity(", ".withValues(alpha: ")

with open("lib/screens/paywall_success_screen.dart", "w") as f:
    f.write(content)

with open("lib/screens/settings/profile_screen.dart", "r") as f:
    content = f.read()

content = content.replace("import '../../models/models.dart';\n", "")

with open("lib/screens/settings/profile_screen.dart", "w") as f:
    f.write(content)
