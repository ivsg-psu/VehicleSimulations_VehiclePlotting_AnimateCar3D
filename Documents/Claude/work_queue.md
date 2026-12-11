# Work queue: AnimateCar3D   (updated 2026-12-11)
Next IDs: Q018 · S001 · W019 · D022 · T002 · B001 · L001 · R001
<!-- Kit v0.9. Read at session start by the startup hook (first ~120 lines), so keep the important parts near the top and the file under ~150 lines. Claude updates the ID ledger in the same edit that assigns an ID. -->

## Now
*What Claude is actively doing; at most two items, each with what "done" looks like.*
- Unattended night (D021): W016 and W018 committed (1af1b6c) and pushed on claude/2026-12-11-AnimateCar3D-hondaFit, which holds MRG1's commits too; one merge request for the morning (MRG2). W015 is blocked on VDClass (W017).

## Priorities
*W- and T-items, highest first, grouped High / Medium / Low / Someday. Open items only, redrawn after each finished item; a finished item moves to "Finished" below, newest first (`- [x] W031 Title (commit, date)`), never dropped. Format: `- [ ] W### Title — done when: … — links: Q/D/B IDs`*
### High
- [ ] W016 (Sean light) Demos use the 2009 Honda Fit Sport instead of CarMesh3D's 'sample' car and the Prius (all cars; vans and boxes stay; frame-rate test keeps the Prius); README GIFs remade — done when: all demos and tests pass hidden, GIFs under 20 MB committed, merged — links: D018, D019, D020; branch claude/2026-12-11-AnimateCar3D-hondaFit (stacked on MRG1's branch) — committed 1af1b6c, pushed; 3 test scripts and 8 demos pass hidden; 19 GIFs remade, largest 6.1 MB; waiting on Sean's merge (MRG2). Seen in the frames: the branching GIF's first frame (t = 0) shows no vehicle; the car appears later (for W006)
- [ ] W015 (Blocked) fcn_AnimateCar3D_fillPathMotion calls VDClass's fcn_VD_calcBodyPitchRollFromAccel (VDClass_2026_12_11); VDClass in dependencies.json; the contract check gains it — done when: on a new branch after MRG1, all tests and demos pass hidden, merged — links: D017, W013 — blocked on VDClass (W017): its release zips still carry CLAUDE.md, .claude\ and Documents\Claude\, which the installer would put in Utilities\ (the W014 problem). Plan once unblocked: pass SmoothTime = smoothRows*median time step, so the window stays exactly round(0.5/TimeStep); keep `acceleration` for the brake lights
- [ ] W017 (Blocked) VDClass release zips leave out Claude's files (a root .gitattributes with export-ignore, as CarMesh3D and DebugTools) — done when: VDClass's receipt names a release made after it — links: W015, W014 — waiting on VDClass: REQ_AnimateCar3D_W017 (sent 2026-12-11 02:58)
- [ ] W002 (Sean heavy) Retell each demo in the narrated assertion-evidence style, one design doc per demo (as VDClass) — done when: every menu demo reworked and reviewed by Sean — links: W001, D014 (one demo end to end at a time, with that demo's W005-W012 changes folded in)
### Medium
*W005-W012 (all Sean heavy): Sean's T001 found changes needed in each menu demo (D011, D013); what to change in each is still to be written down with Sean. Each is done inside W002 when its demo is retold (D014).*
- [ ] W005 Menu demo 1, examples (script_demo_AnimateCar3D_examples): Sean's changes — done when: changes listed with Sean, made, reviewed — links: D011, T001
- [ ] W006 Menu demo 2, branching (script_demo_AnimateCar3D_branching): Sean's changes — done when: as W005 — links: D011, T001
- [ ] W007 Menu demo 3, confederate (script_demo_AnimateCar3D_confederate): Sean's changes — done when: as W005 — links: D011, T001
- [ ] W008 Menu demo 4, denseTraffic (script_demo_AnimateCar3D_denseTraffic): Sean's changes — done when: as W005 — links: D011, T001
- [ ] W009 Menu demo 5, liveFolder (script_demo_AnimateCar3D_liveFolder): Sean's changes — done when: as W005 — links: D011, T001
- [ ] W010 Menu demo 6, pedestriansGate (script_demo_AnimateCar3D_pedestriansGate): Sean's changes — done when: as W005 — links: D011, T001
- [ ] W011 Menu demo 7, pathLines (script_demo_AnimateCar3D_pathLines): Sean's changes — done when: as W005 — links: D011, T001
- [ ] W012 Menu demo 8, frameRate (script_demo_AnimateCar3D_frameRate): Sean's changes — done when: as W005 — links: D011, T001
### Low
- [ ] W018 (Sean light) AnimateCar3D's own release zips leave out Claude's files: a root .gitattributes with export-ignore for CLAUDE.md, .claude and Documents/Claude (as CarMesh3D, DebugTools; the W014 problem, if another repo ever installs AnimateCar3D) — done when: committed, merged — links: W014, W017 — committed 1af1b6c (a copy of DebugTools' file; not checked with git check-attr, which would prompt); waiting on MRG2
- [ ] W004 (Blocked) Stale header text in three functions — done when: merged — links: W001, D012 — headers fixed with revision entries, tests pass (2026-12-11 00:36); on claude/2026-12-10-AnimateCar3D-headers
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
- [x] W014 REQ_DebugTools_W049: install moved to CarMesh3D_2026_12_11_alpha, which has no CLAUDE.md, .claude\ or Documents\Claude\; contract 79 of 79; receipt Done (2026-12-11 02:30)
- [x] W013 Body pitch/roll helper to VDClass: fcn_VD_calcBodyPitchRollFromAccel in VDClass_2026_12_11 (VDClass W091; inputs K x 1 columns); AnimateCar3D's use of it is W015 (D017) (2026-12-11 02:23)
- [x] T001 Sean tried the demo menu: changes needed in each demo, now W005-W012 (D011, 2026-12-10)
- [x] W001 Template v1.4 migration with the demo menu (merged as dfa1ae6, 2026-12-10)
- [x] W003 CarMesh3D release for AnimateCar3D: CarMesh3D_2026_12_10_alpha (receipt Done 17:09); contract check 79 of 79 against it (2026-12-10 17:16)
- [x] CLAUDE.md filled in (Purpose, Commands, Layout, Single sources, Conventions, Related repos, Glossary, Gotchas); Never-open section removed. D002 ← Q002, D003 ← Q001, D004 ← Q003 (2026-12-10)
- [x] Project set up from Claude_BrennanStarterKit (core, matlab) (2026-12-10)
