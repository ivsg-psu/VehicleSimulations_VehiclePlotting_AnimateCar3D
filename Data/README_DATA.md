# Data

Inputs for the AnimateCar3D demos and tests:

- `staticScene_cubeGrid.csv`: the static scene used in the demos (210 colored 2 m cubes on a 20 m grid, off the road, and five buildings); read with `fcn_AnimateCar3D_loadStaticScene`
- `traffic_fourLaneRoad.csv`: 300 vehicles on a four-lane road, 15 s at 2 Hz, in the long traffic format (`id, time, X, Y, yaw, length, width, height`); read with `fcn_AnimateCar3D_loadTrafficFile`. Written by `DemoScripts/script_demo_AnimateCar3D_denseTraffic.m` if missing.
- `frameRate_results.csv`: the timing results written by `DemoScripts/script_demo_AnimateCar3D_frameRate.m` when its `flagSaveResults` is true (see "Frame rate" in the main README)
- `answersSoFar_AnimateCar3D_demo.mat` (if present): the demo menu's memory of which demos were shown; git-ignored, one per computer

The formats are described under "Input files" in the main README; the files of a watched folder for live use (`<instance>.csv`, traffic files, `sceneList.csv`, `displayCriteria.txt`) under "Live use". The live demo writes its watched folder in the system's temporary folder, not here. Vehicle meshes are not kept here: they come from the CarMesh3D library's `Data` folder (installed in `Utilities`; see "Dependencies" in the main README).
