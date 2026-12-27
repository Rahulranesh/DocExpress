import re

with open("lib/screens/settings/profile_screen.dart", "r") as f:
    content = f.read()

content = content.replace(".slideY(begin: 0.3, duration: 300.ms, curve: Curves.easeOut)", ".slideY(begin: 0.3, duration: 300.ms, curve: Curves.easeOut)")

with open("lib/screens/settings/profile_screen.dart", "w") as f:
    f.write(content)
