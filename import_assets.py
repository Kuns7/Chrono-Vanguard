#!/usr/bin/env python3
"""
Chronoguard Asset Import Pipeline
===================================
Slices generated spritesheets from the asset pack catalog and
places correctly named PNG files into res://assets/sprites/

Usage:
  python import_assets.py

Requirements:
  pip install Pillow numpy

Input files (place in project root):
  characters_warrior_mage_*.jpg
  characters_archer_support_*.jpg
  enemies_tier1_*.jpg
  enemies_tier2_*.jpg
  bosses_*.jpg
  vfx_sword_magic_effects_*.jpg
  vfx_enemy_death_effects_*.jpg
  skill_icons_complete_*.jpg
  env_forest_stage_*.jpg
  env_graveyard_stage_*.jpg
  env_dungeon_stage_*.jpg
  env_boss_arena_*.jpg

Output: E:/Project/Chronoguard/assets/sprites/
"""

import os
import sys
import glob
from pathlib import Path

try:
    from PIL import Image
    import numpy as np
except ImportError:
    print("ERROR: Pillow not installed. Run: pip install Pillow numpy")
    sys.exit(1)

# ==============================================================
# CONFIGURATION
# ==============================================================
PROJECT_ROOT = Path("E:/Project/Chronoguard")
ASSETS_DIR   = PROJECT_ROOT / "assets" / "sprites"
BRAIN_DIR    = Path("C:/Users/DJANU/.gemini/antigravity-cli/brain/64d44458-4aa1-45ac-97c6-16bcdb35940d")

# Sprite sheet frame size
HERO_FRAME_W   = 64
HERO_FRAME_H   = 64
ENEMY_FRAME_W  = 64
ENEMY_FRAME_H  = 64
BOSS_FRAME_W   = 128
BOSS_FRAME_H   = 128
ICON_FRAME_W   = 64
ICON_FRAME_H   = 64

# Background split: top=forest, bottom=graveyard (both in same image)
# Each background is sliced as a full panoramic image

CHROMA_BLUE = (100, 149, 237)  # Cornflower blue background to key out
CHROMA_THRESHOLD = 40

def remove_bg(img: Image.Image, bg_color=CHROMA_BLUE, threshold=CHROMA_THRESHOLD) -> Image.Image:
    """Remove solid background color, replace with transparency."""
    img = img.convert("RGBA")
    data = np.array(img, dtype=np.int16)
    r, g, b = data[:,:,0], data[:,:,1], data[:,:,2]
    diff = (
        np.abs(r - bg_color[0]) +
        np.abs(g - bg_color[1]) +
        np.abs(b - bg_color[2])
    )
    mask = diff < threshold
    data[:,:,3] = np.where(mask, 0, 255)
    return Image.fromarray(data.astype(np.uint8), "RGBA")

def clean_scale(img: Image.Image, target_w: int, target_h: int) -> Image.Image:
    """Nearest-neighbor scale to exact target size."""
    return img.resize((target_w, target_h), Image.NEAREST)

def find_latest_file(pattern: str) -> Path | None:
    """Find most recently created file matching glob pattern."""
    matches = sorted(glob.glob(pattern), key=os.path.getmtime, reverse=True)
    return Path(matches[0]) if matches else None

# ==============================================================
# COPY BACKGROUNDS (no slicing needed — use as-is)
# ==============================================================
def import_backgrounds():
    print("\n[1/7] Importing backgrounds...")
    bg_map = {
        "env_forest_stage_*.jpg":    "bg_stage_1.png",
        "env_graveyard_stage_*.jpg": "bg_stage_2.png",
        "env_dungeon_stage_*.jpg":   "bg_stage_3.png",
        "env_boss_arena_*.jpg":      "bg_stage_boss.png",
    }
    
    for pattern, out_name in bg_map.items():
        src = find_latest_file(str(BRAIN_DIR / pattern))
        if not src:
            print(f"  WARN: {pattern} not found, skipping.")
            continue
        img = Image.open(src).convert("RGB")
        out_path = ASSETS_DIR / out_name
        img.save(out_path, "PNG")
        print(f"  OK: {out_name} ({img.width}x{img.height})")

