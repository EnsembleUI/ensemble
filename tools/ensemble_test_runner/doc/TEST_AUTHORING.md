# Test Authoring

## Application modes

The same YAML vocabulary runs against standalone Ensemble, pure Flutter, and
mixed Flutter/Ensemble applications. Standalone tests require `startScreen`.
Host-driven tests normally omit it and launch through `ApplicationTestDriver`.
Use `--tests-dir=tests --test-entry=test/application_tests.dart` for host
suites. The runner never modifies a custom entry file. `--mode=integration`
reuses that entry from a generated `integration_test/` wrapper. `example_host/`
is a runnable Flutter login → 3-tab shell with Ensemble opened from the bottom
nav or a host card.

## Element targets

`id:` remains shorthand for an exact `ValueKey<String>` match. Use `target:`
for exact accessible or compound matching:

```yaml
- expectVisible:
    target:
      label: Continue
      role: button
      within: {id: login_form}
      occurrence: 0
```

All supplied fields are conjunctive. `within` must resolve to one ancestor.
Without `occurrence`, multiple matches are an error. There is no heuristic
fallback. Secure editable values are removed from observations. Screenshots
include the rendered screen contents, including secure fields.

When the observer cannot produce a unique selector, use its logical-pixel
bounds as another conjunctive target field:

```yaml
- tap:
    target:
      text: Wifiversterker 2
      bounds: {left: 16, top: 653.75, width: 120.08, height: 22}
```

Bounds are matched against the current rendered element when the action runs;
they do not send a raw coordinate tap. Include the observed text or role when
available. If the screen has moved enough that the bounds no longer identify
one element, the action fails instead of choosing another match.

`ensemble_test_runner` can act as the execution backend for test authoring. The recommended loop is:

Suites may set `mode: widget` (the default) or `mode: integration` in
`tests/config.yaml`. The CLI `--mode` option overrides that value. Integration
mode runs the same YAML engine in an installed application on one Android
emulator or iOS simulator selected with `--device-id`. It is serial. Suite
`devices` entries whose platform matches the connected target still apply
locale/theme; viewport/model are ignored, and other platforms are skipped.
`--device` filters those matching rows.

1. Inspect the app:
   ```sh
   dart run ensemble_test_runner:ensemble_test --inspect-app
   ```
2. Generate or scaffold a test under `ensemble/apps/<appName>/tests`.
3. Validate without booting Flutter:
   ```sh
   dart run ensemble_test_runner:ensemble_test --validate-only
   ```
4. Run the selected test and request machine-readable output:
   ```sh
   dart run ensemble_test_runner:ensemble_test --id=login_valid --report=json
   ```

## Test Shape

Each `.test.yaml` file defines one test at the root. Use metadata so generated tests are easy to organize and select.

```yaml
# yaml-language-server: $schema=https://cdn.ensembleui.com/schemas/ensemble_tests_schema.json
id: login_valid
feature: login
tags: [smoke, auth]
description: Valid user can log in and reach Home
priority: high
startScreen: Login
retry: 3
steps:
  - expectVisible:
      id: email_field
```

Use `startScreen` to choose where the test starts. Use `session` when the test
needs captured app state from another test before mounting that screen.
Use `retry` for known flaky external flows; `retry: 3` means one initial attempt
plus up to three additional attempts.

## Suite Config

Put shared runner settings in `tests/config.yaml`, next to the `*.test.yaml`
files:

```yaml
# yaml-language-server: $schema=https://cdn.ensembleui.com/schemas/ensemble_test_config_schema.json
mocks:
  - mocks/common/base.mock.json

initialState:
  storage:
    apiUrl: http://ensemble.test/api/devices
  env:
    APP_LOCALE: nl

screenshots:
  enabled: true

# Device matrix (viewport + optional locale/theme). Use one entry for a single device.
devices:
  - id: android_nl
    platform: android
    model: Samsung Galaxy S20
    locale: nl
    theme: light
  - id: iphone_en
    platform: ios
    model: iPhone 15 Pro
    locale: en
    theme: dark

performance:
  enabled: true
timers:
  enabled: true
  maxStartAfterSeconds: 1
  maxRepeatIntervalSeconds: 1
  maxNumberOfTimes: 15
logApiCalls:
  enabled: true
logStorage:
  enabled: true
```

`logApiCalls` / `logStorage` emit one file per test case (not a suite-wide dump).
App console lines printed during a test are always written as
`{testId}_app_console.log` on that test's artifacts.
Suite `mocks` are applied before each test file's `mocks` (later entries win for
the same API name). Suite `initialState` is the base for every test;
test-level `storage` / `keychain` / `env` keys override suite values.

