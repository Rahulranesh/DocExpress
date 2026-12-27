# Theme Guide Preview 🎨

## Visual Walkthrough

### Page 1: Welcome 👋

```
┌─────────────────────────────────────┐
│                  ×                  │
│                                     │
│              🎨                     │
│         (animated)                  │
│                                     │
│    Welcome to DocXpress!            │
│                                     │
│  We've got something special        │
│         for you! ✨                 │
│                                     │
│  ┌───────────────────────────────┐ │
│  │     ✨                        │ │
│  │  Personalize Your Experience  │ │
│  │                               │ │
│  │  Choose from beautiful themes │ │
│  │  and switch between light &   │ │
│  │  dark modes!                  │ │
│  └───────────────────────────────┘ │
│                                     │
│         ● ○ ○                       │
│                                     │
│              [Next]                 │
└─────────────────────────────────────┘
```

**Features**:
- Animated 🎨 emoji (shimmer + shake)
- Gradient info card
- Welcoming, friendly tone
- Clear value proposition

---

### Page 2: Color Themes 🌈

```
┌─────────────────────────────────────┐
│                  ×                  │
│                                     │
│              🌈                     │
│                                     │
│    Multiple Color Themes            │
│                                     │
│  Pick your favorite color palette   │
│       to match your style!          │
│                                     │
│  ┌─────┐ ┌─────┐ ┌─────┐           │
│  │ 🌅  │ │ 🌊  │ │ 🌲  │           │
│  │Sunst│ │Ocean│ │Forst│           │
│  │     │ │  ✓  │ │     │           │
│  └─────┘ └─────┘ └─────┘           │
│                                     │
│  ┌─────┐ ┌─────┐ ┌─────┐           │
│  │ 💜  │ │ 🌸  │ │ 🌙  │           │
│  │Lavdr│ │Rose │ │Midnt│           │
│  │     │ │     │ │     │           │
│  └─────┘ └─────┘ └─────┘           │
│                                     │
│  ℹ️ Tap the palette icon 🎨        │
│     anytime to change themes!       │
│                                     │
│         ○ ● ○                       │
│                                     │
│      [Back]      [Next]             │
└─────────────────────────────────────┘
```

**Features**:
- Interactive 3×2 grid
- Live theme switching
- Visual gradient previews
- Selection indicator (✓)
- Animated on tap
- Helpful tip at bottom

---

### Page 3: Light & Dark Modes 🌓

```
┌─────────────────────────────────────┐
│                  ×                  │
│                                     │
│          ☀️      🌙                │
│                                     │
│      Light & Dark Modes             │
│                                     │
│  Switch between light and dark      │
│  modes for comfortable viewing!     │
│                                     │
│  ┌───────────────────────────────┐ │
│  │ ☀️  Light Mode            ✓  │ │
│  │     Bright and clear          │ │
│  └───────────────────────────────┘ │
│                                     │
│  ┌───────────────────────────────┐ │
│  │ 🌙  Dark Mode                 │ │
│  │     Easy on the eyes          │ │
│  └───────────────────────────────┘ │
│                                     │
│  ┌───────────────────────────────┐ │
│  │ 🔄  Auto Mode                 │ │
│  │     Follows system settings   │ │
│  └───────────────────────────────┘ │
│                                     │
│  ⚙️ Change theme settings anytime  │
│     from your Profile!              │
│                                     │
│         ○ ○ ●                       │
│                                     │
│      [Back]    [Got it! 🎉]        │
└─────────────────────────────────────┘
```

**Features**:
- Three mode options
- Interactive selection
- Visual feedback
- Clear descriptions
- Helpful tip
- Celebratory finish button

---

## Animation Details

### Welcome Page (Page 1):
- 🎨 emoji: Shimmer effect (2s) + Shake (1s)
- Fade in: Staggered (100ms, 200ms, 300ms)
- Scale up: Info card (0.9 → 1.0)

