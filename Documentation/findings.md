# Findings

What this demo ran into while wiring `miyako/shadow` `0.3.1` into a 4D project, in the
order they were hit. Each item says what breaks, how it was proven, and what the demo
does about it.

Measured on macOS, 4D 21.2 LTS (100691 / 100694 / 100695), 21.3 LTS (100715) and
21 R5 (100227).

---

## 1. `generate()` and `shadowOnly()` never succeed in 0.3.1 (component defect)

**Symptom.** Every file-mode call returns

```json
{ "ok": false, "error": { "code": "invalid_protocol", "message": "Invalid CLI response envelope" } }
```

even though the CLI exits with status 0, writes a correct PNG and prints a valid
envelope on stdout:

```
{"protocol":1,"ok":true,"output":"/var/folders/…/probe-out2.png","width":540,"height":380}
```

**Cause.** `_validEnvelope` in
`shadow.4dbase/Project/Sources/Classes/Generator.4dm` guards the *valid* case instead of
the invalid one for the two geometry fields:

```4d
If (((Value type($payload.width)=Is real) | … ) & ($payload.width>0))
    return $valid          // $valid is False here: a good width is rejected
End if
```

Width and height are always present in a successful `generate`/`shadow-only` envelope, so
those two lines reject every response. `version()` and `capabilities()` are unaffected
because they are validated before the `Case of`.

**Fix.** Negate the two tests:
`Documentation/patches/shadow-0.3.1-envelope.patch` (5 lines, applied automatically by
`scripts/stage_component.sh`). With the patch all six shadow types pass.

**Status.** Upstream defect; needs a `0.3.2` release. The demo pins `0.3.1` — the current
release — and patches the staged copy so the run is honest about the dependency version.

---

## 2. Picture mode cannot work on any installed build (component defect)

`generatePicture()` / `shadowOnlyPicture()` build their scratch path with

```4d
Get 4D folder(Temporary folder).file("shadow-out-"+Generate UUID+".png")
```

`Get 4D folder` is a legacy command: it returns **Text** (`Value type` = 2), not a
`4D.Folder`, so `.file(…)` raises `-10716 Object or Collection Expected` before the CLI
is launched. Verified with a two-line probe on 21.2 LTS, 21.3 LTS and 21 R5:

```4d
$temp:=Get 4D folder(Temporary folder)   // "Macintosh HD:Users:…:T:" — Value type 2
```

**Fix.** `Folder(Temporary folder; fk platform path).file(…)`, which returns a real
`4D.Folder` (probe: `Folder(Temporary folder; fk platform path)` →
`/var/folders/…/T/`).

**Decision.** The demo does not use picture mode at all: it calls `generate()` and
`shadowOnly()` with explicit input and output files. That keeps one component defect
between the demo and a green run instead of two, and it is the only mode a headless run
can verify (finding 6).

---

## 3. Negative numeric options cannot be passed (component defect)

`_arguments` emits option values as separate tokens: `--light-x`, `-1`. `clap` parses
`-1` as a flag and exits 2 with a two-line message:

```
error: unexpected argument '-1' found
Usage: shadow-cli generate …
```

The component turns that into `invalid_protocol` / *"CLI error response must be one JSON
line ending in LF"* — a misleading message for what is really an argument-quoting problem.
Running the CLI by hand shows the same failure, and `--light-x=-1` works.

**Decision.** The `perspective` preset uses positive light coordinates (`1 / 1 / 28`).
Any demo that needs a negative offset must bypass the component or patch it to emit
`--key=value`.

---

## 4. `READ PICTURE FILE` and `4D.File.picture` need a platform path

On 21.2 LTS a posix path is accepted silently but yields an empty picture:

| call | result |
| --- | --- |
| `READ PICTURE FILE("/tmp/out2.png"; $p)` | `Value type` 3, `Picture size` 0 |
| `READ PICTURE FILE("Macintosh HD:tmp:out2.png"; $p)` | `Value type` 3, `Picture size` 18100 |
| `File("/tmp/out2.png").picture` | `Value type` 3, `Picture size` 0 |

