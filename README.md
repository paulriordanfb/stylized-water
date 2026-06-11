# Wind Waker Cel-Shaded Water

A real-time Wind Waker-style cel-shaded ocean shader built in Godot 4.6 (GL Compatibility renderer).

![Wind Waker cel-shaded water](media/stylized-water.gif)

## Features

- **3-band cel shading** — hard-stepped colour bands driven by wave normals and a directional light
- **Organic caustic lines** — two warped sine grids overlaid to create curvy, hand-drawn-looking light refraction lines
- **Dark caustic underlay** — a subtle second caustic layer that gently darkens the water between the bright lines
- **Vertex wave displacement** — three overlapping sine waves with analytical normals
- **Specular sparkles** — sparse white glints on wave crests
- **Clean horizon** — water stays dark blue to the edge with a sharp sky contrast

## How It Works

Everything is a single `unshaded` spatial shader on a subdivided PlaneMesh — no textures, no Godot lighting, no PBR. The cel-shading bands are computed from `dot(wave_normal, light_dir)` with `step()` thresholds. Caustic lines use `sin(x) * sin(y)` grids with heavy UV warping (layered sine distortion) to break regularity.

See [WATER_SPEC.md](WATER_SPEC.md) for the full visual specification.

## Project Structure

```
water_scene.tscn          — Main scene (camera, light, sky, water mesh)
shaders/water.gdshader    — The water shader
WATER_SPEC.md             — Visual spec / PRD for reproducing this effect
```

## Requirements

- Godot 4.6+ (GL Compatibility renderer)
- No plugins or external assets needed
