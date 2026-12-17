# Demo: 13 example scenarios, each one call to fill and one to play

*Script `DemoScripts/script_demo_AnimateCar3D_examples.m`. Menu option 1 of `script_demo_AnimateCar3D`. It shows `fcn_AnimateCar3D_fillExampleScenario` and `fcn_AnimateCar3D_playScenario`, played a frame at a time through playScenario's two halves, `fcn_AnimateCar3D_startScenario` and `fcn_AnimateCar3D_drawScenarioFrame`.*

## How to run it

After `script_demo_AnimateCar3D` has run once (it installs CarMesh3D and sets the path), type:
```
script_demo_AnimateCar3D_examples
```
It plays every example at real time, about 10 minutes in all. To open it at one example, set `demoStartPanel` first: panel 3 is example 1, and panel `n + 2` is example `n`. For example 5, the mountain road:
```
demoStartPanel = 7; script_demo_AnimateCar3D_examples
```

## Panel by panel

Every example's panel has one step per frame, shown for its `TimeStep`, so it plays at real time. The blue marks on the progress bar are the moments worth jumping to (a turn signal or brake lights coming on, a stop); a click near one lands on it, and the narration names the event for 2 s.

| Panel | What it shows (its claim) | What to notice |
|---|---|---|
| 1 of 16 | Goal: two lines of code animate each of 13 examples. One tile per example, from above | The ego's path is blue, other road users' orange, the centerline options gray |
| 2 of 16 | Setup: each example is two lines, one to fill and one to play. Example 1 at its start | The coloured lines on the road are the centerline options; the camera sits behind and to the right of the ego |
| 3 of 16 (201 steps) | Example 1: a lane change to the left at a steady 15 m/s, the left signal on first | Mark: the left signal comes on (5.2 s), before the car moves over |
| 4 of 16 (341 steps) | Example 2: a steady 12 m/s on the curvy road; the front tires steer with each curve | No marks: nothing changes but the road's direction |
| 5 of 16 (320 steps) | Example 3: slowing for the curves with brake lights on, speeding up on the straights | Mark: the brake lights first come on (2.7 s) |
| 6 of 16 (341 steps) | Example 4: on hills and banked curves the ego rises, falls and leans with the road | The ground is drawn around the road; the camera rises and falls with the ego |
| 7 of 16 (313 steps) | Example 5: up and over a 2 km mountain road, down to about 6 m/s in the hairpins | Pitch and roll exaggerated 6 times; one frame per 0.5 s; mark: first braking |
| 8 of 16 (320 steps) | Example 6: example 3 at night, with headlights and taillights casting pools of light | The dark sky; the brake lights as it slows (mark) |
| 9 of 16 (116 steps) | Example 7: one lap of the race course, up to 18 m/s, braking for the corners | One frame per 0.5 s; mark: first braking, at 0.3 s (step 2), just after the start (it starts at 16 m/s, faster than the first corner allows) |
| 10 of 16 (116 steps) | Example 8: the same lap with hills and banked curves | The ego pitches and rolls with the surface; mark: first braking, at 0.3 s (step 2), as in example 7 |
| 11 of 16 (110 steps) | Example 9: following a lead car (red) 1.5 s behind | Marks: the lead brakes at 6 s, the ego 1.5 s later. The panel ends with the ego's motion (27.3 s); the lead's goes on 3 s more |
| 12 of 16 (78 steps) | Example 10: passing a slow car (gray) through the oncoming lane | Marks: the left signal (1 s), then the right signal (7.7 s) |
| 13 of 16 (98 steps) | Example 11: stopping 2 m before a crosswalk while a pedestrian crosses | Marks: brakes (2.1 s), stopped (6.7 s), moves off (10 s) |
| 14 of 16 (90 steps) | Example 12: straight through one junction, left at the next, a car coming the other way | The path uses the left-turn lane; marks: the left signal (9.3 s), then the brake lights for the turn (12 s) |
| 15 of 16 (137 steps) | Example 13: the camera swings around the ego from ahead-right to behind-right | `CameraSwing=[-10 -170]`, `CameraPitch='road'` |
| 16 of 16 | Summary: all 13 came from the same two calls. Each example's speeds over time | Steady in 1, 2, 4, 10, 13; slowing for curves and turns in 3, 5 to 8, 12; slowing for another road user in 9, stopping for one in 11 |

## The idea

An example scenario is a structure: the road (`Road`), the paths open from the start (`CenterlineOptions`), the objects (`SceneList`) and how each moves (`Motions`). One call fills it, a second plays it:

```
scenario = fcn_AnimateCar3D_fillExampleScenario('laneChange');   % fill
fcn_AnimateCar3D_playScenario(scenario);                         % play
```

Options change how it is played, not what happens: the time between frames, the camera, day or night.

```
scenario = fcn_AnimateCar3D_fillExampleScenario('curvyVaryingSpeed', TimeOfDay='night');
fcn_AnimateCar3D_playScenario(scenario);
scenario = fcn_AnimateCar3D_fillExampleScenario('curvyHills');
fcn_AnimateCar3D_playScenario(scenario, TimeStep=0.25, CameraSwing=[-10 -170], CameraPitch='road');
```

This demo plays each example a frame at a time, so the reader can step back or jump. `fcn_AnimateCar3D_playScenario` is two halves, and a demo panel calls them itself:

```
scenarioState = fcn_AnimateCar3D_startScenario(scenario, AxesHandle=demoAxes);     % the road, the ground, the camera
[scenarioState, frameInfo] = fcn_AnimateCar3D_drawScenarioFrame(scenarioState, k);  % the vehicles at frame k, in any order
```

The panels keep their axes from step to step (`KeepAxes`), so a step only moves the vehicles instead of drawing the scene again (about 1 s). Measured in a hidden run, a step forward takes about 0.1 s with the navigator's own drawing, a jump within an example 0.1 to 0.35 s; entering an example (setting up its scene) 1 to 3 s.

## The picture

The summary (panel 16): each example's speeds over time, the ego in blue and the other road users in orange, all on one speed scale.

![Panel 16: thirteen small plots of speed against time, one per example; the ego's speed is flat in examples 1, 2, 4, 10 and 13, dips for curves and turns in 3, 5 to 8 and 12, follows the lead car down to 5 m/s in 9, and drops to 0 at the crosswalk in 11](../Images/DemoExplanation_examples_lastPanel.png)

## Try this

- Play any example at night: in `exampleList`, give its fill options `{'TimeOfDay','night'}`.
- Give example 2 a random swinging camera: its play options `{'CameraSwing','random'}`.
- Look at a scenario before playing it: `scenario = fcn_AnimateCar3D_fillExampleScenario('passing', FigNum=1);` draws its scene and paths from above.

## Where it is tested

- The examples themselves: `script_test_fcn_AnimateCar3D_fillExampleScenario`.
- Playing a scenario: `script_test_fcn_AnimateCar3D_playScenario`; a frame at a time, in any order: `script_test_fcn_AnimateCar3D_startScenario` and `script_test_fcn_AnimateCar3D_drawScenarioFrame`.
- The panels, the marks and `KeepAxes`: `script_test_fcn_AnimateCar3D_demoPanels`.
- The demo itself: played through hidden, then stepped back through every panel, every mark and random steps (Claude's hidden check, 2026-12-17).
