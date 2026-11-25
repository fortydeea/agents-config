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
