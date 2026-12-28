# What's new

A pull request with a change users notice adds one file here, for example
`marker-reel.json`, instead of editing `whats_new.dart` and the ARB files:

```json
{
  "icon": "qr_code_2",
  "en": "Add a server by scanning its QR code.",
  "de": "Füge einen Server hinzu, indem du seinen QR-Code scannst."
}
```

- `icon`: the name of a Material icon (`Icons.<name>`).
- `en`, `de`: one sentence or two, on one line, without `{` or `}`.
- `highlight`: optional; `false` puts the line behind "Show more".

Before a release, bundle the files into one announcement, in a pull request
into `develop`:

```bash
python3 tool/release/whats_new.py bundle --title-en "…" --title-de "…"
flutter gen-l10n
```

The pull request from `develop` to `main` fails its check while files are left.
