# Zero Hour Agent Instructions

These instructions apply throughout this repository. Explicit user instructions take precedence.

## Start of Every Task

- Confirm the repository root, current branch, and `git status --short --branch` before edits. Work on `Dev` by default under the workflow below; protect unrelated work when switching.
- Read `docs/Technical/Development-Handoff.md`, then the design documents relevant to the task. Distinguish implemented behaviour from proposed design.
- Preserve existing changes from other chats and the user. Never reset, discard, or stage unrelated work.
- If another chat is editing the same files, coordinate scope with the user before overlapping edits. Do not assume a clean working tree or exclusive ownership.

## Project Direction

- Zero Hour is a separate Arma 3 framework set in 2080–2100: grounded combined arms with selective experimental technology.
- IaW is a reference and transfer source, not a runtime dependency. Its branch, version, publishing rules, and gameplay assumptions do not automatically apply here.
- Keep system behaviour in `docs/Systems/`, overarching flow in `docs/Gameplay/`, and implementation details in `docs/Technical/`. Keep the GDD concise and linked.
- A request to plan does not authorise implementation. A request to implement a system does not authorise importing unrelated systems.

## Reuse Existing Working Systems

- Reuse existing working systems by default. When a feature changes only its source, permissions, recipients, listening conditions, range or activation rules, change those conditions through the existing implementation instead of building a separate system.
- Before implementing a related feature, trace the working path end to end, including its callers, timing, lifecycle, multiplayer authority and validation. Identify exactly which conditions need to differ and preserve the proven behavior everywhere else.
- Reuse the actual implementation through parameters, callbacks or shared interfaces. Copying its code into a new loop, sender, worker or pipeline is duplication, not reuse. Keep shared behavior under one owner so fixes apply to every caller.
- Introduce a separate implementation only when a concrete requirement cannot reasonably use the existing system. Explain that requirement and why extending the existing path is insufficient to the user before building the alternative. Convenience or a new feature name is not sufficient justification.
- Verify the existing behavior and the new conditions together, including simultaneous use where applicable. When a variant fails while the original works, compare their paths first and investigate the differences before changing unrelated working systems. Keep local test results distinct from dedicated-server and multiplayer validation.

## Transferring Systems

- Inspect the source checkout, branch, revision, local modifications, dependencies, and callers before copying code. Treat the source checkout as read-only unless explicitly told otherwise.
- Transfer one bounded system at a time. Record the source revision, adapted files, exclusions, dependencies, and validation in the handoff document.
- Use `ZH` identifiers and `\z\ZH\addons\<component>` paths, preserving case. Use `ZH_fnc_` for project functions and `ZH_` for project variables/config classes.
- Remove or redesign IaW-specific faction data, currency, progression assumptions, classnames, endpoints, credentials, extensions, and external-service identifiers. Never repoint Zero Hour at IaW's live data as a shortcut.
- Check provenance and usage permissions before adapting third-party material. Do not enable overlapping AI controllers without assigning behaviour ownership.

## Addon Conventions

- `addons/main` owns shared metadata, version definitions, macros, and all category declarations.
- ALL project macro definitions MUST live in `addons/main/script_macros.hpp`. No `#define` directives in other files, including component/version headers or system-specific headers. Use parameterised macros for addon-specific values instead of local component defines.
- When an applicable macro exists, it MUST be used instead of repeating its expansion or adding a duplicate. Search the shared macro file before introducing a definition and organise it with clear comments.
- ALL category declarations MUST live in `addons/main/categories.hpp`: module, vehicle, unit, editor category/subcategory, and other categories as needed. Preserve the appropriate config class namespaces in that file; consumers reference category classnames rather than redeclaring them. Do not create separate module-category files.
- Every system's implementation MUST stay in its designated `addons/<system>/` folder. Use explicit interfaces and dependencies across systems, not implementation files scattered through other addons. The shared macros/categories above are centrally owned by `main`.
- Before creating any new folder, state its purpose and intended contents to the user. Record new addon ownership in the handoff. Do not create miscellaneous catch-all folders for system code.
- Each addon needs an explicit PBO prefix, component header, and `CfgPatches` entry. Downstream Zero Hour addons declare `ZH_main` as a dependency when using the foundation.
- Declare actual dependencies; do not add CBA, ACE, AI mods, or DLLs speculatively.
- Keep multiplayer authority and locality explicit. State-changing operations, rewards, and persistence must tolerate repeated requests and reconnects without duplication.
- Never store secrets or production player data in tracked files or test fixtures.

