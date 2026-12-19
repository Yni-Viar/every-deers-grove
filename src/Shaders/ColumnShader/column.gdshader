shader_type spatial;

const vec3 upper_color = vec3(1.0);
uniform vec3 lower_color: source_color;
uniform float height = 8.0;

varying vec3 vertex_world_pos;

void vertex() {
	vertex_world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	if (vertex_world_pos.y < height) {
		ALBEDO = lower_color;
	} else {
		ALBEDO = upper_color;
	}
}

//void light() {
//	// Called for every pixel for every light affecting the material.
//	// Uncomment to replace the default light processing function with this one.
//}
