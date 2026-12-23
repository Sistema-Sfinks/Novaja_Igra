# 쓰기: sim2.sh "구성들" "방식들" 떨굴확률
cd "$(dirname "$0")/dev2"; G="/c/Godot_v4.7.1-stable_mono_win64/Godot_v4.7.1-stable_mono_win64_console.exe"; rm -f op3_*.txt
for v in $1; do [ -f zz_s2$v.tscn ] || { echo "없음 $v"; exit 1; }; done
for v in $1; do for p in $2; do (timeout 58 "$G" --headless --path . res://zz_play2.tscn -- $p ${3:-0.5} res://zz_s2$v.tscn 2>&1 | grep -E "RESULT|SCRIPT|TIMEOUT|zz_play2.gd" | sort | uniq -c | head -3 > "op3_${v}_$p.txt") & done; done; wait; cat op3_*.txt
