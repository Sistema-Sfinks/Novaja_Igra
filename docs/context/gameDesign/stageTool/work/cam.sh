cd "$(dirname "$0")/${1:-dev2}"; GD="/c/Godot_v4.7.1-stable_mono_win64/Godot_v4.7.1-stable_mono_win64_console.exe"
for i in 0 1 2 3; do (timeout 35 "$GD" --path . --fixed-fps 60 --position $((40+i*60)),$((40+i*40)) res://zz_cam.tscn -- $i 2>&1 | grep -E "CAM|FAIL|SCRIPT|Parse|fails [1-9]|TIMEOUT" | cut -c1-200 | head -8 > ocam_$i.txt) & done; wait; cat ocam_?.txt
C:/Users/User/anaconda3/python.exe - <<'PY'
from PIL import Image
import os
for k in ("step","branch","flip","far"):
    W=Image.new("RGB",(4*402,3*228))
    for i in range(12):
        f=f"zz_cam_{k}_{i}.png"
        if os.path.exists(f): W.paste(Image.open(f).convert("RGB").resize((398,224),Image.LANCZOS),((i%4)*402,(i//4)*228))
    W.save(f"zz_strip_{k}.png")
PY
