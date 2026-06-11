shader_type spatial;
render_mode unshaded, cull_disabled;

uniform vec3 deep_color : source_color = vec3(0.0, 0.17, 0.52);
uniform vec3 mid_color : source_color = vec3(0.02, 0.37, 0.72);
uniform vec3 bright_color : source_color = vec3(0.18, 0.55, 0.88);

uniform float wave_speed : hint_range(0.1, 5.0) = 0.8;
uniform float wave_amplitude : hint_range(0.01, 1.0) = 0.1;
uniform float wave_frequency : hint_range(0.1, 5.0) = 0.7;

uniform vec3 light_direction = vec3(0.3, -0.7, -0.5);

varying vec3 world_pos;
varying vec3 wave_normal;

// Smooth sine-based distortion to break grid regularity
vec2 warp(vec2 uv, float t) {
	vec2 d;
	d.x = sin(uv.y * 2.1 + t * 0.7) * 0.25
	    + sin(uv.y * 5.3 + uv.x * 1.6 + t * 0.3) * 0.12
	    + sin(uv.x * 3.3 - t * 0.5) * 0.08;
	d.y = sin(uv.x * 2.5 + t * 0.5) * 0.25
	    + sin(uv.x * 5.7 + uv.y * 1.4 + t * 0.4) * 0.12
	    + sin(uv.y * 3.7 - t * 0.6) * 0.08;
	return d;
}

void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;

	// Flatten waves at distance to avoid jagged horizon silhouette
	float cam_dist = length(world_pos.xz);
	float wave_fade = 1.0 - smoothstep(30.0, 60.0, cam_dist);

	float phase1 = world_pos.x * wave_frequency + TIME * wave_speed;
	float phase2 = world_pos.x * wave_frequency * 0.7 + world_pos.z * 0.5 + TIME * wave_speed * 0.8;
	float phase3 = world_pos.z * wave_frequency * 0.4 - TIME * wave_speed * 0.6;

	float amp = wave_amplitude * wave_fade;
	VERTEX.y += sin(phase1) * amp
	           + sin(phase2) * amp * 0.4
	           + sin(phase3) * amp * 0.25;

	float dx = cos(phase1) * amp * wave_frequency
	         + cos(phase2) * amp * 0.4 * wave_frequency * 0.7;
	float dz = cos(phase2) * amp * 0.4 * 0.5
	         + cos(phase3) * amp * 0.25 * wave_frequency * 0.4;

	wave_normal = normalize(vec3(-dx, 1.0, -dz));
	NORMAL = wave_normal;
}

void fragment() {
	vec3 n = normalize(wave_normal);
	vec3 l = normalize(-light_direction);
	float NdotL = dot(n, l);

	// 3-band cel shading
	vec3 color = deep_color;
	color = mix(color, mid_color, step(-0.05, NdotL));
	color = mix(color, bright_color, step(0.35, NdotL));

	// Caustic net — two warped grids overlaid for organic curvy lines
	vec2 uv1 = world_pos.xz * 0.55 + vec2(TIME * 0.08, TIME * 0.03);
	uv1 += warp(uv1, TIME);

	vec2 uv2 = world_pos.xz * 0.48 + vec2(-TIME * 0.06, TIME * 0.07);
	float angle = 0.72;
	uv2 = vec2(uv2.x * cos(angle) - uv2.y * sin(angle),
	            uv2.x * sin(angle) + uv2.y * cos(angle));
	uv2 += warp(uv2 * 1.1, TIME * 1.2);

	float c1 = abs(sin(uv1.x * 3.14159) * sin(uv1.y * 3.14159));
	float c2 = abs(sin(uv2.x * 3.14159) * sin(uv2.y * 3.14159));
	float caustic = min(c1, c2);
	caustic = 1.0 - smoothstep(0.005, 0.06, caustic);

	// Dark caustic shadow layer — broader, softer, darkens between bright lines
	vec2 uv3 = world_pos.xz * 0.35 + vec2(TIME * 0.05, -TIME * 0.04);
	uv3 += warp(uv3 * 0.8, TIME * 0.9) * 1.2;
	vec2 uv4 = world_pos.xz * 0.3 + vec2(-TIME * 0.04, TIME * 0.06);
	float angle2 = 1.1;
	uv4 = vec2(uv4.x * cos(angle2) - uv4.y * sin(angle2),
	            uv4.x * sin(angle2) + uv4.y * cos(angle2));
	uv4 += warp(uv4 * 0.9, TIME * 0.7) * 1.1;

	float d1 = abs(sin(uv3.x * 3.14159) * sin(uv3.y * 3.14159));
	float d2 = abs(sin(uv4.x * 3.14159) * sin(uv4.y * 3.14159));
	float dark_caustic = min(d1, d2);
	dark_caustic = 1.0 - smoothstep(0.02, 0.18, dark_caustic);

	// Distance fade for both caustic layers
	float dist = length(world_pos.xz);
	float dist_fade = 1.0 - smoothstep(20.0, 55.0, dist);
	caustic *= dist_fade;
	dark_caustic *= dist_fade;

	// Apply dark shadows first, then bright lines on top
	color -= vec3(0.01, 0.025, 0.035) * dark_caustic;
	color += vec3(0.6, 0.82, 1.0) * caustic * 0.22;

	// Sparse specular sparkles
	vec3 view_dir = normalize(-VERTEX);
	vec3 half_dir = normalize(l + view_dir);
	float spec = pow(max(dot(n, half_dir), 0.0), 150.0);
	color += vec3(1.0) * step(0.85, spec) * 0.5;

	ALBEDO = color;
}
