#!/bin/bash
# Parse errors of every script, in one go.
G=../tools/godot/Godot_v4.8-stable_win64_console.exe
for f in scripts/*.gd; do timeout 60 $G --headless --path . --check-only --script res://$f 2>&1 | grep -aA1 "SCRIPT ERROR" | grep -av "Identifier not found: \(Fx\|Sfx\|Partida\)" | paste - - - | grep -a "$f" | cut -c1-220 & done; wait
