import sys
from PIL import Image, ImageDraw

def process_icon(src_path):
    img = Image.open(src_path).convert("RGBA")
    w, h = img.size
    
    # Crop the central icon box (the inner squircle is centered around 18% to 82% coordinates)
    left = int(w * 0.185)
    top = int(h * 0.185)
    right = int(w * 0.815)
    bottom = int(h * 0.815)
    
    cropped = img.crop((left, top, right, bottom))
    resized = cropped.resize((512, 512), Image.Resampling.LANCZOS)
    
    # Save main icon
    resized.save("assets/icons/app_icon.png")
    resized.save("assets/icons/app_icon_foreground.png")
    
    print("Successfully processed AI icon into assets/icons/app_icon.png and assets/icons/app_icon_foreground.png")

if __name__ == "__main__":
    src = "/Users/ranesh/.gemini/antigravity/brain/abf8e6d2-969a-4be4-88a7-b457f73b9d44/docxpress_app_icon_1789580214784.png"
    if len(sys.argv) > 1:
        src = sys.argv[1]
    process_icon(src)
