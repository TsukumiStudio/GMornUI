shader_type canvas_item;

// 黒い絵は色を掛けても黒いままなので、輪郭だけを使って塗り直す。
uniform vec4 content_color : source_color = vec4(1.0);

void fragment() {
	COLOR = vec4(content_color.rgb, COLOR.a * content_color.a);
}
