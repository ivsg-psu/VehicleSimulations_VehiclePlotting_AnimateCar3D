# Demo: path lines, the defaults and some options

*Script `DemoScripts/script_demo_AnimateCar3D_pathLines.m`. Menu option 7 of `script_demo_AnimateCar3D`. It shows how the display criteria (`fcn_AnimateCar3D_fillDisplayCriteria`) set the path lines that the selector (`fcn_AnimateCar3D_selectObjects`) lists in `displayList.Paths` and the scene player (`fcn_AnimateCar3D_playScene`) draws.*

## How to run it

After `script_demo_AnimateCar3D` has run once (it installs CarMesh3D and sets the path), type:
```
script_demo_AnimateCar3D_pathLines
```
It takes about 35 s. To open it at a panel, set `demoStartPanel` first: panel 3 is (a), the defaults; panel 4 is (b), the options.
```
demoStartPanel = 4; script_demo_AnimateCar3D_pathLines
```

## Panel by panel

The two animations have one step per 0.1 s of the scene, shown for 0.1 s, so they play at real time. The blue marks on the progress bar are the moments worth jumping to: the ego's first marker (2 s), the van's split (3 s), the ego's second marker (5 s) and the ego reaching full speed (6 s); a click near one lands on it, and the narration names the event for 2 s.

| Panel | What it shows (its claim) | What to notice |
|---|---|---|
| 1 of 5 | Goal: path lines show where each object has been (a trail) and where it will go (a preview), and a few display criteria change how they are drawn. The paths from above | The ego (blue) in the right lane; the van (red) ahead in the left lane splits at 3 s into three branches: keep its lane, move left, cut in. The ego's two marker places |
| 2 of 5 | Setup: the ego's speed rises from 8 to 14 m/s over 6 s, and its motion carries that speed (`PathColor`) and two markers (`PathMarker`) for its path line | The line's colors are the ones its path line takes: blue at 8 m/s, through purple, to red at 14 m/s |
| 3 of 5 (81 steps) | (a) With the default path lines, each object leaves only a trail: the van and its branches in the van's tint, the ego's trail turning from blue to red as it speeds up | The defaults plus `PathRoles={'ego'}`: without it the ego's path is not drawn (the van's branches are, by default). The circle marker appears on the trail behind the ego after 2 s |
| 4 of 5 (81 steps) | (b) With four options, each object also shows a thin preview of where it will go, the lines become ribbons with a center line, each branch gets its own color, and the markers show ahead too | Before 3 s the three branches' previews already fan out ahead of the van; the square marker (5 s) sits on the ego's preview before the ego gets there |
| 5 of 5 | Summary: the same scene, selector and player; only the display criteria changed. (a) left, (b) right, both at 4 s | (a) trails only, in one tint; (b) thin previews, ribbons, a color per branch, the square marker ahead |

## The idea

The selector lists, for every object it shows, its path line: a trail behind it and, if asked for, a preview ahead. The scene player draws them on the ground. How they look is set once, in the display criteria:

```
criteria = fcn_AnimateCar3D_fillDisplayCriteria(PathRoles={'ego'}, MarkerStyles=markerStyles);          % (a)
criteria = fcn_AnimateCar3D_fillDisplayCriteria(PathRoles={'ego'}, MarkerStyles=markerStyles, ...
    PathPreview='thin', PathLineType='ribbonAndLine', PathColorPolicy='branch', MarkerOn='both');      % (b)
```

A motion may carry its own path colors and markers, which come before the criteria's colors:

```
egoPath = struct('Instance','ego', 'Time',pathTime, 'Pose',pose, 'PathColor',pathSpeed, 'PathMarker',egoMarker);
markerStyles = {{'Marker','o','MarkerSize',8}, {'Marker','s','MarkerSize',12,'Color',[0.8 0 0.8],'MarkerFaceColor',[0.8 0 0.8]}};
```

`PathColor` is a value at each instant (here the speed), drawn through `PathColormap`; `PathMarker` is 0 for no marker, or the number of a style in `MarkerStyles`. Each frame is then the selector, then the player:

```
[displayList, selectorState] = fcn_AnimateCar3D_selectObjects(catalog, t, criteria, SelectorState=selectorState, Camera=axesHandle, MeshSet=meshSet);
playerState = fcn_AnimateCar3D_playScene(displayList, meshSet, PlayerState=playerState);
```

This scene is not a scenario structure (it has no road), so the demo calls these two itself, a frame at a time. The selector remembers each object's detail tier from frame to frame, so the demo keeps its memory after each frame played in order; a step back or a jump gives the same picture as playing forward (checked to 1e-6 in the hidden check). The animation panels keep their axes from step to step (`KeepAxes`), so a step only moves the vehicles and lines: about 0.06 to 0.11 s a frame in a hidden run.

## The picture

The summary (panel 5): the scene at 4 s, (a) the defaults on the left, (b) the options on the right.

![Panel 5: two 3D views of the same moment. Left: thin red trails behind the van and its three see-through branches, and a thin purple trail behind the blue ego. Right: wide ribbons; the van's branches orange, blue and purple with thin previews ahead; the ego's thin preview ahead carries a magenta square marker](../Images/DemoExplanation_pathLines_lastPanel.png)

## Try this

- In (b), draw the previews as wide as the trails: `PathPreview='same'`.
- Color every path by its family instead of by branch: `PathColorPolicy='family'`; or one color for all: `PathColorPolicy='fixed', PathColor=[0 0 0]`.
- Show only the last 2 s of each trail: `TrailSeconds=2`.

## Where it is tested

- The display criteria: `script_test_fcn_AnimateCar3D_fillDisplayCriteria`.
- The path lines in the display list: `script_test_fcn_AnimateCar3D_selectObjects`; drawn: `script_test_fcn_AnimateCar3D_playScene`.
- The panels, the marks and `KeepAxes`: `script_test_fcn_AnimateCar3D_demoPanels`.
- The demo itself: played through hidden, then stepped back through every panel, every mark and random steps, each compared with forward play (Claude's hidden check, 2026-12-17).
