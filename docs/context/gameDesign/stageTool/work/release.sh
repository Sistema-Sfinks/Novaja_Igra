# 게임 폴더에서 바로 안드로이드와 배포용 묶음 만들기. 사용: release.sh <베타 번호>
N="$(cd "$(dirname "$0")" && pwd)"; W="$(cygpath -m "$N")"; G2=/c/Users/User/Documents/GodotProjects/Novaja_Igra; O=/c/Users/User/Documents/GodotProjects/testExport
rm -rf "$N/rel$1"; mkdir "$N/rel$1"; tar -C $G2 --exclude=./.git --exclude=./docs --exclude=./.godot -cf - . | tar -xmf - -C "$N/rel$1"
bash "$N/apk.sh" "$N/rel$1" "$W/militsiya_beta$1.apk" && cp "$N/militsiya_beta$1.apk" "$O/militsiya_beta$1_1224.apk"
C:/Users/User/anaconda3/python.exe - "$1" <<'PY'
import zipfile,os,sys
b=sys.argv[1]; T="C:/Users/User/Documents/GodotProjects/testExport/"; note=zipfile.ZipFile(T+"militsiya_beta1_1224.zip").read("militsiya_beta1/읽어보세요.txt").decode("utf-8-sig").replace("베타 1","베타 "+b)
z=T+f"militsiya_beta{b}_1224.zip"
with zipfile.ZipFile(z,"w",zipfile.ZIP_DEFLATED,compresslevel=6) as f:
    for n in ("militsiya.exe","militsiya.pck"): f.write(T+"1224/"+n,f"militsiya_beta{b}/"+n)
    f.writestr(f"militsiya_beta{b}/읽어보세요.txt","\ufeff"+note)
print(zipfile.ZipFile(z).testzip(),round(os.path.getsize(z)/1e6),"MB")
PY
ls -la --time-style=+%H:%M $O | awk '{print $5,$6,$7}'
