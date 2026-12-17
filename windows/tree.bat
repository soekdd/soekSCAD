pushd "%~dp0.." || exit /b 1
if not exist "output\logs" mkdir "output\logs"
if not exist "output\kitchen\parts" mkdir "output\kitchen\parts"
openscad src/kitchen/_outputTree.scad  -o output/kitchen/parts/tree.stl >output/logs/tree.log
popd
