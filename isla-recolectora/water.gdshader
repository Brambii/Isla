shader_type spatial;
// Agua con olas (vertex) y luz en bandas (light). Unidad 4.

uniform vec4 deep_color : source_color = vec4(0.05, 0.3, 0.55, 0.85);
uniform vec4 shallow_color : source_color = vec4(0.25, 0.75, 0.85, 0.85);
uniform float wave_height = 0.08;
uniform float speed = 1.0;
uniform int bands = 3;

varying float wave;

void vertex() {
	// Dos senos que se mueven con TIME desplazan el vértice en Y
	wave = sin(VERTEX.x * 0.8 + TIME * speed) * cos(VERTEX.z * 0.7 + TIME * speed * 0.8);
	VERTEX.y += wave * wave_height;
}

void fragment() {
	ALBEDO = mix(deep_color.rgb, shallow_color.rgb, wave * 0.5 + 0.5);
	ALPHA = deep_color.a;
	ROUGHNESS = 0.2;
	METALLIC = 0.2;
}

void light() {
	// N·L (cuánta luz recibe la superficie) se cuantiza en "bands" escalones
	float ndl = max(dot(NORMAL, LIGHT), 0.0);
	float band = floor(ndl * float(bands)) / float(bands);
	DIFFUSE_LIGHT += LIGHT_COLOR * ALBEDO * band * ATTENUATION / PI;
}
