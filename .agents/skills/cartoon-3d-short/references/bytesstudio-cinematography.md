# BytesStudio: 2D characters in a 3D environment

Use this guide for illustrated character cards staged in a real Three.js world. The upstream cartoon-3d-short supplies billboard, camera, lighting and depth examples. This is a hybrid medium: 2D characters retain their drawing style while the environment, perspective, occlusion and camera movement are spatial.

## Stage the shot

Write a shot table with action, duration, subject, position/look-at, vertical field of view, shot size, character facing, foreground objects, focus and transition. Define one world-up axis (Three.js Y-up), a ground plane and consistent scale. Place an original character texture on a quad with a pivot at its feet; offset the quad's center upward by half its world height. Keep feet attached to the ground and verify contact shadows.

For upright characters, yaw toward the camera on the ground plane; do not copy the camera's full quaternion and accidentally tilt them off the ground. Handle a near-zero horizontal camera-to-character vector without a rotation discontinuity. A flat drawing lacks unseen side/back views: constrain camera travel or supply original alternate poses/views. A large orbit around one front-facing card is not a fully modeled character performance. Coordinate billboard rotation and walk direction to avoid foot sliding.

## Camera and depth

Use the installed Three.js PerspectiveCamera and explicitly set aspect, field of view, near/far and look-at. Recompute its projection matrix when projection settings change. Dolly by moving camera position; zoom by changing field of view deliberately. Keep card framing and world parallax continuous. Check the action axis and eyeline across cuts. Use foreground/middle/background separation without blocking the important action. Inspect occlusion at start, middle and end; fix placement before considering any view-dependent culling.

Use cut or eased, motivated moves rather than copying the example's mandatory perpetual creep, rolls or impact shakes. Prefer a clear hold when appropriate. Derive all transforms from composition seconds. Convert the source's 30 FPS frame constants to seconds before using our 24 FPS timeline; changing FPS without conversion changes performance timing.

## Local rendering route

Read the installed threejs-fundamentals, threejs-animation, threejs-materials and hyperframes guides as needed. Adapt the camera/staging ideas to the existing seekable HyperFrames/Three.js renderer. React/Remotion/@remotion/three examples are not drop-in scripts for this workstation and do not authorize their installation. Make a small representative scene and inspect it before committing a longer render.

Start at 960x540 preview with one worker and one rendering job. Keep shadows, texture sizes, draw calls and post-processing modest on the Maxwell GPU. Begin with a simple material/light/contact-shadow setup; add the source's multiple ink, blur and bloom passes only after validation. Check transparent-card sorting and alpha edges against foreground objects; use appropriate alpha testing/blending and verify actual frames rather than assuming a depth setting fits every shot.

## QA and originality

Check ground contact, silhouette, card edges, texture resolution, consistent lighting, plausible occlusion, clipping planes, lens framing, screen direction and readability throughout each move. Inspect full-speed playback and cut-adjacent frames. Use new stories, character designs, worlds and shot plans. The source's visual-study images stay local and are not production assets. Use Sound for new original music/SFX and the installed mixing guide; do not copy the example soundtrack or invoke its audio generators by default.

## Upstream references

- [Motion/camera analysis](reports/motion.md)
- [Depth analysis](reports/depth.md)
- [Lighting analysis](reports/lighting.md)
- [Character analysis](reports/characters.md)
- Camera timeline reference: `../templates/bridge/story.ts`
- Billboard reference: `../templates/bridge/cast.ts`

The installed guide and its sources are validated. Its Remotion example has not been rendered here, and installation does not constitute a completed hybrid production test.
