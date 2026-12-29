# Rabbit Rogue-Like

2D roguelike platformer in **Godot 4.5.1** and **GDScript**. No external dependencies.
Main scene: `scenes/game.tscn` (F5 in the editor).

## Working with the user

- The user is learning Godot through this project. Talk in **Ukrainian**.
- Default role is **mentor**: explain, hint, review, ask leading questions. Show at most
  ~5-line snippets to illustrate an API. Write code or edit files only when the user asks
  for it directly.
- Explain *why*, compare approaches briefly, and say so when unsure about a Godot API.
- Ask check-understanding questions only at the end of a finished stage, not after every step.
- The user prefers to create nodes, resources and scene wiring **in the editor themselves**.
  When code needs new nodes or resources, describe them (tree, types, values) instead of
  writing `.tscn`/`.tres` by hand.

## Verifying changes (headless Godot)

```sh
G=/Applications/Godot.app/Contents/MacOS/Godot
$G --headless --path . --import                       # rebuild class cache after adding a class_name
$G --headless --path . --check-only --script <file>   # parse/type-check one script
$G --headless --path . --quit-after 120               # run the game ~2 s, read errors and FSM prints
```

For behavior checks, write a throwaway `extends SceneTree` script outside the project and run it
with `--script`. If you edit a `.tscn` on disk while the editor is open, tell the user to reload
the scene and not to save the editor's old copy over it.

## Architecture principles

### Gameplay and visuals are separate
- Gameplay never depends on visuals. The visual layer (`Visual` node + `visual_controller.gd`)
  reads gameplay; the reverse is forbidden.
- **Pull** continuous state (velocity, `facing`) every frame. **Push** one-off events
  (state changed, hit, died) through signals.
- Do not flip a `CharacterBody2D` via `scale.x`. Flip `Visual` (visual) and `HitBoxPivot` (gameplay).
- No root motion. Animations never drive gameplay: no hitboxes or timings in animation tracks.
  Call Method tracks are for VFX/SFX only.

### Character = verbs, states = decisions, intent = wishes
- `Character` (base of `Player` and `Mob`) offers **verbs** (`move_horizontal`, `apply_gravity`,
  `face`) and owns components. It never decides transitions.
- **States** (FSM children) make the decisions and return the next `State.Id` (`NONE` = stay).
  The same state scripts serve the player and enemies.
- **`Intent`** holds what the character wants this frame (`direction`, `wants_attack`, jump).
  `PlayerInput` fills it from the keyboard and `MobBrain` from AI. States read only `Intent`,
  never `Input` directly.
- Frame order in `Character._physics_process`: `intent.update()` → `fsm.physics_update()` → `move_and_slide()`.

### FSM
- Hand-written, node-per-state: `FSM` collects `State` children by `id()`.
- `enter(from)` must initialise **every** field the state uses, on every branch. State nodes
  persist between entries.
- Global transitions (hurt, death) come from outside via `fsm.force(id)`. `DEAD` is terminal.
- `FSM.state_changed` is the only way the visual layer learns about states.

### Data lives in Resources
- Tuning values are custom `Resource` types (`MovementProfile`, `JumpProfile`, `AttackData`).
  `.tres` instances are shared by reference, so **treat them as read-only at runtime**.
  Per-instance state (current HP, timers) lives in nodes.
- Gameplay timings are counted in **physics frames** (`Engine.get_physics_frames()`), not seconds
  and not animation length. `FrameConstants.NEVER` is the "no timestamp" sentinel.
- Attacks have `startup / active / recovery` phases. Derive the phase from elapsed frames;
  don't store it in a flag.

### Combat
- **Hitbox** (`Area2D`): "whom am I touching". **Hurtbox** (`Area2D`): "where I can be hit",
  references a `Health`. **Health** (`Node`): HP plus `died`/`health_changed`.
- Damage flow: attacking state → `hurtbox.receive_hit(damage, source)` → `health.take_damage()`
  → then `hit_received` for the owner's reaction. Each target is hit once per attack.
- Non-hit damage (killzone, hazards) goes through `Health` too (`Health.of(body).kill()`), so
  death always follows one path: `Health.died` → `Character` → `fsm.force(DEAD)`.
- I-frames: disable the hurtbox (`set_vulnerable(false)`), not health.

### AnimationTree
- Root is an `AnimationNodeStateMachine` that mirrors the gameplay FSM. The bridge calls
  `travel()`. Transitions use **Advance Mode = Enabled**; only `Start →` may be Auto.
- Locomotion is a `BlendSpace1D` (idle/run) in **Discrete** blend mode. Kept for the planned
  2.5D port, where 3D animations really blend.
- Sprite frame tracks use **Nearest** interpolation (or Discrete update). Keys start at 0.0, and
  the length equals frames × frame time.
- `AnimationPlayer.root_node` is `Visual` (the default `..`), so animations can only touch visuals.

## Collision layers

| # | Name | Used by |
|---|------|---------|
| 1 | `ground` | tilemap |
| 2 | `enemy_body` | mob body |
| 3 | `player_body` | player body |
| 4 | `player_hurtbox` | player hurtbox; mob hitbox mask |
| 5 | `enemy_hurtbox` | mob hurtbox; player hitbox mask |

Hitboxes have no layer, only a mask. Hurtboxes have a layer and an empty mask.
`.tscn` files store bitmasks: layer N = `2^(N-1)`.

## Project layout (by role)

- `scripts/fsm`: FSM core. `scripts/character`: shared base, intent, visual bridge, and `states/`.
- `scripts/combat`: hitbox, hurtbox, health. `scripts/data`: Resource **types**.
- `scripts/player`, `scripts/mob`: what is specific to each. `scripts/world`: level objects.
- `resources/`: Resource **instances** (`.tres`), grouped by owner. Shared ones stay at the root.
- Move or rename files only through the editor's FileSystem dock, so references and `.uid` files follow.

## Conventions and pitfalls

- snake_case for members, PascalCase for classes and nodes, UPPER_CASE for `const`.
  Prefix internal members with `_`. Name signal handlers `_on_<signal>`.
- Typed GDScript everywhere (`-> void`, typed vars and arrays). Tabs for indentation.
- Avoid bool flag arguments; prefer separate verbs. `speed` is a magnitude, `velocity` is signed.
- Name `.tres` files by context or preset (`land_movement`), not by type.
- Renaming an `@export` drops values already saved in scenes. Re-check the inspector afterwards.
- `Character` connects its own signals in code. Don't also connect them in the scene, or Godot
  reports a double connection.
- `@onready` vars of a parent are still `null` in children's `_ready` (children are ready first).
- Never remove nodes or scenes in the middle of physics. Use `queue_free()` and `call_deferred()`
  (for example, `reload_current_scene.call_deferred()`).
- `is_on_floor()` is valid only after `move_and_slide()`. Floor snapping keeps it true with `velocity.y == 0`.

## Controls

| Action | Key |
|---|---|
| Move left / right | A / D |
| Jump | Space |
| Attack | Left click |

## Direction (not done yet)

Procedural visuals (squash & stretch, events like "jumped"/"landed"), wall-slide, and a later
2.5D port (3D graphics, 2D gameplay). LimboAI may be considered later. The FSM stays hand-written for now.