When `screenshots.enabled` is true, the runner captures automatic step
screenshots and stores them in `build/ensemble_test_runner/report/screenshots.zip`.
The HTML report reads images from the archive in memory without extracting it.
Host suites (`ApplicationTestDriver` / `example_host`) use the same config
flag and attach those frames plus app console, API, and storage logs on each
test result so the HTML report gallery is populated. Host widget tests also
resize the surface to the screenshot device (default iPhone 15 Pro) before
launch so the capture is not stretched into the bezel.
Frame manifests (`*_frames.json`) are written under
`build/ensemble_test_runner/frames/` and folded into the current report payload
inside `report/ensemble_test.db`
(no leftover manifests after report generation).
When performance capture is enabled, those payloads are embedded per screen
in the same database report under `tests[].report.screens` (then `logs/` is
deleted).

When `devices` is set, each test runs once per device (test ids become
`id[deviceId]` when there is more than one device). Device `locale` sets
`APP_LOCALE` / forcedLocale for that run; it does not rewrite
`startScreenInputs`. Device `theme` (`light` / `dark`, or an exact Themes name
like `Light` / `Dark`) is applied via `EnsembleThemeManager` after the app
boots, so it works for any `startScreen`. Explicit test `languageCode` /
`themeMode` inputs are left as written. Each device run writes its own frames
set named after the expanded test id (for example `home[android_nl]_frames.json`).
In integration mode, only entries whose `platform` matches the connected
emulator/simulator run; viewport/model are ignored.

For multi-locale suites, use `anyOf` on text assertions so both languages pass:

```yaml
- waitForText:
    anyOf: [Zwak signaal, Weak signal]
    timeoutMs: 30000
- expectText:
    anyOf: [Verbeter je wifi, Improve your wifi]
- expectNoText:
    anyOf: [IPv6 staat nog uit, IPv6 is still off]
- expectTextContains:
    anyOf: [niet op de beste plek, not in the best location]
```

When `timers.enabled` is true, the CLI temporarily caps numeric
`startAfter`, `repeatInterval`, and optional `maxNumberOfTimes` values in local
app screen YAML while the test process runs, then restores the original files.
Set `maxNumberOfTimes` high enough to cover the whole screen visit — including
mid-test `mocks` steps that wait for a later poll.

## App Context

`--inspect-app` emits JSON with screens, widget IDs, APIs, navigation targets, imports, storage/env references, and lifecycle hints (static EDL walk — no Flutter launch).


## Mocks

Use `mocks` for API responses. Put shared defaults in `tests/config.yaml`, then
override per test when needed.

For small mocks, define them inline:

```yaml
mocks:
  getDevices:
    body:
      count: 2
```

For larger suites, use an ordered list of `.mock.json` files. Later entries
override earlier entries.

```yaml
mocks:
  - mocks/common/base.mock.json
```

You can also mix both forms in one list:

```yaml
mocks:
  - mocks/common/base.mock.json
  - getDevices:
      body:
        count: 3
```

Use a `mocks` step when a test needs to change API responses mid-flow. Step
mocks use the same inline and file-based shapes as root-level mocks, and apply
to subsequent API calls.

```yaml
steps:
  - mocks:
      getDevices:
        body:
          count: 4
  - tap:
      id: refresh_devices
```

For scenario-based suites, keep reusable API data in mock files. The runner does
not know what your scenario variables mean; it only substitutes `${scenario.*}`
values and merges mock entries in order.

```yaml
id: home_scenarios
session: sign_in_session
startScreen: Home

mocks:
  - mocks/common/base.mock.json
  - mocks/devices/${scenario.device}.mock.json
  - mocks/behaviors/${scenario.behavior}.mock.json

scenarios:
  - id: v14_online
    vars:
      device: v14
      behavior: online
      expectedDeviceCount: 2

steps:
  - expectText:
      text: ${scenario.expectedDeviceCount}
```

Each scenario expands to its own test id, for example
`home_scenarios[v14_online]`.

Mock files are JSON files. The root object maps API names to response
overrides:

```json
{
  "getDevices": {
    "statusCode": 200,
    "delayMs": 300,
    "body": {
      "status": []
    }
  }
}
```

Later files override earlier files. Use `delayMs` when a mock should stay
pending briefly before returning, matching the loading behavior of a real API.

### `$extends` and `$merge`

To avoid duplicating large captured payloads, a mock file can extend another
and patch only the fields that change:

```json
{
  "$extends": "mocks/extender-positioning/one_toofar_one_good.mock.json",
  "getExtenderPositioning": {
    "$merge": {
      "body.status[0].Children[1].Children[1].SignalStrength": -65
    }
  }
}
```

- `$extends` — string or list of `.mock.json` paths, using the same paths as
  test-level `mocks:` entries (relative to the tests folder). Parents are
  layered in order before local APIs.
- `$merge` — map of path → value applied onto the existing response for that
  API. Paths use dotted keys and `[index]` segments (JSON Pointer `/a/0/b`
  also works).
- Without `$merge`, an API entry fully replaces the previous response for that
  name.

Inline mocks in a test or step can also use `$merge` against APIs already
loaded from earlier files in the same mocks list:

```yaml
mocks:
  - mocks/extender-positioning/one_too_close.mock.json
  - getExtenderPositioning:
      $merge:
        body.status[0].Children[1].Children[0].SSW.State: Paired
```

## Validation

