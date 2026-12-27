with open('/Users/ranesh/DocExpress/flutter_app/lib/screens/home/home_screen.dart', 'r') as f:
    content = f.read()

# Fix localPath error
content = content.replace("file.localPath ?? file.storagePath", "file.storagePath")

# Fix missing closing parenthesis for Slidable
# The original code ended like this:
#           ),
#         );
#       }).toList(),
# So now it's:
#           ),
#         ); // this closes InkWell, we need another ); to close Slidable
#       }).toList(),

old_code = """          ),
        );
      }).toList(),"""

new_code = """          ),
        ),
        );
      }).toList(),"""

content = content.replace(old_code, new_code)

with open('/Users/ranesh/DocExpress/flutter_app/lib/screens/home/home_screen.dart', 'w') as f:
    f.write(content)

