import 'dart:io';

/// Simple icon generator that creates PNG files directly
/// Run: dart run tool/simple_icon_generator.dart [option_number]
/// Example: dart run tool/simple_icon_generator.dart 1

void main(List<String> args) {
  if (args.isEmpty) {
    print('╔════════════════════════════════════════════════════════════╗');
    print('║         DocXpress Icon Generator - Simple Version          ║');
    print('╚════════════════════════════════════════════════════════════╝');
    print('');
    print('Usage: dart run tool/simple_icon_generator.dart [option]');
    print('');
    print('Available Options:');
    print('  1 - Modern Gradient Document (Blue)');
    print('  2 - Minimalist Blue (DX Typography)');
    print('  3 - Bold Orange (Lightning Bolt)');
    print('  4 - Purple Gradient (Elegant Document)');
    print('  5 - Teal Professional (Check Mark)');
    print('  6 - Thunder DX - Ocean Theme (SUPER RICH) ⚡ NEW!');
    print('');
    print('Example: dart run tool/simple_icon_generator.dart 6');
    print('');
    print('Note: This will create SVG files that you can convert to PNG');
    print('      using online tools or image editors.');
    exit(0);
  }

  final option = int.tryParse(args[0]);
  if (option == null || option < 1 || option > 6) {
    print('❌ Invalid option. Please choose 1-6.');
    exit(1);
  }

  generateIcon(option);
}

void generateIcon(int option) {
  String svg;
  String name;

  switch (option) {
    case 1:
      name = 'Modern Gradient Document';
      svg = _generateModernGradientSVG();
      break;
    case 2:
      name = 'Minimalist Blue';
      svg = _generateMinimalistSVG();
      break;
    case 3:
      name = 'Bold Orange';
      svg = _generateBoldOrangeSVG();
      break;
    case 4:
      name = 'Purple Gradient';
      svg = _generatePurpleGradientSVG();
      break;
    case 5:
      name = 'Teal Professional';
      svg = _generateTealSVG();
      break;
    case 6:
      name = 'Thunder DX - Ocean Theme (SUPER RICH)';
      svg = _generateThunderDXSVG();
      break;
    default:
      print('❌ Invalid option');
      exit(1);
  }

  // Save SVG file
  final svgFile = File('assets/icons/app_icon_option_$option.svg');
  svgFile.writeAsStringSync(svg);

  print('');
  print('✅ Generated: $name');
  print('📁 Saved to: ${svgFile.path}');
  print('');
  print('Next Steps:');
  print('1. Convert SVG to PNG (512x512px) using:');
  print('   - Online: https://svgtopng.com or https://cloudconvert.com');
  print('   - Mac: Open in Preview > Export as PNG at 512x512');
  print('   - Command line: brew install imagemagick');
  print('                   convert -background none -size 512x512 ${svgFile.path} assets/icons/app_icon.png');
  print('');
  print('2. Copy to both icon files:');
  print('   cp assets/icons/app_icon.png assets/icons/app_icon_foreground.png');
  print('');
  print('3. Generate launcher icons:');
  print('   flutter pub run flutter_launcher_icons');
  print('');
}

String _generateModernGradientSVG() {
  return '''<?xml version="1.0" encoding="UTF-8"?>
<svg width="512" height="512" viewBox="0 0 512 512" xmlns="http://www.w3.org/2000/svg">
  <defs>
    <linearGradient id="grad1" x1="0%" y1="0%" x2="100%" y2="100%">
      <stop offset="0%" style="stop-color:#2196F3;stop-opacity:1" />
      <stop offset="100%" style="stop-color:#1976D2;stop-opacity:1" />
    </linearGradient>
  </defs>
  
  <!-- Background -->
  <rect width="512" height="512" rx="128" fill="url(#grad1)"/>
  
  <!-- Document -->
  <rect x="106" y="76" width="300" height="360" rx="24" fill="white"/>
  
  <!-- Document lines -->
  <rect x="146" y="156" width="220" height="12" rx="6" fill="#2196F3" opacity="0.3"/>
  <rect x="146" y="196" width="180" height="12" rx="6" fill="#2196F3" opacity="0.3"/>
  <rect x="146" y="236" width="220" height="12" rx="6" fill="#2196F3" opacity="0.3"/>
  
  <!-- Transform icon circle -->
  <circle cx="346" cy="376" r="40" fill="#2196F3"/>
  
  <!-- Swap arrows -->
  <path d="M 326 376 L 346 366 L 346 386 Z" fill="white"/>
  <path d="M 366 376 L 346 386 L 346 366 Z" fill="white"/>
  <rect x="330" y="373" width="32" height="6" fill="white"/>
</svg>''';
}

