# Demo: pedestrians at a crosswalk, and a parking gate that rises

*Script `DemoScripts/script_demo_AnimateCar3D_pedestriansGate.m`. Menu option 6 of `script_demo_AnimateCar3D`. It shows objects that have no vehicle mesh (pedestrians, a gate arm, posts, buildings: simple shapes from `fcn_AnimateCar3D_fillSimpleShape`) played with a car through `fcn_AnimateCar3D_buildCatalog`, `fcn_AnimateCar3D_selectObjects` and `fcn_AnimateCar3D_playScene`.*

## How to run it

After `script_demo_AnimateCar3D` has run once (it installs CarMesh3D and sets the path), type:
```
script_demo_AnimateCar3D_pedestriansGate
```
It takes about 45 s: three still panels of 6 s each and a 16 s animation at real time. To open it at the animation, set `demoStartPanel` first:
```
demoStartPanel = 3; script_demo_AnimateCar3D_pedestriansGate
```

## Panel by panel

The animation has one step per frame (0.1 s of scene time, shown for 0.1 s). The blue marks on its progress bar are the events; a click near one lands on it, and the step line names the event for 2 s.

| Panel | What it shows (its claim) | What to notice |
|---|---|---|
| 1 of 4 | Goal: a car, 7 pedestrians, a parking gate and 27 posts and buildings play in one 3D scene, through the same catalog, selector and scene player. The scene from above | The ego's path (blue; the dot is where its front stops), each pedestrian's walk (its color, arrow at the end), the crosswalk, the gate's arm (yellow) |
| 2 of 4 | Setup: every moving object is a list of times and poses written in the script; nothing reacts to anything else. The ego's speed, the pedestrians' place across the road, the gate arm's angle, over time | The ego's stop (4.5 to 6.5 s) and the gate's rise (11.2 to 12.6 s) are timed by hand; six pedestrians walk north, one south |
| 3 of 4 (161 steps) | The ego stops 2.1 m before the crosswalk while the pedestrians cross, and the gate's arm is fully up 1.1 s before the ego's front reaches it | Marks: brake lights on (1.5 s), the first pedestrian enters the ego's lane (1.8 s), stopped (4.5 s), moves off (6.5 s), the last pedestrian leaves the lane (7.3 s), the arm starts up (11.2 s), fully up (12.6 s), the ego's front at the gate (13.7 s). The step line counts the pedestrians drawn and those in the ego's lane |
| 4 of 4 | Summary: the ego's front stays out of the crosswalk while any pedestrian is in its lane, and passes the gate 1.1 s after the arm is up. The ego's front along the road over time | The ego moves off at 6.5 s, before the last pedestrian (walker 7) is out of its lane, but is still 1.3 m short of the crosswalk then |

## The idea

Every object, with or without a vehicle mesh, is one row of a scene list and one motion (times and poses). A pedestrian is a row with `role 'pedestrian'` and `meshID 'pedestrian'`; the gate arm is a row with `role 'movingItem'` and `meshID 'bar'`, whose pose includes its pitch; posts and buildings are a static scene. One catalog holds them all, and each frame the selector picks what to draw and the scene player draws it:

```
catalog = fcn_AnimateCar3D_buildCatalog(sceneList, Motions=motions, StaticScene=staticScene);
criteria = fcn_AnimateCar3D_fillDisplayCriteria(MaxDistance=200);
[displayList, selectorState] = fcn_AnimateCar3D_selectObjects(catalog, t, criteria, ...
    SelectorState=selectorState, Camera=axesHandle, MeshSet=meshSet);
playerState = fcn_AnimateCar3D_playScene(displayList, meshSet, PlayerState=playerState);
```

Only the car is drawn as a full mesh. The simple shapes go into one patch with the far boxes (measured in the hidden check: 1 near object, and 23 to 27 far ones while the pedestrians cross, fewer as the ego drives on; about 0.005 s in the player per frame), so a crowd costs little.

Nothing reacts: the margins at the crosswalk and the gate come from the timing written in the script. Change a pedestrian's start time, or the gate's times, and the player plays it back just the same, margin or not.

The animation panel keeps its axes between steps (`KeepAxes`): the road and crosswalk are drawn when the panel is entered, and each step only moves the objects. The selector remembers each object's detail tier from frame to frame, so its memory after every frame played in order is kept, and a jump replays the selector (without drawing) over the frames skipped, as `fcn_AnimateCar3D_drawScenarioFrame` does; a jump gives the same picture as playing forward. Measured in hidden runs: 0.08 to 0.14 s per step forward and 0.09 to 0.19 s per jump (median, with the navigator's own drawing; the higher numbers on a busy computer), so the animation plays at about real time, or a little slower.

## The picture

The summary (panel 4). Left, at the crosswalk (gray band): each pedestrian's time in the ego's lane, in its color, at its place in the crosswalk, and the ego's front (blue); the dot is where the last pedestrian leaves the lane. Right, the whole drive: the gate's arm down (yellow), rising (dotted), and the ego's front reaching the gate.

![Panel 4: left, distance along the road against time near the crosswalk: the ego's front rises, levels off at 33.4 m from 4.5 to 6.5 s, and enters the crosswalk band at 7.8 s, after all seven colored bars (pedestrians in the lane) have ended; right, the whole drive, the ego's front crossing the gate's line at 85 m after the arm has risen](../Images/DemoExplanation_pedestriansGate_lastPanel.png)

## Try this

- Start the north-bound walker later: in `walkerStarts`, change the last value from 0.2 to 1.5, and watch panel 4: the ego now reaches the crosswalk while that pedestrian is still in its lane (nothing reacts).
- Make the crowd larger: add rows to `walkerColors`, `walkerStarts` and `walkerX`; the step line's count and the player's far count grow, the time per frame hardly changes.

## Where it is tested

- Simple shapes: `script_test_fcn_AnimateCar3D_fillSimpleShape`.
- The catalog, selector and player: `script_test_fcn_AnimateCar3D_buildCatalog`, `script_test_fcn_AnimateCar3D_selectObjects`, `script_test_fcn_AnimateCar3D_playScene`.
- The panels, the marks and `KeepAxes`: `script_test_fcn_AnimateCar3D_demoPanels`.
- The demo itself: played through hidden, then stepped back through every panel, every mark and random steps, with a jump checked against forward play, and the GIF saving run on a copy (Claude's hidden check, 2026-12-17).
