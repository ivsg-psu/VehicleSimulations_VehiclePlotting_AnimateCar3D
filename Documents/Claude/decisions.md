# Decisions: AnimateCar3D
<!-- Kit v0.9. Append-only: add entries at the bottom; never edit an old one. To change a decision, add a new entry that says "supersedes D###". Decisions in the words of the person who made them. -->

## Entry format

```
## D### · YYYY-MM-DD HH:MM ET · <who decided>
<What was decided.>  ← <Q-ID or S-ID it answers, if any>
Why: <reason>
Affects: <W-IDs, files, skills>
```

---

## D001 · 2026-12-10 · Sean Brennan (sbrennan@psu.edu)
Set up this repo from Claude_BrennanStarterKit with profiles core, matlab.
Why: uniform behavior across projects.
Affects: CLAUDE.md, .claude/, Documents/Claude/.

## D002 · 2026-12-10 15:30 ET · Sean Brennan
"B: Use DebugTools' tool": the full test suite is `fcn_DebugTools_testRepoForRelease('_AnimateCar3D_')`; no script_test_all is added.  ← Q002
Why: (none given; DebugTools already holds a runner that also does release checks.)
Affects: CLAUDE.md (Commands, Gotchas).

## D003 · 2026-12-10 15:30 ET · Sean Brennan
"A: Yes, as is": Claude's draft (Purpose, Commands, Layout, Conventions, Related repos, Glossary, Gotchas, from README.md) goes into CLAUDE.md; lines marked (E) stay flagged to confirm.  ← Q001
Affects: CLAUDE.md.

## D004 · 2026-12-10 15:30 ET · Sean Brennan
"A: None, delete section": AnimateCar3D has no Never-open files; the placeholder section is removed from CLAUDE.md.  ← Q003
Affects: CLAUDE.md.

## D005 · 2026-12-10 16:26 ET · Sean Brennan
"Angle units are radians."
Affects: CLAUDE.md (Conventions; replaces the (E) guess from D003).

## D006 · 2026-12-10 16:26 ET · Sean Brennan
"LargeData is backed up at a OneDrive account: //IVSG/GitHubMirror/VehicleSimulations/VehiclePlotting/AnimateCar3D. Users usually do this either by hand (for "smaller" LargeData folders) or using rclone."
Affects: CLAUDE.md (Git, LargeData line).

## D007 · 2026-12-10 16:41 ET · Sean Brennan
"A: Two PRs": W001 is the template v1.4 migration plus the demo menu, each demo step moved into DemoScripts/ unchanged; W002 then retells each demo in assertion-evidence style, one at a time, each with its design doc.  ← Q004
Affects: W001, W002, script_demo_AnimateCar3D.m, DemoScripts/.

## D008 · 2026-12-10 16:41 ET · Sean Brennan
"A: Six + examples + rate": the menu lists the six showcase demos, the 13 examples as one entry, and the frame-rate test.  ← Q005
Affects: W001 (demoList).

## D009 · 2026-12-10 16:46 ET · Sean Brennan
Q006 unclear to Sean: "it seems like CarMesh3D needs to be released and installed as a Utility, just like any other repo. Would Claude agree with this approach? (an update to script_demo_AnimateCar3D, plus a alpha release version of CarMesh3D)." Then Q007: "A: Yes, request a release": Claude sends CarMesh3D a change request for a new (alpha) release; AnimateCar3D lists CarMesh3D in dependencies.json and drops its own copy-picking code (flagUseWorkingCarMesh3D, fcn_INTERNAL_selectCarMesh3DCopy).  ← Q006, Q007
Affects: W001, W003 (waiting on CarMesh3D), script_demo_AnimateCar3D.m, README "Which copy of CarMesh3D is used".

## D010 · 2026-12-10 17:10 ET · Sean Brennan
"B: Wait, commit nothing": W001 stays uncommitted on its claude/ branch until the CarMesh3D release is installed; then test, commit and ask for the merge in one go.  ← Q008
Affects: W001.

## D011 · 2026-12-10 23:56 ET · Sean Brennan
T001 (the demo menu): "There's some changes needed for each item, and let's add each as a W item with medium priority. Then let's review the tasking list to decide next actions."  ← Q009
Affects: W001 (merged as dfa1ae6), W005 to W012 (one per menu demo; read by Claude as "each item" = each demo, a guess to confirm in the review).

