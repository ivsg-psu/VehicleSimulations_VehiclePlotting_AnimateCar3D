# Demo: a confederate with branches, and the ego's responses

*Script `DemoScripts/script_demo_AnimateCar3D_confederate.m`. Menu option 3 of `script_demo_AnimateCar3D`. It shows the pipeline under the examples: `fcn_AnimateCar3D_loadSceneList` (branches and `respondsTo`), `fcn_AnimateCar3D_buildCatalog`, `fcn_AnimateCar3D_fillDisplayCriteria`, `fcn_AnimateCar3D_selectObjects` and `fcn_AnimateCar3D_playScene`.*

## How to run it

After `script_demo_AnimateCar3D` has run once (it installs CarMesh3D and sets the path), type:
```
script_demo_AnimateCar3D_confederate
```
It takes about a minute: four still panels of 6 s each and 9 s of animation, one step per 0.1 s of the scene, which plays slower than real time (after the splits a step takes about 0.2 to 0.35 s to draw). To open it at the animation after the splits (panel 4), set `demoStartPanel` first:
```
demoStartPanel = 4; script_demo_AnimateCar3D_confederate
```

## Panel by panel

A confederate van comes toward the ego's road. At 2.5 s it splits into three maneuvers; at 3 s the ego splits into three responses, each linked to the maneuver it answers. The animation (panels 3 and 4) has one step per 0.1 s of scene time. The blue marks on panel 4's progress bar are the moments worth jumping to; a click near one lands on it, and the narration names the event for 1 s.

| Panel | What it shows (its claim) | What to notice |
|---|---|---|
| 1 of 6 | Goal: one scene can play several futures at once: a van that may stop, cross or turn onto the road, and an ego that answers each. Every path from above | The ego's path before its split is dark gray and the van's red. After the split each pair has one color: the van's maneuver is dashed and the ego's response solid. The black dots are the split points (3.0 s and 2.5 s) |
| 2 of 6 | Setup: the eight objects are eight rows of one scene list. `branchOf` names a branch's parent, and `respondsTo` pairs each ego response with a van maneuver. The scene at 0 s | The two code lines (scene list, then catalog). The van is drawn in full like the ego (`FixedTiers`). The colored cubes and the two large blocks are the static scene |
| 3 of 6 (25 steps) | Until 2.5 s there is one future: the ego drives along the road at 10 m/s while the van (tinted red: the confederate) comes toward it at 8 m/s, square to the road | The camera stands still. Each step runs the selector and moves the vehicles. The narration gives the selector and player calls |
| 4 of 6 (66 steps) | From 2.5 s the van plays all three maneuvers at once, and from 3 s the ego plays its three responses | Pairs share a color: green `van_stops` / `ego_carryOn`, orange `van_crosses` / `ego_brake`, purple `van_turns` / `ego_swerve`. The branches are see-through and leave trails. Marks: the van's split and brake lights (2.5 s), the ego's split and brake lights (3.0 s), `ego_swerve` starts to steer (3.4 s), `van_stops` stopped (4.1 s), `van_turns` starts to steer (4.4 s), `ego_brake` stopped (4.7 s), `van_crosses` in the ego's lane (5.4 s) |
| 5 of 6 | Each ego response keeps at least 18 m (rear axle to rear axle) from the van maneuver it answers. Carrying on regardless would come within 8.6 m of the crossing van | Distance over time for each pair (solid) and for carrying on against crossing (dashed gray). Braking stops at x = 38.3 m, 32 m before the van's crossing line. Moving left ends 22 m behind the turned van, one lane to its left |
| 6 of 6 | Summary: one scene list, one catalog and one selector-and-player loop showed three van maneuvers and three ego responses side by side, each pair in its own color | The speeds. The van stops by 4.1 s or holds 8 m/s. The ego carries on at 10 m/s, brakes to a stop by 4.7 s, or slows to 8 m/s while it moves left |

The numbers in panels 5 and 6 are computed from the motions when the script runs, not typed in.

## The idea

A branch is one row of the scene list. `branchOf` names its parent and `branchID` numbers it. On an ego branch, `respondsTo` names the confederate branch it answers. The motions are kept separately, one per instance:

