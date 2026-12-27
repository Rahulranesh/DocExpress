import re

with open('lib/screens/notes/notes_screen.dart', 'r') as f:
    content = f.read()

# Replace pinnedNotes ListGroup
content = re.sub(
    r"ListGroup\(\s*children:\s*pinnedNotes\.map\(\(note\)\s*=>\s*_buildNoteRow\(note,\s*isDark\)\)\.toList\(\),\s*\)",
    r"""Column(
              children: [
                for (int i = 0; i < pinnedNotes.length; i++) ...[
                  if (i > 0) const SizedBox(height: 8),
                  _buildNoteRow(pinnedNotes[i], isDark),
                ],
              ],
            )""",
    content
)

# Replace unpinnedNotes ListGroup
content = re.sub(
    r"ListGroup\(\s*children:\s*unpinnedNotes\.map\(\(note\)\s*=>\s*_buildNoteRow\(note,\s*isDark\)\)\.toList\(\),\s*\)",
    r"""Column(
              children: [
                for (int i = 0; i < unpinnedNotes.length; i++) ...[
                  if (i > 0) const SizedBox(height: 8),
                  _buildNoteRow(unpinnedNotes[i], isDark),
                ],
              ],
            )""",
    content
)

# Add _tagColor function and modify _buildNoteRow
build_note_row_def = r"Widget _buildNoteRow\(Note note, bool isDark\) \{"

tag_color_func = """Color _tagColor(List<String> tags, bool isDark) {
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

content = content.replace(build_note_row_def, tag_color_func)

# Replace InkWell contents
inkwell_start = r"""return InkWell(
      onTap: () => context.openNoteEditor(noteId: note.id),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: kPad, vertical: 10),"""

new_inkwell_start = """return InkWell(
      borderRadius: BorderRadius.circular(kRadius),
      onTap: () => context.openNoteEditor(noteId: note.id),
      child: Container(
        decoration: BoxDecoration(
          color: isDark ? Tone.darkSurface : Tone.surface,
          borderRadius: BorderRadius.circular(kRadius),
          border: Border(
            left: BorderSide(color: _tagColor(note.tags, isDark), width: 3),
            top: BorderSide(color: isDark ? Tone.darkLine : Tone.line),
            right: BorderSide(color: isDark ? Tone.darkLine : Tone.line),
            bottom: BorderSide(color: isDark ? Tone.darkLine : Tone.line),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: kPad, vertical: 10),"""

content = content.replace(inkwell_start, new_inkwell_start)

# We also need to add an extra closing brace for the new Container we just opened wrapping Padding?
# Wait, let's just replace the whole InkWell up to the end of _buildNoteRow.

with open('lib/screens/notes/notes_screen.dart', 'w') as f:
    f.write(content)
