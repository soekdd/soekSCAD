pushd "%~dp0.." || exit /b 1
if not exist "output\kitchen\parts" mkdir "output\kitchen\parts"
openscad src/kitchen/_outputKitchen.scad -o output/kitchen/parts/kitchen.stl
popd
