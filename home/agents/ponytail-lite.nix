{
  lib,
  ponytail,
}: let
  raw = lib.replaceStrings ["\r\n"] ["\n"] (builtins.readFile "${ponytail}/skills/ponytail/SKILL.md");
  parts = lib.splitString "---" raw;
  body =
    if builtins.length parts >= 3 && builtins.head parts == ""
    then lib.trim (lib.concatStringsSep "---" (builtins.tail (builtins.tail parts)))
    else lib.trim raw;
  keepLine = line:
    builtins.match ''\|[[:space:]]*\*\*(full|ultra)\*\*[[:space:]]*\|.*'' line
    == null
    && builtins.match ''-[[:space:]]*(full|ultra):[[:space:]]*".*'' line == null
    && !lib.hasInfix "`/ponytail " line;
  filtered = lib.concatStringsSep "\n" (builtins.filter keepLine (lib.splitString "\n" body));
in
  lib.replaceStrings ["# Ponytail\n" "\n\n\n"] ["# Ponytail (lite)\n" "\n\n"] filtered
