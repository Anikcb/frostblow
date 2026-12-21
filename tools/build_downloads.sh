#!/bin/zsh
# Builds the files that players download. Needs Godot 4.8 with its export templates, on a Mac.
# Run from the project folder:  zsh tools/build_downloads.sh
set -e
rm -rf build && mkdir -p build/windows build/mac/installer
godot --headless --path . --import
godot --headless --path . --export-release Windows build/windows/Frostblow.exe
godot --headless --path . --export-release Mac build/mac/Frostblow.zip
# The Mac installer: the app next to a shortcut to the Applications folder.
ditto -x -k build/mac/Frostblow.zip build/mac/installer
ln -s /Applications build/mac/installer/Applications
hdiutil create -volname Frostblow -srcfolder build/mac/installer -format UDZO -ov build/Frostblow-Mac.dmg
(cd build/windows && zip -9 ../Frostblow-Windows.zip Frostblow.exe)
rm -rf build/mac build/windows
ls -lh build