## Removing and Replacing Systems

- When a feature or implementation is removed or replaced, remove its obsolete files, unused code, registrations, dependencies and references as part of that change. Do not leave abandoned implementations, disabled copies or unused fallback files in the active source or packaged mod.
- Use names and classnames that describe the active replacement. Do not retain legacy modules, compatibility aliases or obsolete addon names merely to avoid updating missions. Remove them when the replacement is ready; keep a legacy compatibility path only when the user explicitly requests it. Identify affected mission references before removal and document any required mission update.
- Before deleting a file, check its callers and shared responsibilities. Remove only the obsolete portions when a file still supports an active system. Preserve unrelated user work, read-only references, historical documentation and already-applied database migrations.
- Complete and validate the replacement before removing code still needed by the current runtime. For website-managed starter kits, remove the old hard-coded kit definitions and their unused files once published-kit delivery and the validated cache path replace them. Do not retain hard-coded kits as an undocumented fallback.
- Check build inputs and package contents for stale artifacts, and record removals and remaining migration work in the handoff.

## Player Controls and Settings

- Every player-facing keybind MUST be exposed as a changeable addon control. Do not ship gameplay actions that rely only on a hard-coded key. Give each action a clear Zero Hour label, a sensible default binding, and document where players can rebind it.
- Keep Zero Hour keybinds organised under the shared **Zero Hour** addon-control category unless a system-specific subgroup is materially clearer. New input systems must remain compatible with the project's eventual consolidated keybind menu.
- Settings that belong to a placed Eden/Zeus module remain module attributes unless the user directs otherwise. Do not duplicate module-owned mission configuration as client settings by default.
- Runtime settings that should be changeable but do not belong to a module MUST use CBA Settings and appear in **Configure Addons** under a clearly named Zero Hour system category. Define whether each setting is client-local, mission-wide, server-enforced, or restart-required.
- Do not add CBA settings to a system speculatively. Identify the settings boundary and wait until the user explicitly authorises CBA options for that system; once authorised, declare the real CBA dependency and provide the Configure Addons category as part of the same implementation.

## RPT Debug Logging

- Gate all Fieldlink-authored RPT logging behind a CBA addon option named **Enable RPT Debug** in **Configure Addons**. This option MUST default to **off**.
- When implementing or extending a system, include useful RPT diagnostics for its initialization, important state changes, and failures. These diagnostics MUST respect the same debug option; do not leave unconditional debug logging in the system.
- This requirement explicitly authorizes the RPT debug addon option. It applies to logging controlled by Fieldlink, not engine-generated script errors or output from other mods.

## Version and Validation

- The development version is defined only in `addons/main/script_macros.hpp`; `.hemtt/project.toml` reads it there. `script_version.hpp` is a compatibility include with no definitions. The initial foundation was `0.1.0.1`.
- Increment BUILD once per completed code change set, not for documentation-only edits or repeated validation attempts. Coordinate shared version edits across chats. Major/minor/patch changes require user direction.
- Run relevant checks for implementation changes. `hemtt build` from this repository root is the default packaging validation; inspect its exit code, logs, and artifacts.
- Do not treat build success as Arma runtime validation. Record pending editor/dedicated-server tests explicitly using the QA plan.
- Documentation-only changes require link and diff checks, not a build.

