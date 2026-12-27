import os
from PIL import Image, ImageDraw, ImageFont

def draw_3d_binder(draw, font_lg, font_sm, x, y, width, height, main_color, label_type):
    """
    Draws a 3D open binder/book document.
    x, y, width, height are the bounding box of the quadrant.
    """
    cx = x + width / 2
    cy = y + height / 2

    # Book dimensions inside quadrant
    bw = int(width * 0.74)
    bh = int(height * 0.70)
    bx = int(cx - bw / 2)
    by = int(cy - bh / 2)

    # Right page shadow / base
    draw.rounded_rectangle(
        [bx + 12, by + 6, bx + bw + 4, by + bh + 4],
        radius=12,
        fill=(0, 0, 0, 45)
    )

    # Right page (white sheet behind)
    draw.rounded_rectangle(
        [bx + 8, by + 4, bx + bw, by + bh],
        radius=10,
        fill=(255, 255, 255, 255)
    )

    # Right page details (lines / grid / chart)
    rx0 = bx + bw * 0.55
    ry0 = by + bh * 0.25
    rx1 = bx + bw * 0.88
    
    if label_type == "WORD":
        for i in range(4):
            ly = ry0 + i * 15
            draw.rounded_rectangle([rx0, ly, rx1, ly + 5], radius=3, fill=main_color)
    elif label_type == "PDF":
        for i in range(3):
            ly = ry0 + i * 18
            draw.rounded_rectangle([rx0, ly, rx1, ly + 7], radius=3, fill=main_color)
    elif label_type == "EXCEL":
        gw = (rx1 - rx0) / 2
        for r in range(3):
            for c in range(2):
                gx = rx0 + c * (gw + 4)
                gy = ry0 + r * 13
                draw.rounded_rectangle([gx, gy, gx + gw, gy + 9], radius=2, fill=main_color)
    elif label_type == "PPT":
        pcx = (rx0 + rx1) / 2
        pcy = ry0 + 22
        pr = 16
        draw.ellipse([pcx - pr, pcy - pr, pcx + pr, pcy + pr], fill=main_color)
        draw.line([pcx, pcy, pcx + pr, pcy], fill=(255, 255, 255, 255), width=3)
        draw.line([pcx, pcy, pcx, pcy - pr], fill=(255, 255, 255, 255), width=3)

    # Left cover page (angled forward)
    left_cover_w = int(bw * 0.58)
    poly_pts = [
        (bx - 4, by - 4),                     # Top Left
        (bx + left_cover_w, by + 6),           # Top Right
        (bx + left_cover_w - 4, by + bh - 2),  # Bottom Right
        (bx - 10, by + bh + 4),                # Bottom Left
    ]
    shadow_poly = [(p[0] + 6, p[1] + 6) for p in poly_pts]
    draw.polygon(shadow_poly, fill=(0, 0, 0, 40))
    draw.polygon(poly_pts, fill=(255, 255, 255, 255))
    draw.line([poly_pts[0], poly_pts[1]], fill=(245, 245, 245, 255), width=2)

    # Symbol text inside left cover
    lc_cx = (poly_pts[0][0] + poly_pts[1][0]) / 2 + 2
    lc_cy = (poly_pts[0][1] + poly_pts[3][1]) / 2

    label_str = ""
    use_font = font_lg
    if label_type == "WORD":
        label_str = "W"
    elif label_type == "PDF":
        label_str = "PDF"
        use_font = font_sm
    elif label_type == "EXCEL":
        label_str = "X"
    elif label_type == "PPT":
        label_str = "P"

    bbox = draw.textbbox((0, 0), label_str, font=use_font)
    tw = bbox[2] - bbox[0]
    th = bbox[3] - bbox[1]

    tx = lc_cx - tw / 2
    ty = lc_cy - th / 2 - bbox[1]

    draw.text((tx, ty), label_str, fill=main_color, font=use_font)

