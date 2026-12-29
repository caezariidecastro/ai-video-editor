# BytesStudio: 2D cinematography

Use this guide for flat SVG/Canvas animation, graphic explainers and hand-drawn scenes. Its high-star upstream source is huashu-art-motion. Most upstream references are Chinese; the camera-language and shot-table references below supply the source detail. Their example renderer is optional source material, not our activated rendering stack.

## Shot design

Write a shot table before building: shot ID, start/end seconds, visual action, shot size, focal subject, camera start/end, transition, safe area and audio cue. Give every move a reason: reveal a relationship, follow action, show scale or place emphasis. Let a shot hold when viewers need to read or understand an action. Alternate wide context, medium action and close detail as the story requires; preserve screen direction, eyelines and clear silhouettes. Cut on action or a visual relationship. Avoid repeating the same push-in on every shot.

## Camera in a flat world

Put the world in one SVG group or Canvas coordinate system. Store camera focus `(cx, cy)` in world coordinates and `zoom > 0`. Transform world point `(x, y)` to `(W/2 + zoom*(x-cx), H/2 + zoom*(y-cy))`. Pan changes focus, a graphic push changes zoom, and a hold keeps both fixed. A flat zoom does not produce physical perspective or true 3D depth of field. Keep captions and interface-safe text in a separate screen-space layer.

Use the installed GSAP paused timeline and the existing seekable HyperFrames integration. Derive camera state from composition seconds, not elapsed wall time. Use seeded variations. Plan hold -> move -> settle intervals and inspect start, mid-move and landing frames. Clamp scale and focal bounds so no edge of the intended world or blank canvas enters the frame. Keep text readable during travel; allow a settled reading hold. For multi-plane parallax, declare the 2.5D treatment and assign deliberate plane depths rather than confusing it with a physical 3D camera.

## Installed workflow and checks

Read hyperframes, gsap-timeline and motion-graphics-direction as relevant. Check the installed registry before building a named effect. Reuse local SVG/HTML/Canvas assets and the established explicit render entrypoint. The upstream Python renderer and voice configuration are not required for this route. Keep the brief's aspect ratio and 24 FPS default; translate frame-based examples to seconds.

Inspect contact sheets at every composition change and watch camera moves at normal speed. Verify silhouette, lead/head room, action geography, text safety, motion continuity, intentional holds and final stream/decode properties. Record which checks were actually run. Do not force constant movement or pass a production solely because an upstream motion-percentage gate passes.

## Upstream references

- [Camera language](镜头语言.md)
- [Shot table](镜头表模板.md)
- Camera implementation reference: `../scripts/engine/lib/camera.js`

These guides were installed and checked as instructions. A new production must validate its own representative workload before full rendering.
