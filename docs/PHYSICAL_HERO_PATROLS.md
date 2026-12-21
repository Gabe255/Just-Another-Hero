# Physical HeroLink patrols — first pass

Daybreak, Echo and Overkill have physical Node3D/NPC actors, bounded Westbrook routes, overhead identity labels, and independent movement before and after the tutorial. Optional character meshes use Claude's existing res://assets/supporting/<Name>.glb convention with existing NPC rig checks and civilian fallback. No GLBs copied or modified. Daybreak's aerial pose is placeholder.

HeroLink dispatch now estimates actual route travel time. Assistance only applies upon reaching the destination, remains limited to one credited assist per incident, and does not complete player objectives. Partners stay nearby until the incident closes, then return to patrol. Stale dispatches are canceled. Actors hide while indoors; outdoor patrols pause while hidden. Nearby residents can greet each partner once per resident memory; assistance counts and greetings use existing saved dictionaries, not a new save schema.

Limitations: authored Westbrook corridors only; no navmesh, traffic avoidance, full independent resolutions, cross-district schedules, or final flight animation. Actor positions reset on new world instantiation. The roster models remain on Claude's separate branch until integration. Tests added to verify.gd for movement, actual arrival, assistance ledger and return to patrol. Runtime validation still required.
