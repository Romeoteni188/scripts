#!/usr/bin/env bash

set -e

echo "╔════════════════════════════════╗"
echo "║      LIMPIEZA DE NIX           ║"
echo "╚════════════════════════════════╝"

before=$(du -sb /nix 2>/dev/null | awk '{print $1}')

echo
echo "Espacio usado antes:"
du -sh /nix

echo
echo "Eliminando generaciones antiguas y paquetes sin uso..."
nix-collect-garbage -d

after=$(du -sb /nix 2>/dev/null | awk '{print $1}')

freed=$((before - after))

echo
echo "Espacio usado después:"
du -sh /nix

echo
echo "╔════════════════════════════════╗"
echo -n "  Espacio liberado: "
numfmt --to=iec-i --suffix=B "$freed"
echo "╚════════════════════════════════╝"
