#!/bin/sh
set -eu

addon_dir=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
godot_bin=${GODOT_BIN:-$(command -v godot 2>/dev/null || echo /Applications/Godot.app/Contents/MacOS/Godot)}
work_dir=$(mktemp -d)
trap 'rm -rf "$work_dir"' EXIT

input_dir=${GMORN_INPUT_DIR:-"$addon_dir/../gmorn_input"}
if [ ! -f "$input_dir/gmorn_input.gd" ]; then
	echo "Set GMORN_INPUT_DIR to the GMornInput checkout." >&2
	exit 1
fi
mkdir -p "$work_dir/addons/gmorn_ui"
cp "$addon_dir"/*.gd "$addon_dir"/*.gdshader "$addon_dir"/*.tres "$addon_dir"/plugin.cfg "$work_dir/addons/gmorn_ui/"
cp "$addon_dir/verify.gd" "$work_dir/verify.gd"
cat > "$work_dir/project.godot" <<'PROJECT'
config_version=5

[application]

config/name="GMornUI Verify"
config/features=PackedStringArray("4.7")
PROJECT

# 入力の部品が無くても釦単独で使えることを、コピーする前に確かめる。
"$godot_bin" --headless --path "$work_dir" --script addons/gmorn_ui/verify_button.gd
mkdir -p "$work_dir/addons/gmorn_input"
cp "$input_dir"/*.gd "$work_dir/addons/gmorn_input/"
verify_log="$work_dir/verify.log"
"$godot_bin" --headless --path "$work_dir" --script verify.gd > "$verify_log" 2>&1 || { cat "$verify_log"; exit 1; }
cat "$verify_log"
# 実行時のエラーは終了コードに出ない。
! grep -q 'SCRIPT ERROR:' "$verify_log"
