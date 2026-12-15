# Work queue: AnimateCar3D
**ID ledger: next W019 · Q019 · S001 · D022 · T002 · B001 · L001 · R001**
<!-- Kit v0.9. The priorities are cards (skill session-handoff, cards.md). The start-up hook shows each card down to "Item notes"; keep what an agent must see at start above it. Claude updates the ID ledger in the same edit that assigns an ID. -->

## Goals
- **G1 (draft) IVSG researchers can make clear 3D animations and GIFs of scenes with many vehicles, pedestrians and moving items, in plain MATLAB, with vehicles that look like real ones.** Done when: every menu demo and README GIF shows this with validated vehicle meshes, and the tests pass.
- **G2 (draft) Every menu demo tells its story clearly, in the narrated assertion-evidence style, and Sean has reviewed each one.** Done when: all eight menu demos are retold, each with its design doc, and reviewed by Sean.
- **G3 (draft) AnimateCar3D takes its libraries only as clean releases, and leaves vehicle-dynamics estimates to VDClass.** Done when: CarMesh3D and VDClass come in as releases with no Claude files in them, and body pitch and roll come from VDClass.

## Names
- **Fit**: CarMesh3D's validated mesh of a 2009 Honda Fit Sport (vehicle ID `2009_Honda_Fit_Sport`), now the car in every demo except the frame-rate test.
- **sample car**: CarMesh3D's built-in, box-like simple car (`'sample'`), the old demo car.
- **menu demo**: one of the eight demos in `DemoScripts/` that the main demo's menu runs.
- **assertion-evidence style**: each step's title states a claim and its figure shows the evidence for it (as in VDClass's demos).
- **MRG1, MRG2**: merge requests posted in the chat. MRG2 is branch `claude/2026-12-11-AnimateCar3D-hondaFit`, which also holds MRG1's commits, so merging MRG2 alone brings in both.
- **Claude files**: a repo's `CLAUDE.md`, `.claude/` and `Documents/Claude/`; in a library installed under `Utilities/` they could be taken for this repo's rules.
- **VDClass**: IVSG's vehicle-dynamics library (a related repo).
- **contract check**: `fcn_AnimateCar3D_checkCarMesh3D`, which checks that the installed CarMesh3D still has everything AnimateCar3D uses.

## Priorities
*As of: 2026-12-15 01:58*

