# 안드로이드 내보내기 시험. 사용: apk.sh <프로젝트 사본> <나올 apk>
N="$(cd "$(dirname "$0")" && pwd)"; W="$(cygpath -m "$N")"; GD="/c/Godot_v4.7.1-stable_mono_win64/Godot_v4.7.1-stable_mono_win64_console.exe"
A="$N/appdata"; mkdir -p "$A/Godot/export_templates/4.7.1.stable.mono"; cp -n "$N"/tpl/* "$A/Godot/export_templates/4.7.1.stable.mono/" 2>/dev/null
[ -f "$N/debug.keystore" ] || "/c/Program Files/Java/jdk-20/bin/keytool" -genkeypair -keyalg RSA -alias androiddebugkey -keypass android -keystore "$W/debug.keystore" -storepass android -dname "CN=Android Debug,O=Android,C=US" -validity 9999 -deststoretype pkcs12 2>&1 | tail -1
SDK="$(cygpath -m "$LOCALAPPDATA")/Android/Sdk"
sed -e "s#export/android/android_sdk_path = .*#export/android/android_sdk_path = \"$SDK\"#; s#export/android/java_sdk_path = .*#export/android/java_sdk_path = \"C:/Program Files/Android/Android Studio/jbr\"#; s#export/android/debug_keystore = .*#export/android/debug_keystore = \"$W/debug.keystore\"#" "$APPDATA/Godot/editor_settings-4.7.tres" > "$A/Godot/editor_settings-4.7.tres"
cd "$1"; sed -i 's#package/unique_name=.*#package/unique_name="com.example.militsiya"#; s#package/name=.*#package/name="Prospekt"#; s#^architectures/armeabi-v7a=.*#architectures/armeabi-v7a=false#' export_presets.cfg
grep -q "import_etc2_astc" project.godot || sed -i 's#^\[rendering\]#[rendering]\n\ntextures/vram_compression/import_etc2_astc=true#' project.godot
export APPDATA="$(cygpath -w "$A")"; timeout 200 "$GD" --headless --path . --import > oimpA.txt 2>&1; timeout 300 "$GD" --headless --path . --export-debug "Android" "$2" > oapk.txt 2>&1; grep -iE "error|cannot|fail|invalid" oapk.txt | grep -v "Failed to get property" | head -12 | cut -c1-260; ls -la "$2"
