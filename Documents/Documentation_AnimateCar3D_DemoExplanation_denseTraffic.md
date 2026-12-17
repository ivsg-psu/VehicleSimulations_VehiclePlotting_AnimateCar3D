# Demo: dense traffic from one file, with a panning camera

*Script `DemoScripts/script_demo_AnimateCar3D_denseTraffic.m`. Menu option 4 of `script_demo_AnimateCar3D`. It shows `fcn_AnimateCar3D_loadTrafficFile` (many vehicles from one file), the selector `fcn_AnimateCar3D_selectObjects` (what to draw, and at which detail) and the scene player `fcn_AnimateCar3D_playScene` (drawing it, moving what was drawn before).*

## How to run it

After `script_demo_AnimateCar3D` has run once (it installs CarMesh3D and sets the path), type:
```
script_demo_AnimateCar3D_denseTraffic
```
It loads the meshes and the traffic, chooses what to draw at every frame (about 20 s in all, before the figure opens), then plays four panels, about 50 s (the animation's 301 frames take about 0.1 s each to draw, so its 15 s of scene time play in about 30 s). To open it at the panning camera, set `demoStartPanel` first:
```
demoStartPanel = 3; script_demo_AnimateCar3D_denseTraffic
```

## Panel by panel

| Panel | What it shows (its claim) | What to notice |
|---|---|---|
| 1 of 4 | Goal: of the 300 vehicles in one traffic file, only those the camera sees need drawing, each at the detail its size on screen calls for. The road from above at t = 7.4 s, Y stretched | Gray: out of view, not drawn. Yellow: merged into shared patches. Orange: a simpler mesh. Blue: the ego, in full detail. Black: the camera and the left and right edges of its view. At that moment 147 vehicles are drawn, the ego included: 1 in full detail, 9 simpler, 137 merged |
| 2 of 4 | Setup: all 300 vehicles come from one long-format file, one row per vehicle every 0.5 s (9300 rows; a size for the 36 trucks). Each vehicle's X over time | Green lines rise (the one lane going the ego's way), gray lines fall (the two lanes coming the other way). The ego (blue, 13 m/s) climbs faster than the view's center (dashed, 6 m/s), so it overtakes the camera |
| 3 of 4 (301 steps) | The camera pans at 6 m/s while the ego drives at 13 m/s: the ego enters the view at the left (t = 0.8 s), passes its center (t = 7.4 s), and is still in view when the file ends (t = 15 s), 37% of the way from the center to the right edge | Marks: the ego entering the view (step 16), and passing its center (step 148). The step line gives the time, the ego's speed and how many vehicles are drawn at each detail (the ego included). The colored cubes are fixed landmarks 20 m apart, so the panning shows |
| 4 of 4 | Summary: at no step were more than 156 of the 301 vehicles (the 300 in the file and the ego) drawn, and only the ego was drawn in full detail (no traffic vehicle comes close enough to the camera to need it) | 112 to 156 drawn at each step; 6 to 18 with a simpler mesh (the limit is 40); 95 to 141 merged into two shared patches, which cost two graphics objects however many they hold |

## The idea

The traffic is one table in "long" format: one row per vehicle per time step (`id, time, X, Y, yaw`, and `length, width, height` for a vehicle drawn as a box). One call reads it all:

```
[trafficList, motions] = fcn_AnimateCar3D_loadTrafficFile(trafficFile, MeshID=carID);
catalog = fcn_AnimateCar3D_buildCatalog(sceneList, Motions=motionsWithEgo, StaticScene=staticScene);
criteria = fcn_AnimateCar3D_fillDisplayCriteria(MaxDistance=250);
```

Then, each step, the selector decides what the camera sees and at which detail, and the player draws it, moving the graphics it drew the step before:

```
[displayList, selectorState] = fcn_AnimateCar3D_selectObjects(catalog, t, criteria, SelectorState=selectorState, Camera=gca, MeshSet=meshSet);
playerState = fcn_AnimateCar3D_playScene(displayList, meshSet, PlayerState=playerState);
```

Detail goes by size on screen: an object larger than 105 pixels gets the full mesh (wheels, lights), the next largest up to 40 get a simpler mesh, and the rest are merged into shared patches. The ego is always drawn in full detail.

This demo runs the selector for every frame first, in order, with the camera given as a structure (its position, target, view angle and the plot's size, 608 x 296 pixels), and keeps each frame's display list. The panel then only points the camera and moves the vehicles to the frame's list, so the reader can step back or jump. Measured in a hidden run: a step forward or back takes about 0.1 s (with the navigator's own drawing), a jump 0.1 to 0.25 s, entering the panel (setting up the ground and the player) about 0.6 to 0.9 s.

## The picture

The summary (panel 4): left, the vehicles drawn at each step against the 300 in the file; right, the vehicles drawn at each detail, with the two marks as dotted lines.

![Panel 4: two plots against time. Left: a dashed line at 300 vehicles in the file, and the vehicles drawn, between about 110 and 155. Right: the vehicles merged into shared patches (about 95 to 140), with a simpler mesh (about 6 to 18), and in full detail (1, the ego)](../Images/DemoExplanation_denseTraffic_lastPanel.png)

## Try this

- Slow the ego's crossing: in the settings, set `cameraSpeed = 9;`. The ego then enters at 1.4 s and reaches the view's center only at 12.8 s. The narration, the marks and the goal panel's moment are worked out from the data, so they follow (checked in a hidden run). At `cameraSpeed = 13;` the camera keeps pace with the ego, which then stays just outside the view's left edge, and the panel says so.
- Draw more vehicles in full detail: give `fcn_AnimateCar3D_fillDisplayCriteria` a smaller `TopScreenSize` than its 105 pixels (for example `TopScreenSize=40`, still above `MergeBelowSize`, 37), and watch the "in full detail" count of the step line (not tried in a hidden run).

## Where it is tested

- Reading the file: `script_test_fcn_AnimateCar3D_loadTrafficFile`.
- Choosing what to draw: `script_test_fcn_AnimateCar3D_selectObjects`; drawing it: `script_test_fcn_AnimateCar3D_playScene`.
- The panels, the marks and `KeepAxes`: `script_test_fcn_AnimateCar3D_demoPanels`.
- The demo itself: played through hidden, then stepped back through every panel and every frame of the animation, jumped to the first and last frames, every mark and 10 random frames, and checked that a frame reached by jumps looks the same as the frame drawn fresh (Claude's hidden check, 2026-12-17).
