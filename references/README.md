# JUST ANOTHER HERO — Visual Reference Library

Read before modeling, rendering, animation, environment construction or UI implementation. This guide supplements [Project Vision](../docs/PROJECT_VISION.md). External references are inspiration only, never bundled production assets. Original approved concept images must be uploaded separately; do not treat absent files as available.

## 1. Art direction
- [Hi-Fi RUSH](https://store.steampowered.com/app/1817230/HiFi_RUSH/): expressive stylized 3D characters, controlled outlines, simplified light bands, cartoon environments.
- [Spider-Man: Across the Spider-Verse](https://www.sonypictures.com/movies/spidermanacrossthespiderverse): halftones, graphic composition, comic typography, colored shadows, speed trails and impact frames. Not a character or costume reference.
- [Sunset Overdrive](https://store.steampowered.com/app/847370/Sunset_Overdrive/): colorful urban architecture and energetic movement.
- [Marvel's Spider-Man Remastered](https://store.steampowered.com/app/1817070/Marvels_SpiderMan_Remastered/): rooftop scale, skyline composition, street-to-air continuity. Do not adopt photorealism.
- [Watch Dogs 2](https://store.steampowered.com/app/447040/Watch_Dogs_2/): crowd diversity, street activity and environmental storytelling.
Overall target: genuinely cartoon-like 3D with detailed inhabited streets, not generic low-poly, photorealism or primitive mannequins.

## 2. Original character references — upload pending
The approved comparison sheet chosen by the director shows both blue hero variants, civilian clothes, mask expressions, wings and customization. Use that exact sheet as primary authority when it is available. Planned files:
- characters/approved-hero-sheet.webp
- characters/visual-overview.png
- characters/armored-front.png
- characters/powered-front.png
- characters/civilian-look.png
These are planned paths, not existing files.

Powered Human: default Black university student, customizable appearance, expressive white-blue mask eyes, exposed textured hair, raised collar, black/electric-blue suit with lightning patterns, loose tapered trousers, stylized sneakers. No cape; no separate chest emblem. Hood optional, not default.
Armored Hero: original black/graphite armor with controlled silver accents and electric-blue channels, angular helmet and V-shaped visor, integrated armored boots, deployable wings, retractable helmet. Avoid excessive silver, spherical helmet, circular reactor, obvious separate primitive shapes or copied Iron Man design.
Civilian: casual layered streetwear, hoodies, jackets, loose trousers, sneakers, backpack and optional accessories. Diverse customizable skin tones and hairstyles. Same protagonist identity across outfits.

## 3. Character modeling benchmark
Existing Claude and Codex model screenshots were not approved as final assets. Claude's version appeared blocky and overly gray; Codex's version captured the blue visor better but had conspicuous faceting and angular primitive surfaces. Screenshots cannot establish topology, weights or performance.
- Model cohesive curved surfaces with intentional bevels, consistent panel gaps, carefully shaped helmet, articulated joints and integrated boots.
- Match the approved drawing's silhouette before detailing. Do not substitute generic mannequin proportions.
- Use compatible skeletons where practical, clean skinning, deformation tests, facial/mask expressions and material separation.
- Render front, rear, side, three-quarter and close-up views with consistent neutral light and camera.
- Inspect silhouette and materials against the approved sheet. Provide .blend, .glb, actual triangle counts, textures, rig and animation checks.
- Provisional image-to-3D workflows may be evaluated only with appropriate rights and verified cost; no paid runtime dependency.

## 4. City and districts
Original NYC-inspired city; working name New Haven City. Large, vertically explorable, dense, walkable, with unique skyline and coherent road/transit networks. Map size not locked.
Visual search briefs (not uploaded images):
- Central: Manhattan street canyons, articulated skyscraper facades, rooftop water towers and busy intersections.
- Westbrook: Brooklyn brownstones, stoops, corner shops, basketball courts, neighborhood parks.
- University: urban campus courtyards, libraries, student apartments, cafés.
- The Strip: illuminated entertainment district, cinemas, arcades, signage and crowds.
- Iron Harbor: cranes, warehouses, loading docks and waterfront silhouettes.
- Evergreen Park: tree-lined paths, lakes, sports areas and skyline beyond.
- Bayview: coastal neighborhoods, beach boardwalk, amusement pier and small businesses.
Additional visual studies: Chinatown-inspired storefronts, bridges, elevated trains, subway entrances, construction and service alleys.
Use real-world architectural reference for layout and detail, but stylize all geometry and create original signs and brands.

## 5. Enterable interiors
Create reference boards for apartment (two bedrooms, lived-in living room and gaming setup), convenience store, clothing/sneaker shop, electronics shop, café, restaurant, barber, arcade, cinema, mall, gym, university classrooms/library, hospital, police station, museum and transit stations.
Each board should show exterior entrance, floor plan, eye-level interior, lighting and prop closeups. Design usable doors and believable navigation; no decorative shops masquerading as interactive locations.

## 6. Streets, props and realistic details
Reference modular roads, sidewalks, crosswalks, traffic signals, bike racks, bus stops, subway stairs, streetlights, utility covers, trash bins, fire escapes, ventilation, air conditioners, cables, water towers, signage, shop displays, window reflections, puddles, litter, posters, stickers and cobwebs.
Create street scenes in daylight, sunset, nighttime and rain. Show pigeons, dogs, deliveries, street cleaning, construction workers and pedestrians with varied outfits. Keep density scalable.

## 7. Vehicles and transportation
Original stylized taxis, sedans, vans, delivery trucks, buses, subway trains, bicycles, police cars, ambulances and fire engines. Reference orthographic views, door/window proportions, lights, wheels and interiors for rideable vehicles. Fictional branding and readable silhouettes.

## 8. Supporting cast
Concept boards pending: Jordan (roommate), Marcus, Maya, Andre, Zoe, Professor Bennett and family members. Different faces, hair, clothing, age-appropriate styling, posture and expressions; avoid recolored protagonist clones.
Existing heroes: Daybreak (solar mentor), Overkill (strength), Echo (sound), Frostbite (ice), Flashpoint (teleportation), Astra (gravity), Gold Standard (celebrity), Rubberband (elasticity). Names provisional. Each needs original silhouette, distinct palette and civilian counterpart where appropriate.

## 9. Villains and everyday adversaries
Concept boards pending:
- The Director: blank white featureless head, black suit, white gloves, tall top hat, theatrical black-and-white ink effects.
- Blackout: supernatural shadow form and dark lighting effects.
- Crashout: expressive shockwave villain.
- Glitch: digital illusion motif.
- Mirage: reflective illusion motif.
- Heavyweight: theatrical wrestling-inspired silhouette.
- Dead Channel: broadcast-themed design.
- Copycat: mutable visual identity.
- Ink henchmen, everyday fictional criminals, rogue powered characters and police/emergency responders.
Keep action non-graphic and comic-styled. No real gang branding. Do not use stereotypes for civilian or adversary designs.

## 10. Movement and animation
Study game animation footage from the reference games above for timing and presentation, not for copying assets. Prepare original pose sheets for walk, sprint, super-speed, jump, hurdle, vault, slide, climb, wall run, ledge grab, swing, hover, flight, glide, flip, roll, landing and adaptive recovery. Show transitions rather than isolated poses. Armored hero wings and helmet need clear open/closed states.
Combat visual boards: readable anticipation, stylized energy effects, shield shapes, aerial movement, comic impact frames and recovery animations. Maintain visibility and player control.

## 11. Rendering and VFX
Reference boards: toon lighting, controlled outlines, halftone patterns, fabric and armor materials, emissive blue energy, wind streaks, swing tethers, shields, stylized impact lettering, rain, wet surfaces, dust and airborne debris.
Build a Godot benchmark street with both heroes, NPCs, shop interior and day/night/rain variants before scaling production. Effects must remain readable and individually adjustable; avoid excessive bloom, motion blur and camera shake.
- [Godot spatial shader documentation](https://docs.godotengine.org/en/stable/tutorials/shaders/shader_reference/spatial_shader.html)
- [Godot 3D asset import](https://docs.godotengine.org/en/stable/tutorials/assets_pipeline/importing_3d_scenes/index.html)
- [Blender glTF exporter](https://docs.blender.org/manual/en/latest/addons/import_export/scene_gltf2.html)

## 12. UI, phone and menus
Original graphic comic style, restrained typography and high contrast. Reference boards pending: title menu, character creation, suit editor, health/energy HUD, minimap, crime alerts, dialogue subtitles, pause/settings, map, photo mode and controller prompts.
Phone screens: Messages, CityWatch (simulated emergency reporting), Maps, Social, News, Music, Camera, Banking, HeroLink. All screens must support controller focus and navigation; HUD elements should be individually adjustable.

## 13. Activities and fictional brands
Reference boards pending for apartment consoles/controllers, arcade cabinets, fictional game menus, basketball courts, bowling, amusement park, electronics packaging, merchandise, furniture, clothing and shoes. Create original brands and artwork.

## 14. Cinematics and comedy
Study comic panel layouts, reaction shots, expressive mask eyes, facial animation, visual timing and restrained speech-like audio. No voice actors. Avoid forced slang and constant comedic interruptions. Serious scenes remain serious.

## 15. Acceptance checklist
- Approved concept is present and inspected before final modeling.
- Original design and third-party rights respected.
- Rendered previews reviewed at multiple angles.
- No blocky primitive mannequin as final character.
- Materials and lighting match visual benchmark.
- Geometry, rigging, export and runtime performance independently verified.
- Asset source and license recorded.
- Placeholders explicitly labeled.
- Do not approve a model solely because it exports successfully.

## 16. Reference library status
This index is committed as text. External links are starting points and have not been independently revalidated in this edit. Original artwork and additional image boards remain to be uploaded. Do not claim image assets exist in the repository until verified.