String _generateMinimalistSVG() {
  return '''<?xml version="1.0" encoding="UTF-8"?>
<svg width="512" height="512" viewBox="0 0 512 512" xmlns="http://www.w3.org/2000/svg">
  <!-- Background -->
  <rect width="512" height="512" fill="#1976D2"/>
  
  <!-- DX Text -->
  <text x="256" y="300" font-family="Arial, sans-serif" font-size="200" font-weight="900" 
        fill="white" text-anchor="middle" letter-spacing="-8">DX</text>
  
  <!-- Underline -->
  <rect x="116" y="330" width="280" height="8" rx="4" fill="white"/>
</svg>''';
}

String _generateBoldOrangeSVG() {
  return '''<?xml version="1.0" encoding="UTF-8"?>
<svg width="512" height="512" viewBox="0 0 512 512" xmlns="http://www.w3.org/2000/svg">
  <defs>
    <linearGradient id="grad2" x1="0%" y1="0%" x2="100%" y2="100%">
      <stop offset="0%" style="stop-color:#FF6B35;stop-opacity:1" />
      <stop offset="100%" style="stop-color:#FF8C42;stop-opacity:1" />
    </linearGradient>
  </defs>
  
  <!-- Background -->
  <rect width="512" height="512" rx="128" fill="url(#grad2)"/>
  
  <!-- Document -->
  <rect x="116" y="86" width="280" height="340" rx="20" fill="white"/>
  
  <!-- Lightning bolt -->
  <path d="M 256 140 L 220 256 L 270 256 L 236 372 L 310 240 L 260 240 Z" 
        fill="#FF6B35" stroke="#FF6B35" stroke-width="4"/>
</svg>''';
}

String _generatePurpleGradientSVG() {
  return '''<?xml version="1.0" encoding="UTF-8"?>
<svg width="512" height="512" viewBox="0 0 512 512" xmlns="http://www.w3.org/2000/svg">
  <defs>
    <linearGradient id="grad3" x1="0%" y1="0%" x2="100%" y2="100%">
      <stop offset="0%" style="stop-color:#6A1B9A;stop-opacity:1" />
      <stop offset="100%" style="stop-color:#9C27B0;stop-opacity:1" />
    </linearGradient>
  </defs>
  
  <!-- Background -->
  <rect width="512" height="512" rx="128" fill="url(#grad3)"/>
  
  <!-- Document card -->
  <rect x="136" y="116" width="240" height="280" rx="16" fill="white"/>
  
  <!-- Document icon -->
  <rect x="196" y="176" width="120" height="140" rx="8" fill="#6A1B9A" opacity="0.2"/>
  <rect x="216" y="196" width="80" height="10" rx="5" fill="#6A1B9A"/>
  <rect x="216" y="220" width="80" height="10" rx="5" fill="#6A1B9A"/>
  <rect x="216" y="244" width="60" height="10" rx="5" fill="#6A1B9A"/>
  
  <!-- Down arrow -->
  <circle cx="256" cy="350" r="30" fill="#9C27B0"/>
  <path d="M 256 330 L 256 360 M 246 350 L 256 360 L 266 350" 
        stroke="white" stroke-width="6" stroke-linecap="round" fill="none"/>
</svg>''';
}

String _generateTealSVG() {
  return '''<?xml version="1.0" encoding="UTF-8"?>
<svg width="512" height="512" viewBox="0 0 512 512" xmlns="http://www.w3.org/2000/svg">
  <!-- Background -->
  <rect width="512" height="512" fill="#00897B"/>
  
  <!-- Document -->
  <rect x="96" y="66" width="320" height="380" rx="24" fill="white"/>
  
  <!-- Top bar -->
  <rect x="96" y="66" width="320" height="60" rx="24" fill="#00897B"/>
  <rect x="96" y="102" width="320" height="24" fill="#00897B"/>
  
  <!-- Document lines -->
  <rect x="136" y="166" width="240" height="16" rx="8" fill="#00897B" opacity="0.3"/>
  <rect x="136" y="206" width="240" height="16" rx="8" fill="#00897B" opacity="0.3"/>
  <rect x="136" y="246" width="200" height="16" rx="8" fill="#00897B" opacity="0.3"/>
  
  <!-- Check mark circle -->
  <circle cx="346" cy="376" r="40" fill="#00897B"/>
  
  <!-- Check mark -->
  <path d="M 330 376 L 340 386 L 362 364" 
        stroke="white" stroke-width="8" stroke-linecap="round" stroke-linejoin="round" fill="none"/>
</svg>''';
}