### Themes Page (Page 2):
- 🌈 emoji: Scale animation (500ms)
- Grid items: Staggered fade in (50ms each)
- On tap: Scale + glow effect
- Selected: Border + shadow + checkmark

### Modes Page (Page 3):
- ☀️🌙 emojis: Staggered fade in (0ms, 200ms)
- Mode cards: Slide in from left (400ms each)
- On tap: Border color + background change
- Selected: Primary color + checkmark

### Page Transitions:
- Smooth horizontal slide (300ms)
- Ease in/out curve
- Page indicators animate width (8px ↔ 24px)

---

## User Interactions

### Navigation:
- **Swipe**: Left/right to change pages
- **Buttons**: Back/Next for explicit navigation
- **Close**: × button to dismiss anytime
- **Outside tap**: Dismiss dialog

### Theme Selection (Page 2):
- **Tap palette**: Instantly changes app theme
- **Visual feedback**: Border + glow + checkmark
- **Live preview**: See theme throughout app

### Mode Selection (Page 3):
- **Tap mode**: Instantly switches brightness
- **Visual feedback**: Border + background + checkmark
- **Live preview**: See mode change immediately

---

## Copy & Tone

### Friendly & Approachable:
- "We've got something special for you! ✨"
- "Pick your favorite color palette to match your style!"
- "Got it! 🎉"

### Clear & Helpful:
- "Tap the palette icon 🎨 anytime to change themes!"
- "Change theme settings anytime from your Profile!"
- "Follows system settings"

### Encouraging:
- "Personalize Your Experience"
- "Multiple Color Themes"
- "Light & Dark Modes"

---

## Technical Specs

### Dialog:
- **Max Width**: 400px
- **Max Height**: 600px
- **Border Radius**: 24px
- **Padding**: 32px horizontal
- **Background**: Surface color (theme-aware)

### Page Indicators:
- **Active**: 24px × 8px
- **Inactive**: 8px × 8px
- **Spacing**: 4px
- **Animation**: 300ms

### Buttons:
- **Height**: 48px
- **Border Radius**: 12px
- **Font Weight**: 600
- **Spacing**: 12px between

### Grid (Themes):
- **Columns**: 3
- **Spacing**: 12px
- **Aspect Ratio**: 1:1
- **Border Radius**: 12px

### Mode Cards:
- **Height**: Auto
- **Padding**: 16px
- **Border Radius**: 12px
- **Border Width**: 1px (2px when selected)

---

## Accessibility

### Screen Readers:
- All buttons have semantic labels
- Page indicators announce current page
- Theme/mode selections announce changes

### Keyboard Navigation:
- Tab through interactive elements
- Enter/Space to select
- Escape to dismiss

### Visual:
- High contrast in all themes
- Clear focus indicators
- Large touch targets (48px minimum)
- Readable font sizes (12-24px)

---

## Storage

### Hive Keys:
```dart
'theme_guide_shown' → bool (has user seen guide?)
'theme_mode'        → int  (0=light, 1=dark, 2=system)
'color_palette'     → int  (0-5, palette index)
```

### Persistence:
- Survives app restarts ✓
- Survives app updates ✓
- Cleared on uninstall ✓
- Cleared on "Clear Data" ✓

---

## Edge Cases Handled

✅ First install → Shows guide  
✅ After clear data → Shows guide again  
✅ Rapid theme switching → Smooth, no lag  
✅ Dismiss during animation → Clean exit  
✅ Rotate device → Responsive layout  
✅ Small screens → Scrollable content  
✅ Large screens → Constrained width  
✅ Slow device → Animations still smooth  

---

## Result

A delightful, informative, and non-intrusive way to introduce users to DocXpress's powerful theme customization features! 🎨✨

Users feel:
- **Welcomed** 👋
- **Informed** 📚
- **Empowered** 💪
- **Delighted** 😊