`--validate-only` checks generated tests without running Flutter. It reports blocking errors for invalid YAML shape, missing tests, duplicate IDs, unknown sessions, and unknown screens. It reports warnings for likely unknown widget IDs/APIs.

Warnings do not fail the command. Errors exit with code `2`.

## Selection

Use selection flags for development, CI shards, and repair loops:

```sh
dart run ensemble_test_runner:ensemble_test --feature=login
dart run ensemble_test_runner:ensemble_test --tag=smoke
dart run ensemble_test_runner:ensemble_test --path=auth/
dart run ensemble_test_runner:ensemble_test --id=login_valid
dart run ensemble_test_runner:ensemble_test --device=android_nl
```

`--device` limits the suite device matrix to the given id(s) from
`tests/config.yaml` (repeatable / comma-separated). Default is all devices.

Prerequisites are included automatically when a selected test depends on them.

## CLI Inputs

Use repeatable `--input key=value` flags for values that should come from the
command line:

```sh
dart run ensemble_test_runner:ensemble_test \
  --input adminPassword='s4C>M7U6t~' \
  --input expectedDeviceCount=2
```

Reference them in test YAML with `${inputs.key}`:

```yaml
# Shared apiUrl / APP_LOCALE can live in tests/config.yaml initialState.
initialState:
  keychain:
    adminPassword: ${inputs.adminPassword}
steps:
  - expectText:
      text: ${inputs.expectedDeviceCount}
```

## CI Output

Stable exit codes:

- `0`: all selected tests passed
- `1`: test failure
- `2`: setup/config/validation failure
- `3`: internal runner error

Reports:

```sh
dart run ensemble_test_runner:ensemble_test --report=json --report-file=build/ensemble-tests.json
dart run ensemble_test_runner:ensemble_test --report=junit --report-file=build/ensemble-tests.xml
```

JSON failures include a `failure` object with `kind`, `expected`, `actual`, `suggestions`, and screen context so an author can update the test with less guesswork.

## Scaffolding

Create a valid starter test:

```sh
dart run ensemble_test_runner:ensemble_test \
  --scaffold-test=login_valid \
  --feature=login \
  --tag=smoke \
  --screen=Login
```

Then replace `TODO_widget_test_id` with an ID from `--inspect-app`.

## Global script functions

Use a root `script` name to load a global script. Each scenario can select a
function, pass typed arguments, and provide its expected result. This lets one
test file cover multiple functions from the same script, using the existing
scenario format. Each expanded scenario gets a fresh script context.

```yaml
id: format_display_name_tests
script: profileUtils

scenarios:
  - id: valid_full_name
    vars:
      function: formatDisplayName
      args: [Ada, Lovelace]
      expected: Ada Lovelace
  - id: null_first_name
    vars:
      function: formatDisplayName
      args: [null, Lovelace]
      expected: Lovelace
  - id: normalize_locale
    vars:
      function: normalizeLocale
      args: [" EN-us "]
      expected: en-us
  - id: both_names_null
    vars:
      function: formatDisplayName
      args: [null, null]
      expected: ""

steps:
  - expectFunctionResult:
      function: ${scenario.function}
      args: ${scenario.args}
      equals: ${scenario.expected}
```

The script is loaded from the app's global script resources. The named
function must be declared by that script. The assertion reports the expanded
scenario ID, function name, actual return value, and expected value on failure.

## Global action scenarios

Use a root `action: {name: loadProfile}` to execute a user-defined global
action before assertions. Each scenario runs with fresh state, dependency
response sequences, call history, and target events. The runnable
`example/ensemble/apps/helloApp/tests/load_profile.test.yaml` covers cached
profiles, failed fetching, and successful fetching followed by saving.

Configure dependency outcomes with `mocks.actions.<name>.events`, for example
`events: {onSuccess: {data: {displayName: Ada, locale: en}}}`.
An exact placeholder such as `events: ${scenario.readOutcome}` preserves a map.
Use `responses: [{events: {onError: {}}}, {events: {onSuccess: {}}}]` for a
dependency retried during one invocation. Exhausting the sequence fails the
attempt. A test retry restarts the sequence. Suite, profile, file and test mocks
compose by action name, with later fixtures replacing earlier fixtures.

`expectActionCalled` accepts `name`, optional `inputs`, and optional `times`.
Inputs match supplied fields using deep equality. Omitting `times` requires at
least one match. Zero requires no matching calls. `expectActionNotCalled`
accepts a name and optional inputs. `expectActionEvent` accepts a name and
optional data and observes events emitted by the target to its caller. Child
events reach this assertion only when the parent forwards them.

Global dependencies execute their real definition unless mocked. The target
itself cannot be mocked. API fixtures and `expectStorage` remain available.
Unconfigured API requests fail action tests. Use `action.expectError` for an
expected unhandled error message substring.

Action cases run alongside screen cases through the normal test command,
selection, retries, and reports. Custom Ensemble hosts use `ApplicationTestDriver`
and initialize Ensemble in `prepareTest` for both kinds of case. The runner
uses that configuration to create the action scope. Widget and integration
entries share this execution path.
