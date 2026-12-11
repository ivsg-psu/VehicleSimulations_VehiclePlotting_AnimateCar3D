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
