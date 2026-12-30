---
name: three-d-hands-contacts
description: Check Blender rigs and shot dependencies before rendering, then diagnose floating or sliding feet, broken grips, prop transfers, surface penetration and contacts hidden by the camera.
license: MIT
---

# Rig, contact and shot checks

**Reopen the shot.** Open a versioned copy with the project’s pinned Blender build. Check linked meshes and textures, active camera and camera markers, rig action assignments, action slots or NLA strips in use, and constraint targets. Seek to the approach, hold and release in a fresh session. A control curve can exist while the evaluated character stands still.

**Trace both sides.** Locate the contacting point on the evaluated hand, foot or other extremity and independently locate its intended anchor on the prop or floor. For a moving prop, transform the anchor with its surface on each frame. For an intended drag, specify the expected travel. Use the same coordinate space and units. Choose tolerances from the character’s scale, the material and the framing. Measure consecutive frames across the transfer, including entry and exit. During a handoff, check when each hand gains or loses the load. A foot planted on a moving platform should follow the platform.

**Review the camera.** Inspect a crop of the touch and the whole frame. Distance alone can miss an inverted palm, a hidden thumb, a passing prop or fingers inside a solid. Play through the release for jumps in parent space and for a sliding foot under a moving pelvis. Fix the affected keys, constraint influence, anchor or weight transfer, then recheck the same interval after reopening the shot.

**Use the local audit when a numeric track is available.** The [input contract](references/contact-audit.md) describes one sampled contact in metres and the exit codes. Run [audit_contacts.py](scripts/audit_contacts.py) with the existing standalone Python, passing the track path and optionally a new report path. The script reports offending frames. Use the bundled [neutral exercise](scripts/blender_contact_exercise.py) only in a fresh background Blender process with factory startup, two threads and an unused output directory. It builds its own disposable scene. For an episode, use its existing evaluated data and camera review.

Record the scene version, frame range, coordinate convention, tolerances, gaps and camera findings. [Upstream hands and contacts guide](https://github.com/remi-kailli/blender-procedural-animation-skill/blob/66dc2e977c1fe51909d8094ee3bf30cf3f02d93e/skills/three-d-hands-contacts/SKILL.md).