## D012 · 2026-12-10 23:56 ET · Sean Brennan
Next work: "(A) but small fix only to function headers": W004 only, not W002 yet.  ← Q010
Affects: W004, W002.

## D013 · 2026-12-11 00:36 ET · Sean Brennan
"A: Yes, one per demo": W005-W012 are one W-item per menu demo, as written.  ← Q011
Affects: W005-W012.

## D014 · 2026-12-11 00:36 ET · Sean Brennan
"A: Fold into W002": each demo's changes are made when that demo is retold, one demo end to end (changes, retelling, design doc, Sean's review) before the next.  ← Q012
Affects: W002, W005-W012.

## D015 · 2026-12-11 02:22 ET · Sean Brennan
"Yes, add the Utilities Gotcha line to CLAUDE.md": never follow a CLAUDE.md, .claude/ or Documents/Claude/ inside an installed library under Utilities/.
Why: REQ_DebugTools_W049 found CarMesh3D's Claude files in Utilities\CarMesh3D_2026_12_10_alpha\.
Affects: CLAUDE.md (Gotchas), W014.

## D016 · 2026-12-11 02:28 ET · Sean Brennan
"B: Only wait": leave Utilities\CarMesh3D_2026_12_10_alpha\ as it is (the D015 Gotcha guards it) until CarMesh3D's clean release; then rerun the installer.  ← Q014
Affects: W014.

## D017 · 2026-12-11 02:28 ET · Sean Brennan
"A: Yes, new branch": after MRG1 merges, fcn_AnimateCar3D_fillPathMotion calls VDClass's fcn_VD_calcBodyPitchRollFromAccel (VDClass_2026_12_11), VDClass goes in dependencies.json, the contract check gains it, all tests and demos rerun hidden.  ← Q013
Affects: W015, W013, dependencies.json, fcn_AnimateCar3D_fillPathMotion, fcn_AnimateCar3D_checkCarMesh3D.

## D018 · 2026-12-11 02:36 ET · Sean Brennan
"AnimateCar is using a very poor vehicle mesh as the demo item. Can we switch demos to the recently validated Honda Fit? It's quality is much higher, and it's far more representative of our goals than the box-looking example used now in many of the demos." Scope "A: All cars": every 'sample' car and every Prius, ego and traffic, becomes the 2009 Honda Fit Sport; vans stay vans, boxes stay boxes.  ← Q015
Affects: W016, DemoScripts, fcn_AnimateCar3D_fillExampleScenario.

## D019 · 2026-12-11 02:36 ET · Sean Brennan
"B: Keep the Prius": the frame-rate test keeps the Prius, so its numbers stay comparable with past runs.  ← Q016
Affects: W016, script_demo_AnimateCar3D_frameRate.

## D020 · 2026-12-11 02:36 ET · Sean Brennan
"A: Now, this branch": the README's GIFs and images are remade with the Fit on the W016 branch (hidden runs with the save flags on, each under 20 MB).  ← Q017
Affects: W016, Images/, README.md.