String _generateThunderDXSVG() {
  // Ocean Theme Colors from app_theme.dart
  // primary: #0EA5E9 (Sky Blue)
  // primaryLight: #38BDF8 (Light Blue)
  // primaryDark: #0284C7 (Deep Blue)
  // secondary: #14B8A6 (Teal)
  // secondaryLight: #2DD4BF (Light Teal)
  // accent: #06B6D4 (Cyan)
  
  return '''<?xml version="1.0" encoding="UTF-8"?>
<svg width="512" height="512" viewBox="0 0 512 512" xmlns="http://www.w3.org/2000/svg">
  <defs>
    <!-- Main Background Gradient (Sky Blue to Deep Blue) -->
    <linearGradient id="bgGrad" x1="0%" y1="0%" x2="100%" y2="100%">
      <stop offset="0%" style="stop-color:#0EA5E9;stop-opacity:1" />
      <stop offset="50%" style="stop-color:#0284C7;stop-opacity:1" />
      <stop offset="100%" style="stop-color:#0369A1;stop-opacity:1" />
    </linearGradient>
    
    <!-- Thunder Gradient (Cyan to Light Teal) -->
    <linearGradient id="thunderGrad" x1="0%" y1="0%" x2="100%" y2="100%">
      <stop offset="0%" style="stop-color:#FFEB3B;stop-opacity:1" />
      <stop offset="30%" style="stop-color:#FDD835;stop-opacity:1" />
      <stop offset="60%" style="stop-color:#2DD4BF;stop-opacity:1" />
      <stop offset="100%" style="stop-color:#06B6D4;stop-opacity:1" />
    </linearGradient>
    
    <!-- DX Text Gradient (White with glow) -->
    <linearGradient id="textGrad" x1="0%" y1="0%" x2="100%" y2="100%">
      <stop offset="0%" style="stop-color:#FFFFFF;stop-opacity:1" />
      <stop offset="50%" style="stop-color:#E0F2FE;stop-opacity:1" />
      <stop offset="100%" style="stop-color:#BAE6FD;stop-opacity:1" />
    </linearGradient>
    
    <!-- Glow Effect -->
    <radialGradient id="glowGrad" cx="50%" cy="50%">
      <stop offset="0%" style="stop-color:#2DD4BF;stop-opacity:0.8" />
      <stop offset="50%" style="stop-color:#06B6D4;stop-opacity:0.4" />
      <stop offset="100%" style="stop-color:#0EA5E9;stop-opacity:0" />
    </radialGradient>
    
    <!-- Thunder Glow (Yellow to Cyan) -->
    <radialGradient id="thunderGlowGrad" cx="50%" cy="50%">
      <stop offset="0%" style="stop-color:#FFEB3B;stop-opacity:0.6" />
      <stop offset="50%" style="stop-color:#2DD4BF;stop-opacity:0.3" />
      <stop offset="100%" style="stop-color:#06B6D4;stop-opacity:0" />
    </radialGradient>
    
    <!-- Shadow for depth -->
    <filter id="shadow" x="-50%" y="-50%" width="200%" height="200%">
      <feGaussianBlur in="SourceAlpha" stdDeviation="8"/>
      <feOffset dx="0" dy="4" result="offsetblur"/>
      <feComponentTransfer>
        <feFuncA type="linear" slope="0.5"/>
      </feComponentTransfer>
      <feMerge>
        <feMergeNode/>
        <feMergeNode in="SourceGraphic"/>
      </feMerge>
    </filter>
    
    <!-- Strong glow filter for thunder -->
    <filter id="thunderGlow" x="-100%" y="-100%" width="300%" height="300%">
      <feGaussianBlur stdDeviation="10" result="coloredBlur"/>
      <feMerge>
        <feMergeNode in="coloredBlur"/>
        <feMergeNode in="coloredBlur"/>
        <feMergeNode in="coloredBlur"/>
        <feMergeNode in="SourceGraphic"/>
      </feMerge>
    </filter>
    
    <!-- Text glow -->
    <filter id="textGlow" x="-50%" y="-50%" width="200%" height="200%">
      <feGaussianBlur stdDeviation="4" result="coloredBlur"/>
      <feMerge>
        <feMergeNode in="coloredBlur"/>
        <feMergeNode in="SourceGraphic"/>
      </feMerge>
    </filter>
  </defs>
  
  <!-- Background with rounded corners -->
  <rect width="512" height="512" rx="128" fill="url(#bgGrad)"/>
  
  <!-- Decorative circles for depth -->
  <circle cx="100" cy="100" r="80" fill="url(#glowGrad)" opacity="0.3"/>
  <circle cx="412" cy="412" r="100" fill="url(#glowGrad)" opacity="0.3"/>
  
  <!-- Subtle grid pattern for tech feel -->
  <g opacity="0.08">
    <line x1="0" y1="128" x2="512" y2="128" stroke="white" stroke-width="1"/>
    <line x1="0" y1="256" x2="512" y2="256" stroke="white" stroke-width="1"/>
    <line x1="0" y1="384" x2="512" y2="384" stroke="white" stroke-width="1"/>
    <line x1="128" y1="0" x2="128" y2="512" stroke="white" stroke-width="1"/>
    <line x1="256" y1="0" x2="256" y2="512" stroke="white" stroke-width="1"/>
    <line x1="384" y1="0" x2="384" y2="512" stroke="white" stroke-width="1"/>
  </g>
  
  <!-- Thunder glow background -->
  <circle cx="256" cy="256" r="180" fill="url(#thunderGlowGrad)" opacity="0.4"/>
  
  <!-- "D" Letter - LEFT side (Bold, with gradient and glow) -->
  <g filter="url(#textGlow)">
    <text x="140" y="310" 
          font-family="Arial, sans-serif" 
          font-size="200" 
          font-weight="900" 
          fill="url(#textGrad)" 
          text-anchor="middle">D</text>
  </g>
  
  <!-- MAIN THUNDER/LIGHTNING BOLT - CENTER (Large, with strong glow) -->
  <g filter="url(#thunderGlow)">
    <path d="M 280 120 L 220 256 L 265 256 L 232 392 L 320 240 L 275 240 Z" 
          fill="url(#thunderGrad)" 
          stroke="#FFFFFF" 
          stroke-width="6" 
          stroke-linejoin="round"/>
  </g>
  
  <!-- "X" Letter - RIGHT side (Bold, with gradient and glow) -->
  <g filter="url(#textGlow)">
    <text x="372" y="310" 
          font-family="Arial, sans-serif" 
          font-size="200" 
          font-weight="900" 
          fill="url(#textGrad)" 
          text-anchor="middle">X</text>
  </g>
  
  <!-- Energy particles around the composition -->
  <g fill="#2DD4BF" opacity="0.8">
    <circle cx="120" cy="180" r="5"/>
    <circle cx="392" cy="180" r="5"/>
    <circle cx="120" cy="340" r="4"/>
    <circle cx="392" cy="340" r="4"/>
    <circle cx="256" cy="100" r="4"/>
    <circle cx="256" cy="420" r="4"/>
  </g>
  
  <!-- Highlight sparkles on thunder -->
  <g fill="white" opacity="0.95">
    <circle cx="275" cy="135" r="4"/>
    <circle cx="235" cy="250" r="3"/>
    <circle cx="315" cy="245" r="3"/>
    <circle cx="240" cy="380" r="4"/>
  </g>
  
  <!-- Electric arcs connecting letters to thunder -->
  <g stroke="#2DD4BF" stroke-width="2" fill="none" opacity="0.5" stroke-linecap="round">
    <path d="M 180 260 Q 210 250 230 256"/>
    <path d="M 332 260 Q 302 250 282 256"/>
  </g>
  
  <!-- Speed lines for dynamic feel -->
  <g stroke="white" stroke-width="3" stroke-linecap="round" opacity="0.15">
    <line x1="60" y1="256" x2="120" y2="256"/>
    <line x1="392" y1="256" x2="452" y2="256"/>
    <line x1="256" y1="60" x2="256" y2="100"/>
    <line x1="256" y1="412" x2="256" y2="452"/>
  </g>
  
  <!-- Corner accent lines -->
  <g stroke="url(#thunderGrad)" stroke-width="4" stroke-linecap="round" opacity="0.6">
    <line x1="80" y1="80" x2="120" y2="80"/>
    <line x1="80" y1="80" x2="80" y2="120"/>
    <line x1="432" y1="80" x2="392" y2="80"/>
    <line x1="432" y1="80" x2="432" y2="120"/>
    <line x1="80" y1="432" x2="120" y2="432"/>
    <line x1="80" y1="432" x2="80" y2="392"/>
    <line x1="432" y1="432" x2="392" y2="432"/>
    <line x1="432" y1="432" x2="432" y2="392"/>
  </g>
</svg>''';
}
