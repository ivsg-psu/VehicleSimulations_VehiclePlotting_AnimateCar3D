# Work queue: AnimateCar3D   (updated 2026-12-10)
Next IDs: Q009 · S001 · W005 · D011 · T002 · B001 · L001 · R001
<!-- Kit v0.9. Read at session start by the startup hook (first ~120 lines), so keep the important parts near the top and the file under ~150 lines. Claude updates the ID ledger in the same edit that assigns an ID. -->

## Now
*What Claude is actively doing; at most two items, each with what "done" looks like.*
- W001: committed on claude/2026-12-10-AnimateCar3D-template-v1.4; waiting on Sean's T001 and the merge.

## Priorities
*W- and T-items, highest first, grouped High / Medium / Low / Someday. Open items only, redrawn after each finished item; a finished item moves to "Finished" below, newest first (`- [x] W031 Title (commit, date)`), never dropped. Format: `- [ ] W### Title — done when: … — links: Q/D/B IDs`*
### High
- [ ] W001 Template v1.4 migration of script_demo_AnimateCar3D, with the demo menu (DemoScripts/, dependencies.json, bootstrap v1.3) — done when: Sean's T001 passes, PR merged — links: D007, D008, D009, D010; hidden checks passed 2026-12-10 17:16 (contract 79/79 with CarMesh3D_2026_12_10_alpha, all 8 demos, scripted menu 7|q): C:\Users\snb10\Desktop\Claude\Project_AnimateCar3D\scratch\claudeRun_W001_checkDemos.m
- [ ] T001 Sean tries the demo menu (order, titles, pace, time estimates) — links: W001
- [ ] W002 Retell each demo in the narrated assertion-evidence style, one design doc per demo (as VDClass) — done when: every menu demo reworked and reviewed by Sean — links: W001
### Medium
- [ ] 
### Low
- [ ] W004 Stale header text: fcn_AnimateCar3D_fillExampleScenario and fcn_AnimateCar3D_playScenario name the old script_examples_AnimateCar3D.m; fcn_AnimateCar3D_checkCarMesh3D says the main demo sets MATLABFLAG_ANIMATECAR3D_CARMESH3D_ROOT (it now clears it) — done when: headers updated with revision entries, their tests pass — links: W001
### Someday
- [ ] 

## Waiting on the user
*Only what is still undecided or untested; answered items come off as soon as they are read. A BUG answer closes the test and the fix moves to Next or Bugs.*
### Questions
*Self-contained: files, items, options (recommended first), what each leads to.*
- 

### Tests to run
*T-step ranges and the design file they are in.*
- T001 (posted in the chat 2026-12-10): try the demo menu.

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
- [x] W003 CarMesh3D release for AnimateCar3D: CarMesh3D_2026_12_10_alpha (receipt Done 17:09); contract check 79 of 79 against it (2026-12-10 17:16)
- [x] CLAUDE.md filled in (Purpose, Commands, Layout, Single sources, Conventions, Related repos, Glossary, Gotchas); Never-open section removed. D002 ← Q002, D003 ← Q001, D004 ← Q003 (2026-12-10)
- [x] Project set up from Claude_BrennanStarterKit (core, matlab) (2026-12-10)
