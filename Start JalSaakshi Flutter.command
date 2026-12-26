#!/bin/zsh
cd "$(dirname "$0")/app/build/web"
open "http://localhost:4874"
exec python3 -m http.server 4874
