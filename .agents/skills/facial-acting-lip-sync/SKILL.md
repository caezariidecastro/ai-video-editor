---
name: facial-acting-lip-sync
description: Animate a Blender character’s expressions and speech mouth shapes to a selected recording, using hand-keyed or Rhubarb cues and close-up review for English, Filipino and Taglish.
---

# Facial acting and dialogue lip sync

Start with the selected dry WAV for the speaker, its position and trims in the edit, the scene timebase, and the face rig version. Inspect the actual close-up or shot camera. Map a neutral mouth, lip seal, open jaw and rounded shape to the character’s supported shape keys or bones. Add teeth/lip or tongue shapes only where the design supports them. Check that a smile, blink or raised brow can coexist with a lip seal. Keep expression controls and mouth cues separately editable.

**Choose the cue source.** Hand-key the dominant mouth shapes from the actual audio and its waveform. If a reviewed Rhubarb executable is available, generate its timed mouth-shape JSON from that same take. Use PocketSphinx with the dialogue text for English, or try the phonetic recognizer for Filipino or Taglish. Map its letters to this rig before creating keys. For example, A can drive the sealed mouth for m/b/p, F a puckered vowel, and X the relaxed rest when extended shapes include X. Listen and correct locally. Speech energy can guide jaw intensity, while consonant closures and anticipations need separate cues.

**Place the shapes.** Convert a cue’s source seconds to the edit timebase. For a normal-speed strip, use the frame where the audible clip starts plus (cue time minus source trim in seconds) multiplied by effective fps. Read effective fps as scene fps divided by fps base. For example, a cue at source 0.75 s in a clip trimmed by 0.25 s and starting at frame 101 lands at frame 113 at 24 fps. Use the strip’s time mapping for retimed audio. Retain fractional timing until assigning discrete keys. If several cues share a frame, choose the most legible transition in context. Preserve short closures where audible, ramp between shapes to suit the character, release into rest in silence, and confine each take to its own speaker and shot interval.

**Verify the acting.** Scrub a close-up across a visible m, b or p, an open or rounded vowel, and a pause. Play the shot at speed with the selected WAV. Inspect whether eyes and brows express what the character means, whether the listener stays quiet and whether the lips move in the final edit at the same moments as in the preview. Derive captions from dialogue audio independently of mouth cues. Record the take ID, frame range, rig map and manual corrections. Record listening as pending when it could not be performed.

[Rhubarb recognizers and mouth shapes](https://github.com/DanielSWolf/rhubarb-lip-sync/tree/v1.14.0) · [Blender facial acting demonstration](https://www.youtube.com/watch?v=NEZVF93fKsM).