# ==============================================================
# IMPORT SKILL ICONS — 5 rows x 3 cols grid of 64x64 icons
# ==============================================================
def import_skill_icons():
    print("\n[2/7] Importing skill icons...")
    src = find_latest_file(str(BRAIN_DIR / "skill_icons_complete_*.jpg"))
    if not src:
        print("  WARN: skill_icons_complete_*.jpg not found, skipping.")
        return
    
    sheet = Image.open(src).convert("RGBA")
    sheet_w, sheet_h = sheet.size
    cols = 3
    rows = 5
    frame_w = sheet_w // cols
    frame_h = sheet_h // rows
    
    icon_names = [
        "icon_vanguard_slash", "icon_iron_fortress", "icon_fireball",
        "icon_ice_spike", "icon_lightning_bolt", "icon_heal",
        "icon_holy_light", "icon_blessing", "icon_judgement_of_chronos",
        "icon_arrow_shot", "icon_provoking_shout", "icon_poison_arrow",
        "icon_aegis_renewal", "icon_blazing_charge", "icon_raise_dead",
    ]
    
    icons_dir = PROJECT_ROOT / "assets" / "icons"
    icons_dir.mkdir(parents=True, exist_ok=True)
    
    for r in range(rows):
        for c in range(cols):
            idx = r * cols + c
            if idx >= len(icon_names):
                break
            x = c * frame_w
            y = r * frame_h
            icon = sheet.crop((x, y, x + frame_w, y + frame_h))
            icon = clean_scale(icon, ICON_FRAME_W, ICON_FRAME_H)
            out_path = icons_dir / f"{icon_names[idx]}.png"
            icon.save(out_path, "PNG")
    
    # Also save the full icons sheet for AtlasTexture use
    sheet_out = ASSETS_DIR / "skill_icons_sheet.png"
    sheet.save(sheet_out, "PNG")
    print(f"  OK: {len(icon_names)} icons + full sheet")

# ==============================================================
# COPY CHARACTER & ENEMY SHEETS (used as-is by hframes/vframes)
# ==============================================================
def import_character_sheets():
    print("\n[3/7] Importing character spritesheets...")
    # We use the generated sheets as-is since hero.gd references hframes/vframes
    char_map = {
        "characters_warrior_mage_*.jpg":   "characters_warrior_mage.png",
        "characters_archer_support_*.jpg": "characters_archer_support.png",
    }
    for pattern, out_name in char_map.items():
        src = find_latest_file(str(BRAIN_DIR / pattern))
        if not src:
            print(f"  WARN: {pattern} not found.")
            continue
        img = Image.open(src).convert("RGBA")
        out_path = ASSETS_DIR / out_name
        img.save(out_path, "PNG")
        print(f"  OK: {out_name} ({img.width}x{img.height})")

def import_enemy_sheets():
    print("\n[4/7] Importing enemy spritesheets...")
    enemy_map = {
        "enemies_tier1_slime_skeleton_zombie_*.jpg": "enemies_tier1.png",
        "enemies_tier2_goblin_ogre_lich_*.jpg":      "enemies_tier2.png",
        "bosses_dullahan_slimeking_necromancer_*.jpg": "bosses_sheet.png",
    }
    for pattern, out_name in enemy_map.items():
        src = find_latest_file(str(BRAIN_DIR / pattern))
        if not src:
            print(f"  WARN: {pattern} not found.")
            continue
        img = Image.open(src).convert("RGBA")
        out_path = ASSETS_DIR / out_name
        img.save(out_path, "PNG")
        print(f"  OK: {out_name} ({img.width}x{img.height})")

def import_vfx_sheets():
    print("\n[5/7] Importing VFX sheets...")
    vfx_map = {
        "vfx_sword_magic_effects_*.jpg":  "vfx_combat.png",
        "vfx_enemy_death_effects_*.jpg":  "vfx_death.png",
    }
    for pattern, out_name in vfx_map.items():
        src = find_latest_file(str(BRAIN_DIR / pattern))
        if not src:
            print(f"  WARN: {pattern} not found.")
            continue
        img = Image.open(src).convert("RGBA")
        out_path = ASSETS_DIR / out_name
        img.save(out_path, "PNG")
        print(f"  OK: {out_name}")

