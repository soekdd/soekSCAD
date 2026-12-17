#!/bin/bash
# Force quit all OpenSCAD processes owned by the current user, including GUI sessions.
exec pkill -KILL -i -x -u "$UID" openscad
