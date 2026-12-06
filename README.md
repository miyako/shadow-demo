# Shadow Lab — a 4D demo for `miyako/shadow`

**English** | [日本語](README.ja.md)

An interactive 4D form that drives [`miyako/shadow`](https://github.com/miyako/shadow) —
the 4D component that wraps the Rust `shadow-cli` for generating six kinds of image
shadow — and shows exactly what the component returns on every press.

![Shadow Lab running](Documentation/images/shadowlab-runtime.png)

## What the demo shows

| Point of interest | Where it shows up |
| --- | --- |
| Six shadow types: `drop`, `contact`, `curved`, `long`, `perspective`, `inner` | `TYPE` dropdown, six-node preset gallery along the bottom (a reference sheet, not a click target) |
| Parameter plumbing — the ruler sliders only exist to write numbers into the same options object the CLI receives | `BLUR σ`, `OPACITY`, `OFFSET`, `ANGLE`, `DEPTH`, `SHADOW COLOUR` |
| Two passes per press: a composite and the shadow layer on its own | stage picture and the `SUBJECT (alpha)` / `SHADOW LAYER` previews |
| The envelope, not a black box: `ok`, `width`, `height`, timings, and the options JSON that was sent | `WHAT THE COMPONENT RETURNED` panel |
| A component error is data, not a dialog: `type: glow` returns `{ok:false; error:{code:"E_ARGS"; message}}` | `Break it` |
| Every press costs a process launch — the demo reports the wall time instead of hiding it | status line |
| Presets behave like a guided tour | `Auto tour`, `Random`, `SET TIMER` |
| Appearance: the chrome follows the system light/dark setting, the render stage does not | `Project/Sources/styleSheets.css`, explained below |

The form is a fixed 1160 × 780 window, and its UI text is English only (the underlying
data — shadow names and option keys — is CLI vocabulary and is not translated).

## Appearance

The window chrome follows the macOS light/dark setting: `Project/Sources/styleSheets.css`
defines the page, card, caption and field colours in a `prefers-color-scheme` pair, and the
form's `colorScheme` property is left unset so 4D follows the system. 4D decides which
branch applies **when the form opens**, so a change of appearance takes effect the next
time the form is opened, not while it is on screen.

Two surfaces are deliberately pinned light in both appearances, because the thing on them
is a near-black shadow that has to be judged:

- the render stage (`#FFFFFF`) — a dark chrome around a dark shadow would hide the very
  thing the demo measures;
- the six gallery thumbnails — each is rendered with `background: #FFFFFF`, so the plate
  travels with the picture instead of depending on the panel behind it.

| Light appearance | Dark appearance |
| --- | --- |
| ![Shadow Lab in light appearance](Documentation/images/shadowlab-runtime.png) | ![Shadow Lab in dark appearance](Documentation/images/shadowlab-runtime-dark.png) |

## Requirements

- 4D 21.x (developed and verified on 21.2 LTS 100694 and 21.3 LTS 100715)
- `tool4d` from the same installation for the headless self test

## Run it in the IDE

```bash
git clone https://github.com/miyako/shadow-demo.git
cd shadow-demo
./scripts/stage_component.sh     # stage the pinned component release (+ patch, see below)
```

Then open `Project/ShadowDemo.4DProject`. The `onStartup` method opens Shadow Lab; the
window is reused if it is already open.

The first launch shows a modal **syntax error** window while the component loads: choose
続ける / *Continue* and the demo runs normally. It comes from the release itself, not
from the demo — see finding 8 in [Documentation/findings.md](Documentation/findings.md).

`scripts/stage_component.sh` is a one-off preparation step, not the normal way to use a
dependency: `Project/Sources/dependencies.json` is the source of truth and the IDE fetches
that component by itself. The script exists because release `0.3.1` needs a five-line fix
before it can report success at all — see **Known issue** below and
[Documentation/findings.md](Documentation/findings.md). Re-run it after bumping the pin.

## Headless acceptance run

```bash
./scripts/selftest.sh                    # compile check + runtime cases
./scripts/compile.sh                     # the compile check alone
SKIP_COMPILE=1 ./scripts/selftest.sh     # runtime cases only
TOOL4D="/Applications/4D 21.3 LTS (100715)/tool4d.app/Contents/MacOS/tool4d" ./scripts/selftest.sh
```

`scripts/compile.sh` runs `Compile project` first, because that is the only pass that
reports some defects — the interpreter and `4dlsp check-syntax` both accept undeclared
variables such as `Value type($v)=Is number`, `Round` with one parameter, or a form
variable without a `Compiler` method. It is not optional politeness: finding 9 in
`Documentation/findings.md` is a silent wrong-answer bug that only the compiler showed.

```
  ok   generate/drop                   18486
  ok   generate/contact                57345
  ok   generate/curved                 21926
  ok   generate/long                   34113
  ok   generate/perspective            25339
  ok   generate/inner                  44546
  ok   shadowOnly/drop                 18046
  ok   reject/glow                           invalid --type: unknown shadow type: glow
  ok   generatePicture/drop
  ok   fields/presets

compile success=True errors=0 warnings=0

0.3.1 | 10 cases | failed 0 | 126 ms
```

`ShadowDemo_SelfTest` runs every preset through the component in file mode, asserts the
envelope and the PNG written to disk, checks that a bad type comes back as an envelope
rather than an exception, asserts the preset → field mapping numerically (`fields/presets`),
and reports the picture-mode case as *skipped* when the host
cannot decode a PNG at all. The JSON report lands in
`output/selftest.json`.

Run it with `--skip-onstartup --dataless`: the demo stores nothing, so no data file is
needed.

## Known issue: the pinned release cannot succeed on its own

`miyako/shadow` `0.3.1` (the current release) rejects **every** successful `generate()`
and `shadowOnly()` call with `invalid_protocol / "Invalid CLI response envelope"`: the
width and height guards in `_validEnvelope` are inverted, so a correct envelope fails
validation. `scripts/stage_component.sh` applies
[`Documentation/patches/shadow-0.3.1-envelope.patch`](Documentation/patches/shadow-0.3.1-envelope.patch)
to the staged copy so the demo runs against the released version instead of a private
fork.

A fourth defect is visible but harmless: the release's sources do not pass the
compiler, so the IDE opens with a syntax-error window on the component (finding 8).
Choose *Continue*; interpreted runs are unaffected and the acceptance run is the proof.

Two further `0.3.1` defects are documented but not needed by this demo (it never calls
picture mode and never sends a negative number): `generatePicture()` cannot work on any
installed build, and negative numeric options are rejected by `clap`. All three are
written up in [Documentation/findings.md](Documentation/findings.md).

## Project layout

```
Project/ShadowDemo.4DProject          project file (compatibilityVersion 2100)
Project/Sources/dependencies.json     the dependency declaration (miyako/shadow 0.3.1)
Project/Sources/Forms/ShadowLab/      the one form: form.4DForm + method + ObjectMethods
Project/Sources/Methods/              ShadowDemo_* helpers, ShadowLab_Open (startup)
Project/Sources/DatabaseMethods/onStartup.4dm
Resources/demo/                       the demo subjects (card, badge, star, wordmark, eyebrow)
scripts/stage_component.sh            fetch + patch the pinned component
scripts/compile.sh                    whole-project compile check
scripts/selftest.sh                   compile check + headless acceptance run
scripts/make_assets.py                regenerates Resources/demo/*.png
scripts/capture.sh                    regenerates the screenshot above (full 4D app)
Documentation/findings.md             chokepoints, defects and workarounds found on the way
```

Every UI control funnels into one method, `ShadowDemo_Apply`, which builds the options
object (`ShadowDemo_Options`), renders (`ShadowDemo_Render`) and presents the result
(`ShadowDemo_Present` / `ShadowDemo_Describe`). The headless run drives the same
`ShadowDemo_Render` through a file-mode variant, so the form and the test cannot drift
apart.

## Credits and licence

`miyako/shadow` and `shadow-cli` are MIT-licensed, © Keisuke Miyako. This demo project is
MIT-licensed as well — see [LICENSE](LICENSE).
