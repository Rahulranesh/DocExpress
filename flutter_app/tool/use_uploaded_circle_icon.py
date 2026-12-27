import os
from PIL import Image

def process_user_uploaded_icon(src_path):
    img = Image.open(src_path).convert("RGBA")
    
    # 1. Save standard full-size app icon (512x512)
    icon_512 = img.resize((512, 512), Image.Resampling.LANCZOS)
    icon_512.save("assets/icons/app_icon.png")

    # 2. Save adaptive icon foreground:
    # Android adaptive icons apply a ~66% to ~72% mask over the 108dp (512px) foreground layer.
    # We inset the circle image to 70% size (358x358) in the center of 512x512
    # so Android's system mask wraps the circle perfectly!
    target_dim = int(512 * 0.70) # 358px
    scaled_circle = img.resize((target_dim, target_dim), Image.Resampling.LANCZOS)

    fg_canvas = Image.new("RGBA", (512, 512), (0, 0, 0, 0))
    offset = (512 - target_dim) // 2
    fg_canvas.paste(scaled_circle, (offset, offset), mask=scaled_circle)
    fg_canvas.save("assets/icons/app_icon_foreground.png")

    print("Successfully processed exact uploaded image into assets/icons/app_icon.png & app_icon_foreground.png!")

if __name__ == "__main__":
    src = "/Users/ranesh/.gemini/antigravity/brain/abf8e6d2-969a-4be4-88a7-b457f73b9d44/.tempmediaStorage/media_abf8e6d2-969a-4be4-88a7-b457f73b9d44_1789581002265.png"
    process_user_uploaded_icon(src)
