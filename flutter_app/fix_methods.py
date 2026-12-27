with open('lib/screens/notes/notes_screen.dart', 'r') as f:
    content = f.read()

# Add _tagColor before _buildNoteRow
tag_func = """
  Color _tagColor(List<String> tags, bool isDark) {
    if (tags.any((t) => t.toLowerCase().contains('work'))) {
      return isDark ? Tone.darkSignal : Tone.signal; // blue
    }
    if (tags.any((t) => t.toLowerCase().contains('personal'))) {
      return isDark ? Tone.darkTypeXls : Tone.typeXls; // green
    }
    if (tags.any((t) => t.toLowerCase().contains('idea'))) {
      return isDark ? Tone.darkTypePpt : Tone.typePpt; // amber
    }
    return isDark ? Tone.darkLine : Tone.lineStrong; // default grey
  }

  Widget _buildNoteRow(Note note, bool isDark) {"""

content = content.replace("  Widget _buildNoteRow(Note note, bool isDark) {", tag_func)

with open('lib/screens/notes/notes_screen.dart', 'w') as f:
    f.write(content)
