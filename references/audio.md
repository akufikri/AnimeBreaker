# Voice acting, Foley and sound design

Use [ElevenLabs](https://elevenlabs.io/) for synthetic dialogue and narration and [Freesound](https://freesound.org/) for permitted non-musical effects and ambience. Respect silent briefs, supplied stems and explicit project overrides. Do not add speech just because a character is visible. Never use Freesound to source music. Keep score production separate.

## Spot the scene before animating

Copy assets/audio.json into the project. Replace the draft entries. Use project frames with inclusive starts and exclusive ends. Link each cue to a cut, character or physical event. Reserve room for breaths, reaction holds and sound tails. Store dialogue, Foley, ambience and any authorized music on separate tracks. Use the same timeline and fps as the Three.js render. Keep credentials, temporary URLs and private consent records out of the project and ZIP.

## Cast and direct with ElevenLabs

1. Create a cast entry per character and language. Specify vocal age impression, register, rhythm, accent, diction, pronunciation of names and emotional range. Choose an available authorized voice. Avoid imitation of identifiable people. Use a custom voice only with documented permission and appropriate service rights. Verify distribution rights for the actual plan and voice.
2. If authorized access is available, audition a short neutral line and a contrasting emotional line in [Text to Speech](https://elevenlabs.io/docs/eleven-creative/playground/text-to-speech). Choose for intelligibility and character fit in context. Freeze voice ID, model ID, language, settings supported by that model and an accepted reference take across cuts. Record intentional changes as new versions. Reuse accepted files rather than regenerating them.
3. Separate acting direction from spoken text. Direct objective, listener, breath, emotional turn and pace. For example, a courier recognizes a friend after a scare. Let the first syllable catch, pause, then soften the final word. Use only controls supported by the selected model. Keep nonspoken notes out of the spoken field. Listen for misread names, changing accents, awkward pauses and clipped endings.
4. Use the web interface or the authorized [speech with timing API](https://elevenlabs.io/docs/api-reference/text-to-speech/convert-with-timestamps). For API work read ELEVENLABS_API_KEY from the environment. Keep it server-side. Save the decoded audio and available alignment with the selected take. Character timestamps describe text timing. Derive mouth poses from the actual sounds and review lip closures, vowels, breaths and jaw motion visually.
5. Convert local audio offsets to global frames with cue_start + round(seconds × fps), accounting for any trimmed leading silence. For an overlong take, adjust delivery or revise the timing before locking the edit. Preserve the line's meaning and natural cadence. Check subtitles against the accepted audio.

## Source effects from Freesound

- Search by action, surface, intensity and listener distance, for example "single sneaker step damp grass close dry". Audition results for room tone, clipping, unrelated speech and unwanted music. Use a small set of matching variations for repeated steps. Keep perspective and ambience continuous across cuts.
- Check the [Freesound license guidance](https://freesound.org/help/faq/#licenses) and each sound page. Prefer CC0 for straightforward reuse. For CC BY include the title, creator, source URL, exact license and link, and modifications in credits. Exclude NC material from commercial or uncertain-use projects unless separate permission covers that use. Hold assets with unclear rights. Check service terms separately for API use and raw file redistribution. Keep a credit record even for CC0.
- Use authorized downloads or user-supplied licensed originals. Store the source ID, URL, creator, license version and link, edits and local file per selected sound. Do not invent results. Generate credits from actual selections. Keep unverified previews out of final exports.
- Anchor the audible transient to resolved contact, not the file start. Trigger a grass step once on load, then use a softer rustle on toe release only if audible. A sustained plant must not retrigger each tick. Let thickness, force and distance guide gain and filtering. Keep airborne feet silent unless the shot calls for another sound.

## Mix and verify

Use 48 kHz as a working default unless delivery requires another rate. Keep dialogue intelligible, reduce competing effects under lines and check transitions, noise, clipping, stereo placement and mono compatibility. Measure against the requested loudness specification. Play back the decoded MP4 and check dialogue, subtitles, first and last cues, contact sync and audio tails. Compare final frame count with the locked plan. Preserve stems and deliver cue and credit records with the master.

For Restricted Mode set the master audio lock to the versioned cast and cue plan or intentional silence. Record heard evidence and cue IDs under sound. Add blockers for missing required audio, unauthorized voice changes, unresolved rights or absent required credits. Flag perceptible timing errors for revision. If access is missing, return a voice brief, line list, search terms and pending cues. Label silent or temporary previews. Never claim generation, downloads or listening that did not occur. Do not spend credits or submit private lines without authorization.
