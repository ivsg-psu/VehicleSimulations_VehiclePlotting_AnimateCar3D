# Work queue: AnimateCar3D
**ID ledger: next W023 · Q030 · S001 · D035 · T003 · B001 · L002 · R001**
<!-- Kit v0.9. The priorities are cards (skill session-handoff, cards.md). The start-up hook shows each card down to "Item notes"; keep what an agent must see at start above it. Claude updates the ID ledger in the same edit that assigns an ID. -->

## Goals
- **G1 IVSG researchers can make clear 3D animations and GIFs of scenes with many vehicles, pedestrians and moving items, in plain MATLAB, with vehicles that look like real ones.** Done when: every menu demo and README GIF shows this with validated vehicle meshes, and the tests pass.
- **G2 Every menu demo tells its story clearly, in the narrated assertion-evidence style, and Sean has reviewed each one.** Done when: all eight menu demos are retold, each with its design doc, and reviewed by Sean.
- **G3 AnimateCar3D takes its libraries only as clean releases, and leaves vehicle-dynamics estimates to VDClass.** Done when: CarMesh3D and VDClass come in as releases with no Claude files in them, and body pitch and roll come from VDClass.

## Names
- **Fit**: CarMesh3D's validated mesh of a 2009 Honda Fit Sport (vehicle ID `2009_Honda_Fit_Sport`), the car in every demo except the frame-rate test.
- **menu demo**: one of the eight demos in `DemoScripts/` that the main demo's menu runs.
- **panel navigator**: `fcn_AnimateCar3D_demoPanels` (copied from Templates v1.6): each demo is a list of panels with play, pause, step and next-panel buttons.
- **assertion-evidence style**: each step's title states a claim and its figure shows the evidence for it (as in VDClass's demos).
- **the panels branch**: `claude/2026-12-17-AnimateCar3D-demoPanels`, holding the 2026-12-17 night's work (MRG3 when posted).
- **the night**: the unattended run of 2026-12-17 (D028), paused for memory at 06:26, stopped at about 09:52 (Q026 C).
- **Claude files**: a repo's `CLAUDE.md`, `.claude/` and `Documents/Claude/`; in a library installed under `Utilities/` they could be taken for this repo's rules.
- **VDClass**: IVSG's vehicle-dynamics library (a related repo).
- **contract check**: `fcn_AnimateCar3D_checkCarMesh3D`, which checks that the installed CarMesh3D still has everything AnimateCar3D uses.

## Priorities
*As of: 2026-12-17 12:35. Order set for Sean's review of 2026-12-17 (renumbered). Today's unattended bite: cards #1-#3, in a fresh session after the PC reboot (D033, D034); #4 is Sean's.*

### #1 Demo 5 (liveFolder) works in the panel navigator, and is checked
*The night's builder started it; its notes stop at the design, so the script's state is unknown. Not committed.*
- **Status:** Now
- **Goal:** G2
- **What:** Finish `DemoScripts/script_demo_AnimateCar3D_liveFolder.m` as panels, write `Documents/Documentation_AnimateCar3D_DemoExplanation_liveFolder.md` (missing), keep `Images/DemoExplanation_liveFolder_lastPanel.png` current, then an independent check and a commit.
- **Why:** The last two menu demos still use the old format; the menu mixes formats until they are done.
- **How:** Read the builder's notes (`Project_AnimateCar3D\scratch\night_2026-12-17\liveFolder_notes.md`, 13 claims of the old demo). Live data only moves forward: forward-only animation is allowed if the demo says so. The watched folder stays in tempdir. One MATLAB at a time; no command forms that prompt (L001).
- **Then:** Card #3.
- **Next by:** Claude
- **Next:** Read the uncommitted script, finish it, check it.
- **Sean's part:** Unattended: nothing until T002.
- **Duration:** Claude 2 h, Sean 0 min
- **Can start:** now
- **As of:** 2026-12-17 11:59
- **ID:** W009

