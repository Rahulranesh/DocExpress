with open('lib/screens/notes/notes_screen.dart', 'r') as f:
    content = f.read()

# Add the missing closing parenthesis for Container
old_end = """          ],
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {"""

new_end = """          ],
        ),
      ),
      ),
    );
  }

  String _formatDate(DateTime date) {"""

content = content.replace(old_end, new_end)

with open('lib/screens/notes/notes_screen.dart', 'w') as f:
    f.write(content)
