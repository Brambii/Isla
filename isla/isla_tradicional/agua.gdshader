shader_type spatial;
// Agua con olas: suma de 3 ondas senoidales con distinta dirección y frecuencia.
// - vertex():   desplaza los vértices (olas visibles en la silueta)
// - fragment(): recalcula la normal por píxel (brillo suave) y pinta espuma en crestas

uniform vec4 color_agua : source_color = vec4(0.02, 0.30, 0.45, 0.92);
uniform vec4 color_espuma : source_color = vec4(0.8, 0.95, 1.0, 1.0);
uniform float amplitud = 0.12;
uniform float frecuencia = 0.5;
uniform float velocidad = 1.0;
uniform float umbral_espuma = 1.5;

varying float ola;
varying vec3 pos_mundo;

const vec2 D1 = vec2(0.9, 0.3);
const vec2 D2 = vec2(-0.5, 0.8);
const vec2 D3 = vec2(0.3, -0.95);

float altura_ola(vec2 p, float t) {
	float h = sin(dot(p, D1) * frecuencia + t * velocidad);
	h += 0.7 * sin(dot(p, D2) * frecuencia * 1.7 + t * velocidad * 1.3);
	h += 0.5 * sin(dot(p, D3) * frecuencia * 2.3 + t * velocidad * 1.9);
	return h;
}

// Gradiente (derivada) de la altura: sirve para calcular la normal
vec2 gradiente_ola(vec2 p, float t) {
	vec2 g = D1 * frecuencia * cos(dot(p, D1) * frecuencia + t * velocidad);
	g += 0.7 * D2 * frecuencia * 1.7 * cos(dot(p, D2) * frecuencia * 1.7 + t * velocidad * 1.3);
	g += 0.5 * D3 * frecuencia * 2.3 * cos(dot(p, D3) * frecuencia * 2.3 + t * velocidad * 1.9);
	return g;
}

void vertex() {
	vec3 w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	pos_mundo = w;
	ola = altura_ola(w.xz, TIME);
	VERTEX.y += ola * amplitud;
}

void fragment() {
	vec2 g = gradiente_ola(pos_mundo.xz, TIME);
	vec3 n = normalize(vec3(-g.x * amplitud, 1.0, -g.y * amplitud));
	NORMAL = normalize((VIEW_MATRIX * vec4(n, 0.0)).xyz);

	float espuma = smoothstep(umbral_espuma, 2.1, ola);
	ALBEDO = mix(color_agua.rgb, color_espuma.rgb, espuma);
	ALPHA = mix(color_agua.a, 1.0, espuma);
	ROUGHNESS = 0.12;
	SPECULAR = 0.5;
}