### #2 Demo 8 (frameRate) works in the panel navigator, and is checked
*Same state as card #1: design written (7 panels), script not finished or checked. Not committed. It keeps the Prius (D019).*
- **Status:** Now
- **Goal:** G2
- **What:** Finish `DemoScripts/script_demo_AnimateCar3D_frameRate.m` as panels, write `Documents/Documentation_AnimateCar3D_DemoExplanation_frameRate.md` (missing), check, commit.
- **Why:** As card #1.
- **How:** The builder's notes (`frameRate_notes.md`) list 9 claims and a 7-panel design. The timings must still be measured the same way as before, outside the navigator's own drawing, so the reported steps per second keep their meaning.
- **Then:** Card #3.
- **Next by:** Claude
- **Next:** Read the uncommitted script, finish it, check it.
- **Sean's part:** Unattended: nothing until T002.
- **Duration:** Claude 2 h, Sean 0 min
- **Can start:** now
- **As of:** 2026-12-17 11:59
- **ID:** W012

### #3 The whole demo set passes together, and its docs match it
*The night stopped before its integrate step: no full run of the changed tests and the menu was made with everything together.*
- **Status:** Waiting
- **Goal:** G1
- **What:** (a) Hidden run of every changed function's test, the contract check, and the main demo through the menu for all 8 demos. (b) The menu's time estimates in `demoList` (several say "about 30 s"; the demos now take 35 s to a minute). (c) `CLAUDE.md` Commands bullet and README "Getting started" step 4 for the figure menu (texts in `menu_notes.md`). (d) The main demo's template version lines (still v1.4). (e) Push the panels branch and post MRG3.
- **Why:** Each piece passed alone; nothing has shown they pass together.
- **How:** One MATLAB at a time, short runs, no prompting command forms (L001). Not `fcn_DebugTools_testRepoForRelease` (hours).
- **Then:** Card #4.
- **Next by:** Claude
- **Next:** After cards #1 and #2.
- **Sean's part:** Unattended: nothing.
- **Duration:** Claude 1 h, Sean 0 min
- **Can start:** after cards #1 and #2 (parts b-d now)
- **Waits on:** cards #1, #2
- **As of:** 2026-12-17 11:59
- **ID:** W019

### #4 Sean watches every demo on screen and judges it (T002)
*All checks so far were hidden; nobody has seen the panel demos run on a screen.*
- **Status:** Waiting
- **Goal:** G2
- **What:** T002: Sean runs `script_demo_AnimateCar3D` and plays each demo, judging look, pace, order of panels and narration, and answers each demo's open sub-items (cards #6-#11).
- **Why:** The content changes of the night were Claude's judgement (D024); only Sean can accept them. Hidden pictures cannot be trusted for see-through cars (branching panel 3).
- **How:** One demo at a time, with that demo's card open; Sean's answers become fixes on that card.
- **Then:** Cards #6-#11 fixes, then card #12 (merge).
- **Next by:** Sean
- **Next:** After card #3, or now for the 6 committed demos (1, 2, 3, 4, 6, 7).
- **Sean's part:** Heavy: about 10 min per demo, 80 min in all.
- **Duration:** Claude 0 min, Sean 80 min
- **Can start:** now (6 demos), after card #3 (all 8)
- **As of:** 2026-12-17 11:59
- **ID:** T002