def import_ui_sheet():
    print("\n[6/7] Importing UI assets...")
    src = find_latest_file(str(BRAIN_DIR / "ui_fantasy_rpg_complete_*.jpg"))
    if not src:
        print("  WARN: ui_fantasy_rpg_complete_*.jpg not found.")
        return
    img = Image.open(src).convert("RGBA")
    ui_dir = PROJECT_ROOT / "assets" / "ui"
    ui_dir.mkdir(parents=True, exist_ok=True)
    out_path = ui_dir / "ui_sheet.png"
    img.save(out_path, "PNG")
    print(f"  OK: ui_sheet.png ({img.width}x{img.height})")

# ==============================================================
# GENERATE IMPORT PRESET (.import files)
# ==============================================================
def write_import_file(png_path: Path, is_sprite: bool = True):
    """Write a .import file with pixel-perfect settings."""
    compress_mode = 0  # lossless
    filter_nearest = True
    content = f"""[remap]

importer="texture"
type="CompressedTexture2D"
uid=""
path="{str(png_path).replace(str(PROJECT_ROOT), 'res://').replace(chr(92), '/')}"

[deps]

source_file="{str(png_path).replace(str(PROJECT_ROOT), 'res://').replace(chr(92), '/')}"
dest_files=["{str(png_path).replace(str(PROJECT_ROOT), 'res://.godot/imported').replace(chr(92), '/').replace('.png', '.ctex')}"]

[params]

compress/mode={compress_mode}
compress/high_quality=false
compress/lossy_quality=0.7
compress/normal_map=0
compress/channel_pack=0
mipmaps/generate=false
mipmaps/limit=-1
roughness/mode=0
roughness/src_normal=""
process/fix_alpha_border=true
process/premult_alpha=false
process/normal_map_invert_y=false
process/hdr_as_srgb=false
process/hdr_clamp_exposure=false
process/size_limit=0
detect_3d/compress_to=1
svg/scale=1.0
editor/scale_with_editor_scale=false
editor/convert_colors_with_editor_theme=false
"""
    import_path = Path(str(png_path) + ".import")
    import_path.write_text(content, encoding="utf-8")

def generate_all_import_files():
    print("\n[7/7] Generating .import preset files...")
    count = 0
    for png_file in ASSETS_DIR.glob("**/*.png"):
        write_import_file(png_file, is_sprite=True)
        count += 1
    icons_dir = PROJECT_ROOT / "assets" / "icons"
    if icons_dir.exists():
        for png_file in icons_dir.glob("*.png"):
            write_import_file(png_file)
            count += 1
    print(f"  OK: {count} .import files generated")

# ==============================================================
# VALIDATION
# ==============================================================
def validate_assets():
    print("\n[Validation] Checking critical asset paths...")
    required = [
        ASSETS_DIR / "bg_stage_1.png",
        ASSETS_DIR / "bg_stage_2.png",
        ASSETS_DIR / "bg_stage_3.png",
        ASSETS_DIR / "eldrin.png",
        ASSETS_DIR / "lyra.png",
        ASSETS_DIR / "slime.png",
        ASSETS_DIR / "skeleton.png",
        PROJECT_ROOT / "scripts" / "autoload" / "SpriteRegistry.gd",
        PROJECT_ROOT / "scripts" / "autoload" / "VFXManager.gd",
        PROJECT_ROOT / "scripts" / "autoload" / "EnemyData.gd",
    ]
    all_ok = True
    for path in required:
        if path.exists():
            print(f"  OK  : {path.name}")
        else:
            print(f"  MISS: {path.name}")
            all_ok = False
    
    if all_ok:
        print("\n✅ All critical assets validated successfully!")
    else:
        print("\n⚠️  Some assets missing. Check WARN messages above.")
    return all_ok

# ==============================================================
# MAIN
# ==============================================================
if __name__ == "__main__":
    print("=" * 60)
    print(" Chronoguard Asset Import Pipeline")
    print("=" * 60)
    
    ASSETS_DIR.mkdir(parents=True, exist_ok=True)
    
    import_backgrounds()
    import_skill_icons()
    import_character_sheets()
    import_enemy_sheets()
    import_vfx_sheets()
    import_ui_sheet()
    # Disable manual import generation - Godot handles this automatically and correctly
    # generate_all_import_files()
    validate_assets()
    
    print("\n✅ Import pipeline complete!")
    print("   Reload project in Godot editor to auto-import all assets.")
