import os
from PIL import Image, ImageDraw, ImageFont

def generate_logo(size=512, is_foreground=False):
    img = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    draw = ImageDraw.Draw(img)

    # 1. Background (if full icon)
    if not is_foreground:
        bg_radius = int(size * 0.22)
        bg_color = (18, 23, 34, 255) # #121722
        draw.rounded_rectangle([0, 0, size, size], radius=bg_radius, fill=bg_color)

    # 2. Tiles setup
    padding = int(size * 0.08) if is_foreground else int(size * 0.05)
    grid_size = size - (padding * 2)
    spacing = int(size * 0.03)
    tile_size = (grid_size - spacing) // 2
    tile_radius = int(tile_size * 0.20)

    tiles = [
        # (row, col, label, color_rgb)
        (0, 0, "PDF", (217, 45, 32, 255)),  # Red #D92D20
        (0, 1, "PPT", (249, 115, 22, 255)), # Orange #F97316
        (1, 0, "DOC", (22, 119, 232, 255)), # Blue #1677E8
        (1, 1, "XLS", (14, 159, 86, 255)),  # Green #0E9F56
    ]

    # Try loading a clean sans-serif font
    font_size = int(tile_size * 0.38)
    font = None
    possible_fonts = [
        "/System/Library/Fonts/Helvetica.ttc",
        "/System/Library/Fonts/SFNS.ttf",
        "/System/Library/Fonts/Supplemental/Arial.ttf",
        "/Library/Fonts/Arial.ttf"
    ]
    for font_path in possible_fonts:
        if os.path.exists(font_path):
            try:
                font = ImageFont.truetype(font_path, font_size)
                break
            except Exception:
                pass
    if font is None:
        font = ImageFont.load_default()

    for row, col, label, color in tiles:
        x0 = padding + col * (tile_size + spacing)
        y0 = padding + row * (tile_size + spacing)
        x1 = x0 + tile_size
        y1 = y0 + tile_size

        draw.rounded_rectangle([x0, y0, x1, y1], radius=tile_radius, fill=color)

        # Draw text centered inside tile
        bbox = draw.textbbox((0, 0), label, font=font)
        text_w = bbox[2] - bbox[0]
        text_h = bbox[3] - bbox[1]
        text_x = x0 + (tile_size - text_w) / 2
        text_y = y0 + (tile_size - text_h) / 2 - bbox[1]

        draw.text((text_x, text_y), label, fill=(255, 255, 255, 255), font=font)

    # 3. Badge 2026 on top right
    badge_w = int(size * 0.22)
    badge_h = int(size * 0.10)
    badge_x1 = size - padding + int(size * 0.02)
    badge_x0 = badge_x1 - badge_w
    badge_y0 = padding - int(size * 0.02)
    badge_y1 = badge_y0 + badge_h

    badge_font_size = int(badge_h * 0.6)
    badge_font = None
    for font_path in possible_fonts:
        if os.path.exists(font_path):
            try:
                badge_font = ImageFont.truetype(font_path, badge_font_size)
                break
            except Exception:
                pass
    if badge_font is None:
        badge_font = ImageFont.load_default()

    # White border around badge
    draw.rounded_rectangle(
        [badge_x0 - 3, badge_y0 - 3, badge_x1 + 3, badge_y1 + 3],
        radius=badge_h // 2,
        fill=(255, 255, 255, 255)
    )
    # Blue fill badge #1A73E8
    draw.rounded_rectangle(
        [badge_x0, badge_y0, badge_x1, badge_y1],
        radius=badge_h // 2,
        fill=(26, 115, 232, 255)
    )

    badge_bbox = draw.textbbox((0, 0), "2026", font=badge_font)
    bw = badge_bbox[2] - badge_bbox[0]
    bh = badge_bbox[3] - badge_bbox[1]
    bx = badge_x0 + (badge_w - bw) / 2
    by = badge_y0 + (badge_h - bh) / 2 - badge_bbox[1]

    draw.text((bx, by), "2026", fill=(255, 255, 255, 255), font=badge_font)

    return img

if __name__ == "__main__":
    os.makedirs("assets/icons", exist_ok=True)
    
    # Main icon
    icon = generate_logo(512, is_foreground=False)
    icon.save("assets/icons/app_icon.png")
    
    # Foreground icon for adaptive Android icon
    fg_icon = generate_logo(512, is_foreground=True)
    fg_icon.save("assets/icons/app_icon_foreground.png")
    
    print("Generated assets/icons/app_icon.png and assets/icons/app_icon_foreground.png successfully!")
