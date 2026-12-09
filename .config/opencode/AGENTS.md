# General Context

Work-specific context lives in `AGENTS-work.md`, which is loaded only on work machines via `work.json`.

## Programming Languages & Tools

### Primary Languages
- **Rust**: For game development side projects (ECS, macroquad)

### LSP Plugins Enabled
- `rust-analyzer-lsp` - Rust language server

## Side Projects

### ASCII Game Development
- Building a Dwarf Fortress/Rogue-like game in Rust
- Tech stack exploration: ratatui → bracket-lib → macroquad + specs (ECS)
- CP437 glyphs for ASCII graphics
- Requirements:
  - Wayland support (no X11)
  - ECS architecture (specs library)
  - World simulation with terrain (500x500+ grids)
  - Viewport/camera system for large maps
  - Support for terrain modification (digging, construction)
- Current: Using macroquad for rendering, specs for ECS
- Tiles defined in `assets/tiles.yaml`

## Knowledge Vault

My distilled work and research knowledge lives in the Obsidian vault at
`~/code/go/src/github.com/stringy/notes` — a wiki-style vault with topic pages in
`topics/` (indexed by `topics/README.md`) and per-session summary notes in
`sessions/`. Consult it whenever a question about my past work, prior research, or
how a component works comes up, and before starting any research, design, or
investigation work. Read the relevant index, search for terms, and read only the
matching sections — never load whole files or the whole vault. After finishing a
substantive session, offer to run `/distil` to capture durable knowledge into the
vault.

## Workflow Preferences

### Session Management
- Use `/resume` to continue previous conversations
- Use `exit` or `q` to end sessions
- Use `/plan` when working on complex multi-step changes

### When to Use Planning Mode
- For complex refactoring or architectural changes

## Technical Interests

- **Security**: Runtime detection, policy enforcement, eBPF monitoring
- **Systems Programming**: Low-level Linux, BPF, file system monitoring
- **Game Development**: ASCII games, ECS architecture, procedural generation
- **Testing**: Comprehensive test coverage with meaningful test cases

## Common Gotchas to Remember

### Go Development
- Always check for existing test patterns before adding new tests
- Follow the codebase's existing structure for new features
- stdlib `filepath.Match` doesn't support `**` globstar

### Game Development
- Terminal emulators have limitations for complex graphics
- Square tiles in terminals require special handling
- Wayland compatibility is essential

## Questions I Frequently Ask

- "How does [X component] work?" - Want architectural understanding
- "Can you investigate why [error]?" - Debugging assistance
- "Tell me about [technology/concept]" - Learning new things
- "Look at [file] and tell me what's wrong" - Code review help
- "Add test cases for [feature]" - Test coverage improvements
- "Follow the existing patterns in [file]" - Consistency is important

## Language Preferences

- **Conversation**: Use British English when speaking to me (e.g. "behaviour", "colour", "optimise", "analyse")
- **Code and code-adjacent files** (comments, commit messages, documentation, skill files): Use American English, except in repositories under `~/code/go/src/github.com/stringy/` where British English is fine

## Reminder

When helping me:
- **Read files first** before proposing changes
- **Follow existing code patterns** in the file you're modifying
- **Run tests** to verify changes work
- **Deduplicate** rather than add redundant code/tests
- **Investigate thoroughly** when I report errors
- **Keep it simple** - don't over-engineer
- **Why is more important than what** - don't over comment on code

### Code Intelligence

Prefer LSP over Grep/Glob/Read for code navigation:
- `goToDefinition` / `goToImplementation` to jump to source
- `findReferences` to see all usages across the codebase
- `workspaceSymbol` to find where something is defined
- `documentSymbol` to list all symbols in a file
- `hover` for type info without reading the file
- `incomingCalls` / `outgoingCalls` for call hierarchy

Before renaming or changing a function signature, use
`findReferences` to find all call sites first.

Use Grep/Glob only for text/pattern searches (comments,
strings, config values) where LSP doesn't help.

After writing or editing code, check LSP diagnostics before
moving on. Fix any type errors or missing imports immediately.
