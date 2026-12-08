# Open-source game and 3D world implementation plan

This document records reusable sources and the integration strategy for Mladshiy. It is not permission to copy an entire third-party application or redistribute assets without checking each asset's own licence.

## Project constraints
- Flutter Android application; keep the existing Flutter app and current feature branch.
- Target Android 10+.
- Preschool audience, primarily ages 3–6.
- Russian, Tatar and English; core activities must work offline.
- Do not add advertising, purchases, external links or uncontrolled network downloads to the child experience.
- Keep source attribution and licence files beside imported third-party assets.
- Do not add an engine dependency until a small proof-of-concept is built and measured on a real Android device.

## Reusable code and technology
| Source | What is useful | Licence / integration note |
|---|---|---|
| https://github.com/flame-engine/flame | Flutter game loop, components, touch input, sprites, animation, collision and effects | MIT. Good candidate for self-contained 2D interactive activities; add only after a prototype and size/performance check. |
| https://github.com/flutter/games | Official Flutter game templates, including drag/drop card and endless-runner examples | Flutter Casual Games Toolkit is described as BSD-licensed. Reuse only relevant template code and preserve notices. |
| https://github.com/KDE/gcompris | Broad activity taxonomy and educational interaction inspiration | AGPL-3.0; repository states AI-generated contributions are not accepted. Do not copy its code into this project. Use only high-level mechanic inspiration and independently implement it. |

## 3D characters and animation sources
| Source | Candidate content | Licence / validation |
|---|---|---|
| https://github.com/Kinemiq/free-game-animations | 35 humanoid GLB/FBX clips: idle, walk, run, jump, dance, wave, sit, climb and more | Repository states CC0-1.0. Verify release archive, skeleton compatibility, clip names and checksums before import. |
| https://gobkit.com/freebies | Small animated GLB character and animal packs | Publisher states CC0-1.0. Check each downloaded GLB and pack metadata; inspect mobile polygon/texture budgets. |
| https://quaternius.com/ | Stylized characters, props and animation packs | Use only packs whose individual download page explicitly states CC0; keep source URL and licence snapshot in the asset manifest. |
| https://3dvalley.com/3d-animations | Search/index for CC0 Quaternius animation clips | Aggregator, not the original licence authority; verify against the original Quaternius pack. |

## Game mechanics to implement as original Mladshiy activities
Do not make the game library a list of near-identical multiple-choice screens. Each activity should have its own interaction loop and success criteria.
1. Sound safari — hear a spoken animal/object clue, then tap the matching 3D object; optional child speech answer via explicit microphone button.
2. Shape workshop — drag, rotate and snap pieces into a silhouette; age 3–4 uses 2–3 large pieces, age 5–6 adds distractors and rotation.
3. Build a bridge — place a limited number of blocks across a gap, then run a toy across; teach spatial reasoning and cause/effect.
4. Garden cycle — choose seed, water, wait for growth, identify what the plant needs; sequence and nature learning.
5. Shadow finder — match a 3D object to its silhouette; rotate the object to inspect it.
6. Story path — choose actions in a short illustrated story; multiple safe outcomes, oral language and social-emotional vocabulary.
7. Rhythm copy — listen to a short beat and tap it back; adjustable tempo and no penalty for retries.
8. Treasure map — follow simple directional instructions (forward/left/right) on a small map; later connect this mechanic to the world avatar.
9. Food-chain builder — connect plant/animal cards into a simple age-appropriate food chain.
10. Pattern loom — drag pieces into repeating patterns rather than selecting from static answer buttons.
11. Daily-life role play — pack a bag, set a table, sort laundry or prepare a picnic with meaningful object interactions.
12. Mini-lab — change one variable (light/water/magnet/float) and observe a safe visual result.

Each activity must have: age-band variants, clear instructions in RU/TT/EN, hint/retry flow, one-time reward per completed round, offline assets, accessibility semantics and widget tests.

## 3D world: current gap and target
The current LumiWorldScreen displays a static GLB island and positions a separate character viewer over it. Arrow buttons change the character's screen alignment and camera target; this is not yet true character locomotion through a shared 3D scene. The character viewer can play clips found inside its GLB, but this alone does not prove that the hero has a compatible walk/idle rig.

Target architecture:
- One scene containing environment, collision/navigation surface, avatar, camera and interactive hotspots.
- Character movement driven by a virtual joystick / touch-to-move; smooth acceleration, deceleration and camera follow.
- Idle/walk/run/jump/wave/celebrate clips retargeted to one verified skeleton.
- Animation state machine selects clips from movement and interaction state; blend idle↔walk rather than restarting clips on every tap.
- Hotspots are world-space objects with accessible Flutter labels and deterministic navigation.
- Low-poly LODs, compressed textures, capped draw calls, frame-time monitoring and graceful 2D fallback for weaker devices.
- Persist position safely; restore to a nearby safe spawn if saved coordinates are invalid.

Before replacing the current viewer, build a small proof-of-concept that loads the selected avatar and environment together, moves the avatar across a collision-tested ground plane, switches idle/walk clips, and runs on a physical Android 10+ device. Choose the 3D runtime only after measuring it. A model-viewer widget that only renders separate GLBs is not sufficient for the target.

## Acceptance checklist
- [ ] Source and licence recorded for every imported code sample and asset.
- [ ] At least 12 genuinely different game interaction loops, not just renamed quizzes.
- [ ] Separate difficulty/content for ages 3–4 and 5–6.
- [ ] All child-facing text and voice prompts available in RU/TT/EN.
- [ ] Offline start and replay; no endless loading spinner.
- [ ] Rewards cannot be farmed by repeatedly opening the completion dialog.
- [ ] 3D avatar rig and clips inspected, named and tested before integration.
- [ ] Free movement and camera follow work in a shared 3D scene on a physical phone.
- [ ] Android 10+ build, tests, static analysis and APK artifact all pass.