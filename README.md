<p align="center">
  <img src="docs/icon.png" width="128" alt="Orbita icon">
</p>

<h1 align="center">Orbita</h1>

<p align="center">
  Your Claude Code usage limits in the macOS menu bar.<br>
  Session, weekly and per-model limits, each with its reset time.
</p>

<p align="center">
  <img src="docs/panel-dark.png" width="320" alt="Orbita panel in dark mode">
  <img src="docs/panel-light.png" width="320" alt="Orbita panel in light mode with elevated usage">
</p>

Orbita is a small native app (about 2 MB, about 14 MB of memory) that lives in
the menu bar and shows the same numbers as Claude Code's `/usage` command:

- **Session**: the rolling 5-hour window
- **Weekly**: all models
- **Weekly per model**: for example Fable
- When each one resets, as a countdown and as a time

The thin marker on each bar shows how much of the window has already passed.
If the filled part ends before the marker, you are using less than an even
pace would allow.

> Orbita is an independent project. It is not affiliated with or endorsed by
> Anthropic.

## Install

Requires macOS 14 or later. Pick one of the two ways below.

### Download the app

1. Download `Orbita-<version>.zip` from the
   [latest release](https://github.com/lucasAlmeidaSilveira/orbita/releases/latest),
   unzip it and move `Orbita.app` to `/Applications`.
2. Open it. macOS blocks the first launch because the app is not notarized
   by Apple (that requires a paid developer account).
3. Go to **System Settings → Privacy & Security**, scroll to the message about
   Orbita and click **Open Anyway**. This is needed only once.

If you prefer the terminal, this does the same as step 3:

```sh
xattr -dr com.apple.quarantine /Applications/Orbita.app
```

### Build from source

Needs Apple's Command Line Tools (`xcode-select --install`). Xcode is not
needed.

```sh
git clone https://github.com/lucasAlmeidaSilveira/orbita.git
cd orbita
Scripts/build-app.sh --install
```

This compiles the app, copies it to `/Applications` and opens it. Because the
app is built on your own Mac, macOS runs it without a Gatekeeper warning.

Click the ring in the menu bar, then **Connect to Claude Code**. You need to be
signed in to Claude Code with a Claude subscription on the same Mac.

To remove it: quit Orbita from its menu and delete `/Applications/Orbita.app`.

## How it works, and what it touches

- Claude Code stores its login in your macOS Keychain. After you click
  Connect, Orbita reads that item through `/usr/bin/security`, the same tool
  Claude Code uses to save it.
- It sends one `GET` request to `https://api.anthropic.com/api/oauth/usage`
  on each refresh (every 2 minutes by default, and when you open the panel).
- The access token is held in memory for the duration of that request. It is
  never written to disk, logged, or sent anywhere else.
- Orbita is read-only. It never refreshes or changes the login, so it cannot
  sign Claude Code out.

## Limitations

- The usage endpoint is not a documented public API. If Anthropic changes it,
  Orbita may stop showing data until it is updated. Unknown limit types are
  shown generically instead of breaking the app.
- Orbita does not renew the Claude Code login. If Claude Code has not run for
  a while its token expires; Orbita then shows the last known values with a
  notice, and recovers on its own the next time you use Claude Code.
- A limit whose reset time has passed is shown as empty until the next
  successful refresh.

## Settings

Open the `···` menu in the panel:

- Refresh interval (1, 2, 5 or 15 minutes)
- Which limit the menu bar ring follows (session, weekly, or the highest)
- Show or hide the percentage next to the ring
- Launch at login
- Disconnect

## Development

```
Sources/
  OrbitaCore/   domain model, credential reader, API client (no UI)
  OrbitaUI/     state, design tokens, SwiftUI views, localization
  Orbita/       the app: composition root only
  OrbitaDev/    developer tool (icon, snapshots, live fetch)
Tests/
  OrbitaCoreTests/
Resources/      Info.plist, icon, translations
Scripts/        build, test, icon
```

```sh
Scripts/test.sh                              # unit tests
swift run orbita-dev fetch                   # read live usage and print it
swift run orbita-dev snapshots /tmp/orbita   # render every panel state to PNG
Scripts/make-icon.sh                         # regenerate the icon after editing the logo
```

The UI depends on the `UsageProviding` protocol, so another data source can be
added without touching the views. New limit types returned by the API appear
automatically; give them a proper name in `LimitPresentation.swift`.

To add a language, copy `Resources/pt-BR.lproj`, translate the values and
rebuild.

## Em português

O Orbita mostra na barra de menus do Mac os limites de uso do Claude Code:
sessão de 5 horas, semana e semana por modelo, com a hora em que cada um
reinicia. A interface já vem traduzida para português.

Para instalar, baixe o `.zip` da
[última versão](https://github.com/lucasAlmeidaSilveira/orbita/releases/latest),
mova o `Orbita.app` para Aplicativos e abra. Na primeira vez o macOS bloqueia:
vá em **Ajustes do Sistema → Privacidade e Segurança** e clique em **Abrir Mesmo
Assim**. Outra opção é compilar com os três comandos da seção **Build from
source**, que não passa por esse bloqueio.

Depois clique no anel na barra de menus e em **Conectar ao Claude Code**.

## License

[MIT](LICENSE)
