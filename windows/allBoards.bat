pushd "%~dp0.." || exit /b 1
if not exist "output\logs" mkdir "output\logs"
if not exist "output\kitchen\boards" mkdir "output\kitchen\boards"
for /l %%x in (0, 1, 3) do (
  echo generating board... %%x
  openscad src/kitchen/_outputFront.scad -D material=%%x -o output/kitchen/boards/board%%x.stl >>output/logs/boards.log
)
popd
