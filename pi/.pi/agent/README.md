# Pi agent configuration notes

`settings.json` uses this package entry:

```json
"packages": [
  "git:github.com/JustinFirsching/pi-extensions@master"
]
```

This is intentional: I want to run the latest version of my own extensions from `master`, rather than wait for an npm release.

If switching to the published npm releases, replace the Git entry in the existing `packages` array with:

```json
"packages": [
  "npm:@justinfirsching/pi-stash",
  "npm:@justinfirsching/pi-queue-manager"
]
```

Those unpinned npm references select the latest published versions. Don’t configure the Git package and the individual npm packages together, or the same extensions may load twice.

`settings.json` is parsed as strict JSON, so keep comments in this file rather than inserting them into `settings.json` itself.
