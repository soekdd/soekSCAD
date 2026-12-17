@echo off & setlocal disabledelayedexpansion
set from=%1
set to=%2
set outDir=%3
pushd "%~dp0.." || exit /b 1
if not exist "output\logs" mkdir "output\logs"
if not exist "output\kitchen\%outDir%" mkdir "output\kitchen\%outDir%"
echo start part generation from %from% to %to%
for /l %%x in (%from%, 1, %to%) do (
  echo generating part %%x at %DATE:/=-% %TIME::=:%
  openscad src/kitchen/_outputPart.scad -D partNo=%%x -o output/kitchen/%outDir%/part%%x.stl >output/logs/part_%%x.log
)
popd