def create_circular_4quadrant_logo(size=512, is_adaptive_fg=False):
    # Base size for full resolution rendering
    render_size = 512
    img = Image.new("RGBA", (render_size, render_size), (0, 0, 0, 0))
    draw = ImageDraw.Draw(img)

    half = render_size // 2
    divider = 6

    # Brand Colors matching reference image
    blue_bg  = (6, 96, 246, 255)   # Top-Left Blue
    red_bg   = (229, 28, 28, 255)   # Top-Right Red
    green_bg = (0, 166, 56, 255)    # Bottom-Left Green
    orange_bg= (255, 109, 0, 255)   # Bottom-Right Orange

    # 1. 4 Quadrant Background Rectangles
    draw.rectangle([0, 0, half, half], fill=blue_bg)
    draw.rectangle([half, 0, render_size, half], fill=red_bg)
    draw.rectangle([0, half, half, render_size], fill=green_bg)
    draw.rectangle([half, half, render_size, render_size], fill=orange_bg)

    # Fonts
    font_size_lg = int(render_size * 0.18)
    font_size_sm = int(render_size * 0.11)
    possible_fonts = [
        "/System/Library/Fonts/Supplemental/Arial Bold.ttf",
        "/System/Library/Fonts/Helvetica.ttc",
        "/System/Library/Fonts/Supplemental/Arial.ttf",
        "/Library/Fonts/Arial.ttf"
    ]
    font_lg = None
    font_sm = None
    for fpath in possible_fonts:
        if os.path.exists(fpath):
            try:
                font_lg = ImageFont.truetype(fpath, font_size_lg)
                font_sm = ImageFont.truetype(fpath, font_size_sm)
                break
            except Exception:
                pass
    if font_lg is None:
        font_lg = ImageFont.load_default()
        font_sm = ImageFont.load_default()

    # Draw 3D Binders in each quadrant
    draw_3d_binder(draw, font_lg, font_sm, 0, 0, half, half, blue_bg, "WORD")
    draw_3d_binder(draw, font_lg, font_sm, half, 0, half, half, red_bg, "PDF")
    draw_3d_binder(draw, font_lg, font_sm, 0, half, half, half, green_bg, "EXCEL")
    draw_3d_binder(draw, font_lg, font_sm, half, half, half, half, orange_bg, "PPT")

    # White cross divider
    draw.rectangle([half - divider//2, 0, half + divider//2, render_size], fill=(255, 255, 255, 255))
    draw.rectangle([0, half - divider//2, render_size, half + divider//2], fill=(255, 255, 255, 255))

    # Mask into a PERFECT CIRCLE
    mask = Image.new("L", (render_size, render_size), 0)
    mask_draw = ImageDraw.Draw(mask)
    mask_draw.ellipse([0, 0, render_size, render_size], fill=255)

    circle_img = Image.new("RGBA", (render_size, render_size), (0, 0, 0, 0))
    circle_img.paste(img, (0, 0), mask=mask)

    if not is_adaptive_fg:
        # Standard icon (full size circle)
        return circle_img
    else:
        # Adaptive Icon Foreground: Inset the circle to ~70% (360px diameter inside 512x512)
        # so Android's circle mask clips background cleanly without cropping ANY of the binder circle
        target_diameter = int(render_size * 0.70)
        scaled_circle = circle_img.resize((target_diameter, target_diameter), Image.Resampling.LANCZOS)
        
        fg_canvas = Image.new("RGBA", (size, size), (0, 0, 0, 0))
        offset = (size - target_diameter) // 2
        fg_canvas.paste(scaled_circle, (offset, offset), mask=scaled_circle)
        return fg_canvas

if __name__ == "__main__":
    os.makedirs("assets/icons", exist_ok=True)
    
    # Generate full circle icon
    icon = create_circular_4quadrant_logo(512, is_adaptive_fg=False)
    icon.save("assets/icons/app_icon.png")
    
    # Generate adaptive inset circle foreground icon
    fg_icon = create_circular_4quadrant_logo(512, is_adaptive_fg=True)
    fg_icon.save("assets/icons/app_icon_foreground.png")
    
    print("Perfect circle 4-quadrant launcher icon generated successfully!")
