# Lumi 3D island prototype

This is the first Godot 4 runtime prototype for the Mladshiy preschool app.
The Godot project is rooted at the repository root and uses the existing GLB
files in assets/models.

## Implemented

- Procedural low-poly island terrain with a real concave physics collider.
- Trees are 3D GLB instances attached to StaticBody3D obstacle bodies.
- Lumi is a CharacterBody3D with capsule collider, gravity, acceleration,
  directional turning and move_and_slide collision handling.
- NavigationAgent3D supports destination movement and local avoidance.
- Touch direction buttons, keyboard controls and tap-to-walk destination input.
- The imported character animation list is inspected at runtime; walk/run and
  idle/stand clips are selected when those clips actually exist.

## Run

From the repository root, run `bash tool/prepare_godot_assets.sh` once to fetch and verify the Kenney CC0 character atlas, then open the project in Godot 4.x and run `godot_world/scenes/lumi_island.tscn`. The preparation script pins the source revision and verifies the Git blob hash before placing the texture at the relative path expected by the GLB.

## Flutter integration status

This prototype is a standalone Godot scene. It is not yet embedded inside
Flutter's widget tree. The production integration step is to host the Godot
Android library in the Flutter Android app and bridge movement and scene events
through a platform channel. The host must manage engine lifecycle and only one
Godot instance is supported per Android process. Do not remove the Flutter
shell until integration is tested on a physical Android device.

## Limitations

- The character GLB is inspected at runtime. If the source model has no rig or
  walk/idle clips, this scene cannot invent skeletal animation; a verified,
  licensed rigged GLB with animation clips must be supplied.
- The terrain navigation mesh is baked at runtime and may need offline baking
  on slower Android hardware. Its voxel dimensions are aligned to the default
  navigation map to avoid cell-height mismatch warnings.
- Visual polish, island art direction, joystick UX, and full localization remain.
