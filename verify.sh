#!/bin/sh
set -eu

addon_dir=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
godot_bin=${GODOT_BIN:-$(command -v godot 2>/dev/null || echo /Applications/Godot.app/Contents/MacOS/Godot)}
work_dir=$(mktemp -d)
trap 'rm -rf "$work_dir"' EXIT

button_dir=${GMORN_BUTTON_DIR:-"$addon_dir/../gmorn_button"}
if [ ! -f "$button_dir/gmorn_button.gd" ]; then
	echo "Set GMORN_BUTTON_DIR to the GMornButton checkout." >&2
	exit 1
fi
input_dir=${GMORN_INPUT_DIR:-"$addon_dir/../gmorn_input"}
if [ ! -f "$input_dir/gmorn_input.gd" ]; then
	echo "Set GMORN_INPUT_DIR to the GMornInput checkout." >&2
	exit 1
fi
mkdir -p "$work_dir/addons/gmorn_ui" "$work_dir/addons/gmorn_button" "$work_dir/addons/gmorn_input"
cp "$input_dir"/*.gd "$work_dir/addons/gmorn_input/"
cp "$button_dir"/*.gd "$work_dir/addons/gmorn_button/"
# 古い版の GMornButton にはシェーダーが無い。
find "$button_dir" -maxdepth 1 -name "*.gdshader" -exec cp {} "$work_dir/addons/gmorn_button/" \;
cp "$addon_dir"/*.gd "$addon_dir"/*.tres "$addon_dir"/plugin.cfg "$work_dir/addons/gmorn_ui/"
cp "$addon_dir/verify.gd" "$work_dir/verify.gd"

cat > "$work_dir/project.godot" <<'PROJECT'
config_version=5

[application]

config/name="GMornUI Verify"
config/features=PackedStringArray("4.7")
PROJECT

"$godot_bin" --headless --path "$work_dir" --script verify.gd
