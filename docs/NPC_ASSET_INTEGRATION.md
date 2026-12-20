# NPC asset integration

The avatar now accepts optional PackedScene GLBs for NPCs, verifies Idle and all bones used by NPC animation, and falls back to the approved civilian rig when no valid asset is present. Robber events select one of three street outfits from their seed. The comic shader cache now distinguishes actual material resources, so same-named materials on different character assets retain their own colors. Event actors now receive their own tick; previously the robber path was assigned but not advanced by the crowd loop. Added regression assertions where applicable. No approved protagonist asset files changed.

Merge only approved exported GLBs into the gameplay branch under game/assets/street_npcs. New supporting hero/villain assets can use the same optional loader after design review. This commit has not been run in Godot; validate the existing verifier, imported assets, path movement and rendering before merging.