### #5 Every menu demo is retold in the narrated assertion-evidence style
*Umbrella for cards #1, #2 and #6-#11. Done for 6 of 8 demos on the panels branch (committed 2026-12-17), each with an explanation file; demos 5 and 8 are cards #1-#2.*
- **Status:** Now
- **Goal:** G2
- **What:** Each menu demo told step by step in the panel navigator, with one explanation file per demo.
- **Why:** The demos are how researchers learn AnimateCar3D (D014); D023: the panel format is the first goal.
- **How:** The night (D024) replaced "one demo at a time with Sean" by "all at once, Sean reviews after".
- **Then:** G2 is done when Sean has reviewed all eight (card #4) and the fixes are in.
- **Next by:** Claude
- **Next:** Cards #1 and #2.
- **Sean's part:** Heavy: card #4.
- **Duration:** Claude 0 min beyond the sub-cards, Sean 0 min
- **Can start:** now
- **As of:** 2026-12-17 11:59
- **ID:** W002

### #6 Demo 1 (examples): Sean's open sub-items
*Committed 8787c5b; checked hidden, all passed (median 0.09 s per step).*
- **Status:** Waiting
- **Goal:** G2
- **What:** Open sub-items from the check: (a) examples 7 and 8 have their only mark at 0.3 s, of little use (drop marks in the first second?); (b) the centerline-option lines are blue and orange, the same colors that mean ego and other road users on the goal and summary tiles; (c) panel 2 says the camera is "behind and to its right", not confirmed in the snapshots.
- **Why:** Content changed by Claude's judgement (D024).
- **How:** Sean answers in T002; Claude makes the fixes.
- **Then:** Card #12.
- **Next by:** Sean
- **Next:** T002, demo 1.
- **Sean's part:** Light: answer 3 sub-items, 5 min.
- **Duration:** Claude 30 min, Sean 5 min
- **Can start:** now
- **As of:** 2026-12-17 11:59
- **ID:** W005

### #7 Demo 2 (branching): Sean's open sub-items
*Committed 32bcc9c; checked hidden, all passed; every car in view at all 61 steps.*
- **Status:** Waiting
- **Goal:** G2
- **What:** (a) panel 3 after the split has never been seen on screen (hidden exports draw see-through cars as dots); (b) the title says "ten" in words, so changing `numBranches` leaves it wrong; (c) the tiles hard-code the navigator's 170 px control strip; (d) panel 1's narration wraps to about 6 lines and squeezes the top view; (e) the detail-levels figure was cut (reason in the script): keep cut?; (f) the old GIF's first frame showed no vehicle: check the new one.
- **Why:** As card #6.
- **How:** As card #6.
- **Then:** Card #12.
- **Next by:** Sean
- **Next:** T002, demo 2.
- **Sean's part:** Light: 6 sub-items, 10 min.
- **Duration:** Claude 30 min, Sean 10 min
- **Can start:** now
- **As of:** 2026-12-17 11:59
- **ID:** W006

### #8 Demo 3 (confederate): Sean's open sub-items
*Committed 7c98a5e; checked hidden, all passed after two fixes (stop time 4.7 s; "real time" removed).*
- **Status:** Waiting
- **Goal:** G2
- **What:** (a) plays slower than real time after the splits (0.27 s per 0.1 s step, max 0.75 s); (b) panel 2's claim (eight rows of one scene list) is shown by a view with only 2 vehicles: weak evidence; (c) branch speeds at the split time are those of the next step; (d) one drawing function per panel kind instead of the template's single drawScene.
- **Why:** As card #6.
- **How:** As card #6.
- **Then:** Card #12.
- **Next by:** Sean
- **Next:** T002, demo 3.
- **Sean's part:** Light: 4 sub-items, 5 min.
- **Duration:** Claude 30 min, Sean 5 min
- **Can start:** now
- **As of:** 2026-12-17 11:59
- **ID:** W007

### #9 Demo 4 (denseTraffic): Sean's open sub-items
*Committed d813129; checked hidden, all passed after four fixes (counts include the ego, 301; a mark that never happens removed; timing words).*
- **Status:** Waiting
- **Goal:** G2
- **What:** (a) the near tier is not really shown; (b) plays at about half real time; (c) at step 1 the ego is out of view but counted as "1 in full detail"; (d) the selector plot has a fixed size; (e) the end-of-run Command Window line was dropped.
- **Why:** As card #6.
- **How:** As card #6.
- **Then:** Card #12.
- **Next by:** Sean
- **Next:** T002, demo 4.
- **Sean's part:** Light: 5 sub-items, 5 min.
- **Duration:** Claude 30 min, Sean 5 min
- **Can start:** now
- **As of:** 2026-12-17 11:59
- **ID:** W008

### #10 Demo 6 (pedestriansGate): Sean's open sub-items
*Committed d81ce2d; checked hidden, all passed; claims checked against the drawn graphics.*
- **Status:** Waiting
- **Goal:** G2
- **What:** (a) the ego moves off at 6.5 s while walker 7 is still in its lane; (b) the gate arm rises to 83 degrees, not 90; (c) view angle 30 degrees instead of 40; (d) the step line is long and can carry two events; (e) the wording "nothing reacts".
- **Why:** As card #6.
- **How:** As card #6.
- **Then:** Card #12.
- **Next by:** Sean
- **Next:** T002, demo 6.
- **Sean's part:** Light: 5 sub-items, 5 min.
- **Duration:** Claude 30 min, Sean 5 min
- **Can start:** now
- **As of:** 2026-12-17 11:59
- **ID:** W010

### #11 Demo 7 (pathLines): Sean's open sub-items
*Committed 4b24aaa; checked hidden, all passed with no fixes; keeps real time.*
- **Status:** Waiting
- **Goal:** G2
- **What:** (a) the two side-by-side figures became panel (a), panel (b) and a side-by-side summary at 4 s; (b) the explanation picture has a lot of white sky and nearly square summary tiles; (c) the step line can carry two events; (d) one drawing function per panel kind.
- **Why:** As card #6.
- **How:** As card #6.
- **Then:** Card #12.
- **Next by:** Sean
- **Next:** T002, demo 7.
- **Sean's part:** Light: 4 sub-items, 5 min.
- **Duration:** Claude 20 min, Sean 5 min
- **Can start:** now
- **As of:** 2026-12-17 11:59
- **ID:** W011

### #12 The panels branch is merged into main (MRG3)
*9 commits on the panels branch (53b2a19 to 4b24aaa plus records); pushed with the records of 2026-12-17.*
- **Status:** Waiting
- **Goal:** G2
- **What:** Sean merges `claude/2026-12-17-AnimateCar3D-demoPanels`.
- **Why:** Brings the navigator, the scenario split, the figure menu and the retold demos to main.
- **How:** Claude posts MRG3 after card #3; Sean squash-merges on GitHub.
- **Then:** Cards #13-#14.
- **Next by:** Sean
- **Next:** After cards #3, #4 and the fixes Sean wants before merging.
- **Sean's part:** Light: 10 min.
- **Duration:** Claude 10 min, Sean 10 min
- **Can start:** after card #3
- **Waits on:** cards #3, #4
- **As of:** 2026-12-17 11:59
- **ID:** W022

### #13 Templates gets the KeepAxes field and an axes reset between panels
*Needed by every 3D demo here; the local copy of the navigator has it, Templates does not.*
- **Status:** Now
- **Goal:** G1
- **What:** A change request to Templates (`REQ_AnimateCar3D_W020`): (a) the optional panel field `KeepAxes` (kept graphics 0.04-0.08 s per frame against 0.7-1.4 s drawn from scratch, D025; test case 20015); (b) reset the axes when leaving a KeepAxes 3D panel, so a 2D panel after it does not inherit perspective, camera and lighting (each demo now works around it).
- **Why:** One navigator in one place; AnimateCar3D's copy should come back to the Templates version.
- **How:** Skill change-requests; no private content.
- **Then:** When Templates releases it, AnimateCar3D takes the new copy.
- **Next by:** Claude
- **Next:** Write and send the request.
- **Sean's part:** Unattended: nothing.
- **Duration:** Claude 20 min, Sean 0 min
- **Can start:** now
- **As of:** 2026-12-17 11:59
- **ID:** W020

### #14 CarMesh3D's plotScene leaves sane axis limits
*Found by three demo agents: after `fcn_CarMesh3D_plotScene` the axis limits are about ±9000 m, which breaks `exportgraphics` of these scenes (the explanation pictures needed workarounds).*
- **Status:** Now
- **Goal:** G1
- **What:** A change request to CarMesh3D (`REQ_AnimateCar3D_W021`).
- **Why:** Pictures for docs and review files come out wrong or need tricks.
- **How:** Skill change-requests, with a small reproduction.
- **Then:** A new CarMesh3D release, then the contract check.
- **Next by:** Claude
- **Next:** Write and send the request.
- **Sean's part:** Unattended: nothing.
- **Duration:** Claude 20 min, Sean 0 min
- **Can start:** now
- **As of:** 2026-12-17 11:59
- **ID:** W021

### #15 VDClass's release installs without its Claude files (check)
*VDClass's receipt says Done, release VDClass_2026_12_11b. Only the install check is left.*
- **Status:** Waiting
- **Goal:** G3
- **What:** Install VDClass_2026_12_11b hidden and check `Utilities\VDClass_2026_12_11b` has no Claude files; mark the receipt seen.
- **Why:** Unblocks card #16.
- **How:** On a new claude/ branch from main, after MRG3 or stacked on the panels branch.
- **Then:** Card #16.
- **Next by:** Sean
- **Next:** Sean's go-ahead (Sean said "Not now" on 2026-12-15 03:38).
- **Sean's part:** Light: say go.
- **Duration:** Claude 10 min, Sean 1 min
- **Can start:** on Sean's go
- **As of:** 2026-12-17 11:59
- **ID:** W017

### #16 AnimateCar3D's body pitch and roll come from VDClass's helper
*The helper is in VDClass (fcn_VD_calcBodyPitchRollFromAccel); AnimateCar3D still uses its own copy of the formula.*
- **Status:** Blocked
- **Goal:** G3
- **What:** `fcn_AnimateCar3D_fillPathMotion` calls VDClass's helper; VDClass goes into `dependencies.json`; the contract check gains it.
- **Why:** VDClass owns every vehicle-dynamics estimate (D017).
- **How:** Pass SmoothTime = (number of rows smoothed) times the median time step, so the smoothing window stays as now; keep the local acceleration for the brake lights. Then all tests and demos hidden.
- **Then:** A merge request to Sean.
- **Next by:** Claude
- **Next:** After card #15.
- **Sean's part:** Light: review and merge, 10 min.
- **Duration:** Claude 1 h, Sean 10 min
- **Can start:** after card #15
- **Waits on:** card #15
- **As of:** 2026-12-17 11:59
- **ID:** W015

## Waiting on the user
*Only what is still undecided or untested; answered items come off as soon as they are read. A BUG answer closes the test and the fix moves to Next or Bugs.*
### Questions
- 

### Tests to run
- T002 (card #4): Sean watches every demo on screen; sub-items on cards #6-#11.

## Bugs (open)
- 

## Rules learned (to place into the kit)
*`L### (<who>, YYYY-MM-DD HH:MM) "<their words>" → proposed layer: global / skill / project`*
- L001 (Sean, 2026-12-17 09:52, Q027 B "Agent wording only") The night's agents caused about 30 permission prompts (`git -C`, PowerShell `-replace`/`Set-Content` on scratch files, `Get-Process` with extra columns, `Wait-Process`); one waited 87 min. Every workflow or agent prompt names these forms as forbidden, with the no-prompt replacement (plain `git`; Claude's Edit tool; no process checks; no waiting commands); no settings change. Also: at most one hidden MATLAB at a time per run (the 06:26 memory pause). → proposed layer: skill (workflow / unattended runs)

## Item notes
- W009, W012 (2026-12-17): the night's builders for liveFolder and frameRate were stopped by the memory pause; their notes stop at the design. Their uncommitted scripts and pictures are in the working tree.
- W016, W018, W004 were merged with MRG2 (PR #2, main 68ae222) and moved to Finished.
- Night notes for every piece: `C:\Users\snb10\Desktop\Claude\Project_AnimateCar3D\scratch\night_2026-12-17\`.

## Finished
- [x] Night 2026-12-17 (D023-D028): navigator, menu and icons from Templates with KeepAxes (53b2a19); playScenario split into startScenario + drawScenarioFrame (7945fa6); figure menu (c02cc37); demos 1, 2, 3, 4, 6, 7 retold as panels, each checked hidden by a second agent (8787c5b, 32bcc9c, 7c98a5e, d813129, d81ce2d, 4b24aaa) (2026-12-17 11:59)
- [x] W016 Every car in the demos and README GIFs is the Fit (merged with MRG2, 68ae222, 2026-12-17)
- [x] W018 AnimateCar3D's release zips leave out its Claude files (merged with MRG2, 2026-12-17)
- [x] W004 Three function headers fixed (merged with MRG2, 2026-12-17)
- [x] W014 REQ_DebugTools_W049: install moved to CarMesh3D_2026_12_11_alpha, which has no CLAUDE.md, .claude\ or Documents\Claude\; contract 79 of 79; receipt Done (2026-12-11 02:30)
- [x] W013 Body pitch/roll helper to VDClass: fcn_VD_calcBodyPitchRollFromAccel in VDClass_2026_12_11 (VDClass W091; inputs K x 1 columns); AnimateCar3D's use of it is W015 (D017) (2026-12-11 02:23)
- [x] T001 Sean tried the demo menu: changes needed in each demo, now W005-W012 (D011, 2026-12-10)
- [x] W001 Template v1.4 migration with the demo menu (merged as dfa1ae6, 2026-12-10)
- [x] W003 CarMesh3D release for AnimateCar3D: CarMesh3D_2026_12_10_alpha (receipt Done 17:09); contract check 79 of 79 against it (2026-12-10 17:16)
- [x] CLAUDE.md filled in (Purpose, Commands, Layout, Single sources, Conventions, Related repos, Glossary, Gotchas); Never-open section removed. D002 ← Q002, D003 ← Q001, D004 ← Q003 (2026-12-10)
- [x] Project set up from Claude_BrennanStarterKit (core, matlab) (2026-12-10)