## Git and Releases

- Work directly on `Dev` for now. Create an independent development branch only when the user asks for one; name it with the issue number only (for example, `35`). Before switching, inspect the base and working tree and use an isolated worktree if needed to protect another chat's uncommitted work. Do not automatically delete shared branches, force-push, or rewrite shared history.
- Branch-management permission does not itself authorise merging, publishing, or committing/pushing unrelated changes. Existing commit/push and release rules below still apply.

- Commit and push only when requested. Review/stage the requested files; earlier push permission is not standing permission for later work.
- Do not run `hemtt release` or `hemtt publish`, deploy, or alter live services without explicit user instruction.
- No Zero Hour release branch or Workshop target is configured by these instructions. Do not import IaW's `Dev`/Workshop publishing configuration.

## GitHub Issues and Project Tracking

- The user authorises creating/managing Zero Hour issues, assignments, and project items as part of ongoing work. Repository: `Badger-190/A3-Zero-Hour`; board: https://github.com/users/Badger-190/projects/2 (A3 Zero Hour Project).
- Before substantial work, search existing issues and reuse the matching issue. Create missing scoped issues with purpose, addon/folder ownership, dependencies, acceptance criteria and validation requirements. Avoid one issue for every small edit.
- Add each issue to project 2. Use Backlog for future scope, Ready for actionable agreed work, In progress when actively working, In review when implementation awaits review/validation, and Done only after acceptance and closure as completed. A successful build does not satisfy required runtime checks.
- Assign only user-approved GitHub owners who are assignable in the repository. Do not invent responsibilities, invite collaborators, change repository permissions, or replace another assignee without user direction. The user approved `Badger-190` as the initial owner. Assign initial work to that account; confirm responsibilities before assigning additional people.
- During work, update the issue with material scope changes, blockers, branch/PR links and validation evidence. Finish each task with current status and remaining checks. Do not spam unchanged progress comments.
- `tools/github/Update-WorkItem.ps1 -Issue <number> -Status '<status>' [-Assignee <approved-login>]` adds an issue to the board and sets status. It requires authenticated `gh` repository/project access and does not close issues or create commits.
- This is agent-driven tracking on each work session, not an unattended scheduler. Do not claim background automation is configured. Any future GitHub Actions workflow must use appropriately scoped stored credentials, never committed tokens.
- Link PRs to issues when PR creation is requested/authorised. Use closing keywords only when the PR fulfils the issue's acceptance criteria; otherwise use a reference and retain the outstanding validation work.

## Change Notes

- Maintain two tracked files in `docs/Changelog/`: `Full-Change-History.md` and `Discord-Update.md`.
- Full history records all completed changes by date and descriptive update name, with version where applicable. Include Added, Changed, Removed, validation, and outstanding limitations as relevant. Preserve older entries; never clear or replace the full history.
- Discord notes are a concise summary of the current update. The ENTIRE file/message MUST NOT EXCEED 4,000 characters, including headings, whitespace, formatting and links. Count the final saved text before delivery; any extra Discord text must fit within the same limit.
- Keep full details in the full-history file and link to its GitHub location from the Discord summary. Do not claim new details are published until pushed. Shorten the summary rather than truncating the history or exceeding the limit.
- Update both files for completed code/design changes. Revisions to the same unfinished change set can update its current entry; preserve completed historical entries. Clearly distinguish planned features, implemented code, build verification and in-game validation.
- Preparing notes never authorises sending Discord messages, committing, pushing, or publishing.

## End-of-Task Handoff

- Update `docs/Technical/Development-Handoff.md` for meaningful code changes: implemented scope, validation evidence, pending runtime checks, open choices, and relevant source provenance.
- Keep it concise and current. Record facts, not speculative completion claims; never include secrets or full logs.
- Report changed behaviour, checks run, limitations, and whether anything was committed/pushed.
