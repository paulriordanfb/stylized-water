# Stylized Cel-Shaded Water — Minimal Spec

## Reference

![Reference](reference.png)

Match the water style shown in the reference image. The key characteristics to reproduce:

## Requirements

1. **Cel-shaded colour bands** — The water surface uses hard-stepped colour transitions (not smooth gradients) between a dark shadow band, a mid-tone base, and a bright highlight band. All blues, no teal/cyan/green.

2. **Gentle wave motion** — Overlapping sine waves create a calm, undulating surface. Waves should ripple, not churn.

## Platform

Godot 4, GL Compatibility renderer. Unshaded shader — all lighting is computed via step functions in the fragment shader, no PBR.
