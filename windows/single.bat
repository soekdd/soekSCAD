echo off
SETLOCAL DISABLEDELAYEDEXPANSION
set outDir=single
set part=32

"%~dp0partLoop.bat" %part% %part% %outDir%