`Picture size(picture)` also returned a byte count (18100) rather than the usual
`"540x380"` text in this build, so `Picture size` is only usable as "non-zero = decoded".

**Consequence for the demo.** `ShadowDemo_Render` and `ShadowDemo_Present` always pass
`.platformPath` to `READ PICTURE FILE`; nothing reads a picture through dot notation.

---

## 5. A class instance cannot be cached in `Storage`

The first draft cached the component instance:

```4d
Use (Storage)
    Storage.shadowTool:=cs.Shadow.Generator.new($target)
End use
```

Two errors, in order: `-10719 Shared Object needs a "Use" before altering a property`
(then fixed) and `-10721 Not supported value type in a shared object` — class instances
are not storable in a shared object.

**Consequence for the demo.** `ShadowDemo_Tool` builds a fresh instance per render. That
is cheap: the constructor only resolves the CLI path in `/RESOURCES/bin/`.

---

## 6. Headless `tool4d` never fetches dependencies

- `tool4d` prints `PackageManager Dependency 'shadow' cannot be found` on every run and
  fetches nothing, even though `Components/shadow.4dbase` is staged and the class store
  resolves. The message is cosmetic — `Value type(cs.Shadow)` is 38 (object) and the
  component runs. Staging (`scripts/stage_component.sh`) is what makes a headless run
  possible; the IDE would do the same when the project is opened.
- `OB Keys(cs)` does **not** list component namespaces (only `DataStore`), so namespace
  presence must be probed with `Value type(cs.Shadow)`.
- A headless run needs `--dataless`; without it tool4d stops at
  `Data file … doesn't exist` and `--create-data` fails.

Picture decoding itself is fine headless: once `READ PICTURE FILE` gets a platform
path, `Resources/demo/card.png` decodes inside a `--dataless` run. The empty pictures in
finding 4 were the posix path, not the headless host.

**Consequence.** The acceptance run (`ShadowDemo_SelfTest`) asserts file-mode output
(exit code, envelope, PNG size on disk) and keeps the picture-mode case as a
`pictureDecode` flag, so a host without picture codecs reports *skipped* instead of a
false failure.

---

## 7. Smaller chokepoints

| Chokepoint | What happened | Resolution |
| --- | --- | --- |
| `Round($value)` | the interpreter accepted it, so the first fix (`Round(Num($value)*100)`) looked right; the **compiler** then said *"Missing parameters."* — one-argument `Round` does not pass the 21.x prototype | `Round(Num($value)*100; 0)` |
| `4dlsp` CLI | *"a relative --project path requires --workspace"* | `--workspace . --project Project/ShadowDemo.4DProject` |
| `fourdform` preview | warned about a missing `styleSheets.css` | the form declares `"css"` nowhere; all styling is in the form JSON |
| Form JSON inputs | single-line inputs rendered as multi-line fields | `"multiline": "no"` on every value input, `"fill": "transparent"` for the flat look |
| `4D.File.getContent()` | returns `{ size }` (an object) in 21.x, not a Blob, so `$blob:=$file.getContent()` raises `-10716` | read sizes from `4D.File.size` |
| `OB Copy($o; *)` | the classic `*` flag is *"Incompatible type"* to the 21.x compiler (same family as `Round($value)`); `JSON Stringify($o; *)` then failed at *runtime* with error 54 | `OB Copy($o; True)`, `JSON Stringify($o)` |
| `fourdform` preview after theming | the form now relies on `styleSheets.css`, so a standalone preview shows unthemed colours | read the colours from a runtime capture, not from the preview |

---

## 8. The pinned release does not compile, so the IDE reports a syntax error on open

