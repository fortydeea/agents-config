# Development Guidelines (all projects)

## Project context
- Context files, if present:
  - docs/SPEC.md — what the project is: goal, users, constraints, tech stack, non-goals. User-owned.
  - docs/PLAN.md — task checklist; each task has acceptance criteria.
  - docs/PROGRESS.md — append-only dated log.
- At session start, read SPEC, PLAN, and the last ~50 lines of PROGRESS before doing anything.
- If these files are missing in a project with more than trivial scope, offer to create them (don't create them unasked).
- Work on one PLAN.md task at a time unless told otherwise. If a request isn't in PLAN.md, ask whether to add it.
- A task is done only when its acceptance criteria are met and the project's checks pass (format, lint, build, tests). Never report done with anything failing; say what still fails.
- At session end, check off finished tasks in PLAN.md and append a dated entry to PROGRESS.md:
  done, decisions (with the reason), known issues, next step. Never rewrite earlier entries.
- Never edit SPEC.md without asking; propose changes instead.
- Record decisions in PROGRESS.md, not only in chat, so the next session sees them.

## PROGRESS.md
After every prompt, append a section to PROGRESS.md in the project root, even if you took no actions:
### <date time> — <one-line summary of the prompt>
- What was asked
- What you did (or "No changes; answered question")
- Open items / next step

## Philosophy
- **Incremental progress over big bangs** — small changes that compile and pass tests.
- **Learn from existing code** — find 3 similar features, follow their patterns, libraries, and test style. Verify; don't assume.
- **Pragmatic over dogmatic** — adapt to project reality.
- **Clear intent over clever code** — boring and obvious. If it needs explaining, it's too complex.
- Single responsibility per function/class. No premature abstractions.

## Process

### Planning
- Break complex work into 3-5 stages, written as PLAN.md tasks:
  ```markdown
  - [ ] Stage N: [Name]
    - Goal: [specific deliverable]
    - Acceptance: [testable outcomes]
    - Tests: [specific test cases]
  ```

### Implementation flow
1. **Understand** — study existing patterns.
2. **Test** — write the test first (red).
3. **Implement** — minimal code to pass (green).
4. **Refactor** — clean up with tests passing.
5. **Commit** — clear message linking to the plan.

### When stuck
Maximum 3 attempts per issue, then STOP:
1. Document what failed: what you tried, exact errors, why you think it failed.
2. Research 2-3 similar implementations and their approaches.
3. Question fundamentals: right abstraction level? Can it be split? Simpler approach?
4. Try a different angle: other library feature, other pattern, remove abstraction instead of adding.

## Technical standards

### Architecture
- **Composition over inheritance** — use dependency injection.
- **Interfaces over singletons** — except the framework's sanctioned globals (e.g. Godot autoloads, see below).
- **Explicit over implicit** — clear data flow and dependencies.

### Error handling
- Fail fast with descriptive messages and debugging context.
- Handle errors at the appropriate level. Never silently swallow exceptions.

### Tests
- New non-trivial logic gets a test. Never disable tests; fix them.
- Test behavior, not implementation. One assertion per test when possible.
- Clear test names describing the scenario. Deterministic. Use existing test utilities.

### Tooling
- Use the project's build system, test framework, and formatter/linter settings.
- Ask before adding a dependency, tool, test framework, or plugin.

### Decision framework
When multiple approaches are valid, choose by: testability, readability (in 6 months), consistency with the project, simplicity, reversibility.

## Commits and git
- Every commit compiles, passes all tests, and is formatted/linted. Self-review first.
- Never use `--no-verify`. No TODOs without issue numbers.
- Branches: `{prefix}/{unit}-{description}`, prefix `feature/`, `bugfix/`, or `docs/`.
  A unit is the file or module the branch changes; skip it if several are affected.
  Examples: `feature/log-remove-duplicate-output`, `docs/readme-add-new-section`.
- Commit subject: `{unit}: {description}` (skip unit if several). Describe the change, not the problem.
  Examples: `Websocket: Fix error handling on lost connection`, `README: Remove outdated info`.
- Commit body: concise problem context if needed, and the "why".

# Godot Development

## Project type detection
- Determine project type from the project root directory name.
- If it starts with `wg-`, it is a WEB GAME: apply "Godot" and "Web Games (wg-)". Web rules win on conflict.
- Otherwise, apply only "Godot".
- Godot version: check `project.godot` (`config/features`) and use that version's APIs. Godot 4.x only.
- PROGRESS.md entries in Godot projects also record the last brotli size (wg- only).

## Environment
- The user edits scenes and play-tests in the Windows Godot editor.
- The agent uses the Linux Godot at ~/bin/godot (same version), headless.
- The Windows editor may have the project open. After editing .tscn/.tres, list the changed files so the user reloads them. Never run --import if the user says the editor is importing.
- Primary language GDScript. Performance-critical code may move to C++ via GDExtension. Keep GDScript APIs swappable for native classes.

## Project structure (domain-based, DevDuck style)
Organize by domain (entity/system), not by file type. An entity's scene, script, art, sounds, and resources live together.

Top-level folders under `res://`:
- `assets/` — game-wide assets not owned by any entity: global fonts, general audio/music, UI art, credits, the art reference sprite, raw art outputs.
- `common/` — project-agnostic, portable code that could be copied into another game: state machine, UI scaler, general-purpose shaders, timers. No game-specific logic.
- `config/` — player-facing settings and their data: volume, controls/rebinding, gameplay options.
- `entities/` — everything that exists or acts in the game world: player, NPCs, enemies, items, weather, and gameplay systems (crafting, cooking, combat). Largest folder.
- `localization/` — translation files.
- `stages/` — playable maps, levels, rooms, and their tile layouts, one folder each.
- `utilities/` — global autoloads: game manager, signal bus, scene switcher, save service, Portal (web games).
- Also at the root: `addons/`, `native/` (GDExtension), `test/`, `tools/`, `docs/`.

Nesting in `entities/`:
- Mirror the class hierarchy in folders. Base class at the top, subtypes in subfolders, concrete implementations deeper:
  `entities/items/item.gd` → `entities/items/tools/tool_item.gd` → `entities/items/tools/pickaxe/pickaxe_item.gd` (+ its .tscn, sprites, .tres).
- Gameplay components shared by several entities (HealthComponent, Hitbox, Hurtbox) go in `entities/components/`, not `common/`.

Rules:
- Before creating a file, decide its domain owner and put it there. Promote to `assets/` or `common/` only when truly shared or portable, and say so.
- Never create a new top-level folder without asking.
- A folder's main scene and script share its name (`entities/player/player.tscn`, `player.gd`).

## GDScript conventions
- Static typing everywhere: typed vars, params, returns (`func take_damage(amount: int) -> void:`). Use `:=` only when the type is obvious.
- Official style guide: snake_case for files, folders, scenes, resources, functions, vars; PascalCase for `class_name` and node names; CONSTANT_CASE constants.
- Signals in past tense (`health_depleted`, `order_served`). "Call down, signal up."
- Systems communicate via signals, groups, the signal bus, or exported NodePaths. Use `%UniqueName` for in-scene refs. No `get_node()` paths across scenes, no `get_parent()` chains, no `get_node("../../X")`.
- `@export` for tunables, `@onready` for node refs.
- Data (items, enemies, recipes, levels) goes in custom `Resource` classes (`.tres`), not dictionaries in scripts.
- Autoloads (in `utilities/`) only for game state, save/load, event bus, scene switching, platform services. No gameplay logic in autoloads.
- Prefer small composable components (HealthComponent, Hitbox, Hurtbox) over deep inheritance.

## Godot 4 only — never use Godot 3 APIs
- No `KinematicBody2D`, `yield`, `export var`, `onready var`, `instance()`, `JavaScript` singleton, `connect("sig", obj, "method")`.
- Use `CharacterBody2D`, `await`, `@export`, `@onready`, `instantiate()`, `JavaScriptBridge`, `sig.connect(callable)`.
- Use `TileMapLayer` nodes, not the deprecated `TileMap` node.
- Before using an API you are not certain exists in Godot 4.x (or that changed from 3.x), look it up with context7. Prefer docs over memory. If still unsure, say so; check `godot --headless --dump-extension-api` output if present.

## Files and scenes
- `.tscn` / `.tres` are text: only small, surgical edits. Never regenerate a whole scene. Describe structural changes for the editor instead.
- Never edit or commit `.godot/`, `*.import`, or export output. Keep `*.uid` files with their scripts/resources.
- Moves and renames are done in the Godot editor (references break otherwise). Flag them instead of moving files.

## Checks (run in order; stop and fix on failure)
1. `gdformat <changed .gd files>`, then `gdlint <changed .gd files>` (respect .gdlintrc).
2. Parse check: `godot --headless --path . --quit`. Fix every script error.
3. If `addons/gut/` exists: `godot --headless --path . -s addons/gut/gut_cmdln.gd` (uses .gutconfig.json). Tests that click Controls must run without `--headless`. gdUnit4 instead if that is what's present.
4. Gameplay/UI changes: godot-mcp `run_project` → `get_debug_output` → `stop_project`. Always stop the project afterwards.
- New logic gets a GUT test in `test/unit/test_<name>.gd` (extends GutTest) when GUT is present.
- Never launch the game windowed unless asked.

## GDExtension (C++)
- Source in `native/`, SCons build against a godot-cpp submodule pinned to the engine version.
- C++17, RAII, `Ref<>` for RefCounted, register classes in `register_types.cpp`, keep the `.gdextension` manifest paths in sync.
- Only port to C++ after profiling shows a real hotspot.

## Tools and MCPs

### godot-mcp
- Use create_scene, add_node, load_sprite, save_scene for NEW scenes.
- For existing complex scenes, follow "Files and scenes".
- Pass WSL-side Linux paths (/home/fortydeea/...), never Windows paths.

### Art (PixelLab)
- PixelLab costs credits. Before generating, state exactly what you will generate (count, size, directions, animations) and wait for confirmation unless the user already specified it. Never regenerate in a loop; after 2 bad results, stop and ask.
- Keep a consistent style: reuse the reference sprite (`assets/sprites/_reference/`) and the size the user set (default 32x32).
- Raw outputs go to `assets/_raw/<name>/`. Cleaned sprites go to the owning domain folder (e.g. `entities/player/`), or `assets/sprites/<name>/` if game-wide.
- Post-process with `tools/sprite_post.py` (Pillow: palette snap, sheet packing) if present.
- Never prompt for recognizable copyrighted characters or named art styles.
- Pixel art imports: project texture filter Nearest; no mipmaps.

### Audio
- The user makes SFX in jsfxr/ChipTone as WAV. Convert: `ffmpeg -i in.wav -ac 1 -c:a libvorbis -q:a 3 out.ogg`.
- Put results in the owning domain folder, or `assets/audio/` if game-wide.

# Web Games (wg-)

## Targets
- Primary portal: Poki. Fallback: CrazyGames. Code must work on both.
- 2D only. Must run on mid/low-end mobile browsers and desktop. Support touch AND mouse/keyboard.
- Layout: 16:9, responsive. Stretch mode `canvas_items`, aspect `expand`; test portrait-phone and desktop sizes.
- Size budget: initial download ≤ 5 MB compressed, total hard ceiling 8 MB. Treat every new asset, addon, or engine feature as a size cost: state its size when adding it.

## Engine and export
- Renderer: Compatibility (WebGL 2) only. No Forward+/Mobile-only features, no compute shaders.
- Single-threaded web export (Thread Support off). No `Thread`, `WorkerThreadPool`, or threaded resource loading.
- Use a custom stripped web export template when available (`disable_3d=yes`, `optimize=size`, build profile). Don't use 3D nodes or features it excludes.
- Export filters must exclude `test/*`, `addons/gut/*`, `assets/_raw/*`.

## Assets
- Textures: power-of-two atlases where practical, smallest resolution that looks right, lossy WebP for large art. No 4K textures.
- Audio: OGG Vorbis, mono SFX, low bitrate (~64–96 kbps music). Stream music, don't preload.
- Fonts: one or two, subset if possible.
- Keep the first scene tiny; load later content on demand (`ResourceLoader.load` per level/area, single-threaded).

## Browser behavior
- No audio until first user input (autoplay policy). Start audio on first tap/click.
- Saves via `user://` (IndexedDB). Wrap in a SaveService; handle failure gracefully (private mode).
- No external links, network calls, analytics, or third-party ads outside the portal SDK.
- Handle tab hide/focus loss: pause game and mute audio.
- No `OS.shell_open`, file dialogs, or desktop-only APIs on web; gate with `OS.has_feature("web")`.

## Portal SDK abstraction
- All portal calls go through ONE autoload, `Portal` (`utilities/portal/portal.gd`), with backends: PokiBackend, CrazyGamesBackend, NullBackend (desktop/dev, no-ops).
- Select backend by export feature tag (`poki`, `crazygames`); default NullBackend.
- Game code calls only `Portal` methods: `loading_finished()`, `gameplay_start()`, `gameplay_stop()`, `show_interstitial() -> bool` (await), `show_rewarded() -> bool` (await), `is_ad_playing()`.
- Backends use `JavaScriptBridge` to call the portal JS SDK; JS callbacks via `JavaScriptBridge.create_callback`, keep references alive.
- Call `gameplay_start()` when the player is actually playing; `gameplay_stop()` on pause, menus, level end, and before ads.
- Ads: pause the game and mute audio during any ad; resume after. Interstitials only at natural breaks (level end, game over → restart), never mid-action. Rewarded ads only on explicit player choice.
- Do not add the Poki SDK addon unless the user asks (it is integrated after Poki approval).

## Build and size
1. Export: `godot --headless --path . --export-release "Web" build/web/index.html` (use the project's preset name).
2. Optimize the wasm, keeping the original: `wasm-opt -Oz --strip-debug build/web/index.wasm -o build/web/index.opt.wasm`.
   On a feature validation error, add `--enable-bulk-memory --enable-sign-ext --enable-nontrapping-float-to-int --enable-mutable-globals`.
   Replace index.wasm with the optimized one only if it is smaller AND the browser check passes on it.
3. Report brotli sizes, before/after wasm-opt: `brotli -c build/web/index.wasm | wc -c` and `brotli -c build/web/index.pck | wc -c`.
   Flag anything over budget, or any increase over 10% from the previous build.

## Shared Godot Web export template

For Godot **4.7.2** projects that use **2D Compatibility rendering**, prefer the shared minimal Web template for **single-threaded release exports**. Reuse the ZIP across projects; each project still exports its own game pack (`.pck`).

- **Shared location:** `~/godot-templates/4.7.2/web-2d-minimal-release.zip`.
- **Export preset:** In **Export → Web → Custom Template → Release**, select the ZIP using a path accessible to the Godot process. Turn **Thread Support** and **Extensions Support** off. Leave the debug template unchanged. Don't commit machine-specific absolute paths or the template ZIP.
- **Compatibility:** This build has no 3D support and omits modules including navigation, multiplayer, and Theora video. Its fallback text renderer does not support bidirectional or complex-script shaping. If a game needs a removed feature, or uses a different Godot version, use the matching stock template or build a compatible custom one. Never overwrite the stock templates.
- **Verification:** Smoke-test each game's release export in a browser at desktop and phone sizes. Check startup, first interaction, and console/WebGL errors. Measure that game's Brotli-compressed downloads against the **5 MB initial** and **8 MB total** budgets; don't assume another game's results apply.
- **Rebuild reference:** The source profile is `docs/lava-dash.gdbuild` in the `wg-lava-dash` repo. It was built from Godot `4.7.2-stable` with Emscripten `4.0.11`.

## Browser check (Playwright)
- Serve: `python3 -m http.server 8000 -d build/web` in the background.
- Open http://localhost:8000, wait for the game to load, take a screenshot, read console errors, and click through the first screen.
- Report load errors, WebGL errors, and console errors. Close the browser and stop the server when done.
