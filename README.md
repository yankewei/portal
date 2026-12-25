My personal homepage based on the [Fumadocs](https://github.com/fuma-nama/fumadocs)

## Playground

The `/play/` gallery hosts browser-only editions of Douyin H5 projects. To refresh the checked-in static bundles, run after installing dependencies:

```sh
bash scripts/import-playground.sh /path/to/hotpot/hotpot /path/to/twin-cats-douyin/xiaozhan/.local/双猫开饭
pnpm run build
```

The second argument is the existing generated H5 project, not the native mini-game. The importer bundles only allowlisted game modules and frontend assets; the browser host uses local storage and HTML audio instead of Douyin accounts and cloud archives. Never commit the original SDK, CLI state, credentials, or private backend. The distributed browser JavaScript is public, as with any web application.