**Symptom.** Opening the demo in 4D 21.2 LTS (100694) raises a modal *シンタックスエラー*
window as the component loads, pointing at
`Generator._execute` line 68 (`$result:=This._decode(This._cli.execute(...); $command)`),
the last line of that function. The dialog offers 詳細情報 / 編集 / 続ける / 閉じる, so it
is a compiler diagnostic, not a runtime error, and the demo runs normally afterwards.

**Cause.** It is inherent to the `0.3.1` sources: the same window appears with the
untouched release, before the envelope patch of finding 1, and the reported line is
above the patched region. The interpreter executes the same code without complaint,
which is why `tool4d` acceptance runs are green and the IDE still complains.

**Ruled out.**

| Attempt | Result |
| --- | --- |
| stale `Project/DerivedData` | moved both projects' `DerivedData` aside, relaunched: same dialog |
| optional `End function` terminators (16 inserted) | the error moves to `Generator:constructor` line 15, so the original structure is not the cause |
| `4dlsp check-syntax` on the component project | only `550.3 function or property file is unexpected` warnings, no error |

**Consequence.** Nothing for the demo logic, and the acceptance run proves it. It is
cosmetic friction at launch and another reason to want a `0.3.2`; the demo's README says
to choose 続ける/Continue. Do not "fix" the component by injecting `End function` or by
compiling it: the interpreted path is the one the release was built and tested for.

---

## 9. `Value type(...)=Is number` is always false — and only the compiler says so

**Symptom.** None at first. Every preset press left the five parameter fields at their
defaults (blur 10, opacity 40 %, offset 8), while the stage picture was rendered from the
preset's own options. The rulers therefore disagreed with the picture, and any nudge of a
ruler afterwards sent default-derived numbers.

**Cause.** `Is number` is not a `Value type` constant. The undefined constant evaluates to
`0`, no `Value type` code is `0`, so `Value type($v)=Is number` is *always false* (written
as `#` it is always true — the variant that the `4dlang` pitfalls file warns about, but the
`=` form has the opposite failure and no warning). Six guards in `ShadowDemo_Fields` were
written that way.

**Why it survived my own verification.** Three separate misses, in order of severity:

1. I never ran the compiler. I used `4dlsp check-syntax` (39 files, 0 diagnostics) and
   treated that as "syntax checked". `check-syntax` and `validate` stay silent on
   undeclared variables — the `4dcli` skill says so explicitly, in the section I had
   already read. `Compile project` reports all six lines in one pass.
2. I read the evidence and did not check it. The OCR of my own capture printed
   `10`, `40`, `8` for a `drop` preset whose options are blur 18, 35 %, offset 12. Both
   sets of numbers were in front of me — the capture and `ShadowDemo_Presets` — and the
   comparison was the one step I skipped.
3. The acceptance run only exercised the render path. `ShadowDemo_SelfTest` checked pixels
   and envelopes, never the preset → field mapping, which is the only part of the UI the
   headless run could have covered.

**Fix.** `ShadowDemo_Fields` tests `Is real | Is longint | Is integer` explicitly.
`ShadowDemo_SelfTest` gained `fields/presets`, which asserts the six presets' field values
literally (18/35/12/45/20 for `drop`, and so on) rather than mirroring the implementation,
and fails on mismatch with the value it got and the value it wanted:

```
FAIL fields/presets   drop.blur got 10 want 18; contact.blur got 10 want 8; ...
```

Verified by mutation: restoring one `Is number` guard makes exactly that case fail.
`scripts/compile.sh` now runs `Compile project` and `scripts/selftest.sh` runs it before the
runtime cases, so the compiler, not my reading, is the gate.

**Two facts worth keeping.** `Compile project` under `tool4d` *does* resolve the component's
class store once `Components/` is staged (0 errors, `success:true` on 21.2 LTS 100694 and
21.3 LTS 100715) — the `4dcli` skill warns that it cannot, which is true for some builds but
not this one, so the compile pass is worth attempting in a host project with a dependency.
And a compile report is only evidence if it is fresh: `success` is `false` in a report the
run never rewrote, which is why `scripts/compile.sh` deletes `output/compile.json` first.

