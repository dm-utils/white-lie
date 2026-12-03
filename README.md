# White Lie

Hide and seek in the harbour: hiders become a prop (a barrel, a crate, a buoy), seekers have two and a half minutes
to find them. Stand still and you look like the real thing; move and you give yourself away.

Godot 4.7.2 (GDScript), deterministic integer simulation, online play through a relay with rollback.
Runs on the web, Windows and Android; an iOS preset (landscape on both sides, privacy data declared) is in place for TestFlight.

Android test app: `nl.steefbeest.whitelie.debug`, label "White Lie test", from https://play.white-lie.steefbeest.nl/android.apk.
It installs next to the old test app (`com.st33f.whitelie`, label "White Lie"), which no longer updates; local progress
does not move to the new app. Sign in in the new app to get the cloud profile back; uninstall the old app when done with it.

- Run the tests: `godot --headless --path . res://tests/run_tests.tscn -- --no-crash-reports --no-network`
- Bot balance: `godot --headless --path . res://tests/hide_balance.tscn -- --sessions=60`
- Debug entry: `godot --path . -- --scene=hide --seed=123` (web: `index.html?scene=hide&seed=123`)
- Generated content (never edit the output by hand): `tools/gen_haven.py` (map), `tools/art/props.py` (props),
  `tools/art/tiles.py` (ground atlas), `tools/audio/sfx.py` (sounds)

© ST33F. All rights reserved: the source is visible, it is not open source.