```
sceneRows = struct('instance', {'ego','ego_carryOn','ego_brake','ego_swerve','van','van_stops','van_crosses','van_turns'}, ...
    'role', {'ego','ego','ego','ego','confederate','confederate','confederate','confederate'}, ...
    'meshID', {carID, carID, carID, carID, vanID, vanID, vanID, vanID}, ...
    'branchOf', {'','ego','ego','ego','','van','van','van'}, 'branchID', {0,1,2,3,0,1,2,3}, ...
    'respondsTo', {'','van_stops','van_crosses','van_turns','','','',''}, ...
    'color', {[],green,orange,purple,[],green,orange,purple});
sceneList = fcn_AnimateCar3D_loadSceneList(sceneRows);
catalog = fcn_AnimateCar3D_buildCatalog(sceneList, Motions=motions, StaticScene=staticScene);
criteria = fcn_AnimateCar3D_fillDisplayCriteria(MaxDistance=250, FixedTiers={'ego','near'; 'confederate','near'}, BranchAlpha=0.55);
```

Each frame is two calls. The selector picks what to draw and how finely, and the player moves it, keeping its graphics from the frame before:

```
[displayList, selectorState] = fcn_AnimateCar3D_selectObjects(catalog, t, criteria, SelectorState=selectorState, Camera=axesHandle, MeshSet=meshSet);
playerState = fcn_AnimateCar3D_playScene(displayList, meshSet, PlayerState=playerState);
```

By default the criteria draw every branch (`FlagAlwaysShowBranches`) and stop drawing a parent once it splits (`FlagHideParentAtSplit`). Each branch is see-through (`BranchAlpha`) and leaves a trail in its color from the split point (`FlagBranchPaths`).

The panels keep their axes from step to step (`KeepAxes`), so a step only moves the vehicles. The selector remembers each object's tier from the frame before. To make any frame match playing forward, the demo keeps the selector's state after each frame. A jump ahead first runs the selector over the frames it skipped, without drawing them (`fcn_INTERNAL_drawSceneStep`). Measured in a hidden run:

| What | Time |
|---|---|
| A step forward before the splits | about 0.11 to 0.16 s |
| A step forward after the splits | about 0.2 to 0.35 s (six see-through vehicles and their trails) |
| A jump within a panel | about 0.2 to 0.3 s |

## The picture

The summary (panel 6) shows the speeds over time: the van's maneuvers on the left and the ego's responses on the right, each in its pair's color. The parents are red (the van) and dark gray (the ego).

![Panel 6: two plots of speed against time. Left, the van: red at 8 m/s until 2.5 s, then van_stops (green) falls to 0 by about 4.1 s while van_crosses (orange) and van_turns (purple) hold 8 m/s. Right, the ego: dark gray at 10 m/s until 3 s, then ego_carryOn (green) holds 10 m/s, ego_brake (orange) falls to 0 by about 4.7 s, and ego_swerve (purple) slows to 8 m/s by about 4.3 s](../Images/DemoExplanation_confederate_lastPanel.png)

## Try this

- Draw the parent at the split too: in the script's criteria, add `FlagHideParentAtSplit=false`.
- Show where each branch is going as well as where it has been: add `PathPreview='thin'` to the criteria.
- Make the branches solid: set `BranchAlpha=1`. The pairs are then told apart only by color.

## Where it is tested

- The scene list with branches and `respondsTo`: `script_test_fcn_AnimateCar3D_loadSceneList`.
- The catalog: `script_test_fcn_AnimateCar3D_buildCatalog`.
- The criteria, the selector and its memory between frames: `script_test_fcn_AnimateCar3D_fillDisplayCriteria`, `script_test_fcn_AnimateCar3D_selectObjects`.
- The player: `script_test_fcn_AnimateCar3D_playScene`.
- The panels, the marks and `KeepAxes`: `script_test_fcn_AnimateCar3D_demoPanels`.
- The demo itself was checked by Claude in a hidden run (2026-12-17). The checks:
  - it played through, then stepped back through every panel, every mark and 10 random steps;
  - a jump gives the same vehicle poses as playing forward;
  - the GIF made with `flagSaveGifs` matches the committed one.
