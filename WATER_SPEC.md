# Wind Waker Cel-Shaded Water — Visual Spec

## Target
Reproduce the open-ocean water from The Legend of Zelda: The Wind Waker as a real-time shader in Godot 4 (GL Compatibility renderer). The result should read as stylized, hand-drawn water — not realistic water.

## Reference
Study screenshots of Wind Waker's open ocean (sailing scenes, not near-shore). The defining characteristics are described below.

---

## 1. Colour Palette

The water is **saturated blue** — not teal, not cyan, not green-blue. Think royal/cobalt blue.

Three distinct colour bands are visible on the surface, driven by a directional light and the wave normals:
- **Shadow band** — deep navy blue (darkest, visible on wave faces angled away from the light)
- **Base band** — medium cobalt blue (the dominant colour covering most of the surface)
- **Highlight band** — bright sky blue (on wave faces angled toward the light)

Transitions between bands are **hard steps** (cel-shaded), not smooth gradients. There is no specular ramp or soft falloff — the colour snaps from one band to the next.

## 2. Wave Motion

The surface undulates with gentle, overlapping sine waves:
- Multiple wave layers (at least 3) with different directions, speeds, and frequencies to avoid a single repetitive pattern.
- Primarily horizontal scroll (waves travel mostly along X), with a secondary wave along Z for variety.
- Amplitude is gentle — the surface should ripple, not churn. Think calm open ocean, not a storm.
- Vertex normals must be analytically derived from the wave function (not flat-shaded) so the cel-shading bands follow the wave shapes smoothly.
- **Wave amplitude fades to zero at distance** to prevent a jagged silhouette at the horizon.

## 3. Caustic Pattern — Bright Lines

The most distinctive Wind Waker water feature: a network of **thin, bright, curvy lines** on the surface, resembling light refracted through shallow water.

Key qualities:
- **Organic and irregular** — the lines must curve, wander, and vary in thickness. They should look hand-drawn, never computer-generated.
- **NOT a grid** — if the underlying math uses a grid (e.g. sine grids), the UV coordinates must be heavily warped/distorted with multi-layered sine distortion so no straight lines or repeating grid pattern is perceptible.
- **Two overlapping grids at different scales and rotations** — their intersection (min) creates an irregular cell network. The two grids should scroll at different speeds and directions.
- **Thin lines, not filled shapes** — the bright areas are the *edges* of the cell pattern, not the cell interiors. Think of the bright lines as the mesh of a fishing net, not the holes.
- **Colour**: light blue-white, additive on top of the base water colour. Subtle — they tint the water lighter, they don't blast it white.
- **Fade with distance** — caustics become invisible in the far distance. Only the near and mid-ground show them.

## 4. Caustic Pattern — Dark Underlay

Beneath the bright caustic lines, there is a **second, independent caustic layer** that **darkens** the water slightly:
- Same organic cell-network technique as the bright layer but at a **larger scale** and with **softer/wider lines**.
- The darkening is **very subtle** — nearly the same colour as the base water. It should add gentle depth variation, not create obvious dark patches.
- Scrolls at a different speed/direction than the bright layer so the two layers drift independently.
- Also fades with distance.

## 5. Specular Sparkles

Occasional small, bright **white dots** appear on wave crests — like sunlight glinting off the surface:
- Very sparse — only a few visible at any time.
- Appear where the specular half-vector aligns with the wave normal.
- Hard-edged (step threshold), not soft glows.
- Pure white, small, and fleeting as waves shift.

## 6. Horizon

The horizon must look **clean and natural**:
- The water remains its full dark blue colour all the way to the horizon. **No fog wash-out, no colour blending toward the sky.**
- The sky is distinctly **lighter** than the water, creating a clear contrast line at the horizon — this is intentional and matches Wind Waker's look.
- The water plane must extend far enough (and the camera far-plane must be large enough) that the mesh edge is never visible.
- The sky below the horizon (ProceduralSky ground colour) should be close to the sky horizon colour to avoid a dark equator artifact.
- Caustics and wave displacement fade out before the horizon so the distant water is flat and uniform.

## 7. Sky

Simple procedural sky gradient — no clouds needed:
- Lighter blue at the horizon, deeper blue at the zenith.
- Brighter and warmer than the water to create contrast.
- The ground half of the sky (below horizon) should match the sky-horizon colour to avoid visible seams.

## 8. Scene Setup

- **Mesh**: Large subdivided PlaneMesh (high enough subdivision for smooth waves, e.g. 128x128).
- **Camera**: Low angle (~20° pitch) so the horizon is visible in the upper third of the frame. Wide FOV (~60°).
- **Light**: Single DirectionalLight3D angled from above-front, used only for cel-shading band calculation (the shader is unshaded — the light direction is a shader uniform, not Godot's lighting pipeline).
- **Shader**: `render_mode unshaded, cull_disabled` — all lighting is computed in the fragment shader with step functions. No PBR, no Godot lights.

## 9. What to Avoid

- **Teal/cyan/green water** — the colour must be blue.
- **Straight or grid-aligned caustic lines** — always warp/distort UVs heavily.
- **Filled circles or blobs** for caustics — the pattern is thin *lines* forming cell edges, not filled shapes.
- **Fog or colour blending at the horizon** — the water stays dark blue. Don't try to blend it into the sky.
- **Realistic water effects** — no reflections, no refraction, no Fresnel, no transparency. This is cel-shaded.
- **Overly prominent dark caustics** — the dark underlay should be barely noticeable, just a hint of depth.