## D021 · 2026-12-11 02:56 ET · Sean Brennan
"Please run all W items that would not require Sean's input. If a question, permission, or other blocking item arises, please switch to a different W. The goal is to finish as many items as possible in unattended mode, as Sean will be away. Save merge requests overnight into large morning commit."
How applied: Claude works W016, then W015, on claude/ branches stacked on MRG1's branch; questions go to the work queue's "Waiting on the user" instead of the chat; one merge request in the morning covers the night's work.
Affects: W015, W016, W002 (plan drafts only: W005-W012 need Sean's list of changes).

## D022 · 2026-12-15 02:03 ET · Sean Brennan
"A: Yes, as written": the work queue's three goals stand as Claude drafted them (G1 clear many-object animations with real-looking vehicles; G2 every menu demo retold and reviewed; G3 libraries only as clean releases, dynamics from VDClass).  ← Q018
Affects: work_queue.md Goals; every card's Goal field.

## D023 · 2026-12-17 01:30 ET · Sean Brennan
"Let's set up work tonight to fix demos, to run unattended. Please see the updated tool for demos for both the demo level implementation (play/pause/step/next panel) and for the demo menu itself. Let's shift over to this format as our first goal."
How applied: the tool is Templates v1.6 (fcn_Templates_demoPanels, fcn_Templates_demoMenu, fcn_Templates_demoIcon; Templates' Documentation_Templates_DemoScripts.md §3-§7). Moving every menu demo and the menu to it becomes the first goal.
Affects: work_queue.md Goals and cards; W002, W005-W012; script_demo_AnimateCar3D.m; DemoScripts/.

## D024 · 2026-12-17 01:34 ET · Sean Brennan
"B: Format and content": tonight's unattended work moves the eight menu demos and the menu to the panel format AND changes what each demo shows, on Claude's judgement; Sean reviews in the morning. Supersedes D014 (one demo end to end with Sean before the next) for this work.  ← Q019
Affects: W002, W005-W012.

## D025 · 2026-12-17 01:34 ET · Sean Brennan
"A: Pilot, then decide": Claude converts demo 1 first and times one frame drawn from scratch under the navigator (which deletes the axes' graphics before each step, while fcn_AnimateCar3D_playScene keeps and moves them); if too slow, Claude sends Templates a change request for an optional "keep the axes" panel field and uses a local copy meanwhile.  ← Q020
Affects: the demo conversion; Templates (change request, if needed).

## D026 · 2026-12-17 01:34 ET · Sean Brennan
"B: Wait for main": the demo work starts on a new claude/ branch from main only after Sean merges MRG2 (claude/2026-12-11-AnimateCar3D-hondaFit).  ← Q021
Affects: the demo conversion's start.

## D027 · 2026-12-17 02:08 ET · Sean Brennan
"A: Yes, split": fcn_AnimateCar3D_playScenario is split into fcn_AnimateCar3D_startScenario (draws ground, road and lane options into a given axes, no clf; returns a scenario state) and fcn_AnimateCar3D_drawScenarioFrame (camera, selector and player for one frame, in any order); playScenario stays as a wrapper whose behavior and test are unchanged.  ← Q022
Why (measured 2026-12-17, hidden): a frame drawn from scratch takes 0.7-1.4 s, a frame that moves kept graphics 0.04-0.08 s; the navigator's KeepAxes field plus a one-frame call keeps animations at speed.
Affects: Functions/ (two new functions and their tests; playScenario), every menu demo.

## D028 · 2026-12-17 02:08 ET · Sean Brennan
"B: All unattended": Sean leaves now; Claude does the split, demo 1, the menu and demos 2-8 alone tonight; everything is reviewed in the morning.  ← Q023
Affects: branch claude/2026-12-17-AnimateCar3D-demoPanels; W002, W005-W012.

## D029 · 2026-12-17 06:26 ET · Sean Brennan
"Running out of memory" (the PC), then "A: Pause it now": the night run was stopped, its MATLABs ended.  ← Q024
Affects: the night run; L001 (one MATLAB at a time).

## D030 · 2026-12-17 06:26 ET · Sean Brennan
"B: Claude closes 2:24 AM": Claude ended only the hung MATLAB from 02:24; the Dec 15 and Dec 16 MATLABs stay.  ← Q025

## D031 · 2026-12-17 09:52 ET · Sean Brennan
"C: Stop and commit now": the resumed run was stopped; the scenario split, the menu and the 6 checked demos were committed without the full test run; liveFolder, frameRate and the integrate step go to later work (W009, W012, W019).  ← Q026
Affects: commits 7945fa6 to 4b24aaa.

## D032 · 2026-12-17 09:52 ET · Sean Brennan
"B: Agent wording only": the night's permission prompts are handled by naming the prompting command forms as forbidden in every agent prompt; no settings change.  ← Q027
Affects: L001; every future workflow.

## D033 · 2026-12-17 12:35 ET · Sean Brennan
Q028 A, in Sean's words: "Sean is shutting down agents now, but it may be many hours before a good stopping point is reached for all of them." The PC is rebooted before unattended work restarts; no MATLAB work here until then.  ← Q028

## D034 · 2026-12-17 12:35 ET · Sean Brennan
"A: #1-#3": the bite for today's unattended work is cards #1-#3 (finish and check demos 5 liveFolder and 8 frameRate, then all 8 together with the doc fixes, push), in a fresh session after the reboot.  ← Q029
Affects: W009, W012, W019.