---

## 10. Dark mode is a substrate problem, and three plausible controls are dead ends

Adding a dark appearance to a demo whose subject is a near-black shadow is not one
decision but four, and three of the "obvious" 4D answers do not work.

**The chrome can follow the OS; the stage cannot.** Removing `colorScheme` from the form is
what makes it follow the system (`"automatic"` is not a value 4D accepts), and the colours
have to be *removed* from the `.4DForm` JSON and defined in `Project/Sources/styleSheets.css`:
a value in the form JSON always beats the stylesheet. The stage, the previews and the six
gallery thumbnails stay light in both appearances, because a `#111827` shadow on a `#15171C`
page is not a demo of anything. The thumbnails get that substrate from the component itself —
they are rendered with `background: #FFFFFF` rather than relying on the panel behind them.

Measured from the two captures now in `Documentation/images/`, same form, unpinned:

| | page | panel | header band | stage |
| --- | --- | --- | --- | --- |
| light | `#F3F4F6` | `#FFFFFF` | `#111827` | `#FFFFFF` |
| dark | `#15171C` | `#1E2128` | `#111827` | `#FFFFFF` |

The stylesheet is resolved **once, when the form opens**: switching the OS appearance with
the window on screen changes nothing until it is reopened. That is 4D's behaviour, not a bug
in the CSS, and it is worth saying out loud in a demo people will switch appearance under.

**Dead end 1 — `fill: transparent` on a flat button.** The six gallery thumbnails were a
picture input with a borderless flat button laid on top as the click target. A flat button
paints an opaque face whatever CSS says: the face measured `#FFFFFF` in light appearance
(which is why nobody noticed for months — a white face on a white plate) and `#1E1E1E` in
dark. `fill: #FF0000` proves the selector reaches the object; `fill: transparent` changes
nothing, because transparent is not a face a button can have.

**Dead end 2 — `"events": ["onClick"]` on an input.** The next attempt was to drop the
button and put the handler on the picture input itself. The form then never opens: the run
sits at a modal dialog until it is killed. Inputs take `onDataChange`/`onValidate`; a
synthesised `onClick` key is not rejected loudly, it is rejected by the form failing to load.

**Dead end 3 — `pictureButton` + `OBJECT SET PICTURE`.** A `pictureButton` is the one 4D
object that is both an image and a click target, so the six thumbnails became
`{"type": "pictureButton", "rowCount": 1, "columnCount": 1, "events": ["onClick"]}` fed from
`OBJECT SET PICTURE` in the gallery method. It compiles, it runs, and every cell renders
empty (`#15171C`, the page showing through) — the runtime picture never reaches the button
on this build.

**What ships.** The thumbnails are plain picture inputs with the plate baked into the
rendered PNG, so they are visible in both appearances, and the gallery is a reference sheet
rather than six click targets — `TYPE`, `Auto tour` and `Random` still change presets. The
README says so instead of promising a click that is not there.

**One capture lesson, again.** Every capture of this form showed six blank cells even after
the thumbnails worked in the running window. The chain method runs in the form's process
(`CALL FORM`), so `DELAY PROCESS` inside it does not let that process's `On Timer` run: the
timer-driven gallery had never executed at screenshot time. Calling `ShadowDemo_Gallery()`
directly from the chain fixed the picture. A screenshot is a claim about the app; only the
app settles it — the six cells in the running window were confirmed by the person at the
keyboard, not by a histogram.

---

## What would make this demo simpler

A `0.3.2` of `miyako/shadow` with findings 1, 2 and 3 fixed would let the demo drop
`Documentation/patches/`, call `generatePicture()` (no temporary files in demo code) and
accept negative offsets. Bumping `Project/Sources/dependencies.json` and deleting the
patch is the whole migration.
