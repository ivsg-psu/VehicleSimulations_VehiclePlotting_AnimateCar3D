# Demo: one vehicle splitting into ten decision branches

*Script `DemoScripts/script_demo_AnimateCar3D_branching.m`. Menu option 2 of `script_demo_AnimateCar3D`. It shows the two lowest layers of AnimateCar3D: a display list built straight from the motions (`fcn_AnimateCar3D_fillDisplayList`) and the scene player (`fcn_AnimateCar3D_playScene`), with no catalog or selector. The motions come from `fcn_AnimateCar3D_fillBranchMotions`.*

## How to run it

After `script_demo_AnimateCar3D` has run once (it installs CarMesh3D and sets the path), type:
```
script_demo_AnimateCar3D_branching
```
It takes about 30 s: three still panels of 6 s each and a 6 s animation at real time. To open it at the animation (panel 3), set `demoStartPanel` first:
```
demoStartPanel = 3; script_demo_AnimateCar3D_branching
```

## Panel by panel

The ego drives straight at 8 m/s. At 2 s it splits into ten branches, each easing into its own steady turn, from a hard left (radius 16 m) to a hard right. The animation (panel 3) has one step per 0.1 s of scene time, 61 steps. The two blue marks on its progress bar are the split (step 21, 2.0 s) and the end of the steering ramp (step 29, 2.8 s); a click near one lands on it.

| Panel | What it shows (its claim) | What to notice |
|---|---|---|
| 1 of 4 | Goal: one vehicle can be drawn as ten possible futures at once: it drives straight for 2 s, then splits into ten branches, from a hard left to a hard right. Every path from above | The ego's path is dark gray up to the split (black dot). Each branch has its color, blue (hard left) to red (hard right). The chosen branch 4 is thicker |
| 2 of 4 | Setup: each step is one display list, built straight from the motions, and the scene player draws whatever the list holds. The scene at 0 s | The two calls of each step. Every car is a 2009 Honda Fit Sport, drawn in full (tier `'near'`). The car is in view at 0 s (it was not in the old GIF, W006) |
| 3 of 4 (61 steps) | The ego drives straight at 8 m/s for 2 s, then splits into 10 branches at once, each starting exactly at its pose | Branches are see-through except branch 4 (a gentle left, solid). Each leaves a line on the ground. The step line gives the time, the speed, and what the player drew new or reused at that step |
| 4 of 4 | Summary: one display list a step, built straight from the motions, drew the ego and then its 10 branches with one scene player, every vehicle in view from the first step | Heading and steering over time. Every branch ramps its steering in over 0.8 s, then holds it, so its heading turns at a steady rate: by 6 s from 103 degrees left (branch 1) to 103 degrees right (branch 10) |

The numbers in the narration (speed, radius, ramp time, end headings) are computed from the motions when the script runs, not typed in. The branch settings are one EDIT HERE block at the top of the script.

## The idea

The motions are one call. The parent (`ego`) runs from 0 to the split; each branch (`ego_branch1` to `ego_branch10`) starts at the parent's last pose:

```
branchMotions = fcn_AnimateCar3D_fillBranchMotions(NumBranches=10, SplitTime=2, Duration=6, Speed=8, MaxCurvature=1/16, VehicleSpec=carSpec);
```

Each step is two calls. The first builds the display list for time `t`: before the split one row (the ego), after it one row per branch, each with its pose, wheel spin and steer angles, color and opacity. The second draws it, keeping the graphics from the step before:

```
displayList = fcn_AnimateCar3D_fillDisplayList(Time=t, Instance={branches.Instance}, MeshID=carID, Pose=poses, WheelSpin=spins, SteerAngle=steers, Color=branchColors, Alpha=branchAlpha);
playerState = fcn_AnimateCar3D_playScene(displayList, meshSet, PlayerState=playerState);
```

The player keeps an object's graphics by its instance name. When the ego leaves the list at the split, its graphics are hidden, then handed to the first branch that arrives with the same mesh and tier: a fresh player draws 9 cars new and reuses 1 there. Hidden graphics are kept for reuse (120 steps by default), so stepping back and forward through the split draws nothing new; the step line shows this.

The animation panel keeps its axes from step to step (`KeepAxes`), so a step only moves the vehicles and the path lines. There is no selector, so nothing else is remembered between steps: a jump gives the same picture as playing forward (checked to 1e-6 on the vehicles' transforms).

The camera stands still. Its view angle is fitted to every point of every path, with the car's size around each point, and it turns so the paths sit in the middle of the plot (`fcn_INTERNAL_fitCamera`). The old camera pointed about 34 degrees away from the ego's start, outside its 25-degree view, so the first second showed no car (work-queue card #6, W006).

Measured in a hidden run (2026-12-17):

| What | Time |
|---|---|
| A step forward before the split (one car) | about 0.08 s |
| A step forward after the split (ten see-through cars and their lines) | about 0.10 s |
| A jump within the animation | about 0.11 s (median), up to 0.34 s |

## The picture

The summary (panel 4) shows each branch's heading (left) and steering (right) over time. The ego is dark gray up to the split at 2 s; each branch is in its color, the chosen branch 4 thicker. The dotted lines are the split (2 s) and the end of the steering ramp (2.8 s).

![Panel 4: two plots against time from 0 to 6 s. Left, heading: zero until 2 s, then ten lines fanning out, each turning at a steady rate after 2.8 s, from +103 degrees (branch 1, blue) to -103 degrees (branch 10, red). Right, steer angle: zero until 2 s, a straight ramp to 2.8 s, then flat, from +8.9 degrees (branch 1) to -8.9 degrees (branch 10); branch 4 is thicker at +3 degrees](../Images/DemoExplanation_branching_lastPanel.png)

## Try this

- Make the branches solid: in the script, set `branchAlpha(:) = 1`. Only the colors then tell them apart.
- Split into fewer, wider-spread branches: set `numBranches = 5` and `maxCurvature = 1/10` in the EDIT HERE block. The camera refits itself to the new paths.
- See the player's reuse: in panel 3, step to 1.9 s, then one step forward. The step line says what was drawn new and what was reused.

## Where it is tested

- The branch motions: `script_test_fcn_AnimateCar3D_fillBranchMotions`.
- The display list: `script_test_fcn_AnimateCar3D_fillDisplayList`.
- The player, with its reuse of hidden graphics: `script_test_fcn_AnimateCar3D_playScene`.
- The panels, the marks and `KeepAxes`: `script_test_fcn_AnimateCar3D_demoPanels`.
- The demo itself was checked by Claude in a hidden run (2026-12-17). The checks:
  - it played through, then stepped back through every panel, both marks and 10 random steps;
  - at every step of the animation, every car's box lies inside the plot box, seen through the axes' own camera;
  - a jump gives the same vehicle poses as playing forward;
  - at the split a fresh player draws 9 new and reuses 1;
  - GIF saving (`flagSaveGifs`) still runs, writing 61 frames, with the car in the first one. It was run on a copy writing to a scratch folder, so the README's GIF was not remade.
