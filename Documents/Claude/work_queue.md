# Work queue: AnimateCar3D   (updated 2026-12-10)
Next IDs: Q013 · S001 · W015 · D016 · T002 · B001 · L001 · R001
<!-- Kit v0.9. Read at session start by the startup hook (first ~120 lines), so keep the important parts near the top and the file under ~150 lines. Claude updates the ID ledger in the same edit that assigns an ID. -->

## Now
*What Claude is actively doing; at most two items, each with what "done" looks like.*
- W004 committed on claude/2026-12-10-AnimateCar3D-headers (tests pass); waiting on Sean's merge. Next: W002, demo by demo (D014).

## Priorities
*W- and T-items, highest first, grouped High / Medium / Low / Someday. Open items only, redrawn after each finished item; a finished item moves to "Finished" below, newest first (`- [x] W031 Title (commit, date)`), never dropped. Format: `- [ ] W### Title — done when: … — links: Q/D/B IDs`*
### High
- [ ] W002 Retell each demo in the narrated assertion-evidence style, one design doc per demo (as VDClass) — done when: every menu demo reworked and reviewed by Sean — links: W001, D014 (one demo end to end at a time, with that demo's W005-W012 changes folded in)
### Medium
*W005-W012: Sean's T001 found changes needed in each menu demo (D011, D013); what to change in each is still to be written down with Sean. Each is done inside W002 when its demo is retold (D014).*
- [ ] W005 Menu demo 1, examples (script_demo_AnimateCar3D_examples): Sean's changes — done when: changes listed with Sean, made, reviewed — links: D011, T001
- [ ] W006 Menu demo 2, branching (script_demo_AnimateCar3D_branching): Sean's changes — done when: as W005 — links: D011, T001
- [ ] W007 Menu demo 3, confederate (script_demo_AnimateCar3D_confederate): Sean's changes — done when: as W005 — links: D011, T001
- [ ] W008 Menu demo 4, denseTraffic (script_demo_AnimateCar3D_denseTraffic): Sean's changes — done when: as W005 — links: D011, T001
- [ ] W009 Menu demo 5, liveFolder (script_demo_AnimateCar3D_liveFolder): Sean's changes — done when: as W005 — links: D011, T001
- [ ] W010 Menu demo 6, pedestriansGate (script_demo_AnimateCar3D_pedestriansGate): Sean's changes — done when: as W005 — links: D011, T001
- [ ] W011 Menu demo 7, pathLines (script_demo_AnimateCar3D_pathLines): Sean's changes — done when: as W005 — links: D011, T001
- [ ] W012 Menu demo 8, frameRate (script_demo_AnimateCar3D_frameRate): Sean's changes — done when: as W005 — links: D011, T001
### Low
- [ ] W014 Answer REQ_DebugTools_W049: the installed Utilities\CarMesh3D_2026_12_10_alpha\ holds CarMesh3D's own Claude files (CLAUDE.md, .claude\, Documents\Claude\); never follow them; after CarMesh3D's first release without them, reinstall so the old folder is replaced — done when: the clean release is installed, receipt Done — links: receipt Taken 2026-12-11 01:17
- [ ] W013 Waiting on VDClass: REQ_AnimateCar3D_W013 (the body pitch/roll from accelerations, extracted from fcn_AnimateCar3D_fillPathMotion as a helper for VDClass; Sean 2026-12-11 00:42: "I'd like to get VDClass handling all the vehicle dynamics prediction of effects, including approximations") — done when: receipt Done with the VDClass release; then Sean decides whether AnimateCar3D calls it (VDClass in dependencies.json) — links: helper and test C:\Users\snb10\Desktop\Claude\Project_AnimateCar3D\scratch\repro_W013\ (match with AnimateCar3D: difference 0 in 5 cases) — taken as VDClass W091; built on a VDClass claude/ branch (a43ef26), name and call as proposed, in Functions/BodyMotion/; waits on Sean's VDClass merge and a VDClass release. Callers must pass K x 1 columns (rows now stop with an error); it now needs DebugTools (2026-12-11 01:29)
- [ ] W004 Stale header text in three functions — done when: merged — links: W001, D012 — headers fixed with revision entries, tests pass (2026-12-11 00:36); on claude/2026-12-10-AnimateCar3D-headers
### Someday
- [ ] 

## Waiting on the user
*Only what is still undecided or untested; answered items come off as soon as they are read. A BUG answer closes the test and the fix moves to Next or Bugs.*
### Questions
*Self-contained: files, items, options (recommended first), what each leads to.*
- 

### Tests to run
*T-step ranges and the design file they are in.*
- 

## Blocked
- 

## Bugs (open)
*Full B-items are kept here until closed (skill debugging).*
- 

## Parked / Someday
- 

## Rules learned (to place into the kit)
*`L### (<who>, YYYY-MM-DD HH:MM) "<their words>" → proposed layer: global / skill / project`*
- 

## Finished
- [x] T001 Sean tried the demo menu: changes needed in each demo, now W005-W012 (D011, 2026-12-10)
- [x] W001 Template v1.4 migration with the demo menu (merged as dfa1ae6, 2026-12-10)
- [x] W003 CarMesh3D release for AnimateCar3D: CarMesh3D_2026_12_10_alpha (receipt Done 17:09); contract check 79 of 79 against it (2026-12-10 17:16)
- [x] CLAUDE.md filled in (Purpose, Commands, Layout, Single sources, Conventions, Related repos, Glossary, Gotchas); Never-open section removed. D002 ← Q002, D003 ← Q001, D004 ← Q003 (2026-12-10)
- [x] Project set up from Claude_BrennanStarterKit (core, matlab) (2026-12-10)
