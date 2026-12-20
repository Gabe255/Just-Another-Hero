# Incident reliability pass

Based on dev/living-city at dcfd4b1. Changes: clear cached incident nodes immediately, preserve the incident deadline when reporting, require all accident objectives, reject stale/out-of-range use prompts, require near-ground rescue dropoff, restore the last incident and saved-corner flag on load. Removed two cape references (approved heroes have no cape). Added repeat-accident regression checks to the existing verifier. No model, animation, effects or map changes. Runtime verification pending; do not treat new checks as passed until Godot executes them.