### #1 Every car in the demos and README GIFs is the Fit
*The switch from the sample car and the Prius is done, tested and pushed on MRG2's branch; only Sean's review and merge are left.*
- **Status:** Now
- **Goal:** G1
- **What:** All demos and examples use the Fit for every car (vans and boxes stay); the 19 README GIFs are remade with it.
- **Why:** The sample car looks like a box and misrepresents what AnimateCar3D is for; the Fit is validated and far closer to the goal (Sean, D018).
- **How:** One function, `fcn_AnimateCar3D_fillDemoMeshIDs`, names the demo car and van; every demo takes them from it. The frame-rate test keeps the Prius so its timings stay comparable (D019).
- **Then:** Sean merges; the README on main shows the Fit.
- **Next by:** Sean
- **Next:** Review and merge MRG2 (the GIFs in the pull request's Files changed tab show how the Fit looks).
- **Sean's part:** Light: look at the GIFs and merge, about 15 min.
- **Duration:** Claude 0 min, Sean 15 min
- **Can start:** now
- **As of:** 2026-12-15 01:58
- **ID:** W016

### #2 AnimateCar3D's body pitch and roll come from VDClass's helper
*The helper was moved into VDClass (in its release VDClass_2026_12_11); AnimateCar3D still uses its own copy of the formula.*
- **Status:** Blocked
- **Goal:** G3
- **What:** `fcn_AnimateCar3D_fillPathMotion` calls VDClass's `fcn_VD_calcBodyPitchRollFromAccel`; VDClass goes into `dependencies.json`; the contract check gains it.
- **Why:** Sean wants VDClass to own every vehicle-dynamics estimate, approximations included (D017), so the formula lives in one place.
- **How:** Pass SmoothTime = (number of rows smoothed) times the median time step, so the smoothing window stays exactly as now; keep the local acceleration for the brake lights. Then all tests and demos hidden.
- **Then:** A merge request to Sean.
- **Next by:** VDClass
- **Next:** Once VDClass has a release without Claude files (card #3), install it and make the change on a new branch.
- **Sean's part:** Light: review and merge, about 10 min.
- **Duration:** Claude 1 h, Sean 10 min
- **Can start:** when card #3 is done
- **Waits on:** VDClass: a release whose zip leaves out its Claude files (card #3, W017).
- **As of:** 2026-12-15 01:58
- **ID:** W015

### #3 VDClass's releases install without its Claude files
*AnimateCar3D asked VDClass to leave its Claude files out of release zips, as CarMesh3D and DebugTools do.*
- **Status:** Blocked
- **Goal:** G3
- **What:** VDClass adds a root `.gitattributes` that leaves its Claude files out of release zips, and makes a new release.
- **Why:** The installer unzips a library into `Utilities/`, where VDClass's `CLAUDE.md` could be taken for AnimateCar3D's rules (the problem CarMesh3D had, W014).
- **How:** A change request to VDClass, `REQ_AnimateCar3D_W017`, sent 2026-12-11 02:58.
- **Then:** Card #2 can start.
- **Next by:** VDClass
- **Next:** VDClass's receipt names a release made after the fix; Claude then checks the installed copy has no Claude files.
- **Sean's part:** Unattended: nothing.
- **Duration:** Claude 10 min, Sean 0 min
- **Can start:** now
- **Waits on:** VDClass's receipt with Done and a release name.
- **As of:** 2026-12-15 01:58
- **ID:** W017

### #4 Every menu demo is retold in the narrated assertion-evidence style
*Sean tried the demo menu and found changes needed in each demo (cards #5 to #12); each is folded in when its demo is retold, one demo at a time.*
- **Status:** Now
- **Goal:** G2
- **What:** Each menu demo is reworked to tell its story step by step, with one design doc per demo (as VDClass does).
- **Why:** The demos are how researchers learn AnimateCar3D; Sean wants each one clear and reviewed (D014).
- **How:** One demo end to end at a time: list its changes with Sean, retell it, write its design doc, Sean reviews.
- **Then:** The next demo, in menu order.
- **Next by:** Sean
- **Next:** With Claude, list the changes wanted in demo 1, examples (card #5).
- **Sean's part:** Heavy: list the changes and review each demo, about 30 min per demo.
- **Duration:** Claude 2 h per demo, Sean 30 min per demo
- **Can start:** now
- **As of:** 2026-12-15 01:58
- **ID:** W002

### #5 Menu demo 1 (examples) has the changes Sean wants
*Part of card #4; the first demo to be retold.*
- **Status:** Now
- **Goal:** G2
- **What:** Sean's changes to `script_demo_AnimateCar3D_examples`, written down with Sean, made and reviewed.
- **Why:** Sean's try of the demo menu (T001) found changes needed in this demo (D011).
- **How:** Inside card #4, when this demo is retold.
- **Then:** Card #6.
- **Next by:** Sean
- **Next:** With Claude, list what should change in this demo.
- **Sean's part:** Heavy: list the changes and review, about 30 min.
- **Duration:** Claude 2 h, Sean 30 min
- **Can start:** now
- **As of:** 2026-12-15 01:58
- **ID:** W005

### #6 Menu demo 2 (branching) has the changes Sean wants
*Part of card #4. Seen in its GIF: the first frame (t = 0) shows no vehicle; the car appears later.*
- **Status:** Waiting
- **Goal:** G2
- **What:** Sean's changes to `script_demo_AnimateCar3D_branching`, written down with Sean, made and reviewed.
- **Why:** Sean's try of the demo menu (T001) found changes needed in this demo (D011).
- **How:** Inside card #4, when this demo is retold.
- **Then:** Card #7.
- **Next by:** Sean
- **Next:** With Claude, list what should change in this demo.
- **Sean's part:** Heavy: list the changes and review, about 30 min.
- **Duration:** Claude 2 h, Sean 30 min
- **Can start:** after card #5
- **Waits on:** card #5 (one demo at a time, D014).
- **As of:** 2026-12-15 01:58
- **ID:** W006

### #7 Menu demo 3 (confederate) has the changes Sean wants
*Part of card #4.*
- **Status:** Waiting
- **Goal:** G2
- **What:** Sean's changes to `script_demo_AnimateCar3D_confederate`, written down with Sean, made and reviewed.
- **Why:** Sean's try of the demo menu (T001) found changes needed in this demo (D011).
- **How:** Inside card #4, when this demo is retold.
- **Then:** Card #8.
- **Next by:** Sean
- **Next:** With Claude, list what should change in this demo.
- **Sean's part:** Heavy: list the changes and review, about 30 min.
- **Duration:** Claude 2 h, Sean 30 min
- **Can start:** after card #6
- **Waits on:** card #6 (one demo at a time, D014).
- **As of:** 2026-12-15 01:58
- **ID:** W007

### #8 Menu demo 4 (denseTraffic) has the changes Sean wants
*Part of card #4.*
- **Status:** Waiting
- **Goal:** G2
- **What:** Sean's changes to `script_demo_AnimateCar3D_denseTraffic`, written down with Sean, made and reviewed.
- **Why:** Sean's try of the demo menu (T001) found changes needed in this demo (D011).
- **How:** Inside card #4, when this demo is retold.
- **Then:** Card #9.
- **Next by:** Sean
- **Next:** With Claude, list what should change in this demo.
- **Sean's part:** Heavy: list the changes and review, about 30 min.
- **Duration:** Claude 2 h, Sean 30 min
- **Can start:** after card #7
- **Waits on:** card #7 (one demo at a time, D014).
- **As of:** 2026-12-15 01:58
- **ID:** W008

### #9 Menu demo 5 (liveFolder) has the changes Sean wants
*Part of card #4.*
- **Status:** Waiting
- **Goal:** G2
- **What:** Sean's changes to `script_demo_AnimateCar3D_liveFolder`, written down with Sean, made and reviewed.
- **Why:** Sean's try of the demo menu (T001) found changes needed in this demo (D011).
- **How:** Inside card #4, when this demo is retold.
- **Then:** Card #10.
- **Next by:** Sean
- **Next:** With Claude, list what should change in this demo.
- **Sean's part:** Heavy: list the changes and review, about 30 min.
- **Duration:** Claude 2 h, Sean 30 min
- **Can start:** after card #8
- **Waits on:** card #8 (one demo at a time, D014).
- **As of:** 2026-12-15 01:58
- **ID:** W009

### #10 Menu demo 6 (pedestriansGate) has the changes Sean wants
*Part of card #4.*
- **Status:** Waiting
- **Goal:** G2
- **What:** Sean's changes to `script_demo_AnimateCar3D_pedestriansGate`, written down with Sean, made and reviewed.
- **Why:** Sean's try of the demo menu (T001) found changes needed in this demo (D011).
- **How:** Inside card #4, when this demo is retold.
- **Then:** Card #11.
- **Next by:** Sean
- **Next:** With Claude, list what should change in this demo.
- **Sean's part:** Heavy: list the changes and review, about 30 min.
- **Duration:** Claude 2 h, Sean 30 min
- **Can start:** after card #9
- **Waits on:** card #9 (one demo at a time, D014).
- **As of:** 2026-12-15 01:58
- **ID:** W010

### #11 Menu demo 7 (pathLines) has the changes Sean wants
*Part of card #4.*
- **Status:** Waiting
- **Goal:** G2
- **What:** Sean's changes to `script_demo_AnimateCar3D_pathLines`, written down with Sean, made and reviewed.
- **Why:** Sean's try of the demo menu (T001) found changes needed in this demo (D011).
- **How:** Inside card #4, when this demo is retold.
- **Then:** Card #12.
- **Next by:** Sean
- **Next:** With Claude, list what should change in this demo.
- **Sean's part:** Heavy: list the changes and review, about 30 min.
- **Duration:** Claude 2 h, Sean 30 min
- **Can start:** after card #10
- **Waits on:** card #10 (one demo at a time, D014).
- **As of:** 2026-12-15 01:58
- **ID:** W011

### #12 Menu demo 8 (frameRate) has the changes Sean wants
*Part of card #4; the last demo. It keeps the Prius (D019).*
- **Status:** Waiting
- **Goal:** G2
- **What:** Sean's changes to `script_demo_AnimateCar3D_frameRate`, written down with Sean, made and reviewed.
- **Why:** Sean's try of the demo menu (T001) found changes needed in this demo (D011).
- **How:** Inside card #4, when this demo is retold.
- **Then:** Card #4 is done.
- **Next by:** Sean
- **Next:** With Claude, list what should change in this demo.
- **Sean's part:** Heavy: list the changes and review, about 30 min.
- **Duration:** Claude 2 h, Sean 30 min
- **Can start:** after card #11
- **Waits on:** card #11 (one demo at a time, D014).
- **As of:** 2026-12-15 01:58
- **ID:** W012

### #13 AnimateCar3D's own releases leave out its Claude files
*Done on MRG2's branch; waiting on the merge.*
- **Status:** Now
- **Goal:** G3
- **What:** A root `.gitattributes` with export-ignore for `CLAUDE.md`, `.claude` and `Documents/Claude`.
- **Why:** If another repo ever installs AnimateCar3D, its Claude files must not land in that repo's `Utilities/` (the W014 problem).
- **How:** A copy of DebugTools' file, committed in 1af1b6c (not checked with `git check-attr`, which would prompt).
- **Then:** Nothing more.
- **Next by:** Sean
- **Next:** Merge MRG2 (it carries this change).
- **Sean's part:** Light: part of the MRG2 merge, about 2 min.
- **Duration:** Claude 0 min, Sean 2 min
- **Can start:** now
- **As of:** 2026-12-15 01:58
- **ID:** W018

### #14 Three function headers describe the code as it is now
*Header-only fixes, tested and pushed; waiting on the merge.*
- **Status:** Blocked
- **Goal:** G1
- **What:** Stale header text fixed in `fcn_AnimateCar3D_checkCarMesh3D`, `fcn_AnimateCar3D_fillExampleScenario` and `fcn_AnimateCar3D_playScenario`, each with a revision entry.
- **Why:** Headers are what users read first; stale text misleads them (D012: headers only, no code change).
- **How:** Committed in d2f536f on MRG1's branch; its tests pass.
- **Then:** Nothing more.
- **Next by:** Sean
- **Next:** Merge MRG2 (it carries MRG1's commits).
- **Sean's part:** Light: part of the MRG2 merge, about 2 min.
- **Duration:** Claude 0 min, Sean 2 min
- **Can start:** now
- **Waits on:** Sean's merge of MRG2.
- **As of:** 2026-12-15 01:58
- **ID:** W004

## Waiting on the user
*Only what is still undecided or untested; answered items come off as soon as they are read. A BUG answer closes the test and the fix moves to Next or Bugs.*
### Questions
*Self-contained: files, items, options (recommended first), what each leads to.*
- Q018 Are the three draft goals right (G1 demos with real-looking vehicles; G2 every menu demo retold and reviewed; G3 libraries only as clean releases, dynamics from VDClass)? A: yes, as written; B: Sean will reword them. (asked 2026-12-15)

### Tests to run
*T-step ranges and the design file they are in.*
- 

## Bugs (open)
*Full B-items are kept here until closed (skill debugging).*
- 

## Rules learned (to place into the kit)
*`L### (<who>, YYYY-MM-DD HH:MM) "<their words>" → proposed layer: global / skill / project`*
- 

## Item notes
*The old list's text of each item, kept as it was when the list became cards (2026-12-15), by ID; also the old list's two lines that were not items.*
- Old "Now" line: Unattended night (D021): W016 and W018 committed (1af1b6c) and pushed on claude/2026-12-11-AnimateCar3D-hondaFit, which holds MRG1's commits too; one merge request for the morning (MRG2). W015 is blocked on VDClass (W017).
- Old note over Medium: *W005-W012 (all Sean heavy): Sean's T001 found changes needed in each menu demo (D011, D013); what to change in each is still to be written down with Sean. Each is done inside W002 when its demo is retold (D014).*
- W016 (Sean light) Demos use the 2009 Honda Fit Sport instead of CarMesh3D's 'sample' car and the Prius (all cars; vans and boxes stay; frame-rate test keeps the Prius); README GIFs remade — done when: all demos and tests pass hidden, GIFs under 20 MB committed, merged — links: D018, D019, D020; branch claude/2026-12-11-AnimateCar3D-hondaFit (stacked on MRG1's branch) — committed 1af1b6c, pushed; 3 test scripts and 8 demos pass hidden; 19 GIFs remade, largest 6.1 MB; waiting on Sean's merge (MRG2). Seen in the frames: the branching GIF's first frame (t = 0) shows no vehicle; the car appears later (for W006)
- W015 (Blocked) fcn_AnimateCar3D_fillPathMotion calls VDClass's fcn_VD_calcBodyPitchRollFromAccel (VDClass_2026_12_11); VDClass in dependencies.json; the contract check gains it — done when: on a new branch after MRG1, all tests and demos pass hidden, merged — links: D017, W013 — blocked on VDClass (W017): its release zips still carry CLAUDE.md, .claude\ and Documents\Claude\, which the installer would put in Utilities\ (the W014 problem). Plan once unblocked: pass SmoothTime = smoothRows*median time step, so the window stays exactly round(0.5/TimeStep); keep `acceleration` for the brake lights
- W017 (Blocked) VDClass release zips leave out Claude's files (a root .gitattributes with export-ignore, as CarMesh3D and DebugTools) — done when: VDClass's receipt names a release made after it — links: W015, W014 — waiting on VDClass: REQ_AnimateCar3D_W017 (sent 2026-12-11 02:58)
- W002 (Sean heavy) Retell each demo in the narrated assertion-evidence style, one design doc per demo (as VDClass) — done when: every menu demo reworked and reviewed by Sean — links: W001, D014 (one demo end to end at a time, with that demo's W005-W012 changes folded in)
- W005 Menu demo 1, examples (script_demo_AnimateCar3D_examples): Sean's changes — done when: changes listed with Sean, made, reviewed — links: D011, T001
- W006 Menu demo 2, branching (script_demo_AnimateCar3D_branching): Sean's changes — done when: as W005 — links: D011, T001
- W007 Menu demo 3, confederate (script_demo_AnimateCar3D_confederate): Sean's changes — done when: as W005 — links: D011, T001
- W008 Menu demo 4, denseTraffic (script_demo_AnimateCar3D_denseTraffic): Sean's changes — done when: as W005 — links: D011, T001
- W009 Menu demo 5, liveFolder (script_demo_AnimateCar3D_liveFolder): Sean's changes — done when: as W005 — links: D011, T001
- W010 Menu demo 6, pedestriansGate (script_demo_AnimateCar3D_pedestriansGate): Sean's changes — done when: as W005 — links: D011, T001
- W011 Menu demo 7, pathLines (script_demo_AnimateCar3D_pathLines): Sean's changes — done when: as W005 — links: D011, T001
- W012 Menu demo 8, frameRate (script_demo_AnimateCar3D_frameRate): Sean's changes — done when: as W005 — links: D011, T001
- W018 (Sean light) AnimateCar3D's own release zips leave out Claude's files: a root .gitattributes with export-ignore for CLAUDE.md, .claude and Documents/Claude (as CarMesh3D, DebugTools; the W014 problem, if another repo ever installs AnimateCar3D) — done when: committed, merged — links: W014, W017 — committed 1af1b6c (a copy of DebugTools' file; not checked with git check-attr, which would prompt); waiting on MRG2
- W004 (Blocked) Stale header text in three functions — done when: merged — links: W001, D012 — headers fixed with revision entries, tests pass (2026-12-11 00:36); on claude/2026-12-10-AnimateCar3D-headers

## Finished
- [x] W014 REQ_DebugTools_W049: install moved to CarMesh3D_2026_12_11_alpha, which has no CLAUDE.md, .claude\ or Documents\Claude\; contract 79 of 79; receipt Done (2026-12-11 02:30)
- [x] W013 Body pitch/roll helper to VDClass: fcn_VD_calcBodyPitchRollFromAccel in VDClass_2026_12_11 (VDClass W091; inputs K x 1 columns); AnimateCar3D's use of it is W015 (D017) (2026-12-11 02:23)
- [x] T001 Sean tried the demo menu: changes needed in each demo, now W005-W012 (D011, 2026-12-10)
- [x] W001 Template v1.4 migration with the demo menu (merged as dfa1ae6, 2026-12-10)
- [x] W003 CarMesh3D release for AnimateCar3D: CarMesh3D_2026_12_10_alpha (receipt Done 17:09); contract check 79 of 79 against it (2026-12-10 17:16)
- [x] CLAUDE.md filled in (Purpose, Commands, Layout, Single sources, Conventions, Related repos, Glossary, Gotchas); Never-open section removed. D002 ← Q002, D003 ← Q001, D004 ← Q003 (2026-12-10)
- [x] Project set up from Claude_BrennanStarterKit (core, matlab) (2026-12-10)
