# ImL central configuration — schema v1 (M1.3)

Runtime configuration is independent of the source tree and wallpaper state:
`${XDG_CONFIG_HOME:-$HOME/.config}/iml-shell/settings.json`.

The source includes `config/settings.example.json`. A missing user file uses defaults; the shell does not create or rewrite a file until an explicit setting write. Existing invalid JSON, unknown fields, invalid values and unsupported schema versions retain the last good runtime sample (defaults at startup) and refuse writes until corrected. The v0 migration accepts an unversioned or schemaVersion=0 flat object containing volumeStep, brightnessStep and/or hoverCloseDelayMs; migration only occurs in memory until an explicit successful write. This is a new compatibility rule, not a claim that an earlier shipped schema existed.

| Key | Default | Valid range |
| --- | --- | --- |
| controls.volumeStep | 5 | integer 1–25 percent |
| controls.brightnessStep | 5 | integer 1–25 percent |
| behavior.hoverCloseDelayMs | 250 | integer 0–2000 milliseconds |

Volume and brightness steps apply to IPC/keybinding and slider wheel increments. Hover delay applies to ControlCenter and MediaCenter. Other UI behavior, Bridge, Hyprpaper and existing per-module state are unchanged.

On a running ImL instance:
```fish
bash scripts/iml-ctl settings get
bash scripts/iml-ctl settings set controls.volumeStep 10
bash scripts/iml-ctl settings get
bash scripts/iml-ctl settings reload
```

The set command returns accepted for an asynchronous write request, not proof of persistence. Inspect get afterwards for status and values. A save failure reports save-error and locks out additional writes until a successful reload. External edits are watched; reload is also available. Do not edit the file concurrently with a pending save. The file is written atomically via Quickshell FileView. Runtime/FileView testing is deferred; pure schema/logic fixtures run using `node tests/settings_schema.test.js`.

No graphical Settings UI yet; M1.3 provides the service and contract for that future UI.
