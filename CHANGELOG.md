# Change Log

All notable changes to this project will be documented in this file.
See [Conventional Commits](https://conventionalcommits.org) for commit guidelines.

## 2026-12-21

### Changes

---

Packages with breaking changes:

 - There are no breaking changes in this release.

Packages with other changes:

 - [`ensemble` - `v1.3.5-beta.4`](#ensemble---v135-beta4)
 - [`ensemble_test_runner` - `v1.4.11`](#ensemble_test_runner---v1411)
 - [`ensemble_deeplink` - `v1.3.9`](#ensemble_deeplink---v139)
 - [`ensemble_network_info` - `v1.3.9`](#ensemble_network_info---v139)
 - [`ensemble_location` - `v1.3.9`](#ensemble_location---v139)
 - [`ensemble_file_manager` - `v1.3.9`](#ensemble_file_manager---v139)
 - [`ensemble_auth` - `v1.3.9`](#ensemble_auth---v139)
 - [`ensemble_camera` - `v1.3.9`](#ensemble_camera---v139)
 - [`ensemble_bluetooth` - `v1.3.9`](#ensemble_bluetooth---v139)
 - [`ensemble_face_camera` - `v1.3.9`](#ensemble_face_camera---v139)
 - [`ensemble_moengage` - `v1.3.9`](#ensemble_moengage---v139)
 - [`ensemble_wifi` - `v1.3.9`](#ensemble_wifi---v139)
 - [`ensemble_bracket` - `v1.3.9`](#ensemble_bracket---v139)
 - [`ensemble_qr_scanner` - `v1.3.9`](#ensemble_qr_scanner---v139)
 - [`ensemble_chat` - `v1.3.9`](#ensemble_chat---v139)
 - [`ensemble_contacts` - `v1.3.9`](#ensemble_contacts---v139)
 - [`ensemble_firebase_analytics` - `v1.3.9`](#ensemble_firebase_analytics---v139)
 - [`ensemble_connect` - `v1.3.9`](#ensemble_connect---v139)
 - [`ensemble_adobe_analytics` - `v1.3.9`](#ensemble_adobe_analytics---v139)
 - [`ensemble_stripe` - `v1.3.9`](#ensemble_stripe---v139)
 - [`ensemble_remote_config` - `v1.3.9`](#ensemble_remote_config---v139)

Packages with dependency updates only:

> Packages listed below depend on other packages in this workspace that have had changes. Their versions have been incremented to bump the minimum dependency versions of the packages they depend upon in this project.

 - `ensemble_test_runner` - `v1.4.11`
 - `ensemble_deeplink` - `v1.3.9`
 - `ensemble_network_info` - `v1.3.9`
 - `ensemble_location` - `v1.3.9`
 - `ensemble_file_manager` - `v1.3.9`
 - `ensemble_auth` - `v1.3.9`
 - `ensemble_camera` - `v1.3.9`
 - `ensemble_bluetooth` - `v1.3.9`
 - `ensemble_face_camera` - `v1.3.9`
 - `ensemble_moengage` - `v1.3.9`
 - `ensemble_wifi` - `v1.3.9`
 - `ensemble_bracket` - `v1.3.9`
 - `ensemble_qr_scanner` - `v1.3.9`
 - `ensemble_chat` - `v1.3.9`
 - `ensemble_contacts` - `v1.3.9`
 - `ensemble_firebase_analytics` - `v1.3.9`
 - `ensemble_connect` - `v1.3.9`
 - `ensemble_adobe_analytics` - `v1.3.9`
 - `ensemble_stripe` - `v1.3.9`
 - `ensemble_remote_config` - `v1.3.9`

---

#### `ensemble` - `v1.3.5-beta.4`

 - **REFACTOR**: enhance TVScrollbarWidget visibility handling and initialization logic. ([2b90d671](https://github.com/ensembleUI/ensemble/commit/2b90d67179e7474dde7f952326e68169dd4442f9))
 - **REFACTOR**: make phoneNumber optional and handle empty values in verification actions. ([49810b31](https://github.com/ensembleUI/ensemble/commit/49810b315fb461964d8839b5b619538611f63cbb))
 - **REFACTOR**(tv): keep the held-OK guard only where actions repeat. ([cd539c00](https://github.com/ensembleUI/ensemble/commit/cd539c002aa6c9b1d0089ee6090d4a3ea5c4767f))
 - **REFACTOR**: replace scrollbar outside flag with placement inside|outside. ([e591a202](https://github.com/ensembleUI/ensemble/commit/e591a2025eb977b47036b3e17e1b13b72f550b01))
 - **REFACTOR**(tv): minimize focus rebuild fix. ([a2b0dcd9](https://github.com/ensembleUI/ensemble/commit/a2b0dcd9f0f27e49f110daeec4399a91a7a844e6))
 - **REFACTOR**(action): improve event handler registration and error handling ([#2357](https://github.com/ensembleUI/ensemble/issues/2357)). ([ecbc0b3c](https://github.com/ensembleUI/ensemble/commit/ecbc0b3c55a4a7a697c28b6a7d99d87f3dc96587))
 - **REFACTOR**: simplify modal detection logic in screen tracking ([#2339](https://github.com/ensembleUI/ensemble/issues/2339)). ([3f35c3cf](https://github.com/ensembleUI/ensemble/commit/3f35c3cf9c23009b343fa771d12193cb1ce04d85))
 - **REFACTOR**: optimize focus probing in ListViewState for performance improvements. ([a3b37158](https://github.com/ensembleUI/ensemble/commit/a3b3715854b284f53c910237c9560e59d79fcf43))
 - **REFACTOR**: optimize list generation and improve scrolling animations in TV components. ([9610fad8](https://github.com/ensembleUI/ensemble/commit/9610fad83d8832edca03d373c16aa075feea86ca))
 - **REFACTOR**: improve focus handling in input and tap-enabled wrappers. ([6cdb78b7](https://github.com/ensembleUI/ensemble/commit/6cdb78b7deff526edc10f0ffdfeafdda8f6928fe))
 - **REFACTOR**: enhance focus handling in TV navigation and stabilize scrollbar state. ([146b1289](https://github.com/ensembleUI/ensemble/commit/146b1289e666f44a49af7f0411991a7872c3e07f))
 - **REFACTOR**: update TVScrollbarWidget state class name and improve focus handling. ([284cedb2](https://github.com/ensembleUI/ensemble/commit/284cedb23ddf54aafb92e1d21962005183b29706))
 - **REFACTOR**: improve TV detection logic and clean up unused focus handling code. ([85cbc40c](https://github.com/ensembleUI/ensemble/commit/85cbc40c5c9ad4ee68af93f92ecc4f1dd2bd3821))
 - **REFACTOR**: optimize visibility checks and boundary conditions in scroll handling. ([959f509e](https://github.com/ensembleUI/ensemble/commit/959f509ec82284b5575d89de0a4b2b38fd5709bb))
 - **REFACTOR**: remove indicatorSpacing property from Carousel. ([994d79ef](https://github.com/ensembleUI/ensemble/commit/994d79ef27dc1790c3e51a863e2c3f5264112c29))
 - **REFACTOR**: streamline TVOptions handling and improve focus state management. ([f5fdfbae](https://github.com/ensembleUI/ensemble/commit/f5fdfbae4cb5c27cfde8e34ce01ccafbfc3f405d))
 - **REFACTOR**: rename otp verification methods. ([7e3408e0](https://github.com/ensembleUI/ensemble/commit/7e3408e01a1006700be01e1f4403395eebd13f32))
 - **REFACTOR**: remove fallback for top and bottom inputs in TVFocusEdgesComposite. ([a16bbf66](https://github.com/ensembleUI/ensemble/commit/a16bbf6694a30adddb30bb93abc475b1fb2328c0))
 - **REFACTOR**: update TVFocusEdgeTargetComposite to use target properties for navigation. ([4af34749](https://github.com/ensembleUI/ensemble/commit/4af34749e880263f2936895871ff05a1ff035cda))
 - **REFACTOR**: remove deprecated section parameter and clean up focus group handling. ([720d598f](https://github.com/ensembleUI/ensemble/commit/720d598f28778499e0ac70be64a55ce72a5c5c1b))
 - **REFACTOR**: remove debug prints related to TV scrollbar handling and updated developer docs. ([d640ad20](https://github.com/ensembleUI/ensemble/commit/d640ad20f74f9cff6c9bf8cfd8cc21443c0d3a84))
 - **REFACTOR**: Remove unused imports across various files to clean up code… ([#2317](https://github.com/ensembleUI/ensemble/issues/2317)). ([e68b584c](https://github.com/ensembleUI/ensemble/commit/e68b584c5d8ac9c6ecb2e014027512481c2193dd))
 - **REFACTOR**: update dependencies and improve import statements. ([712e0bb8](https://github.com/ensembleUI/ensemble/commit/712e0bb8e2c42b0cef55b2dd93d5df76ef029ad0))
 - **REFACTOR**: remove font_awesome_flutter dependency and update icon usage. ([a5d66023](https://github.com/ensembleUI/ensemble/commit/a5d66023cff5da18f5390682cfe2ee1e536572b6))
 - **REFACTOR**(wifi): simplify WiFi operations and update permissions. ([628d9b1a](https://github.com/ensembleUI/ensemble/commit/628d9b1a52efd6312f04ab49a1f298c8dcaf4e9f))
 - **REFACTOR**(api): enhance provider resolution and improve SSE cancellation handling. ([cc167aba](https://github.com/ensembleUI/ensemble/commit/cc167abac6cbe01191c50c2c118ff2464c6d8233))
 - **REFACTOR**(tabbar): remove useIndexedTab setter  duplication from TabBarController. ([faafd299](https://github.com/ensembleUI/ensemble/commit/faafd2996c3f0a9b9609acfba4e3286165e2ca80))
 - **REFACTOR**(cdn): improve secret management and artifact handling in CdnDefinitionProvider. ([a2c87792](https://github.com/ensembleUI/ensemble/commit/a2c877925a4d2ac489aab8c5a89f3e66e4dd5a98))
 - **REFACTOR**: enhance navigation logic by evaluating payloads and improving menu item visibility handling. ([9992099b](https://github.com/ensembleUI/ensemble/commit/9992099b36504db84662eb7e2c4e51157b78d105))
 - **REFACTOR**: update color handling in various widget files to use withValues for opacity adjustments. ([47affb3a](https://github.com/ensembleUI/ensemble/commit/47affb3a3b8e84c092c9d912b85ed8987b828e19))
 - **REFACTOR**: update color handling in widget files to use withValues for opacity adjustments. ([562d8e9e](https://github.com/ensembleUI/ensemble/commit/562d8e9e5247d56362a783f6752a3c801016d1a6))
 - **REFACTOR**: replace MaterialState with WidgetState in theme and widget files for improved state management. ([77ece02f](https://github.com/ensembleUI/ensemble/commit/77ece02fecf121320e5f62e042ec993e5f7fd178))
 - **REFACTOR**: simplify payload handling in verification code actions. ([0441b40c](https://github.com/ensembleUI/ensemble/commit/0441b40c7e355eae9e7960f9ea15b41571d5d19d))
 - **REFACTOR**: update CdnDefinitionProvider documentation and clean up comment formatting for improved readability. ([59ae2e98](https://github.com/ensembleUI/ensemble/commit/59ae2e98ffae67e1e3d7d638d9c6fb8a3056a33e))
 - **REFACTOR**: enhance CdnDefinitionProvider by improving error messages, simplifying asset parsing, and refining translation handling. ([f58353c9](https://github.com/ensembleUI/ensemble/commit/f58353c960eedd8eeb1f1edbe14492c54acbc59a))
 - **REFACTOR**: update CdnDefinitionProvider to use a base URL and improve URL construction; change configuration to support CDN hosting. ([3c783cb5](https://github.com/ensembleUI/ensemble/commit/3c783cb5004a2123a8f8e448e30665fd6efa7038))
 - **REFACTOR**: update _parseTheme method to accept a Map and improve theme data handling. ([86110ff9](https://github.com/ensembleUI/ensemble/commit/86110ff9e619e88765b04a31cde0fab2683f0b0e))
 - **REFACTOR**: simplify lastUpdatedAt extraction in CdnDefinitionProvider. ([83f34d09](https://github.com/ensembleUI/ensemble/commit/83f34d097632009811482a2bae70902e991f3d37))
 - **REFACTOR**(stripe): rename onComplete to onSuccess in ShowPaymentSheetAction. ([deddd07c](https://github.com/ensembleUI/ensemble/commit/deddd07cd498d249aca5b15f33319b981adace47))
 - **REFACTOR**(adobe_analytics): streamline initialization and remove redundant checks. ([5714a3fc](https://github.com/ensembleUI/ensemble/commit/5714a3fc1820bb7522f3f08183d46dc727c300df))
 - **REFACTOR**: remove redundant event name checks in LogEvent class. ([09001583](https://github.com/ensembleUI/ensemble/commit/09001583522736c3c6876500ce24041ef47c8438))
 - **REFACTOR**: streamline Adobe Analytics event tracking and remove unused methods. ([d22e3aa8](https://github.com/ensembleUI/ensemble/commit/d22e3aa818a96b8b836ca88fde991b687eb2248c))
 - **REFACTOR**: replace root_jailbreak_sniffer with safe_device for enhanced device security checks. ([2b873f56](https://github.com/ensembleUI/ensemble/commit/2b873f56083dc7c16e79efabe4addc25e66ea327))
 - **REFACTOR**: update validateJsCode method to include DataContext parameter. ([cfee0493](https://github.com/ensembleUI/ensemble/commit/cfee049346da5a82528360b37bbbeb4ce0ff9cd2))
 - **REFACTOR**: update validateJsCode method to remove DataContext parameter. ([ab6bc651](https://github.com/ensembleUI/ensemble/commit/ab6bc651ad44cc07954cd408d72a1f19d977f384))
 - **REFACTOR**: remove no internet widget. ([e03359b2](https://github.com/ensembleUI/ensemble/commit/e03359b2dd6b1290bea39c71c69e2a3d5ad27c13))
 - **REFACTOR**: replace offline widget with error screen for no internet connection. ([b0163a1b](https://github.com/ensembleUI/ensemble/commit/b0163a1ba20eb72c7a459afb3dfa59e1729cf9bf))
 - **REFACTOR**: streamline caching mechanism in CdnDefinitionProvider by consolidating persistent cache keys and improving state management. ([9be858b0](https://github.com/ensembleUI/ensemble/commit/9be858b0265fc8c197c08d61d269b9bfdbd7a3ce))
 - **PERF**(image): cheaper bundled-asset lookup and decode size for bundled images ([#2426](https://github.com/ensembleUI/ensemble/issues/2426)). ([832cce47](https://github.com/ensembleUI/ensemble/commit/832cce470feb42a0d88e2f0e441ab231beeb361f))
 - **FIX**(security): encode Address widget Places proxy query parameters. ([1718c914](https://github.com/ensembleUI/ensemble/commit/1718c91414c9f961681ff9e6c8bcd8c49832b978))
 - **FIX**(security): stop WebView from bypassing TLS and unsafe-browsing defaults. ([a51ba979](https://github.com/ensembleUI/ensemble/commit/a51ba979ddb12fa3cb48af0f436e5a1cb1057fc7))
 - **FIX**: update device_info_plus dependency range. ([735a617a](https://github.com/ensembleUI/ensemble/commit/735a617a768f2a0440a0b9553cd48f54b6dc620e))
 - **FIX**(tv): resync id focus state after widget rebuilds. ([e556a88e](https://github.com/ensembleUI/ensemble/commit/e556a88efc5651fa06cc23c069b5a2b6e8ba3b88))
 - **FIX**(tv): preserve id focus state on rebuild. ([23c57fbf](https://github.com/ensembleUI/ensemble/commit/23c57fbfef6433ff1be1587d1d214530ad0d4de7))
 - **FIX**(deps): cap custom_refresh_indicator below 4.1.0 for the Flutter 3.27 floor. ([65d77aa3](https://github.com/ensembleUI/ensemble/commit/65d77aa3b758f36120cc98bb38a8b0fc97e63e96))
 - **FIX**(dependencies): pin html package version to avoid breaking changes with flutter_html. ([01d1dba0](https://github.com/ensembleUI/ensemble/commit/01d1dba0fe0d9935690257bd00d2d92b3dd7e9d5))
 - **FIX**: remove unused image cache manager override. ([596d5248](https://github.com/ensembleUI/ensemble/commit/596d524861ed39372383dd220e7238b975638e55))
 - **FIX**: remove internal image getters. ([ebc4d6e0](https://github.com/ensembleUI/ensemble/commit/ebc4d6e0f413d05aeae3f2b5549da41b63536773))
 - **FIX**: update documentation and code comments to remove flutter_pca references. ([1a01d00c](https://github.com/ensembleUI/ensemble/commit/1a01d00cc476e1abece0b71685aa313612b95300))
 - **FIX**: scope scrollbar metrics refresh to own scrollable, dedupe visibility logic. ([598b1768](https://github.com/ensembleUI/ensemble/commit/598b17687af4c5399f7ac32f2096b8bfbd8319d0))
 - **FIX**: enforce allowRedirect when using custom cache managers. ([cbf96164](https://github.com/ensembleUI/ensemble/commit/cbf961641d0c497fd984a5e5b322767838c7bff3))
 - **FIX**(tv): keep carousel focus on the settled slide. ([e5d6fa77](https://github.com/ensembleUI/ensemble/commit/e5d6fa7759bf744f2ccd2685587220528774eace))
 - **FIX**(tv): handle key repeat events for D-pad navigation. ([826af4e2](https://github.com/ensembleUI/ensemble/commit/826af4e2cf8e226dce49a6404d06f47fc662ab5e))
 - **FIX**: scope ListView focus probe. ([87b91b11](https://github.com/ensembleUI/ensemble/commit/87b91b11a939ee239c0a62a0e31557264c80f4b7))
 - **FIX**(reels): fix edge cases issue. ([467b359b](https://github.com/ensembleUI/ensemble/commit/467b359bc10f73a3df37b9df5a42238b155e6ad9))
 - **FIX**(tv): keep TVTooltipEntry constructor backward compatible. ([75e50fd8](https://github.com/ensembleUI/ensemble/commit/75e50fd87d984746605176c54cd6c2c35c58fac9))
 - **FIX**(carousel): keep the countdown indicator smooth after navigating back. ([592f79d9](https://github.com/ensembleUI/ensemble/commit/592f79d92b482a62381c31e642fabc363dfbd896))
 - **FIX**(tv): activate once when OK/Enter is held on a remote. ([81f120df](https://github.com/ensembleUI/ensemble/commit/81f120df09396d5eea80884bcc09ee4ffcb6d988))
 - **FIX**(tv): dismiss tooltip on Back without closing the host app. ([d45ad8f3](https://github.com/ensembleUI/ensemble/commit/d45ad8f3811e47dfc4da3c55de28dc89aeca562f))
 - **FIX**: block HTTP redirects for image loading to prevent redirect attacks. ([335bda62](https://github.com/ensembleUI/ensemble/commit/335bda62881f99e47a4e5043f1113fd3c7c62b12))
 - **FIX**: no need for null check. ([d889baaf](https://github.com/ensembleUI/ensemble/commit/d889baaf6a1cabbb4193476da51412d53f0d2974))
 - **FIX**(firestore): dedupe listenForChanges subscriptions to prevent crash ([#2257](https://github.com/ensembleUI/ensemble/issues/2257)). ([3e7a0416](https://github.com/ensembleUI/ensemble/commit/3e7a0416c04e30d24af593eabcf9a49c16d0458a))
 - **FIX**(webview): set cookies for inline HTML on native ([#2298](https://github.com/ensembleUI/ensemble/issues/2298)). ([79519031](https://github.com/ensembleUI/ensemble/commit/79519031e370abe7aa146cadd523f2c83d58da3d))
 - **FIX**(carousel): maintain focus on navigate back from the carousel. ([136c0e79](https://github.com/ensembleUI/ensemble/commit/136c0e79e2e1c3f8ddc07ac1d5415c9c655cf425))
 - **FIX**(navigation): keep Zoom as default Android page transition ([#2408](https://github.com/ensembleUI/ensemble/issues/2408)). ([93b77179](https://github.com/ensembleUI/ensemble/commit/93b7717947f476c1beb4014e1f66f0aaee955c20))
 - **FIX**(cdn): drop startup update check timeout. ([2e0d2a52](https://github.com/ensembleUI/ensemble/commit/2e0d2a5265aaba9754dcce1babe2c7cfb588f462))
 - **FIX**(cdn): load available update before first render on cold start. ([617796e0](https://github.com/ensembleUI/ensemble/commit/617796e05b24ca17f71527d365ee98699c8ed863))
 - **FIX**(navigation): only mirror managed route pops to browser history. ([29155b80](https://github.com/ensembleUI/ensemble/commit/29155b805eb5961336ce16a2dbf0d4c24891344b))
 - **FIX**(scope): keep direct listen() subscriptions when a State receives a new widget instance. ([8dfd389a](https://github.com/ensembleUI/ensemble/commit/8dfd389a8c01abe8809742f313a4071f41a53e47))
 - **FIX**: SSL pinning. ([b317d22d](https://github.com/ensembleUI/ensemble/commit/b317d22d57abcfbc0104a00406a3f45aadaa2b2f))
 - **FIX**(tv): use viewport position instead of screen size for scroll visibility. ([75dce03c](https://github.com/ensembleUI/ensemble/commit/75dce03c5d3229bdf3ba2c28f46f554cc983d9f1))
 - **FIX**(tv): render custom tabWidget in TV tab bar buttons. ([7781d19f](https://github.com/ensembleUI/ensemble/commit/7781d19f41178023f65c5d9ff3c2590820c93acb))
 - **FIX**: preserve carousel state across custom widget rebuilds. ([6c456643](https://github.com/ensembleUI/ensemble/commit/6c456643cd62e46553b8c44edf81734acfbf1f8e))
 - **FIX**: added message. ([6912e744](https://github.com/ensembleUI/ensemble/commit/6912e744b5f8d1e7661f566379482a33ec9842e0))
 - **FIX**: jump tab content back to its start on Back. ([55954287](https://github.com/ensembleUI/ensemble/commit/55954287a48cc2d63a754c5f2c11867cd574909b))
 - **FIX**: keep vertical carousel page on tab back. ([253fb456](https://github.com/ensembleUI/ensemble/commit/253fb456ede5866f03d6323e1f86eb8428bbc502))
 - **FIX**(action): restore page apiMap after executeAction completes. ([d1792947](https://github.com/ensembleUI/ensemble/commit/d179294746c602ea42588191365e6ed366d616d3))
 - **FIX**(sse): honor disconnect/dispose and cap error-path reconnects. ([01e667e3](https://github.com/ensembleUI/ensemble/commit/01e667e3ecc44c0e5470b97099742880e9c58de0))
 - **FIX**(page_model): add 'Actions' to the list of available types in PageModel. ([6dc07f06](https://github.com/ensembleUI/ensemble/commit/6dc07f06e447c5cdbf49be6f29a54e74fa6987e5))
 - **FIX**(cdn): serialize refresh and snapshot persisted cache metadata. ([4031a3a4](https://github.com/ensembleUI/ensemble/commit/4031a3a42b949d6f35b1b68dcf045b2b110b663a))
 - **FIX**: scroll tab content back to the top when Back returns focus to the tab. ([bbdf53fa](https://github.com/ensembleUI/ensemble/commit/bbdf53faad77d00f74c404934b2f4d715e0f9dc5))
 - **FIX**(sse): scope dispose to per-screen provider instance. ([49c0d730](https://github.com/ensembleUI/ensemble/commit/49c0d73006bf82b9f65b3a2911971a3c8ce5ed30))
 - **FIX**(upload): scope cancelAll to upload Workmanager tags only. ([4d763ac4](https://github.com/ensembleUI/ensemble/commit/4d763ac4c883363a96a6a5b8b3c264bf8fb3f0b3))
 - **FIX**(upload): schedule every background batch with unique Workmanager names. ([33829f9b](https://github.com/ensembleUI/ensemble/commit/33829f9b49da513c587a2e603609cf8d1af49723))
 - **FIX**(navigation): clamp navigateViewGroup index before PageController.jumpToPage. ([0ce6723a](https://github.com/ensembleUI/ensemble/commit/0ce6723a14095823fb5d2f1ba3938c45f76c289d))
 - **FIX**: uninitialized getIt and handle externalKey properly. ([9b46738a](https://github.com/ensembleUI/ensemble/commit/9b46738a4a9cde57f09db7f40d174baed9e57550))
 - **FIX**(upload): complete cancelAll when some tasks are already completed. ([93cfc387](https://github.com/ensembleUI/ensemble/commit/93cfc387e700a5a1cb1c327b85f68a8ac56011d2))
 - **FIX**(storage): defer binding dispatches until public storage clear completes. ([8c2a52de](https://github.com/ensembleUI/ensemble/commit/8c2a52de1e84c078ff01905c3bce07428f5dc5ba))
 - **FIX**(listview): sync ListViewCore scroll controller when parent swaps it. ([c792a8a6](https://github.com/ensembleUI/ensemble/commit/c792a8a673196a1ae2eedf92ef488be438644602))
 - **FIX**(page): cancel header timers and dedupe storage event listeners. ([2c45e427](https://github.com/ensembleUI/ensemble/commit/2c45e4273678ff91007d486137e264dedc9c2251))
 - **FIX**(navigation): clamp ViewGroup tab index when payloads shrink. ([2b62b4a2](https://github.com/ensembleUI/ensemble/commit/2b62b4a2072862c27e9292ca0d38cefa1d1d9fad))
 - **FIX**: multiple navigator key. ([7ae53f25](https://github.com/ensembleUI/ensemble/commit/7ae53f2542790c5fe0ec616d98f7aba69f277e3b))
 - **FIX**: keep the focus sensitive field focused on dialog open. ([efc94638](https://github.com/ensembleUI/ensemble/commit/efc94638254ed69c55f8bf8d1192cd5d2c51d6ba))
 - **FIX**: homeScreen mapping for CDN provider. ([d333c165](https://github.com/ensembleUI/ensemble/commit/d333c165f43f8c68dc838fd1a9acfa5041b05b51))
 - **FIX**: update ensemble_app_badger dependency to version 1.6.1. ([9df43b5f](https://github.com/ensembleUI/ensemble/commit/9df43b5fb063b9dcafb25d571267b6799980965c))
 - **FIX**: typo missing semi-colon. ([76d0d99a](https://github.com/ensembleUI/ensemble/commit/76d0d99a8a7f0a2b0f583cb7888c649cfd0b3282))
 - **FIX**(api): correct apiState assignment in HttpResponse class. ([07766dc5](https://github.com/ensembleUI/ensemble/commit/07766dc5d67ebc886b81482fd71fefffadebea15))
 - **FIX**: revert the name to logEvent. ([e2b4abe3](https://github.com/ensembleUI/ensemble/commit/e2b4abe3744c313dbcaeb69861518348a39dd600))
 - **FIX**: refine route change subscription logic in PageGroupState. ([02e03f33](https://github.com/ensembleUI/ensemble/commit/02e03f3321539a01e8dafa776060395f8106a6bd))
 - **FIX**(execute_action): update payload key from 'action' to 'body' in ExecuteActionAction class. ([7e1b8466](https://github.com/ensembleUI/ensemble/commit/7e1b846611b4da27f21fa3474d8a6de05b40b768))
 - **FIX**: semantics handling for aria-label. ([1ef42542](https://github.com/ensembleUI/ensemble/commit/1ef42542757da00f3f86b449764a94d7badb9eba))
 - **FIX**: ensure EnsembleConfigService is initialized before accessing config. ([1f8df899](https://github.com/ensembleUI/ensemble/commit/1f8df8997f7a9ab2dffae88ad96ac898cb49fa0a))
 - **FIX**: handle exceptions in getLocalAssetFullPath. ([8844d487](https://github.com/ensembleUI/ensemble/commit/8844d4874ddde3e7a3244e663c5cdcf0ee6520b7))
 - **FIX**(page_model): convert keys to strings in merged global actions. ([4dcb7e4a](https://github.com/ensembleUI/ensemble/commit/4dcb7e4a888a6259cb4f1a8daceb6338731ec6c8))
 - **FIX**(page_group): ensure default value for switchScreen in condition. ([eb222828](https://github.com/ensembleUI/ensemble/commit/eb222828e52f61c144db05a4cdb6c74f8ab52521))
 - **FIX**(widget): improve semantics label handling in EWidgetState. ([24fe4bd9](https://github.com/ensembleUI/ensemble/commit/24fe4bd914a98f3cf10bd3113bd2d0fd599f067b))
 - **FIX**(firestore_types): handle FirestoreTimestamp conversion in EnsembleFieldValue class. ([a4e8dba0](https://github.com/ensembleUI/ensemble/commit/a4e8dba0142250eee12b09fd012ae85e5ac18f2f))
 - **FIX**(phone_contact): replace RuntimeError with debugPrint for missing contact photo. ([b36b399d](https://github.com/ensembleUI/ensemble/commit/b36b399d91fad26e46e14f0845c624a3f8b768c9))
 - **FIX**(invoke_api_action): handle FirestoreResponse in error handling. ([c8cb1c7b](https://github.com/ensembleUI/ensemble/commit/c8cb1c7b1bb97405bc61893338b1aeab53838a8f))
 - **FIX**(notification_manager): initialize message handling on startup. ([9ca35acb](https://github.com/ensembleUI/ensemble/commit/9ca35acbd9b868198acb29fa618841b362ac8d19))
 - **FIX**: bad state no element on scrollabletabbar. ([f45b71e6](https://github.com/ensembleUI/ensemble/commit/f45b71e67caef2fc7753a837a7c1f27db0eeb4a2))
 - **FIX**(scope): remove redundant listener cleanup in ScopeManager. ([5b6d9c84](https://github.com/ensembleUI/ensemble/commit/5b6d9c844f72205efe9a0e9550cc424ed54ac24c))
 - **FIX**(incorrect header format): explicit convertion of header entry into string. ([84ead788](https://github.com/ensembleUI/ensemble/commit/84ead788a7cd0b1aee50292eabf07bc8ae3c490d))
 - **FIX**(stripe): correct onSuccess callback reference in ShowPaymentSheetAction. ([60ce6612](https://github.com/ensembleUI/ensemble/commit/60ce661276fadee0d8ae863680d4a28c603597ca))
 - **FIX**(ensemble_widget): update binding owner management to use page data for scope. ([ad8d5d64](https://github.com/ensembleUI/ensemble/commit/ad8d5d643b9d0f49f2e346ef5e72d88de19e1d75))
 - **FIX**(tv): reveal focused items in idle page-snapping pagers by whole pages. ([411591c6](https://github.com/ensembleUI/ensemble/commit/411591c60db2cb998a80ed83c3f23b7bef6c646b))
 - **FIX**(scope): improve listener cleanup and restore binding subscriptions for widgets. ([9d0a6553](https://github.com/ensembleUI/ensemble/commit/9d0a6553f4cd0c92bf14050a794a3e47d7478761))
 - **FIX**: evaluating the saveFile action properties. ([dedb9658](https://github.com/ensembleUI/ensemble/commit/dedb9658a8ba16c443de6abce0f3130256f19ad9))
 - **FIX**: correct typo in calendar widget tooltip property. ([dc6d7312](https://github.com/ensembleUI/ensemble/commit/dc6d7312fe0712f41b81dd3c0888215146c6d173))
 - **FIX**(tv): scroll the outer lane only after a pager page move settles. ([107f4c6b](https://github.com/ensembleUI/ensemble/commit/107f4c6bdfef680d1e4e1b1c4f35a41a1a1339c0))
 - **FIX**: unreliable showpreview. ([2365d35e](https://github.com/ensembleUI/ensemble/commit/2365d35e5b44743d1924ce5c6e7875676858296b))
 - **FIX**: auto complete dropdown selected label. ([80b9c8f5](https://github.com/ensembleUI/ensemble/commit/80b9c8f54c753aca7884fd12ed449c5f019d981b))
 - **FIX**: fluttertoast breaking changes. ([d29696d3](https://github.com/ensembleUI/ensemble/commit/d29696d3a4869ce0837c1f200e5ccfe7aa1449f7))
 - **FIX**(cdn): reset invalid manifest cache state. ([4e060421](https://github.com/ensembleUI/ensemble/commit/4e060421ebf7ba2121284ba93c825db7370b8f2d))
 - **FIX**(device): update screenOrientation to use enum name for clarity. ([41b9dee0](https://github.com/ensembleUI/ensemble/commit/41b9dee0c974a06882db5edbd1219084ad81fc9c))
 - **FIX**(security): sanitize saveFile names before writing to storage. ([a3db4674](https://github.com/ensembleUI/ensemble/commit/a3db467427bd473e3b1a02c113369bcdaa75b6a4))
 - **FIX**(security): reject unsafe screen selectors in remote definition fetches. ([db7de5b2](https://github.com/ensembleUI/ensemble/commit/db7de5b28f45c0dd2438ff7d0e1bea61bba1da6d))
 - **FIX**: enhance package name and signature validation in DeviceSecurity class. ([1cecfd8e](https://github.com/ensembleUI/ensemble/commit/1cecfd8ee3f94f071eb292e1b450166f8244ba22))
 - **FIX**(tv): ensure carousel navigation respects loop boundaries and maintains focus. ([26d06181](https://github.com/ensembleUI/ensemble/commit/26d06181234b0bd8c39f6b801481ee7819cbd8c9))
 - **FIX**(page-group): notify selected page on ViewGroup resume. ([ff4cbfc4](https://github.com/ensembleUI/ensemble/commit/ff4cbfc4321635db54cf70bfc4650005fb9aa1de))
 - **FIX**(layout): restore scroll controller when leaving footer scope. ([9f20ea43](https://github.com/ensembleUI/ensemble/commit/9f20ea43ddb389d6a718122dc01240fc5d3d3932))
 - **FIX**: add ActionType.getNetworkInfo to ActionInvokable. ([c7091665](https://github.com/ensembleUI/ensemble/commit/c7091665da2b933cab6aca8161c46ca16760c621))
 - **FIX**: storage updates to page group as well. ([ab6e3c61](https://github.com/ensembleUI/ensemble/commit/ab6e3c613e4e33b7f5f12fe2c4cb517c75cba25c))
 - **FIX**: converted Date objects to Timestamps. ([f59d69d3](https://github.com/ensembleUI/ensemble/commit/f59d69d37154e82a7e195275def76c0f69b19da9))
 - **FIX**: updated the ensemble artifacts logic to have presistent storage. ([bd9b5957](https://github.com/ensembleUI/ensemble/commit/bd9b5957fb85c2f6cada8243b25dc499b6f8bc2d))
 - **FIX**: CheckPermission action execution logic. ([b0af7e40](https://github.com/ensembleUI/ensemble/commit/b0af7e406e5504dc45443091a9657723242f363c))
 - **FIX**(security): block path traversal in local bundled screen resolution. ([b317c925](https://github.com/ensembleUI/ensemble/commit/b317c9256d96cd01f3183866d3f5e38bfe9b6ff7))
 - **FIX**: enhance TV scrollbar widget, list view, tab bar, and box wrapper. ([8d182097](https://github.com/ensembleUI/ensemble/commit/8d182097b94063ce55f1a6d9cf557cf6d86d7025))
 - **FIX**(grid_view): place cacheExtent deprecation ignore above the argument. ([90e24c61](https://github.com/ensembleUI/ensemble/commit/90e24c61965f05cf8eeba35b9f8eb2a44a4b78e7))
 - **FIX**(cdn): normalize platform in User-Agent string and update test description ([#2429](https://github.com/ensembleUI/ensemble/issues/2429)). ([4f7a4a4e](https://github.com/ensembleUI/ensemble/commit/4f7a4a4e8e11cfc2e49ec9e6f02c08f3780c1878))
 - **FIX**: firebase phone auth actions invokable. ([fe94ae21](https://github.com/ensembleUI/ensemble/commit/fe94ae21627c8460028860a8452b71dd99c18cf6))
 - **FIX**: add Bluetooth action types to ActionInvokable. ([8e662847](https://github.com/ensembleUI/ensemble/commit/8e662847ced9033b8cdbffebfec14dcb98e55f18))
 - **FIX**: type comma. ([f0749e36](https://github.com/ensembleUI/ensemble/commit/f0749e36da3e1f3e39866039b1062bd8f81319ee))
 - **FIX**(tv): preserve pager alignment during focus scroll. ([c944129d](https://github.com/ensembleUI/ensemble/commit/c944129df755474aeddc4727f9a2259cdedc3155))
 - **FIX**(scope): enhance binding listener restoration with owner scope management. ([94a97553](https://github.com/ensembleUI/ensemble/commit/94a97553411a674f73915cf6323777fba39cf351))
 - **FIX**(scope): improve listener cleanup and prevent leaks on dialog and bottom sheet closure. ([db65b59a](https://github.com/ensembleUI/ensemble/commit/db65b59ad3e2f6505d03f3cfad4693e4230e01e1))
 - **FIX**(listview): dispose owned scroll controller. ([e5d1c101](https://github.com/ensembleUI/ensemble/commit/e5d1c101080f49ac0596f09d93c1d2df4e4dff22))
 - **FEAT**(ensemble): enhance reusable Actions handling. ([00973129](https://github.com/ensembleUI/ensemble/commit/009731290782caa46ac2bef5e4ec5658714850b2))
 - **FEAT**(cdn): enhance CDN request handling with dynamic headers and versioning. ([f6635c76](https://github.com/ensembleUI/ensemble/commit/f6635c76cced1c921a61ac9e198d4e6bbf4202ea))
 - **FEAT**(wifi): add WiFi connection capabilities. ([b4194289](https://github.com/ensembleUI/ensemble/commit/b41942890e2c1ea15a804eadf183b9b81d779948))
 - **FEAT**(webview): add HTML content and JavaScript injection support. ([b54a3297](https://github.com/ensembleUI/ensemble/commit/b54a3297de9ca1b276542cf76887cf47eecefef7))
 - **FEAT**(cdn): implement CDN asset caching mechanism. ([7cc9f878](https://github.com/ensembleUI/ensemble/commit/7cc9f878591c71d6eb26ec2571e069e427d50e76))
 - **FEAT**: add loading widget support for image and avatar components. ([a34838cb](https://github.com/ensembleUI/ensemble/commit/a34838cbbd007fafeacc8f8a6f5f20adf7872e91))
 - **FEAT**(cdn): enhance asset cache initialization and cleanup. ([9737308c](https://github.com/ensembleUI/ensemble/commit/9737308cd5442f4b1f489e067048ac50b8a991aa))
 - **FEAT**(device): streamline MediaQuery capability and add device metric notifications. ([991650b6](https://github.com/ensembleUI/ensemble/commit/991650b6666e615eca2e9b7f8418af847a08d3d0))
 - **FEAT**(cdn): enhance asset key management and prefetching. ([280d35c6](https://github.com/ensembleUI/ensemble/commit/280d35c6c09c8d191892f10d13d0c79de9c99ad2))
 - **FEAT**(cdn): improve asset cache management and cleanup. ([24f09d4c](https://github.com/ensembleUI/ensemble/commit/24f09d4cdefd1746c1700538b103769e20dc0ad4))
 - **FEAT**: enhance LocalAssetsService with environment variable merging and asset loading. ([359793a3](https://github.com/ensembleUI/ensemble/commit/359793a3b6e801e8f97b985da1f1663213e5580b))
 - **FEAT**: Add reactive orientation support to Device class. ([47fc9314](https://github.com/ensembleUI/ensemble/commit/47fc93148c1eeaea7e87c4eb4131aa368726e9f7))
 - **FEAT**: update .gitignore and enhance ensemble module structure. ([5ec1b8eb](https://github.com/ensembleUI/ensemble/commit/5ec1b8eb926b00d2d0de4ea7f922f5f6e7e5ed9e))
 - **FEAT**(tab): fix persistentTabBar behavior with listview. ([ed51255a](https://github.com/ensembleUI/ensemble/commit/ed51255a0b8456c9ec3654f6ddce1e315cae9d77))
 - **FEAT**(tabbar): add indexed tab mode with on-demand tab building and caching. ([93cd430b](https://github.com/ensembleUI/ensemble/commit/93cd430b0b700ae123ddf378f627ab884067f515))
 - **FEAT**(tabbar): improve focus management and scrolling behavior for tab navigation. ([0ccb49f7](https://github.com/ensembleUI/ensemble/commit/0ccb49f7cf328f0867ad8dd371bb2af4165fe9a2))
 - **FEAT**(cdn): enhance CdnDefinitionProvider with environment variable handling and secret management. ([42669188](https://github.com/ensembleUI/ensemble/commit/42669188ea423c9dba5beac449ee38853f01b88b))
 - **FEAT**(tab): add persistentTabBar option for keep the tab pinned. ([bbafb0d1](https://github.com/ensembleUI/ensemble/commit/bbafb0d1c3be1f321cbe92f3cc0d8598e476dde0))
 - **FEAT**(image): enhance header evaluation for dynamic HTTP headers in image requests. ([e24544fe](https://github.com/ensembleUI/ensemble/commit/e24544fe2587a4119f6c4a8242e9b51948eef57c))
 - **FEAT**(tabs): add testId property for tab items and improve asset loadi… ([#2392](https://github.com/ensembleUI/ensemble/issues/2392)). ([3226a591](https://github.com/ensembleUI/ensemble/commit/3226a59125a8129ce0b2752409a890e1af14e5b8))
 - **FEAT**(image): add support for custom HTTP headers in image requests. ([3a304a2c](https://github.com/ensembleUI/ensemble/commit/3a304a2cd01a2af6046a327a9380cf259cb1e37e))
 - **FEAT**(tab_bar): enhance tab selection logic to preserve selected tab d… ([#2402](https://github.com/ensembleUI/ensemble/issues/2402)). ([cc1a70b2](https://github.com/ensembleUI/ensemble/commit/cc1a70b22077c9edc09cdcb46075a9a89575de9c))
 - **FEAT**(dotenv): implement dotenv bundle parsing and refactor config loading. ([0a987c94](https://github.com/ensembleUI/ensemble/commit/0a987c94aef06e2b220fca85c1d8f43c707fd506))
 - **FEAT**: Add ES6 parser and interpreter runtime support ([#2320](https://github.com/ensembleUI/ensemble/issues/2320)). ([8902b10f](https://github.com/ensembleUI/ensemble/commit/8902b10f0d842dc8a1d99ffd87f05d4ed92db8b3))
 - **FEAT**(action): add ActionType.executeAction to ActionInvokable class. ([b5cc5a4a](https://github.com/ensembleUI/ensemble/commit/b5cc5a4af5ac95b0ed4971349f5cf5ab9a481672))
 - **FEAT**(lottie): add custom Lottie decoder for .lottie file ext support. ([cc73e7cf](https://github.com/ensembleUI/ensemble/commit/cc73e7cf87475a7e538b0c88a099a90c5c63af21))
 - **FEAT**(env): enhance environment variable loading and parsing. ([b7666ceb](https://github.com/ensembleUI/ensemble/commit/b7666ceb292427ad24445cc3080a68e9aca8c47a))
 - **FEAT**(cdn_provider): add runtime translation refresh and testing capabilities. ([c9ba1fd2](https://github.com/ensembleUI/ensemble/commit/c9ba1fd23c34031c96e2248f1b05cf2ba2b4bc88))
 - **FEAT**: implement edge navigation inhrit form parent. ([b927f089](https://github.com/ensembleUI/ensemble/commit/b927f08954a953e6f49e129c26046e97a0dd0881))
 - **FEAT**(secure_storage): enhance secure storage actions with optional encryption parameters. ([dee0bb57](https://github.com/ensembleUI/ensemble/commit/dee0bb571152e95b4cdc658924b2399c6b4f58b4))
 - **FEAT**: add indicatorSpacing, indicatorLeadingWidget, and indicatorTrailingWidget to Carousel. ([07b8c17f](https://github.com/ensembleUI/ensemble/commit/07b8c17fed9e2982207b7b47cc91e6d67bc27434))
 - **FEAT**(test_runner): support live Firebase and HTTP under flutter test ([#2321](https://github.com/ensembleUI/ensemble/issues/2321)). ([9ffe6994](https://github.com/ensembleUI/ensemble/commit/9ffe6994322370ca32a79f1ce75eb06bee251018))
 - **FEAT**: implement row position memory for TVFocusWidget navigation. ([f9856127](https://github.com/ensembleUI/ensemble/commit/f9856127d3af54569c88ec536699195c7896f7d2))
 - **FEAT**(actions): introduce reusable action execution framework. ([482d7de9](https://github.com/ensembleUI/ensemble/commit/482d7de922433bb41a282cfdd018f13866fe511f))
 - **FEAT**(remote_config): add Firebase Remote Config integration. ([906f0133](https://github.com/ensembleUI/ensemble/commit/906f013322dcda45a1740db24b5e21f63ea372e5))
 - **FEAT**(face_camera): separate face detection from ensemble_camera into separate module. ([9857c3cc](https://github.com/ensembleUI/ensemble/commit/9857c3cc3048f2c8879feeb07d77b084181010cd))
 - **FEAT**: add spans support to Text widget for inline rich text and widget embedding. ([69f92b19](https://github.com/ensembleUI/ensemble/commit/69f92b19502c9b7db8248123e192f808b64d1869))
 - **FEAT**: add rememberRowPosition option for enhanced TV focus navigation and optimized the traversal. ([2f67b206](https://github.com/ensembleUI/ensemble/commit/2f67b206e08ad3c93661fc6651209ad58948ade8))
 - **FEAT**(navigation): add static navigatorKey to EnsembleApp and update dismissBottomSheet logic. ([4ec3f9b9](https://github.com/ensembleUI/ensemble/commit/4ec3f9b9dd61f99e1eeb42781309452f036b1ab7))
 - **FEAT**(api): implement DisconnectSSEAction and enhance SSE management. ([e75dce32](https://github.com/ensembleUI/ensemble/commit/e75dce323021aaa7797b63222d1fee7f700a8627))
 - **FEAT**(api): add Server-Sent Events (SSE) API provider. ([c95b8789](https://github.com/ensembleUI/ensemble/commit/c95b87894108ed32de833fa6d83dc52ba3b0cf1e))
 - **FEAT**: load secrets from .env.secrets file in SecretsStore class. ([16adc60b](https://github.com/ensembleUI/ensemble/commit/16adc60bb426a9a71e146d986d4332107dc4f388))
 - **FEAT**: implement row position memory management for TV navigation and focus handling. ([60f2fa78](https://github.com/ensembleUI/ensemble/commit/60f2fa786aae62deebdce0f956c3a0a3b71a0a97))
 - **FEAT**: enhance TV navigation by refining focus selection and caching tile contents. ([d9e8b89c](https://github.com/ensembleUI/ensemble/commit/d9e8b89cffaed47014a97d78b3dfac725ed09766))
 - **FEAT**: add allowRedirect option for Avatar and EnsembleImage widgets. ([1a466c6a](https://github.com/ensembleUI/ensemble/commit/1a466c6a22f46dfb1a6a6931fd36658a33415c30))
 - **FEAT**: add focus indicator and tab colors for TV navigation. ([7f1625b4](https://github.com/ensembleUI/ensemble/commit/7f1625b48d3509226cc462d5916f1f6e6124d00b))
 - **FEAT**(tv): enhance Back key handling for TabBar navigation and add tests. ([1bc91680](https://github.com/ensembleUI/ensemble/commit/1bc91680020f48447eb49ad03a73f25b8d146490))
 - **FEAT**(tv): implement Back key handling to focus selected tab in TabBar. ([2f5f7012](https://github.com/ensembleUI/ensemble/commit/2f5f70124e9262d72969730684d37037030678c8))
 - **FEAT**: Add native Chart widget ([#2412](https://github.com/ensembleUI/ensemble/issues/2412)). ([1cef5e3b](https://github.com/ensembleUI/ensemble/commit/1cef5e3b482475daeaeffdc3cab7d976a0f734b8))
 - **FEAT**: add tests. ([495f86bc](https://github.com/ensembleUI/ensemble/commit/495f86bc1ae7baa91baa138516a83fb736164cb6))
 - **FEAT**: implement XChaCha20-Poly1305 decryption for secrets in CdnDefinitionProvider, enhancing security and payload handling. ([94ec0b19](https://github.com/ensembleUI/ensemble/commit/94ec0b1905ae903d83618c50a828238ba65f6a05))
 - **FEAT**(tv): add opt-in focusHighlightColor, outside and gap scrollbar options. ([7c302f58](https://github.com/ensembleUI/ensemble/commit/7c302f5817b34db3881099eea1ec21da80e716ac))
 - **FEAT**(tv): add tvOptions.allowSelectRepeat; held OK activates once by default. ([a6b2d434](https://github.com/ensembleUI/ensemble/commit/a6b2d434f446387dfcfd2c32e85d55b59686a0e3))
 - **FEAT**(runtime): page-scoped event bus, API disposal guards, storage cleanup. ([f5b5c613](https://github.com/ensembleUI/ensemble/commit/f5b5c613934ba7e66831334fe9900a992c5fe9b1))
 - **FEAT**(listview): add support for scroll direction in ListView. ([aa2c6095](https://github.com/ensembleUI/ensemble/commit/aa2c609548a2e297a77f9519587356aba43d5db2))
 - **FEAT**: add CDN definition provider. ([c1746d87](https://github.com/ensembleUI/ensemble/commit/c1746d87bd7886a6a20a087f772c5a5efd363804))
 - **FEAT**: added firebase analytics rest of unsupported functions. ([04f34898](https://github.com/ensembleUI/ensemble/commit/04f34898dd4a033a130084c0656b769de99e20f1))
 - **FEAT**(tv): scroll focused scrollbar into view. ([7566c5d6](https://github.com/ensembleUI/ensemble/commit/7566c5d6d489cef683542a1c1e3e413441f3ced5))
 - **FEAT**(tv): enhance scrollbar visibility with shared scroll tuning options. ([ccb1f4b5](https://github.com/ensembleUI/ensemble/commit/ccb1f4b5ee5e19227d0fd7ed89ece27732d68784))
 - **FEAT**(image): add blur property for a consistent Gaussian blur. ([323578f1](https://github.com/ensembleUI/ensemble/commit/323578f1a126c2143a846b1f2d2cae79740641c7))
 - **FEAT**(page): add collapsible header support and dynamic title bar height updates. ([d35eba01](https://github.com/ensembleUI/ensemble/commit/d35eba015c0a26429aa4201504bed7c686ed096b))
 - **FEAT**(image): fix loading placeholder handling for SVG and non-SVG images. ([7d57e054](https://github.com/ensembleUI/ensemble/commit/7d57e0547714bd9e7f61ee182db70131b634dc90))
 - **FEAT**: add cacheExtent property to list and grid view. ([0511971e](https://github.com/ensembleUI/ensemble/commit/0511971e3970a13cdf10ca9efa6372ca3a3f591e))
 - **FEAT**(widget): enhance semantics label retrieval logic. ([7ddb5d55](https://github.com/ensembleUI/ensemble/commit/7ddb5d55634fe7aa0c4a3000671e37dc8f9b9e73))
 - **FEAT**(action_scope): enhance event handler registration and scope prep… ([#2344](https://github.com/ensembleUI/ensemble/issues/2344)). ([33dce9cd](https://github.com/ensembleUI/ensemble/commit/33dce9cd35a82410ec2e7ed042ac238745679c02))
 - **FEAT**: improve bracket layout and focus handling. ([16e11d0d](https://github.com/ensembleUI/ensemble/commit/16e11d0d5c7818358b057363fd3fcc177f461433))
 - **FEAT**(stripe): add initializeStripe action and update payment sheet functionality. ([5622bd40](https://github.com/ensembleUI/ensemble/commit/5622bd40b4b21a21b55154444e2dbe2802b1dc68))
 - **FEAT**(navigation): add declarative navigation stack support ([#2351](https://github.com/ensembleUI/ensemble/issues/2351)). ([6e58cfb5](https://github.com/ensembleUI/ensemble/commit/6e58cfb5a211b513423056babee9ae32fcfb4cbf))
 - **FEAT**(stripe): add Stripe payment integration module. ([1f29b783](https://github.com/ensembleUI/ensemble/commit/1f29b783f640e4cd6227c8bd36fd328b0b3f3f57))
 - **FEAT**(border): add dashed and dotted borderStyle for container widgets ([#2356](https://github.com/ensembleUI/ensemble/issues/2356)). ([26d747ed](https://github.com/ensembleUI/ensemble/commit/26d747ed23a14d5138aa35d5833255ae337a6655))
 - **FEAT**(wifi): enhance error handling for Wi-Fi connection failures ([#2355](https://github.com/ensembleUI/ensemble/issues/2355)). ([91e71af2](https://github.com/ensembleUI/ensemble/commit/91e71af2d404b793f11318682453efe782e5b8a1))
 - **FEAT**(tab-bar): add customizable divider thickness. ([a0c5252f](https://github.com/ensembleUI/ensemble/commit/a0c5252f805178b834bd0917ca1fb904947b0dd9))
 - **FEAT**(tab-bar): enhance custom divider handling and layout adjustments. ([eff63820](https://github.com/ensembleUI/ensemble/commit/eff6382056257aa94592be7b448e71969c9c08a1))
 - **FEAT**(border): support decimal border widths and radii. ([c4abae35](https://github.com/ensembleUI/ensemble/commit/c4abae355bf192f4ea01503a398bedd09535b66e))
 - **FEAT**(ensemble_test_runner): add UI observation and improve test diagnostics ([#2375](https://github.com/ensembleUI/ensemble/issues/2375)). ([ba817c19](https://github.com/ensembleUI/ensemble/commit/ba817c19f3c04c4ffc8b411ec5b6e873c6e8bb39))
 - **FEAT**: introduce global action support in ensemble test runner ([#2422](https://github.com/ensembleUI/ensemble/issues/2422)). ([ee6062c7](https://github.com/ensembleUI/ensemble/commit/ee6062c7f1dfe0cc2ee62013dfbe84858b18dfa8))
 - **FEAT**: integrate Assurance functionality into Adobe Analytics module. ([7e16c4e9](https://github.com/ensembleUI/ensemble/commit/7e16c4e9e7b7795e3b9517f264096601c32c1f69))
 - **FEAT**: integrate user profile management into Adobe Analytics module. ([e30660ee](https://github.com/ensembleUI/ensemble/commit/e30660ee8f201db10ad1a30e5c3e94c7a08e585b))
 - **FEAT**: add consent management to Adobe Analytics module. ([9a8a750f](https://github.com/ensembleUI/ensemble/commit/9a8a750f94699a20ada3d1606184df57dbee3720))
 - **FEAT**: enhance Adobe Analytics module with core, edge, and identity functionalities. ([a49e1224](https://github.com/ensembleUI/ensemble/commit/a49e1224f322b4780467d6e9b794e3896a0958fa))
 - **FEAT**: update Adobe Analytics methods to return dynamic results. ([3a9caf08](https://github.com/ensembleUI/ensemble/commit/3a9caf08fa37c03484ff3c04be4bf18bb6bd4d68))
 - **FEAT**: add setupAssurance method to Adobe Analytics module for session management. ([9d01e220](https://github.com/ensembleUI/ensemble/commit/9d01e2201f97baf1320ace14271ee70ceae3255e))
 - **FEAT**: enhance Adobe Analytics event tracking with timeout handling and parameter type adjustments. ([48d4880c](https://github.com/ensembleUI/ensemble/commit/48d4880c3138e463665b704681eec3d5f57188b7))
 - **FEAT**(border): extend decimal border width/radius support to schemas, inputs, and menus. ([49cbdf7d](https://github.com/ensembleUI/ensemble/commit/49cbdf7d13c1d05987a18b9211e3d1637259f0b8))
 - **FEAT**: add Adobe Analytics module for Ensemble integration. ([77fadddb](https://github.com/ensembleUI/ensemble/commit/77fadddb913ed20834f977db0fe78ee79c93005b))
 - **FEAT**(border): update borderWidth handling to support direct double values. ([7d7ef55a](https://github.com/ensembleUI/ensemble/commit/7d7ef55a025867ed7b525d491169063cca3ce6cb))
 - **FEAT**(tab-bar): add overlay indicator option. ([eb025443](https://github.com/ensembleUI/ensemble/commit/eb0254430a2443be2f51d9fc4634e1c53d3d8de5))
 - **FEAT**(tv): add TV tooltip popover with focus management and dismiss functionality. ([44bdf149](https://github.com/ensembleUI/ensemble/commit/44bdf14920f1b535b217bd399e4c7ce65ec5d1c5))
 - **FEAT**(tooltip): enhance TV tooltip popover focus management with parentNode support. ([abccdedf](https://github.com/ensembleUI/ensemble/commit/abccdedf5bdb6b01110af6159230f8136e7d9599))
 - **FEAT**: add new action types for badge management. ([71c98763](https://github.com/ensembleUI/ensemble/commit/71c987631dbc0d82f1f206e8607cc9abc5a5df34))
 - **FEAT**: implement PlaidLinkAction execution logic. ([0db8e85a](https://github.com/ensembleUI/ensemble/commit/0db8e85af03ec8275b1d30137789230518a2dedd))
 - **FEAT**(tooltip): add onTriggered action and enable/disable options for TV tooltip popover. ([1bf4d151](https://github.com/ensembleUI/ensemble/commit/1bf4d1519b9e739c95a5a7469a2326f0606176b5))
 - **FEAT**(tooltip): improve tooltip options evaluation and focus management. ([e2c7ebb5](https://github.com/ensembleUI/ensemble/commit/e2c7ebb5289f00dfb14f7e4a8fe12c8e9b5728ef))
 - **FEAT**: simplify EnsembleStorage method mappings and enhance JSValidator property access error handling. ([05661a5e](https://github.com/ensembleUI/ensemble/commit/05661a5e0d132cbc0342a88f90d8da5521185ec6))
 - **FEAT**: update EnsembleStorage methods to accept dynamic values for setProperty and implement property access checks. ([1e3373a5](https://github.com/ensembleUI/ensemble/commit/1e3373a50185a2732c8468c4f4743da25e72a279))
 - **FEAT**: refactor JSInterpreter validation logic into JSValidator for improved error handling and context-aware checks. ([b47d93ac](https://github.com/ensembleUI/ensemble/commit/b47d93ac1db79e65dc77082c127ca867c5f437a4))
 - **FEAT**: enhance JS code validation in DevMode and add detailed error handling. ([00d0f617](https://github.com/ensembleUI/ensemble/commit/00d0f6172ff96eb2368aca85c6199da12d937db5))
 - **FEAT**(tooltip): optimize TV tooltip content and animation handling during rebuilds. ([0fff74b0](https://github.com/ensembleUI/ensemble/commit/0fff74b096e27b1d702f41b7fabf37a9c316edba))
 - **FEAT**(ensemble_widget): manage shared controller bindings and improve listener cleanup. ([0789d5df](https://github.com/ensembleUI/ensemble/commit/0789d5dffcdae180e02a4f1bef4f2aa75437a371))
 - **FEAT**: add JS code validation method in DevMode class. ([6006ffcb](https://github.com/ensembleUI/ensemble/commit/6006ffcbd1e10044d25109f0574bd858a1db43dd))
 - **FEAT**(chat): enhance chat loading state handling and add optional reas… ([#2360](https://github.com/ensembleUI/ensemble/issues/2360)). ([fbb13c22](https://github.com/ensembleUI/ensemble/commit/fbb13c227228b6d763844691b867158a396c11c1))
 - **FEAT**(ensemble_test_runner): add device-based integration testing mode ([#2367](https://github.com/ensembleUI/ensemble/issues/2367)). ([e91507ed](https://github.com/ensembleUI/ensemble/commit/e91507ed366fd82d3ddb97c35e6374917c209d1f))
 - **FEAT**(tv): implement focus-aware header collapse and background widget support. ([5d7cee63](https://github.com/ensembleUI/ensemble/commit/5d7cee63b856dd276fdfdd8f935cd0e3340d80b0))
 - **FEAT**(tv): update collapsible header configuration and add tests for TV focus behavior. ([9ba88a8a](https://github.com/ensembleUI/ensemble/commit/9ba88a8a28604152f74f4976cd83c1f9586db0ec))
 - **FEAT**(tabbar): enhance focus management and add support for flex-based stretched layouts. ([d4406c0b](https://github.com/ensembleUI/ensemble/commit/d4406c0bafc6ebef048cce4a3c181b1ee053e1b8))
 - **FEAT**: reinitialize app state when internet connectivity is restored. ([e914e337](https://github.com/ensembleUI/ensemble/commit/e914e337e54bbe539f08aa192b0a50b118708a00))
 - **FEAT**(ensemble_test_runner): add ensemble test runner workflow and enh… ([#2371](https://github.com/ensembleUI/ensemble/issues/2371)). ([a8a80e1d](https://github.com/ensembleUI/ensemble/commit/a8a80e1d0dd7a4ab663dc941f7a6ded7ec504780))
 - **FEAT**: implement internet connectivity check in runtime. ([30204d3b](https://github.com/ensembleUI/ensemble/commit/30204d3bb29324d9ae44380fc919b450cf30cfd0))
 - **FEAT**(header): refine collapsible header trigger logic and update schema descriptions. ([039b156d](https://github.com/ensembleUI/ensemble/commit/039b156d5f98e71661a89ee5dd46b98ee6041dcd))
 - **FEAT**(tv): update collapsible header trigger from tvFocus to focus and add default trigger support. ([7f1db016](https://github.com/ensembleUI/ensemble/commit/7f1db01689054f4c368f212574bb2e7bd85bdb3e))
 - **FEAT**: update validateVerificationCode to return user and idToken, enhance onSuccess callback. ([33abb106](https://github.com/ensembleUI/ensemble/commit/33abb10689de2fcb5328194a44097a6757e0298d))
 - **FEAT**: add onVerificationFailure callback to handle verification errors more effectively. ([08bc0ac6](https://github.com/ensembleUI/ensemble/commit/08bc0ac676139b543e24694f290df58dd57d4f13))
 - **FEAT**: add method parameter to verification code actions for improved method handling. ([976adb71](https://github.com/ensembleUI/ensemble/commit/976adb7154ac3a8007828a6bf74e8d9c6c7d5a3c))
 - **FEAT**: add provider parameter to verification code actions for enhanced flexibility. ([440e1f32](https://github.com/ensembleUI/ensemble/commit/440e1f323706ac47243950cdceef441cc00b8694))
 - **FEAT**(tv): animate focus-aware fixed headers. ([0f626c6a](https://github.com/ensembleUI/ensemble/commit/0f626c6ac6b1b786c7bac3c7068c0be50667108c))
 - **FEAT**(schema): add minHeight property to list configuration. ([da049369](https://github.com/ensembleUI/ensemble/commit/da0493694477f5e9be1e488fe733e0e6ea98dfa4))
 - **FEAT**(tabbar): add option to reveal TabBar on focus and refactor focus scrolling behavior. ([adcd242e](https://github.com/ensembleUI/ensemble/commit/adcd242e739ea00169a8674a10a0bcfce6f4b9ad))
 - **FEAT**: implement phone verification actions with firebase phone auth. ([5927c37c](https://github.com/ensembleUI/ensemble/commit/5927c37c9b636f7acf7c480d26db9c8d0217c90e))
 - **FEAT**: enhance secrets management by loading from .env.secrets file and refactor getSecrets method in CdnDefinitionProvider. ([2278ce84](https://github.com/ensembleUI/ensemble/commit/2278ce849745495d1c0f0fdae9f96e86624968c8))
 - **FEAT**(tv): enhance header animation and leading width support for focus transitions. ([ccb7a45b](https://github.com/ensembleUI/ensemble/commit/ccb7a45b73338d8d01707f2aa63c1ab0f4ac7a36))
 - **DOCS**: move layout widget notes out of package readme. ([fc901707](https://github.com/ensembleUI/ensemble/commit/fc9017078bd2147c6486352e886a347a04ef6dcc))
 - **DOCS**: update package and module READMEs. ([74306617](https://github.com/ensembleUI/ensemble/commit/74306617e40588dc149587bddd7a9c7ca87fc5bf))
 - **DOCS**(ensemble): document runtime security and device metric bindings. ([b7087842](https://github.com/ensembleUI/ensemble/commit/b7087842440ae498e11e1f088ddbfcc3f8d7dc5b))
 - **DOCS**(ensemble): document storage.clear and multipart upload paths. ([d88fb624](https://github.com/ensembleUI/ensemble/commit/d88fb624b68136d3f006eac5ea7c6bc78752e1e2))
 - **DOCS**: add comments to clarify asset management methods in LocalAssetsService. ([52ab49bd](https://github.com/ensembleUI/ensemble/commit/52ab49bd0a4a973fc9094393c8872d7e76db9f1a))
 - **DOCS**: update README.md for Ensemble runtime. ([d6581847](https://github.com/ensembleUI/ensemble/commit/d6581847c621994ba6941023bcb3dc86b0706089))
 - **DOCS**: add comprehensive TV developer guide with navigation patterns, architecture, and examples. ([355f7e79](https://github.com/ensembleUI/ensemble/commit/355f7e792878c5cfd3e6575f8a78b2c1c1e19e76))
 - **DOCS**: add rememberRowPosition option to tvOptions for enhanced focus navigation. ([21191875](https://github.com/ensembleUI/ensemble/commit/2119187564e374fb5f8ca748f376349094974756))
 - **DOCS**: document layout widget scroll and tab behavior. ([ba64173e](https://github.com/ensembleUI/ensemble/commit/ba64173e4433c49d6907c78494970639d5a93748))


## 2026-12-17

### Changes

---

Packages with breaking changes:

 - There are no breaking changes in this release.

Packages with other changes:

 - [`ensemble` - `v1.3.8`](#ensemble---v138)
 - [`ensemble_network_info` - `v1.3.8`](#ensemble_network_info---v138)
 - [`ensemble_stripe` - `v1.3.8`](#ensemble_stripe---v138)
 - [`ensemble_file_manager` - `v1.3.8`](#ensemble_file_manager---v138)
 - [`ensemble_chat` - `v1.3.8`](#ensemble_chat---v138)
 - [`ensemble_auth` - `v1.3.8`](#ensemble_auth---v138)
 - [`ensemble_bluetooth` - `v1.3.8`](#ensemble_bluetooth---v138)
 - [`ensemble_wifi` - `v1.3.8`](#ensemble_wifi---v138)
 - [`ensemble_face_camera` - `v1.3.8`](#ensemble_face_camera---v138)
 - [`ensemble_connect` - `v1.3.8`](#ensemble_connect---v138)
 - [`ensemble_contacts` - `v1.3.8`](#ensemble_contacts---v138)
 - [`ensemble_location` - `v1.3.8`](#ensemble_location---v138)
 - [`ensemble_camera` - `v1.3.8`](#ensemble_camera---v138)
 - [`ensemble_deeplink` - `v1.3.8`](#ensemble_deeplink---v138)
 - [`ensemble_remote_config` - `v1.3.8`](#ensemble_remote_config---v138)
 - [`ensemble_firebase_analytics` - `v1.3.8`](#ensemble_firebase_analytics---v138)
 - [`ensemble_qr_scanner` - `v1.3.8`](#ensemble_qr_scanner---v138)
 - [`ensemble_adobe_analytics` - `v1.3.8`](#ensemble_adobe_analytics---v138)
 - [`ensemble_moengage` - `v1.3.8`](#ensemble_moengage---v138)
 - [`ensemble_bracket` - `v1.3.8`](#ensemble_bracket---v138)
 - [`ensemble_test_runner` - `v1.4.10`](#ensemble_test_runner---v1410)

Packages with dependency updates only:

> Packages listed below depend on other packages in this workspace that have had changes. Their versions have been incremented to bump the minimum dependency versions of the packages they depend upon in this project.

 - `ensemble_test_runner` - `v1.4.10`

---

#### `ensemble` - `v1.3.8`

 - **FIX**(cdn): normalize platform in User-Agent string and update test description ([#2429](https://github.com/ensembleUI/ensemble/issues/2429)). ([4f7a4a4e](https://github.com/ensembleUI/ensemble/commit/4f7a4a4e8e11cfc2e49ec9e6f02c08f3780c1878))
 - **FEAT**(image): add blur property for a consistent Gaussian blur. ([323578f1](https://github.com/ensembleUI/ensemble/commit/323578f1a126c2143a846b1f2d2cae79740641c7))

#### `ensemble_network_info` - `v1.3.8`

 - Bump "ensemble_network_info" to `1.3.8`.

#### `ensemble_stripe` - `v1.3.8`

 - Bump "ensemble_stripe" to `1.3.8`.

#### `ensemble_file_manager` - `v1.3.8`

 - Bump "ensemble_file_manager" to `1.3.8`.

#### `ensemble_chat` - `v1.3.8`

 - Bump "ensemble_chat" to `1.3.8`.

#### `ensemble_auth` - `v1.3.8`

 - Bump "ensemble_auth" to `1.3.8`.

#### `ensemble_bluetooth` - `v1.3.8`

 - Bump "ensemble_bluetooth" to `1.3.8`.

#### `ensemble_wifi` - `v1.3.8`

 - Bump "ensemble_wifi" to `1.3.8`.

#### `ensemble_face_camera` - `v1.3.8`

 - Bump "ensemble_face_camera" to `1.3.8`.

#### `ensemble_connect` - `v1.3.8`

 - Bump "ensemble_connect" to `1.3.8`.

#### `ensemble_contacts` - `v1.3.8`

 - Bump "ensemble_contacts" to `1.3.8`.

#### `ensemble_location` - `v1.3.8`

 - Bump "ensemble_location" to `1.3.8`.

#### `ensemble_camera` - `v1.3.8`

 - Bump "ensemble_camera" to `1.3.8`.

#### `ensemble_deeplink` - `v1.3.8`

 - Bump "ensemble_deeplink" to `1.3.8`.

#### `ensemble_remote_config` - `v1.3.8`

 - Bump "ensemble_remote_config" to `1.3.8`.

#### `ensemble_firebase_analytics` - `v1.3.8`

 - Bump "ensemble_firebase_analytics" to `1.3.8`.

#### `ensemble_qr_scanner` - `v1.3.8`

 - Bump "ensemble_qr_scanner" to `1.3.8`.

#### `ensemble_adobe_analytics` - `v1.3.8`

 - Bump "ensemble_adobe_analytics" to `1.3.8`.

#### `ensemble_moengage` - `v1.3.8`

 - Bump "ensemble_moengage" to `1.3.8`.

#### `ensemble_bracket` - `v1.3.8`

 - Bump "ensemble_bracket" to `1.3.8`.


## 2026-12-04

### Changes

---

Packages with breaking changes:

 - There are no breaking changes in this release.

Packages with other changes:

 - [`ensemble` - `v1.3.7`](#ensemble---v137)
 - [`ensemble_network_info` - `v1.3.7`](#ensemble_network_info---v137)
 - [`ensemble_stripe` - `v1.3.7`](#ensemble_stripe---v137)
 - [`ensemble_file_manager` - `v1.3.7`](#ensemble_file_manager---v137)
 - [`ensemble_chat` - `v1.3.7`](#ensemble_chat---v137)
 - [`ensemble_auth` - `v1.3.7`](#ensemble_auth---v137)
 - [`ensemble_bluetooth` - `v1.3.7`](#ensemble_bluetooth---v137)
 - [`ensemble_wifi` - `v1.3.7`](#ensemble_wifi---v137)
 - [`ensemble_face_camera` - `v1.3.7`](#ensemble_face_camera---v137)
 - [`ensemble_connect` - `v1.3.7`](#ensemble_connect---v137)
 - [`ensemble_contacts` - `v1.3.7`](#ensemble_contacts---v137)
 - [`ensemble_location` - `v1.3.7`](#ensemble_location---v137)
 - [`ensemble_camera` - `v1.3.7`](#ensemble_camera---v137)
 - [`ensemble_deeplink` - `v1.3.7`](#ensemble_deeplink---v137)
 - [`ensemble_remote_config` - `v1.3.7`](#ensemble_remote_config---v137)
 - [`ensemble_firebase_analytics` - `v1.3.7`](#ensemble_firebase_analytics---v137)
 - [`ensemble_qr_scanner` - `v1.3.7`](#ensemble_qr_scanner---v137)
 - [`ensemble_adobe_analytics` - `v1.3.7`](#ensemble_adobe_analytics---v137)
 - [`ensemble_moengage` - `v1.3.7`](#ensemble_moengage---v137)
 - [`ensemble_bracket` - `v1.3.7`](#ensemble_bracket---v137)
 - [`ensemble_test_runner` - `v1.4.9`](#ensemble_test_runner---v149)

Packages with dependency updates only:

> Packages listed below depend on other packages in this workspace that have had changes. Their versions have been incremented to bump the minimum dependency versions of the packages they depend upon in this project.

 - `ensemble_test_runner` - `v1.4.9`

---

#### `ensemble` - `v1.3.7`

 - **PERF**(image): cheaper bundled-asset lookup and decode size for bundled images ([#2426](https://github.com/ensembleUI/ensemble/issues/2426)). ([832cce47](https://github.com/ensembleUI/ensemble/commit/832cce470feb42a0d88e2f0e441ab231beeb361f))

#### `ensemble_network_info` - `v1.3.7`

 - Bump "ensemble_network_info" to `1.3.7`.

#### `ensemble_stripe` - `v1.3.7`

 - Bump "ensemble_stripe" to `1.3.7`.

#### `ensemble_file_manager` - `v1.3.7`

 - Bump "ensemble_file_manager" to `1.3.7`.

#### `ensemble_chat` - `v1.3.7`

 - Bump "ensemble_chat" to `1.3.7`.

#### `ensemble_auth` - `v1.3.7`

 - Bump "ensemble_auth" to `1.3.7`.

#### `ensemble_bluetooth` - `v1.3.7`

 - Bump "ensemble_bluetooth" to `1.3.7`.

#### `ensemble_wifi` - `v1.3.7`

 - Bump "ensemble_wifi" to `1.3.7`.

#### `ensemble_face_camera` - `v1.3.7`

 - Bump "ensemble_face_camera" to `1.3.7`.

#### `ensemble_connect` - `v1.3.7`

 - Bump "ensemble_connect" to `1.3.7`.

#### `ensemble_contacts` - `v1.3.7`

 - Bump "ensemble_contacts" to `1.3.7`.

#### `ensemble_location` - `v1.3.7`

 - Bump "ensemble_location" to `1.3.7`.

#### `ensemble_camera` - `v1.3.7`

 - Bump "ensemble_camera" to `1.3.7`.

#### `ensemble_deeplink` - `v1.3.7`

 - Bump "ensemble_deeplink" to `1.3.7`.

#### `ensemble_remote_config` - `v1.3.7`

 - Bump "ensemble_remote_config" to `1.3.7`.

#### `ensemble_firebase_analytics` - `v1.3.7`

 - Bump "ensemble_firebase_analytics" to `1.3.7`.

#### `ensemble_qr_scanner` - `v1.3.7`

 - Bump "ensemble_qr_scanner" to `1.3.7`.

#### `ensemble_adobe_analytics` - `v1.3.7`

 - Bump "ensemble_adobe_analytics" to `1.3.7`.

#### `ensemble_moengage` - `v1.3.7`

 - Bump "ensemble_moengage" to `1.3.7`.

#### `ensemble_bracket` - `v1.3.7`

 - Bump "ensemble_bracket" to `1.3.7`.


## 2026-12-03

### Changes

---

Packages with breaking changes:

 - There are no breaking changes in this release.

Packages with other changes:

 - [`ensemble_test_runner` - `v1.4.8`](#ensemble_test_runner---v148)

---

#### `ensemble_test_runner` - `v1.4.8`

 - Bump "ensemble_test_runner" to `1.4.8`.


## 2026-12-03

### Changes

---

Packages with breaking changes:

 - There are no breaking changes in this release.

Packages with other changes:

 - [`ensemble` - `v1.3.6`](#ensemble---v136)
 - [`ensemble_network_info` - `v1.3.6`](#ensemble_network_info---v136)
 - [`ensemble_stripe` - `v1.3.6`](#ensemble_stripe---v136)
 - [`ensemble_file_manager` - `v1.3.6`](#ensemble_file_manager---v136)
 - [`ensemble_chat` - `v1.3.6`](#ensemble_chat---v136)
 - [`ensemble_auth` - `v1.3.6`](#ensemble_auth---v136)
 - [`ensemble_bluetooth` - `v1.3.6`](#ensemble_bluetooth---v136)
 - [`ensemble_wifi` - `v1.3.6`](#ensemble_wifi---v136)
 - [`ensemble_face_camera` - `v1.3.6`](#ensemble_face_camera---v136)
 - [`ensemble_connect` - `v1.3.6`](#ensemble_connect---v136)
 - [`ensemble_contacts` - `v1.3.6`](#ensemble_contacts---v136)
 - [`ensemble_location` - `v1.3.6`](#ensemble_location---v136)
 - [`ensemble_camera` - `v1.3.6`](#ensemble_camera---v136)
 - [`ensemble_deeplink` - `v1.3.6`](#ensemble_deeplink---v136)
 - [`ensemble_remote_config` - `v1.3.6`](#ensemble_remote_config---v136)
 - [`ensemble_firebase_analytics` - `v1.3.6`](#ensemble_firebase_analytics---v136)
 - [`ensemble_qr_scanner` - `v1.3.6`](#ensemble_qr_scanner---v136)
 - [`ensemble_adobe_analytics` - `v1.3.6`](#ensemble_adobe_analytics---v136)
 - [`ensemble_moengage` - `v1.3.6`](#ensemble_moengage---v136)
 - [`ensemble_bracket` - `v1.3.6`](#ensemble_bracket---v136)
 - [`ensemble_test_runner` - `v1.4.7`](#ensemble_test_runner---v147)

Packages with dependency updates only:

> Packages listed below depend on other packages in this workspace that have had changes. Their versions have been incremented to bump the minimum dependency versions of the packages they depend upon in this project.

 - `ensemble_test_runner` - `v1.4.7`

---

#### `ensemble` - `v1.3.6`

 - **FEAT**: introduce global action support in ensemble test runner ([#2422](https://github.com/ensembleUI/ensemble/issues/2422)). ([ee6062c7](https://github.com/ensembleUI/ensemble/commit/ee6062c7f1dfe0cc2ee62013dfbe84858b18dfa8))

#### `ensemble_network_info` - `v1.3.6`

 - Bump "ensemble_network_info" to `1.3.6`.

#### `ensemble_stripe` - `v1.3.6`

 - Bump "ensemble_stripe" to `1.3.6`.

#### `ensemble_file_manager` - `v1.3.6`

 - Bump "ensemble_file_manager" to `1.3.6`.

#### `ensemble_chat` - `v1.3.6`

 - Bump "ensemble_chat" to `1.3.6`.

#### `ensemble_auth` - `v1.3.6`

 - Bump "ensemble_auth" to `1.3.6`.

#### `ensemble_bluetooth` - `v1.3.6`

 - Bump "ensemble_bluetooth" to `1.3.6`.

#### `ensemble_wifi` - `v1.3.6`

 - Bump "ensemble_wifi" to `1.3.6`.

#### `ensemble_face_camera` - `v1.3.6`

 - Bump "ensemble_face_camera" to `1.3.6`.

#### `ensemble_connect` - `v1.3.6`

 - Bump "ensemble_connect" to `1.3.6`.

#### `ensemble_contacts` - `v1.3.6`

 - Bump "ensemble_contacts" to `1.3.6`.

#### `ensemble_location` - `v1.3.6`

 - Bump "ensemble_location" to `1.3.6`.

#### `ensemble_camera` - `v1.3.6`

 - Bump "ensemble_camera" to `1.3.6`.

#### `ensemble_deeplink` - `v1.3.6`

 - Bump "ensemble_deeplink" to `1.3.6`.

#### `ensemble_remote_config` - `v1.3.6`

 - Bump "ensemble_remote_config" to `1.3.6`.

#### `ensemble_firebase_analytics` - `v1.3.6`

 - Bump "ensemble_firebase_analytics" to `1.3.6`.

#### `ensemble_qr_scanner` - `v1.3.6`

 - Bump "ensemble_qr_scanner" to `1.3.6`.

#### `ensemble_adobe_analytics` - `v1.3.6`

 - Bump "ensemble_adobe_analytics" to `1.3.6`.

#### `ensemble_moengage` - `v1.3.6`

 - Bump "ensemble_moengage" to `1.3.6`.

#### `ensemble_bracket` - `v1.3.6`

 - Bump "ensemble_bracket" to `1.3.6`.


## 2026-11-30

### Changes

---

Packages with breaking changes:

 - There are no breaking changes in this release.

Packages with other changes:

 - [`ensemble` - `v1.3.5`](#ensemble---v135)
 - [`ensemble_network_info` - `v1.3.5`](#ensemble_network_info---v135)
 - [`ensemble_stripe` - `v1.3.5`](#ensemble_stripe---v135)
 - [`ensemble_file_manager` - `v1.3.5`](#ensemble_file_manager---v135)
 - [`ensemble_chat` - `v1.3.5`](#ensemble_chat---v135)
 - [`ensemble_auth` - `v1.3.5`](#ensemble_auth---v135)
 - [`ensemble_bluetooth` - `v1.3.5`](#ensemble_bluetooth---v135)
 - [`ensemble_wifi` - `v1.3.5`](#ensemble_wifi---v135)
 - [`ensemble_face_camera` - `v1.3.5`](#ensemble_face_camera---v135)
 - [`ensemble_connect` - `v1.3.5`](#ensemble_connect---v135)
 - [`ensemble_contacts` - `v1.3.5`](#ensemble_contacts---v135)
 - [`ensemble_location` - `v1.3.5`](#ensemble_location---v135)
 - [`ensemble_camera` - `v1.3.5`](#ensemble_camera---v135)
 - [`ensemble_deeplink` - `v1.3.5`](#ensemble_deeplink---v135)
 - [`ensemble_remote_config` - `v1.3.5`](#ensemble_remote_config---v135)
 - [`ensemble_firebase_analytics` - `v1.3.5`](#ensemble_firebase_analytics---v135)
 - [`ensemble_qr_scanner` - `v1.3.5`](#ensemble_qr_scanner---v135)
 - [`ensemble_adobe_analytics` - `v1.3.5`](#ensemble_adobe_analytics---v135)
 - [`ensemble_moengage` - `v1.3.5`](#ensemble_moengage---v135)
 - [`ensemble_bracket` - `v1.3.5`](#ensemble_bracket---v135)
 - [`ensemble_test_runner` - `v1.4.6`](#ensemble_test_runner---v146)

Packages with dependency updates only:

> Packages listed below depend on other packages in this workspace that have had changes. Their versions have been incremented to bump the minimum dependency versions of the packages they depend upon in this project.

 - `ensemble_test_runner` - `v1.4.6`

---

#### `ensemble` - `v1.3.5`

 - **REFACTOR**(tv): keep the held-OK guard only where actions repeat. ([cd539c00](https://github.com/ensembleUI/ensemble/commit/cd539c002aa6c9b1d0089ee6090d4a3ea5c4767f))
 - **FIX**(deps): cap custom_refresh_indicator below 4.1.0 for the Flutter 3.27 floor. ([65d77aa3](https://github.com/ensembleUI/ensemble/commit/65d77aa3b758f36120cc98bb38a8b0fc97e63e96))
 - **FIX**(tv): keep TVTooltipEntry constructor backward compatible. ([75e50fd8](https://github.com/ensembleUI/ensemble/commit/75e50fd87d984746605176c54cd6c2c35c58fac9))
 - **FIX**(carousel): keep the countdown indicator smooth after navigating back. ([592f79d9](https://github.com/ensembleUI/ensemble/commit/592f79d92b482a62381c31e642fabc363dfbd896))
 - **FIX**(tv): activate once when OK/Enter is held on a remote. ([81f120df](https://github.com/ensembleUI/ensemble/commit/81f120df09396d5eea80884bcc09ee4ffcb6d988))
 - **FIX**(tv): dismiss tooltip on Back without closing the host app. ([d45ad8f3](https://github.com/ensembleUI/ensemble/commit/d45ad8f3811e47dfc4da3c55de28dc89aeca562f))
 - **FIX**(carousel): maintain focus on navigate back from the carousel. ([136c0e79](https://github.com/ensembleUI/ensemble/commit/136c0e79e2e1c3f8ddc07ac1d5415c9c655cf425))
 - **FEAT**(tv): add tvOptions.allowSelectRepeat; held OK activates once by default. ([a6b2d434](https://github.com/ensembleUI/ensemble/commit/a6b2d434f446387dfcfd2c32e85d55b59686a0e3))
 - **FEAT**: Add native Chart widget ([#2412](https://github.com/ensembleUI/ensemble/issues/2412)). ([1cef5e3b](https://github.com/ensembleUI/ensemble/commit/1cef5e3b482475daeaeffdc3cab7d976a0f734b8))

#### `ensemble_network_info` - `v1.3.5`

 - Bump "ensemble_network_info" to `1.3.5`.

#### `ensemble_stripe` - `v1.3.5`

 - Bump "ensemble_stripe" to `1.3.5`.

#### `ensemble_file_manager` - `v1.3.5`

 - Bump "ensemble_file_manager" to `1.3.5`.

#### `ensemble_chat` - `v1.3.5`

 - Bump "ensemble_chat" to `1.3.5`.

#### `ensemble_auth` - `v1.3.5`

 - Bump "ensemble_auth" to `1.3.5`.

#### `ensemble_bluetooth` - `v1.3.5`

 - Bump "ensemble_bluetooth" to `1.3.5`.

#### `ensemble_wifi` - `v1.3.5`

 - Bump "ensemble_wifi" to `1.3.5`.

#### `ensemble_face_camera` - `v1.3.5`

 - Bump "ensemble_face_camera" to `1.3.5`.

#### `ensemble_connect` - `v1.3.5`

 - Bump "ensemble_connect" to `1.3.5`.

#### `ensemble_contacts` - `v1.3.5`

 - Bump "ensemble_contacts" to `1.3.5`.

#### `ensemble_location` - `v1.3.5`

 - Bump "ensemble_location" to `1.3.5`.

#### `ensemble_camera` - `v1.3.5`

 - Bump "ensemble_camera" to `1.3.5`.

#### `ensemble_deeplink` - `v1.3.5`

 - Bump "ensemble_deeplink" to `1.3.5`.

#### `ensemble_remote_config` - `v1.3.5`

 - Bump "ensemble_remote_config" to `1.3.5`.

#### `ensemble_firebase_analytics` - `v1.3.5`

 - Bump "ensemble_firebase_analytics" to `1.3.5`.

#### `ensemble_qr_scanner` - `v1.3.5`

 - Bump "ensemble_qr_scanner" to `1.3.5`.

#### `ensemble_adobe_analytics` - `v1.3.5`

 - Bump "ensemble_adobe_analytics" to `1.3.5`.

#### `ensemble_moengage` - `v1.3.5`

 - Bump "ensemble_moengage" to `1.3.5`.

#### `ensemble_bracket` - `v1.3.5`

 - Bump "ensemble_bracket" to `1.3.5`.


## 2026-11-18

### Changes

---

Packages with breaking changes:

 - There are no breaking changes in this release.

Packages with other changes:

 - [`ensemble` - `v1.3.4`](#ensemble---v134)
 - [`ensemble_network_info` - `v1.3.4`](#ensemble_network_info---v134)
 - [`ensemble_stripe` - `v1.3.4`](#ensemble_stripe---v134)
 - [`ensemble_file_manager` - `v1.3.4`](#ensemble_file_manager---v134)
 - [`ensemble_chat` - `v1.3.4`](#ensemble_chat---v134)
 - [`ensemble_auth` - `v1.3.4`](#ensemble_auth---v134)
 - [`ensemble_bluetooth` - `v1.3.4`](#ensemble_bluetooth---v134)
 - [`ensemble_wifi` - `v1.3.4`](#ensemble_wifi---v134)
 - [`ensemble_face_camera` - `v1.3.4`](#ensemble_face_camera---v134)
 - [`ensemble_connect` - `v1.3.4`](#ensemble_connect---v134)
 - [`ensemble_contacts` - `v1.3.4`](#ensemble_contacts---v134)
 - [`ensemble_location` - `v1.3.4`](#ensemble_location---v134)
 - [`ensemble_camera` - `v1.3.4`](#ensemble_camera---v134)
 - [`ensemble_deeplink` - `v1.3.4`](#ensemble_deeplink---v134)
 - [`ensemble_remote_config` - `v1.3.4`](#ensemble_remote_config---v134)
 - [`ensemble_firebase_analytics` - `v1.3.4`](#ensemble_firebase_analytics---v134)
 - [`ensemble_qr_scanner` - `v1.3.4`](#ensemble_qr_scanner---v134)
 - [`ensemble_adobe_analytics` - `v1.3.4`](#ensemble_adobe_analytics---v134)
 - [`ensemble_moengage` - `v1.3.4`](#ensemble_moengage---v134)
 - [`ensemble_bracket` - `v1.3.4`](#ensemble_bracket---v134)
 - [`ensemble_test_runner` - `v1.4.5`](#ensemble_test_runner---v145)

Packages with dependency updates only:

> Packages listed below depend on other packages in this workspace that have had changes. Their versions have been incremented to bump the minimum dependency versions of the packages they depend upon in this project.

 - `ensemble_test_runner` - `v1.4.5`

---

#### `ensemble` - `v1.3.4`

 - Bump "ensemble" to `1.3.4`.

#### `ensemble_network_info` - `v1.3.4`

 - Bump "ensemble_network_info" to `1.3.4`.

#### `ensemble_stripe` - `v1.3.4`

 - Bump "ensemble_stripe" to `1.3.4`.

#### `ensemble_file_manager` - `v1.3.4`

 - Bump "ensemble_file_manager" to `1.3.4`.

#### `ensemble_chat` - `v1.3.4`

 - Bump "ensemble_chat" to `1.3.4`.

#### `ensemble_auth` - `v1.3.4`

 - Bump "ensemble_auth" to `1.3.4`.

#### `ensemble_bluetooth` - `v1.3.4`

 - Bump "ensemble_bluetooth" to `1.3.4`.

#### `ensemble_wifi` - `v1.3.4`

 - Bump "ensemble_wifi" to `1.3.4`.

#### `ensemble_face_camera` - `v1.3.4`

 - Bump "ensemble_face_camera" to `1.3.4`.

#### `ensemble_connect` - `v1.3.4`

 - Bump "ensemble_connect" to `1.3.4`.

#### `ensemble_contacts` - `v1.3.4`

 - Bump "ensemble_contacts" to `1.3.4`.

#### `ensemble_location` - `v1.3.4`

 - Bump "ensemble_location" to `1.3.4`.

#### `ensemble_camera` - `v1.3.4`

 - Bump "ensemble_camera" to `1.3.4`.

#### `ensemble_deeplink` - `v1.3.4`

 - Bump "ensemble_deeplink" to `1.3.4`.

#### `ensemble_remote_config` - `v1.3.4`

 - **FIX**(remote_config): stop cancelling the Remote Config fetch on iOS ([#2409](https://github.com/ensembleUI/ensemble/issues/2409)). ([60095711](https://github.com/ensembleUI/ensemble/commit/6009571145c16addb4109d549fab92122c9d1547))

#### `ensemble_firebase_analytics` - `v1.3.4`

 - Bump "ensemble_firebase_analytics" to `1.3.4`.

#### `ensemble_qr_scanner` - `v1.3.4`

 - Bump "ensemble_qr_scanner" to `1.3.4`.

#### `ensemble_adobe_analytics` - `v1.3.4`

 - Bump "ensemble_adobe_analytics" to `1.3.4`.

#### `ensemble_moengage` - `v1.3.4`

 - Bump "ensemble_moengage" to `1.3.4`.

#### `ensemble_bracket` - `v1.3.4`

 - Bump "ensemble_bracket" to `1.3.4`.


## 2026-11-16

### Changes

---

Packages with breaking changes:

 - There are no breaking changes in this release.

Packages with other changes:

 - [`ensemble` - `v1.3.3`](#ensemble---v133)
 - [`ensemble_network_info` - `v1.3.3`](#ensemble_network_info---v133)
 - [`ensemble_stripe` - `v1.3.3`](#ensemble_stripe---v133)
 - [`ensemble_file_manager` - `v1.3.3`](#ensemble_file_manager---v133)
 - [`ensemble_chat` - `v1.3.3`](#ensemble_chat---v133)
 - [`ensemble_auth` - `v1.3.3`](#ensemble_auth---v133)
 - [`ensemble_bluetooth` - `v1.3.3`](#ensemble_bluetooth---v133)
 - [`ensemble_wifi` - `v1.3.3`](#ensemble_wifi---v133)
 - [`ensemble_face_camera` - `v1.3.3`](#ensemble_face_camera---v133)
 - [`ensemble_connect` - `v1.3.3`](#ensemble_connect---v133)
 - [`ensemble_contacts` - `v1.3.3`](#ensemble_contacts---v133)
 - [`ensemble_location` - `v1.3.3`](#ensemble_location---v133)
 - [`ensemble_camera` - `v1.3.3`](#ensemble_camera---v133)
 - [`ensemble_deeplink` - `v1.3.3`](#ensemble_deeplink---v133)
 - [`ensemble_remote_config` - `v1.3.3`](#ensemble_remote_config---v133)
 - [`ensemble_firebase_analytics` - `v1.3.3`](#ensemble_firebase_analytics---v133)
 - [`ensemble_qr_scanner` - `v1.3.3`](#ensemble_qr_scanner---v133)
 - [`ensemble_adobe_analytics` - `v1.3.3`](#ensemble_adobe_analytics---v133)
 - [`ensemble_moengage` - `v1.3.3`](#ensemble_moengage---v133)
 - [`ensemble_bracket` - `v1.3.3`](#ensemble_bracket---v133)
 - [`ensemble_test_runner` - `v1.4.4`](#ensemble_test_runner---v144)

Packages with dependency updates only:

> Packages listed below depend on other packages in this workspace that have had changes. Their versions have been incremented to bump the minimum dependency versions of the packages they depend upon in this project.

 - `ensemble_test_runner` - `v1.4.4`

---

#### `ensemble` - `v1.3.3`

 - **FIX**(navigation): keep Zoom as default Android page transition ([#2408](https://github.com/ensembleUI/ensemble/issues/2408)). ([93b77179](https://github.com/ensembleUI/ensemble/commit/93b7717947f476c1beb4014e1f66f0aaee955c20))

#### `ensemble_network_info` - `v1.3.3`

 - Bump "ensemble_network_info" to `1.3.3`.

#### `ensemble_stripe` - `v1.3.3`

 - Bump "ensemble_stripe" to `1.3.3`.

#### `ensemble_file_manager` - `v1.3.3`

 - Bump "ensemble_file_manager" to `1.3.3`.

#### `ensemble_chat` - `v1.3.3`

 - Bump "ensemble_chat" to `1.3.3`.

#### `ensemble_auth` - `v1.3.3`

 - Bump "ensemble_auth" to `1.3.3`.

#### `ensemble_bluetooth` - `v1.3.3`

 - Bump "ensemble_bluetooth" to `1.3.3`.

#### `ensemble_wifi` - `v1.3.3`

 - Bump "ensemble_wifi" to `1.3.3`.

#### `ensemble_face_camera` - `v1.3.3`

 - Bump "ensemble_face_camera" to `1.3.3`.

#### `ensemble_connect` - `v1.3.3`

 - Bump "ensemble_connect" to `1.3.3`.

#### `ensemble_contacts` - `v1.3.3`

 - Bump "ensemble_contacts" to `1.3.3`.

#### `ensemble_location` - `v1.3.3`

 - Bump "ensemble_location" to `1.3.3`.

#### `ensemble_camera` - `v1.3.3`

 - Bump "ensemble_camera" to `1.3.3`.

#### `ensemble_deeplink` - `v1.3.3`

 - Bump "ensemble_deeplink" to `1.3.3`.

#### `ensemble_remote_config` - `v1.3.3`

 - Bump "ensemble_remote_config" to `1.3.3`.

#### `ensemble_firebase_analytics` - `v1.3.3`

 - Bump "ensemble_firebase_analytics" to `1.3.3`.

#### `ensemble_qr_scanner` - `v1.3.3`

 - Bump "ensemble_qr_scanner" to `1.3.3`.

#### `ensemble_adobe_analytics` - `v1.3.3`

 - Bump "ensemble_adobe_analytics" to `1.3.3`.

#### `ensemble_moengage` - `v1.3.3`

 - Bump "ensemble_moengage" to `1.3.3`.

#### `ensemble_bracket` - `v1.3.3`

 - Bump "ensemble_bracket" to `1.3.3`.


## 2026-11-13

### Changes

---

Packages with breaking changes:

 - There are no breaking changes in this release.

Packages with other changes:

 - [`ensemble_test_runner` - `v1.4.3`](#ensemble_test_runner---v143)

---

#### `ensemble_test_runner` - `v1.4.3`

 - **FIX**(test_step_widget): improve scrollUntilVisible logic to recheck visibility after settling ([#2406](https://github.com/ensembleUI/ensemble/issues/2406)). ([f37a36ab](https://github.com/ensembleUI/ensemble/commit/f37a36ab069ae86d8ceb71e5a90d20466fae4f66))


## 2026-11-12

### Changes

---

Packages with breaking changes:

 - There are no breaking changes in this release.

Packages with other changes:

 - [`ensemble` - `v1.3.2`](#ensemble---v132)
 - [`ensemble_network_info` - `v1.3.2`](#ensemble_network_info---v132)
 - [`ensemble_stripe` - `v1.3.2`](#ensemble_stripe---v132)
 - [`ensemble_file_manager` - `v1.3.2`](#ensemble_file_manager---v132)
 - [`ensemble_chat` - `v1.3.2`](#ensemble_chat---v132)
 - [`ensemble_auth` - `v1.3.2`](#ensemble_auth---v132)
 - [`ensemble_bluetooth` - `v1.3.2`](#ensemble_bluetooth---v132)
 - [`ensemble_wifi` - `v1.3.2`](#ensemble_wifi---v132)
 - [`ensemble_face_camera` - `v1.3.2`](#ensemble_face_camera---v132)
 - [`ensemble_connect` - `v1.3.2`](#ensemble_connect---v132)
 - [`ensemble_contacts` - `v1.3.2`](#ensemble_contacts---v132)
 - [`ensemble_location` - `v1.3.2`](#ensemble_location---v132)
 - [`ensemble_camera` - `v1.3.2`](#ensemble_camera---v132)
 - [`ensemble_deeplink` - `v1.3.2`](#ensemble_deeplink---v132)
 - [`ensemble_remote_config` - `v1.3.2`](#ensemble_remote_config---v132)
 - [`ensemble_firebase_analytics` - `v1.3.2`](#ensemble_firebase_analytics---v132)
 - [`ensemble_qr_scanner` - `v1.3.2`](#ensemble_qr_scanner---v132)
 - [`ensemble_adobe_analytics` - `v1.3.2`](#ensemble_adobe_analytics---v132)
 - [`ensemble_moengage` - `v1.3.2`](#ensemble_moengage---v132)
 - [`ensemble_bracket` - `v1.3.2`](#ensemble_bracket---v132)
 - [`ensemble_test_runner` - `v1.4.2`](#ensemble_test_runner---v142)

Packages with dependency updates only:

> Packages listed below depend on other packages in this workspace that have had changes. Their versions have been incremented to bump the minimum dependency versions of the packages they depend upon in this project.

 - `ensemble_test_runner` - `v1.4.2`

---

#### `ensemble` - `v1.3.2`

 - **FIX**(cdn): drop startup update check timeout. ([2e0d2a52](https://github.com/ensembleUI/ensemble/commit/2e0d2a5265aaba9754dcce1babe2c7cfb588f462))
 - **FIX**(cdn): load available update before first render on cold start. ([617796e0](https://github.com/ensembleUI/ensemble/commit/617796e05b24ca17f71527d365ee98699c8ed863))

#### `ensemble_network_info` - `v1.3.2`

 - Bump "ensemble_network_info" to `1.3.2`.

#### `ensemble_stripe` - `v1.3.2`

 - Bump "ensemble_stripe" to `1.3.2`.

#### `ensemble_file_manager` - `v1.3.2`

 - Bump "ensemble_file_manager" to `1.3.2`.

#### `ensemble_chat` - `v1.3.2`

 - Bump "ensemble_chat" to `1.3.2`.

#### `ensemble_auth` - `v1.3.2`

 - Bump "ensemble_auth" to `1.3.2`.

#### `ensemble_bluetooth` - `v1.3.2`

 - Bump "ensemble_bluetooth" to `1.3.2`.

#### `ensemble_wifi` - `v1.3.2`

 - Bump "ensemble_wifi" to `1.3.2`.

#### `ensemble_face_camera` - `v1.3.2`

 - Bump "ensemble_face_camera" to `1.3.2`.

#### `ensemble_connect` - `v1.3.2`

 - Bump "ensemble_connect" to `1.3.2`.

#### `ensemble_contacts` - `v1.3.2`

 - Bump "ensemble_contacts" to `1.3.2`.

#### `ensemble_location` - `v1.3.2`

 - Bump "ensemble_location" to `1.3.2`.

#### `ensemble_camera` - `v1.3.2`

 - Bump "ensemble_camera" to `1.3.2`.

#### `ensemble_deeplink` - `v1.3.2`

 - Bump "ensemble_deeplink" to `1.3.2`.

#### `ensemble_remote_config` - `v1.3.2`

 - Bump "ensemble_remote_config" to `1.3.2`.

#### `ensemble_firebase_analytics` - `v1.3.2`

 - Bump "ensemble_firebase_analytics" to `1.3.2`.

#### `ensemble_qr_scanner` - `v1.3.2`

 - Bump "ensemble_qr_scanner" to `1.3.2`.

#### `ensemble_adobe_analytics` - `v1.3.2`

 - Bump "ensemble_adobe_analytics" to `1.3.2`.

#### `ensemble_moengage` - `v1.3.2`

 - Bump "ensemble_moengage" to `1.3.2`.

#### `ensemble_bracket` - `v1.3.2`

 - Bump "ensemble_bracket" to `1.3.2`.


## 2026-11-12

### Changes

---

Packages with breaking changes:

 - There are no breaking changes in this release.

Packages with other changes:

 - [`ensemble_test_runner` - `v1.4.1`](#ensemble_test_runner---v141)

---

#### `ensemble_test_runner` - `v1.4.1`


## 2026-11-12

### Changes

---

Packages with breaking changes:

 - There are no breaking changes in this release.

Packages with other changes:

 - [`ensemble_test_runner` - `v1.4.0`](#ensemble_test_runner---v140)

---

#### `ensemble_test_runner` - `v1.4.0`

 - Bump "ensemble_test_runner" to `1.4.0`.


## 2026-11-12

### Changes

---

Packages with breaking changes:

 - There are no breaking changes in this release.

Packages with other changes:

 - [`ensemble_test_runner` - `v1.3.13`](#ensemble_test_runner---v1313)

---

#### `ensemble_test_runner` - `v1.3.13`

 - Bump "ensemble_test_runner" to `1.3.13`.


## 2026-11-12

### Changes

---

Packages with breaking changes:

 - There are no breaking changes in this release.

Packages with other changes:

 - [`ensemble` - `v1.3.1`](#ensemble---v131)
 - [`ensemble_network_info` - `v1.3.1`](#ensemble_network_info---v131)
 - [`ensemble_stripe` - `v1.3.1`](#ensemble_stripe---v131)
 - [`ensemble_file_manager` - `v1.3.1`](#ensemble_file_manager---v131)
 - [`ensemble_chat` - `v1.3.1`](#ensemble_chat---v131)
 - [`ensemble_auth` - `v1.3.1`](#ensemble_auth---v131)
 - [`ensemble_bluetooth` - `v1.3.1`](#ensemble_bluetooth---v131)
 - [`ensemble_wifi` - `v1.3.1`](#ensemble_wifi---v131)
 - [`ensemble_face_camera` - `v1.3.1`](#ensemble_face_camera---v131)
 - [`ensemble_connect` - `v1.3.1`](#ensemble_connect---v131)
 - [`ensemble_contacts` - `v1.3.1`](#ensemble_contacts---v131)
 - [`ensemble_location` - `v1.3.1`](#ensemble_location---v131)
 - [`ensemble_camera` - `v1.3.1`](#ensemble_camera---v131)
 - [`ensemble_deeplink` - `v1.3.1`](#ensemble_deeplink---v131)
 - [`ensemble_remote_config` - `v1.3.1`](#ensemble_remote_config---v131)
 - [`ensemble_firebase_analytics` - `v1.3.1`](#ensemble_firebase_analytics---v131)
 - [`ensemble_qr_scanner` - `v1.3.1`](#ensemble_qr_scanner---v131)
 - [`ensemble_adobe_analytics` - `v1.3.1`](#ensemble_adobe_analytics---v131)
 - [`ensemble_moengage` - `v1.3.1`](#ensemble_moengage---v131)
 - [`ensemble_bracket` - `v1.3.1`](#ensemble_bracket---v131)
 - [`ensemble_test_runner` - `v1.3.12`](#ensemble_test_runner---v1312)

Packages with dependency updates only:

> Packages listed below depend on other packages in this workspace that have had changes. Their versions have been incremented to bump the minimum dependency versions of the packages they depend upon in this project.

 - `ensemble_test_runner` - `v1.3.12`

---

#### `ensemble` - `v1.3.1`

 - **FEAT**(tab_bar): enhance tab selection logic to preserve selected tab d… ([#2402](https://github.com/ensembleUI/ensemble/issues/2402)). ([cc1a70b2](https://github.com/ensembleUI/ensemble/commit/cc1a70b22077c9edc09cdcb46075a9a89575de9c))

#### `ensemble_network_info` - `v1.3.1`

 - Bump "ensemble_network_info" to `1.3.1`.

#### `ensemble_stripe` - `v1.3.1`

 - Bump "ensemble_stripe" to `1.3.1`.

#### `ensemble_file_manager` - `v1.3.1`

 - Bump "ensemble_file_manager" to `1.3.1`.

#### `ensemble_chat` - `v1.3.1`

 - Bump "ensemble_chat" to `1.3.1`.

#### `ensemble_auth` - `v1.3.1`

 - Bump "ensemble_auth" to `1.3.1`.

#### `ensemble_bluetooth` - `v1.3.1`

 - Bump "ensemble_bluetooth" to `1.3.1`.

#### `ensemble_wifi` - `v1.3.1`

 - Bump "ensemble_wifi" to `1.3.1`.

#### `ensemble_face_camera` - `v1.3.1`

 - Bump "ensemble_face_camera" to `1.3.1`.

#### `ensemble_connect` - `v1.3.1`

 - Bump "ensemble_connect" to `1.3.1`.

#### `ensemble_contacts` - `v1.3.1`

 - Bump "ensemble_contacts" to `1.3.1`.

#### `ensemble_location` - `v1.3.1`

 - Bump "ensemble_location" to `1.3.1`.

#### `ensemble_camera` - `v1.3.1`

 - Bump "ensemble_camera" to `1.3.1`.

#### `ensemble_deeplink` - `v1.3.1`

 - Bump "ensemble_deeplink" to `1.3.1`.

#### `ensemble_remote_config` - `v1.3.1`

 - Bump "ensemble_remote_config" to `1.3.1`.

#### `ensemble_firebase_analytics` - `v1.3.1`

 - Bump "ensemble_firebase_analytics" to `1.3.1`.

#### `ensemble_qr_scanner` - `v1.3.1`

 - Bump "ensemble_qr_scanner" to `1.3.1`.

#### `ensemble_adobe_analytics` - `v1.3.1`

 - Bump "ensemble_adobe_analytics" to `1.3.1`.

#### `ensemble_moengage` - `v1.3.1`

 - Bump "ensemble_moengage" to `1.3.1`.

#### `ensemble_bracket` - `v1.3.1`

 - Bump "ensemble_bracket" to `1.3.1`.


## 2026-11-10

### Changes

---

Packages with breaking changes:

 - There are no breaking changes in this release.

Packages with other changes:

 - [`ensemble` - `v1.3.0`](#ensemble---v130)
 - [`ensemble_network_info` - `v1.3.0`](#ensemble_network_info---v130)
 - [`ensemble_stripe` - `v1.3.0`](#ensemble_stripe---v130)
 - [`ensemble_file_manager` - `v1.3.0`](#ensemble_file_manager---v130)
 - [`ensemble_chat` - `v1.3.0`](#ensemble_chat---v130)
 - [`ensemble_auth` - `v1.3.0`](#ensemble_auth---v130)
 - [`ensemble_bluetooth` - `v1.3.0`](#ensemble_bluetooth---v130)
 - [`ensemble_wifi` - `v1.3.0`](#ensemble_wifi---v130)
 - [`ensemble_face_camera` - `v1.3.0`](#ensemble_face_camera---v130)
 - [`ensemble_connect` - `v1.3.0`](#ensemble_connect---v130)
 - [`ensemble_contacts` - `v1.3.0`](#ensemble_contacts---v130)
 - [`ensemble_location` - `v1.3.0`](#ensemble_location---v130)
 - [`ensemble_camera` - `v1.3.0`](#ensemble_camera---v130)
 - [`ensemble_deeplink` - `v1.3.0`](#ensemble_deeplink---v130)
 - [`ensemble_remote_config` - `v1.3.0`](#ensemble_remote_config---v130)
 - [`ensemble_firebase_analytics` - `v1.3.0`](#ensemble_firebase_analytics---v130)
 - [`ensemble_qr_scanner` - `v1.3.0`](#ensemble_qr_scanner---v130)
 - [`ensemble_adobe_analytics` - `v1.3.0`](#ensemble_adobe_analytics---v130)
 - [`ensemble_moengage` - `v1.3.0`](#ensemble_moengage---v130)
 - [`ensemble_bracket` - `v1.3.0`](#ensemble_bracket---v130)
 - [`ensemble_test_runner` - `v1.3.11`](#ensemble_test_runner---v1311)

Packages with dependency updates only:

> Packages listed below depend on other packages in this workspace that have had changes. Their versions have been incremented to bump the minimum dependency versions of the packages they depend upon in this project.

 - `ensemble_test_runner` - `v1.3.11`

---

#### `ensemble` - `v1.3.0`

 - **REFACTOR**: update TVFocusEdgeTargetComposite to use target properties for navigation. ([4af34749](https://github.com/ensembleUI/ensemble/commit/4af34749e880263f2936895871ff05a1ff035cda))
 - **REFACTOR**: optimize focus probing in ListViewState for performance improvements. ([a3b37158](https://github.com/ensembleUI/ensemble/commit/a3b3715854b284f53c910237c9560e59d79fcf43))
 - **REFACTOR**: replace scrollbar outside flag with placement inside|outside. ([e591a202](https://github.com/ensembleUI/ensemble/commit/e591a2025eb977b47036b3e17e1b13b72f550b01))
 - **REFACTOR**: remove debug prints related to TV scrollbar handling and updated developer docs. ([d640ad20](https://github.com/ensembleUI/ensemble/commit/d640ad20f74f9cff6c9bf8cfd8cc21443c0d3a84))
 - **REFACTOR**(tv): minimize focus rebuild fix. ([a2b0dcd9](https://github.com/ensembleUI/ensemble/commit/a2b0dcd9f0f27e49f110daeec4399a91a7a844e6))
 - **REFACTOR**: remove deprecated section parameter and clean up focus group handling. ([720d598f](https://github.com/ensembleUI/ensemble/commit/720d598f28778499e0ac70be64a55ce72a5c5c1b))
 - **REFACTOR**: optimize list generation and improve scrolling animations in TV components. ([9610fad8](https://github.com/ensembleUI/ensemble/commit/9610fad83d8832edca03d373c16aa075feea86ca))
 - **REFACTOR**: improve focus handling in input and tap-enabled wrappers. ([6cdb78b7](https://github.com/ensembleUI/ensemble/commit/6cdb78b7deff526edc10f0ffdfeafdda8f6928fe))
 - **REFACTOR**: enhance focus handling in TV navigation and stabilize scrollbar state. ([146b1289](https://github.com/ensembleUI/ensemble/commit/146b1289e666f44a49af7f0411991a7872c3e07f))
 - **REFACTOR**: update TVScrollbarWidget state class name and improve focus handling. ([284cedb2](https://github.com/ensembleUI/ensemble/commit/284cedb23ddf54aafb92e1d21962005183b29706))
 - **REFACTOR**: improve TV detection logic and clean up unused focus handling code. ([85cbc40c](https://github.com/ensembleUI/ensemble/commit/85cbc40c5c9ad4ee68af93f92ecc4f1dd2bd3821))
 - **REFACTOR**: optimize visibility checks and boundary conditions in scroll handling. ([959f509e](https://github.com/ensembleUI/ensemble/commit/959f509ec82284b5575d89de0a4b2b38fd5709bb))
 - **REFACTOR**: remove indicatorSpacing property from Carousel. ([994d79ef](https://github.com/ensembleUI/ensemble/commit/994d79ef27dc1790c3e51a863e2c3f5264112c29))
 - **REFACTOR**: streamline TVOptions handling and improve focus state management. ([f5fdfbae](https://github.com/ensembleUI/ensemble/commit/f5fdfbae4cb5c27cfde8e34ce01ccafbfc3f405d))
 - **REFACTOR**: enhance TVScrollbarWidget visibility handling and initialization logic. ([2b90d671](https://github.com/ensembleUI/ensemble/commit/2b90d67179e7474dde7f952326e68169dd4442f9))
 - **REFACTOR**: remove fallback for top and bottom inputs in TVFocusEdgesComposite. ([a16bbf66](https://github.com/ensembleUI/ensemble/commit/a16bbf6694a30adddb30bb93abc475b1fb2328c0))
 - **FIX**(scope): enhance binding listener restoration with owner scope management. ([94a97553](https://github.com/ensembleUI/ensemble/commit/94a97553411a674f73915cf6323777fba39cf351))
 - **FIX**(ensemble_widget): update binding owner management to use page data for scope. ([ad8d5d64](https://github.com/ensembleUI/ensemble/commit/ad8d5d643b9d0f49f2e346ef5e72d88de19e1d75))
 - **FIX**(scope): keep direct listen() subscriptions when a State receives a new widget instance. ([8dfd389a](https://github.com/ensembleUI/ensemble/commit/8dfd389a8c01abe8809742f313a4071f41a53e47))
 - **FIX**(tv): resync id focus state after widget rebuilds. ([e556a88e](https://github.com/ensembleUI/ensemble/commit/e556a88efc5651fa06cc23c069b5a2b6e8ba3b88))
 - **FIX**: keep vertical carousel page on tab back. ([253fb456](https://github.com/ensembleUI/ensemble/commit/253fb456ede5866f03d6323e1f86eb8428bbc502))
 - **FIX**: remove unused image cache manager override. ([596d5248](https://github.com/ensembleUI/ensemble/commit/596d524861ed39372383dd220e7238b975638e55))
 - **FIX**: remove internal image getters. ([ebc4d6e0](https://github.com/ensembleUI/ensemble/commit/ebc4d6e0f413d05aeae3f2b5549da41b63536773))
 - **FIX**: update documentation and code comments to remove flutter_pca references. ([1a01d00c](https://github.com/ensembleUI/ensemble/commit/1a01d00cc476e1abece0b71685aa313612b95300))
 - **FIX**: scope scrollbar metrics refresh to own scrollable, dedupe visibility logic. ([598b1768](https://github.com/ensembleUI/ensemble/commit/598b17687af4c5399f7ac32f2096b8bfbd8319d0))
 - **FIX**: enforce allowRedirect when using custom cache managers. ([cbf96164](https://github.com/ensembleUI/ensemble/commit/cbf961641d0c497fd984a5e5b322767838c7bff3))
 - **FIX**(tv): render custom tabWidget in TV tab bar buttons. ([7781d19f](https://github.com/ensembleUI/ensemble/commit/7781d19f41178023f65c5d9ff3c2590820c93acb))
 - **FIX**(tv): handle key repeat events for D-pad navigation. ([826af4e2](https://github.com/ensembleUI/ensemble/commit/826af4e2cf8e226dce49a6404d06f47fc662ab5e))
 - **FIX**: scope ListView focus probe. ([87b91b11](https://github.com/ensembleUI/ensemble/commit/87b91b11a939ee239c0a62a0e31557264c80f4b7))
 - **FIX**: scroll tab content back to the top when Back returns focus to the tab. ([bbdf53fa](https://github.com/ensembleUI/ensemble/commit/bbdf53faad77d00f74c404934b2f4d715e0f9dc5))
 - **FIX**(tv): scroll the outer lane only after a pager page move settles. ([107f4c6b](https://github.com/ensembleUI/ensemble/commit/107f4c6bdfef680d1e4e1b1c4f35a41a1a1339c0))
 - **FIX**: enhance TV scrollbar widget, list view, tab bar, and box wrapper. ([8d182097](https://github.com/ensembleUI/ensemble/commit/8d182097b94063ce55f1a6d9cf557cf6d86d7025))
 - **FIX**(tv): keep carousel focus on the settled slide. ([e5d6fa77](https://github.com/ensembleUI/ensemble/commit/e5d6fa7759bf744f2ccd2685587220528774eace))
 - **FIX**(tv): ensure carousel navigation respects loop boundaries and maintains focus. ([26d06181](https://github.com/ensembleUI/ensemble/commit/26d06181234b0bd8c39f6b801481ee7819cbd8c9))
 - **FIX**(tv): preserve pager alignment during focus scroll. ([c944129d](https://github.com/ensembleUI/ensemble/commit/c944129df755474aeddc4727f9a2259cdedc3155))
 - **FIX**: preserve carousel state across custom widget rebuilds. ([6c456643](https://github.com/ensembleUI/ensemble/commit/6c456643cd62e46553b8c44edf81734acfbf1f8e))
 - **FIX**: block HTTP redirects for image loading to prevent redirect attacks. ([335bda62](https://github.com/ensembleUI/ensemble/commit/335bda62881f99e47a4e5043f1113fd3c7c62b12))
 - **FIX**(tv): use viewport position instead of screen size for scroll visibility. ([75dce03c](https://github.com/ensembleUI/ensemble/commit/75dce03c5d3229bdf3ba2c28f46f554cc983d9f1))
 - **FIX**(tv): preserve id focus state on rebuild. ([23c57fbf](https://github.com/ensembleUI/ensemble/commit/23c57fbfef6433ff1be1587d1d214530ad0d4de7))
 - **FIX**(grid_view): place cacheExtent deprecation ignore above the argument. ([90e24c61](https://github.com/ensembleUI/ensemble/commit/90e24c61965f05cf8eeba35b9f8eb2a44a4b78e7))
 - **FIX**(scope): remove redundant listener cleanup in ScopeManager. ([5b6d9c84](https://github.com/ensembleUI/ensemble/commit/5b6d9c844f72205efe9a0e9550cc424ed54ac24c))
 - **FIX**(scope): improve listener cleanup and prevent leaks on dialog and bottom sheet closure. ([db65b59a](https://github.com/ensembleUI/ensemble/commit/db65b59ad3e2f6505d03f3cfad4693e4230e01e1))
 - **FIX**: jump tab content back to its start on Back. ([55954287](https://github.com/ensembleUI/ensemble/commit/55954287a48cc2d63a754c5f2c11867cd574909b))
 - **FIX**(scope): improve listener cleanup and restore binding subscriptions for widgets. ([9d0a6553](https://github.com/ensembleUI/ensemble/commit/9d0a6553f4cd0c92bf14050a794a3e47d7478761))
 - **FIX**(tv): reveal focused items in idle page-snapping pagers by whole pages. ([411591c6](https://github.com/ensembleUI/ensemble/commit/411591c60db2cb998a80ed83c3f23b7bef6c646b))
 - **FEAT**(tv): update collapsible header trigger from tvFocus to focus and add default trigger support. ([7f1db016](https://github.com/ensembleUI/ensemble/commit/7f1db01689054f4c368f212574bb2e7bd85bdb3e))
 - **FEAT**(tab-bar): add customizable divider thickness. ([a0c5252f](https://github.com/ensembleUI/ensemble/commit/a0c5252f805178b834bd0917ca1fb904947b0dd9))
 - **FEAT**: add tests. ([495f86bc](https://github.com/ensembleUI/ensemble/commit/495f86bc1ae7baa91baa138516a83fb736164cb6))
 - **FEAT**(ensemble_widget): manage shared controller bindings and improve listener cleanup. ([0789d5df](https://github.com/ensembleUI/ensemble/commit/0789d5dffcdae180e02a4f1bef4f2aa75437a371))
 - **FEAT**: improve bracket layout and focus handling. ([16e11d0d](https://github.com/ensembleUI/ensemble/commit/16e11d0d5c7818358b057363fd3fcc177f461433))
 - **FEAT**(tabbar): enhance focus management and add support for flex-based stretched layouts. ([d4406c0b](https://github.com/ensembleUI/ensemble/commit/d4406c0bafc6ebef048cce4a3c181b1ee053e1b8))
 - **FEAT**(tv): enhance header animation and leading width support for focus transitions. ([ccb7a45b](https://github.com/ensembleUI/ensemble/commit/ccb7a45b73338d8d01707f2aa63c1ab0f4ac7a36))
 - **FEAT**: add cacheExtent property to list and grid view. ([0511971e](https://github.com/ensembleUI/ensemble/commit/0511971e3970a13cdf10ca9efa6372ca3a3f591e))
 - **FEAT**(schema): add minHeight property to list configuration. ([da049369](https://github.com/ensembleUI/ensemble/commit/da0493694477f5e9be1e488fe733e0e6ea98dfa4))
 - **FEAT**(image): fix loading placeholder handling for SVG and non-SVG images. ([7d57e054](https://github.com/ensembleUI/ensemble/commit/7d57e0547714bd9e7f61ee182db70131b634dc90))
 - **FEAT**: add loading widget support for image and avatar components. ([a34838cb](https://github.com/ensembleUI/ensemble/commit/a34838cbbd007fafeacc8f8a6f5f20adf7872e91))
 - **FEAT**(tv): enhance scrollbar visibility with shared scroll tuning options. ([ccb1f4b5](https://github.com/ensembleUI/ensemble/commit/ccb1f4b5ee5e19227d0fd7ed89ece27732d68784))
 - **FEAT**(tabbar): add option to reveal TabBar on focus and refactor focus scrolling behavior. ([adcd242e](https://github.com/ensembleUI/ensemble/commit/adcd242e739ea00169a8674a10a0bcfce6f4b9ad))
 - **FEAT**(tabbar): improve focus management and scrolling behavior for tab navigation. ([0ccb49f7](https://github.com/ensembleUI/ensemble/commit/0ccb49f7cf328f0867ad8dd371bb2af4165fe9a2))
 - **FEAT**(tv): animate focus-aware fixed headers. ([0f626c6a](https://github.com/ensembleUI/ensemble/commit/0f626c6ac6b1b786c7bac3c7068c0be50667108c))
 - **FEAT**(tv): implement Back key handling to focus selected tab in TabBar. ([2f5f7012](https://github.com/ensembleUI/ensemble/commit/2f5f70124e9262d72969730684d37037030678c8))
 - **FEAT**(header): refine collapsible header trigger logic and update schema descriptions. ([039b156d](https://github.com/ensembleUI/ensemble/commit/039b156d5f98e71661a89ee5dd46b98ee6041dcd))
 - **FEAT**(tv): update collapsible header configuration and add tests for TV focus behavior. ([9ba88a8a](https://github.com/ensembleUI/ensemble/commit/9ba88a8a28604152f74f4976cd83c1f9586db0ec))
 - **FEAT**(tv): implement focus-aware header collapse and background widget support. ([5d7cee63](https://github.com/ensembleUI/ensemble/commit/5d7cee63b856dd276fdfdd8f935cd0e3340d80b0))
 - **FEAT**(tooltip): optimize TV tooltip content and animation handling during rebuilds. ([0fff74b0](https://github.com/ensembleUI/ensemble/commit/0fff74b096e27b1d702f41b7fabf37a9c316edba))
 - **FEAT**: add focus indicator and tab colors for TV navigation. ([7f1625b4](https://github.com/ensembleUI/ensemble/commit/7f1625b48d3509226cc462d5916f1f6e6124d00b))
 - **FEAT**(tooltip): improve tooltip options evaluation and focus management. ([e2c7ebb5](https://github.com/ensembleUI/ensemble/commit/e2c7ebb5289f00dfb14f7e4a8fe12c8e9b5728ef))
 - **FEAT**(tooltip): add onTriggered action and enable/disable options for TV tooltip popover. ([1bf4d151](https://github.com/ensembleUI/ensemble/commit/1bf4d1519b9e739c95a5a7469a2326f0606176b5))
 - **FEAT**: add allowRedirect option for Avatar and EnsembleImage widgets. ([1a466c6a](https://github.com/ensembleUI/ensemble/commit/1a466c6a22f46dfb1a6a6931fd36658a33415c30))
 - **FEAT**(tooltip): enhance TV tooltip popover focus management with parentNode support. ([abccdedf](https://github.com/ensembleUI/ensemble/commit/abccdedf5bdb6b01110af6159230f8136e7d9599))
 - **FEAT**: enhance TV navigation by refining focus selection and caching tile contents. ([d9e8b89c](https://github.com/ensembleUI/ensemble/commit/d9e8b89cffaed47014a97d78b3dfac725ed09766))
 - **FEAT**(tv): add TV tooltip popover with focus management and dismiss functionality. ([44bdf149](https://github.com/ensembleUI/ensemble/commit/44bdf14920f1b535b217bd399e4c7ce65ec5d1c5))
 - **FEAT**: implement row position memory management for TV navigation and focus handling. ([60f2fa78](https://github.com/ensembleUI/ensemble/commit/60f2fa786aae62deebdce0f956c3a0a3b71a0a97))
 - **FEAT**: add rememberRowPosition option for enhanced TV focus navigation and optimized the traversal. ([2f67b206](https://github.com/ensembleUI/ensemble/commit/2f67b206e08ad3c93661fc6651209ad58948ade8))
 - **FEAT**: implement row position memory for TVFocusWidget navigation. ([f9856127](https://github.com/ensembleUI/ensemble/commit/f9856127d3af54569c88ec536699195c7896f7d2))
 - **FEAT**(tab-bar): add overlay indicator option. ([eb025443](https://github.com/ensembleUI/ensemble/commit/eb0254430a2443be2f51d9fc4634e1c53d3d8de5))
 - **FEAT**(border): update borderWidth handling to support direct double values. ([7d7ef55a](https://github.com/ensembleUI/ensemble/commit/7d7ef55a025867ed7b525d491169063cca3ce6cb))
 - **FEAT**: add indicatorSpacing, indicatorLeadingWidget, and indicatorTrailingWidget to Carousel. ([07b8c17f](https://github.com/ensembleUI/ensemble/commit/07b8c17fed9e2982207b7b47cc91e6d67bc27434))
 - **FEAT**(tv): enhance Back key handling for TabBar navigation and add tests. ([1bc91680](https://github.com/ensembleUI/ensemble/commit/1bc91680020f48447eb49ad03a73f25b8d146490))
 - **FEAT**(border): extend decimal border width/radius support to schemas, inputs, and menus. ([49cbdf7d](https://github.com/ensembleUI/ensemble/commit/49cbdf7d13c1d05987a18b9211e3d1637259f0b8))
 - **FEAT**: implement edge navigation inhrit form parent. ([b927f089](https://github.com/ensembleUI/ensemble/commit/b927f08954a953e6f49e129c26046e97a0dd0881))
 - **FEAT**(listview): add support for scroll direction in ListView. ([aa2c6095](https://github.com/ensembleUI/ensemble/commit/aa2c609548a2e297a77f9519587356aba43d5db2))
 - **FEAT**(tv): add opt-in focusHighlightColor, outside and gap scrollbar options. ([7c302f58](https://github.com/ensembleUI/ensemble/commit/7c302f5817b34db3881099eea1ec21da80e716ac))
 - **FEAT**(border): support decimal border widths and radii. ([c4abae35](https://github.com/ensembleUI/ensemble/commit/c4abae355bf192f4ea01503a398bedd09535b66e))
 - **FEAT**(tab-bar): enhance custom divider handling and layout adjustments. ([eff63820](https://github.com/ensembleUI/ensemble/commit/eff6382056257aa94592be7b448e71969c9c08a1))
 - **FEAT**(tv): scroll focused scrollbar into view. ([7566c5d6](https://github.com/ensembleUI/ensemble/commit/7566c5d6d489cef683542a1c1e3e413441f3ced5))
 - **DOCS**: add rememberRowPosition option to tvOptions for enhanced focus navigation. ([21191875](https://github.com/ensembleUI/ensemble/commit/2119187564e374fb5f8ca748f376349094974756))
 - **DOCS**: add comprehensive TV developer guide with navigation patterns, architecture, and examples. ([355f7e79](https://github.com/ensembleUI/ensemble/commit/355f7e792878c5cfd3e6575f8a78b2c1c1e19e76))

#### `ensemble_network_info` - `v1.3.0`

 - Bump "ensemble_network_info" to `1.3.0`.

#### `ensemble_stripe` - `v1.3.0`

 - Bump "ensemble_stripe" to `1.3.0`.

#### `ensemble_file_manager` - `v1.3.0`

 - Bump "ensemble_file_manager" to `1.3.0`.

#### `ensemble_chat` - `v1.3.0`

 - Bump "ensemble_chat" to `1.3.0`.

#### `ensemble_auth` - `v1.3.0`

 - Bump "ensemble_auth" to `1.3.0`.

#### `ensemble_bluetooth` - `v1.3.0`

 - Bump "ensemble_bluetooth" to `1.3.0`.

#### `ensemble_wifi` - `v1.3.0`

 - Bump "ensemble_wifi" to `1.3.0`.

#### `ensemble_face_camera` - `v1.3.0`

 - Bump "ensemble_face_camera" to `1.3.0`.

#### `ensemble_connect` - `v1.3.0`

 - Bump "ensemble_connect" to `1.3.0`.

#### `ensemble_contacts` - `v1.3.0`

 - Bump "ensemble_contacts" to `1.3.0`.

#### `ensemble_location` - `v1.3.0`

 - Bump "ensemble_location" to `1.3.0`.

#### `ensemble_camera` - `v1.3.0`

 - Bump "ensemble_camera" to `1.3.0`.

#### `ensemble_deeplink` - `v1.3.0`

 - Bump "ensemble_deeplink" to `1.3.0`.

#### `ensemble_remote_config` - `v1.3.0`

 - Bump "ensemble_remote_config" to `1.3.0`.

#### `ensemble_firebase_analytics` - `v1.3.0`

 - Bump "ensemble_firebase_analytics" to `1.3.0`.

#### `ensemble_qr_scanner` - `v1.3.0`

 - Bump "ensemble_qr_scanner" to `1.3.0`.

#### `ensemble_adobe_analytics` - `v1.3.0`

 - Bump "ensemble_adobe_analytics" to `1.3.0`.

#### `ensemble_moengage` - `v1.3.0`

 - Bump "ensemble_moengage" to `1.3.0`.

#### `ensemble_bracket` - `v1.3.0`

 - **REFACTOR**: optimize list generation and improve scrolling animations in TV components. ([9610fad8](https://github.com/ensembleUI/ensemble/commit/9610fad83d8832edca03d373c16aa075feea86ca))
 - **REFACTOR**: enhance focus handling in TV navigation and stabilize scrollbar state. ([146b1289](https://github.com/ensembleUI/ensemble/commit/146b1289e666f44a49af7f0411991a7872c3e07f))
 - **REFACTOR**: add layout scale property for Bracket widget and enhance TV navigation. ([f9990fb3](https://github.com/ensembleUI/ensemble/commit/f9990fb36883133b75f52a53fb6bc453c61e520d))
 - **REFACTOR**: remove unused section parameter from _BracketTVFocusProvider. ([55f437dc](https://github.com/ensembleUI/ensemble/commit/55f437dc271084ba19ff1337969b1610491744f0))
 - **FIX**(bracket): prevent jerk/rapid throw when snapping to trailing rounds. ([defc937a](https://github.com/ensembleUI/ensemble/commit/defc937a529bcfef1d07024ed8dc3a5864eb3d2f))
 - **FIX**(bracket): prevent focus and layout crashes. ([142df925](https://github.com/ensembleUI/ensemble/commit/142df9257f7c6f80735fdadb0b3cdd8525cc0700))
 - **FIX**: enhance TV navigation and layout handling in Bracket widget. ([a18aea55](https://github.com/ensembleUI/ensemble/commit/a18aea553fcc82508a3c42815734b872bcff7174))
 - **FIX**: synchronize column index on page change for non-TV devices. ([d1d9c10b](https://github.com/ensembleUI/ensemble/commit/d1d9c10b5b27bc306e3bcfe23940c01294a28692))
 - **FEAT**(border): update borderWidth handling to support direct double values. ([7d7ef55a](https://github.com/ensembleUI/ensemble/commit/7d7ef55a025867ed7b525d491169063cca3ce6cb))
 - **FEAT**: improve bracket layout and focus handling. ([16e11d0d](https://github.com/ensembleUI/ensemble/commit/16e11d0d5c7818358b057363fd3fcc177f461433))
 - **FEAT**(bracket): add selected tab border color and width properties. ([e4cea1e6](https://github.com/ensembleUI/ensemble/commit/e4cea1e64cec3a1597de8359fb4cfab9adc66768))
 - **FEAT**: add selected tab border color and width for enhanced TV tab styling. ([37cb9186](https://github.com/ensembleUI/ensemble/commit/37cb918672f8002ed05768093e751f5f4737d106))
 - **FEAT**: enhance TV navigation by refining focus selection and caching tile contents. ([d9e8b89c](https://github.com/ensembleUI/ensemble/commit/d9e8b89cffaed47014a97d78b3dfac725ed09766))
 - **FEAT**: implement row position memory management for TV navigation and focus handling. ([60f2fa78](https://github.com/ensembleUI/ensemble/commit/60f2fa786aae62deebdce0f956c3a0a3b71a0a97))
 - **FEAT**: add rememberRowPosition option for enhanced TV focus navigation and optimized the traversal. ([2f67b206](https://github.com/ensembleUI/ensemble/commit/2f67b206e08ad3c93661fc6651209ad58948ade8))
 - **FEAT**: implement edge navigation inhrit form parent. ([b927f089](https://github.com/ensembleUI/ensemble/commit/b927f08954a953e6f49e129c26046e97a0dd0881))


## 2026-11-10

### Changes

---

Packages with breaking changes:

 - There are no breaking changes in this release.

Packages with other changes:

 - [`ensemble` - `v1.2.61`](#ensemble---v1261)
 - [`ensemble_network_info` - `v1.2.61`](#ensemble_network_info---v1261)
 - [`ensemble_stripe` - `v1.2.61`](#ensemble_stripe---v1261)
 - [`ensemble_file_manager` - `v1.2.61`](#ensemble_file_manager---v1261)
 - [`ensemble_chat` - `v1.2.61`](#ensemble_chat---v1261)
 - [`ensemble_auth` - `v1.2.61`](#ensemble_auth---v1261)
 - [`ensemble_bluetooth` - `v1.2.61`](#ensemble_bluetooth---v1261)
 - [`ensemble_wifi` - `v1.2.61`](#ensemble_wifi---v1261)
 - [`ensemble_face_camera` - `v1.2.61`](#ensemble_face_camera---v1261)
 - [`ensemble_connect` - `v1.2.61`](#ensemble_connect---v1261)
 - [`ensemble_contacts` - `v1.2.61`](#ensemble_contacts---v1261)
 - [`ensemble_location` - `v1.2.61`](#ensemble_location---v1261)
 - [`ensemble_camera` - `v1.2.61`](#ensemble_camera---v1261)
 - [`ensemble_deeplink` - `v1.2.61`](#ensemble_deeplink---v1261)
 - [`ensemble_remote_config` - `v1.2.61`](#ensemble_remote_config---v1261)
 - [`ensemble_firebase_analytics` - `v1.2.61`](#ensemble_firebase_analytics---v1261)
 - [`ensemble_qr_scanner` - `v1.2.61`](#ensemble_qr_scanner---v1261)
 - [`ensemble_adobe_analytics` - `v1.2.61`](#ensemble_adobe_analytics---v1261)
 - [`ensemble_moengage` - `v1.2.61`](#ensemble_moengage---v1261)
 - [`ensemble_bracket` - `v1.2.61`](#ensemble_bracket---v1261)
 - [`ensemble_test_runner` - `v1.3.10`](#ensemble_test_runner---v1310)

Packages with dependency updates only:

> Packages listed below depend on other packages in this workspace that have had changes. Their versions have been incremented to bump the minimum dependency versions of the packages they depend upon in this project.

 - `ensemble_test_runner` - `v1.3.10`

---

#### `ensemble` - `v1.2.61`

 - **FIX**(navigation): only mirror managed route pops to browser history. ([29155b80](https://github.com/ensembleUI/ensemble/commit/29155b805eb5961336ce16a2dbf0d4c24891344b))

#### `ensemble_network_info` - `v1.2.61`

 - Bump "ensemble_network_info" to `1.2.61`.

#### `ensemble_stripe` - `v1.2.61`

 - Bump "ensemble_stripe" to `1.2.61`.

#### `ensemble_file_manager` - `v1.2.61`

 - Bump "ensemble_file_manager" to `1.2.61`.

#### `ensemble_chat` - `v1.2.61`

 - Bump "ensemble_chat" to `1.2.61`.

#### `ensemble_auth` - `v1.2.61`

 - Bump "ensemble_auth" to `1.2.61`.

#### `ensemble_bluetooth` - `v1.2.61`

 - Bump "ensemble_bluetooth" to `1.2.61`.

#### `ensemble_wifi` - `v1.2.61`

 - Bump "ensemble_wifi" to `1.2.61`.

#### `ensemble_face_camera` - `v1.2.61`

 - Bump "ensemble_face_camera" to `1.2.61`.

#### `ensemble_connect` - `v1.2.61`

 - Bump "ensemble_connect" to `1.2.61`.

#### `ensemble_contacts` - `v1.2.61`

 - Bump "ensemble_contacts" to `1.2.61`.

#### `ensemble_location` - `v1.2.61`

 - Bump "ensemble_location" to `1.2.61`.

#### `ensemble_camera` - `v1.2.61`

 - Bump "ensemble_camera" to `1.2.61`.

#### `ensemble_deeplink` - `v1.2.61`

 - Bump "ensemble_deeplink" to `1.2.61`.

#### `ensemble_remote_config` - `v1.2.61`

 - Bump "ensemble_remote_config" to `1.2.61`.

#### `ensemble_firebase_analytics` - `v1.2.61`

 - Bump "ensemble_firebase_analytics" to `1.2.61`.

#### `ensemble_qr_scanner` - `v1.2.61`

 - Bump "ensemble_qr_scanner" to `1.2.61`.

#### `ensemble_adobe_analytics` - `v1.2.61`

 - Bump "ensemble_adobe_analytics" to `1.2.61`.

#### `ensemble_moengage` - `v1.2.61`

 - Bump "ensemble_moengage" to `1.2.61`.

#### `ensemble_bracket` - `v1.2.61`

 - Bump "ensemble_bracket" to `1.2.61`.


## 2026-11-04

### Changes

---

Packages with breaking changes:

 - There are no breaking changes in this release.

Packages with other changes:

 - [`ensemble` - `v1.2.60`](#ensemble---v1260)
 - [`ensemble_network_info` - `v1.2.60`](#ensemble_network_info---v1260)
 - [`ensemble_stripe` - `v1.2.60`](#ensemble_stripe---v1260)
 - [`ensemble_file_manager` - `v1.2.60`](#ensemble_file_manager---v1260)
 - [`ensemble_chat` - `v1.2.60`](#ensemble_chat---v1260)
 - [`ensemble_auth` - `v1.2.60`](#ensemble_auth---v1260)
 - [`ensemble_bluetooth` - `v1.2.60`](#ensemble_bluetooth---v1260)
 - [`ensemble_wifi` - `v1.2.60`](#ensemble_wifi---v1260)
 - [`ensemble_face_camera` - `v1.2.60`](#ensemble_face_camera---v1260)
 - [`ensemble_connect` - `v1.2.60`](#ensemble_connect---v1260)
 - [`ensemble_contacts` - `v1.2.60`](#ensemble_contacts---v1260)
 - [`ensemble_location` - `v1.2.60`](#ensemble_location---v1260)
 - [`ensemble_camera` - `v1.2.60`](#ensemble_camera---v1260)
 - [`ensemble_deeplink` - `v1.2.60`](#ensemble_deeplink---v1260)
 - [`ensemble_remote_config` - `v1.2.60`](#ensemble_remote_config---v1260)
 - [`ensemble_firebase_analytics` - `v1.2.60`](#ensemble_firebase_analytics---v1260)
 - [`ensemble_qr_scanner` - `v1.2.60`](#ensemble_qr_scanner---v1260)
 - [`ensemble_adobe_analytics` - `v1.2.60`](#ensemble_adobe_analytics---v1260)
 - [`ensemble_moengage` - `v1.2.60`](#ensemble_moengage---v1260)
 - [`ensemble_bracket` - `v1.2.60`](#ensemble_bracket---v1260)
 - [`ensemble_test_runner` - `v1.3.9`](#ensemble_test_runner---v139)

Packages with dependency updates only:

> Packages listed below depend on other packages in this workspace that have had changes. Their versions have been incremented to bump the minimum dependency versions of the packages they depend upon in this project.

 - `ensemble_test_runner` - `v1.3.9`

---

#### `ensemble` - `v1.2.60`

 - **FEAT**(tabs): add testId property for tab items and improve asset loadi… ([#2392](https://github.com/ensembleUI/ensemble/issues/2392)). ([3226a591](https://github.com/ensembleUI/ensemble/commit/3226a59125a8129ce0b2752409a890e1af14e5b8))

#### `ensemble_network_info` - `v1.2.60`

 - Bump "ensemble_network_info" to `1.2.60`.

#### `ensemble_stripe` - `v1.2.60`

 - Bump "ensemble_stripe" to `1.2.60`.

#### `ensemble_file_manager` - `v1.2.60`

 - Bump "ensemble_file_manager" to `1.2.60`.

#### `ensemble_chat` - `v1.2.60`

 - Bump "ensemble_chat" to `1.2.60`.

#### `ensemble_auth` - `v1.2.60`

 - Bump "ensemble_auth" to `1.2.60`.

#### `ensemble_bluetooth` - `v1.2.60`

 - Bump "ensemble_bluetooth" to `1.2.60`.

#### `ensemble_wifi` - `v1.2.60`

 - Bump "ensemble_wifi" to `1.2.60`.

#### `ensemble_face_camera` - `v1.2.60`

 - Bump "ensemble_face_camera" to `1.2.60`.

#### `ensemble_connect` - `v1.2.60`

 - Bump "ensemble_connect" to `1.2.60`.

#### `ensemble_contacts` - `v1.2.60`

 - Bump "ensemble_contacts" to `1.2.60`.

#### `ensemble_location` - `v1.2.60`

 - Bump "ensemble_location" to `1.2.60`.

#### `ensemble_camera` - `v1.2.60`

 - Bump "ensemble_camera" to `1.2.60`.

#### `ensemble_deeplink` - `v1.2.60`

 - Bump "ensemble_deeplink" to `1.2.60`.

#### `ensemble_remote_config` - `v1.2.60`

 - Bump "ensemble_remote_config" to `1.2.60`.

#### `ensemble_firebase_analytics` - `v1.2.60`

 - Bump "ensemble_firebase_analytics" to `1.2.60`.

#### `ensemble_qr_scanner` - `v1.2.60`

 - Bump "ensemble_qr_scanner" to `1.2.60`.

#### `ensemble_adobe_analytics` - `v1.2.60`

 - Bump "ensemble_adobe_analytics" to `1.2.60`.

#### `ensemble_moengage` - `v1.2.60`

 - Bump "ensemble_moengage" to `1.2.60`.

#### `ensemble_bracket` - `v1.2.60`

 - Bump "ensemble_bracket" to `1.2.60`.


## 2026-10-16

### Changes

---

Packages with breaking changes:

 - There are no breaking changes in this release.

Packages with other changes:

 - [`ensemble` - `v1.2.59`](#ensemble---v1259)
 - [`ensemble_network_info` - `v1.2.59`](#ensemble_network_info---v1259)
 - [`ensemble_stripe` - `v1.2.59`](#ensemble_stripe---v1259)
 - [`ensemble_file_manager` - `v1.2.59`](#ensemble_file_manager---v1259)
 - [`ensemble_chat` - `v1.2.59`](#ensemble_chat---v1259)
 - [`ensemble_auth` - `v1.2.59`](#ensemble_auth---v1259)
 - [`ensemble_bluetooth` - `v1.2.59`](#ensemble_bluetooth---v1259)
 - [`ensemble_wifi` - `v1.2.59`](#ensemble_wifi---v1259)
 - [`ensemble_face_camera` - `v1.2.59`](#ensemble_face_camera---v1259)
 - [`ensemble_connect` - `v1.2.59`](#ensemble_connect---v1259)
 - [`ensemble_contacts` - `v1.2.59`](#ensemble_contacts---v1259)
 - [`ensemble_location` - `v1.2.59`](#ensemble_location---v1259)
 - [`ensemble_camera` - `v1.2.59`](#ensemble_camera---v1259)
 - [`ensemble_deeplink` - `v1.2.59`](#ensemble_deeplink---v1259)
 - [`ensemble_remote_config` - `v1.2.59`](#ensemble_remote_config---v1259)
 - [`ensemble_firebase_analytics` - `v1.2.59`](#ensemble_firebase_analytics---v1259)
 - [`ensemble_qr_scanner` - `v1.2.59`](#ensemble_qr_scanner---v1259)
 - [`ensemble_adobe_analytics` - `v1.2.59`](#ensemble_adobe_analytics---v1259)
 - [`ensemble_moengage` - `v1.2.59`](#ensemble_moengage---v1259)
 - [`ensemble_bracket` - `v1.2.59`](#ensemble_bracket---v1259)
 - [`ensemble_test_runner` - `v1.3.8`](#ensemble_test_runner---v138)

Packages with dependency updates only:

> Packages listed below depend on other packages in this workspace that have had changes. Their versions have been incremented to bump the minimum dependency versions of the packages they depend upon in this project.

 - `ensemble_test_runner` - `v1.3.8`

---

#### `ensemble` - `v1.2.59`

 - **FEAT**(runtime): page-scoped event bus, API disposal guards, storage cleanup. ([f5b5c613](https://github.com/ensembleUI/ensemble/commit/f5b5c613934ba7e66831334fe9900a992c5fe9b1))
 - **FEAT**(ensemble_test_runner): add UI observation and improve test diagnostics ([#2375](https://github.com/ensembleUI/ensemble/issues/2375)). ([ba817c19](https://github.com/ensembleUI/ensemble/commit/ba817c19f3c04c4ffc8b411ec5b6e873c6e8bb39))
 - **FEAT**(ensemble_test_runner): add ensemble test runner workflow and enh… ([#2371](https://github.com/ensembleUI/ensemble/issues/2371)). ([a8a80e1d](https://github.com/ensembleUI/ensemble/commit/a8a80e1d0dd7a4ab663dc941f7a6ded7ec504780))
 - **FEAT**(ensemble_test_runner): add device-based integration testing mode ([#2367](https://github.com/ensembleUI/ensemble/issues/2367)). ([e91507ed](https://github.com/ensembleUI/ensemble/commit/e91507ed366fd82d3ddb97c35e6374917c209d1f))
 - **FEAT**(chat): enhance chat loading state handling and add optional reas… ([#2360](https://github.com/ensembleUI/ensemble/issues/2360)). ([fbb13c22](https://github.com/ensembleUI/ensemble/commit/fbb13c227228b6d763844691b867158a396c11c1))

#### `ensemble_network_info` - `v1.2.59`

 - Bump "ensemble_network_info" to `1.2.59`.

#### `ensemble_stripe` - `v1.2.59`

 - Bump "ensemble_stripe" to `1.2.59`.

#### `ensemble_file_manager` - `v1.2.59`

 - Bump "ensemble_file_manager" to `1.2.59`.

#### `ensemble_chat` - `v1.2.59`

 - **FEAT**(chat): enhance chat loading state handling and add optional reas… ([#2360](https://github.com/ensembleUI/ensemble/issues/2360)). ([fbb13c22](https://github.com/ensembleUI/ensemble/commit/fbb13c227228b6d763844691b867158a396c11c1))

#### `ensemble_auth` - `v1.2.59`

 - **FEAT**(auth): refactor Firebase sign-in initialization and add plan decision logic ([#2373](https://github.com/ensembleUI/ensemble/issues/2373)). ([2d84f503](https://github.com/ensembleUI/ensemble/commit/2d84f50327c4ff97a69ebff622af6f701fc1ba59))

#### `ensemble_bluetooth` - `v1.2.59`

 - Bump "ensemble_bluetooth" to `1.2.59`.

#### `ensemble_wifi` - `v1.2.59`

 - Bump "ensemble_wifi" to `1.2.59`.

#### `ensemble_face_camera` - `v1.2.59`

 - Bump "ensemble_face_camera" to `1.2.59`.

#### `ensemble_connect` - `v1.2.59`

 - Bump "ensemble_connect" to `1.2.59`.

#### `ensemble_contacts` - `v1.2.59`

 - Bump "ensemble_contacts" to `1.2.59`.

#### `ensemble_location` - `v1.2.59`

 - Bump "ensemble_location" to `1.2.59`.

#### `ensemble_camera` - `v1.2.59`

 - Bump "ensemble_camera" to `1.2.59`.

#### `ensemble_deeplink` - `v1.2.59`

 - Bump "ensemble_deeplink" to `1.2.59`.

#### `ensemble_remote_config` - `v1.2.59`

 - Bump "ensemble_remote_config" to `1.2.59`.

#### `ensemble_firebase_analytics` - `v1.2.59`

 - Bump "ensemble_firebase_analytics" to `1.2.59`.

#### `ensemble_qr_scanner` - `v1.2.59`

 - Bump "ensemble_qr_scanner" to `1.2.59`.

#### `ensemble_adobe_analytics` - `v1.2.59`

 - Bump "ensemble_adobe_analytics" to `1.2.59`.

#### `ensemble_moengage` - `v1.2.59`

 - Bump "ensemble_moengage" to `1.2.59`.

#### `ensemble_bracket` - `v1.2.59`

 - Bump "ensemble_bracket" to `1.2.59`.


## 2026-09-14

### Changes

---

Packages with breaking changes:

 - There are no breaking changes in this release.

Packages with other changes:

 - [`ensemble` - `v1.2.55`](#ensemble---v1255)
 - [`ensemble_network_info` - `v1.2.55`](#ensemble_network_info---v1255)
 - [`ensemble_stripe` - `v1.2.55`](#ensemble_stripe---v1255)
 - [`ensemble_file_manager` - `v1.2.55`](#ensemble_file_manager---v1255)
 - [`ensemble_chat` - `v1.2.55`](#ensemble_chat---v1255)
 - [`ensemble_auth` - `v1.2.55`](#ensemble_auth---v1255)
 - [`ensemble_bluetooth` - `v1.2.55`](#ensemble_bluetooth---v1255)
 - [`ensemble_wifi` - `v1.2.55`](#ensemble_wifi---v1255)
 - [`ensemble_face_camera` - `v1.2.55`](#ensemble_face_camera---v1255)
 - [`ensemble_connect` - `v1.2.55`](#ensemble_connect---v1255)
 - [`ensemble_contacts` - `v1.2.55`](#ensemble_contacts---v1255)
 - [`ensemble_location` - `v1.2.55`](#ensemble_location---v1255)
 - [`ensemble_camera` - `v1.2.55`](#ensemble_camera---v1255)
 - [`ensemble_deeplink` - `v1.2.55`](#ensemble_deeplink---v1255)
 - [`ensemble_remote_config` - `v1.2.55`](#ensemble_remote_config---v1255)
 - [`ensemble_firebase_analytics` - `v1.2.55`](#ensemble_firebase_analytics---v1255)
 - [`ensemble_qr_scanner` - `v1.2.55`](#ensemble_qr_scanner---v1255)
 - [`ensemble_adobe_analytics` - `v1.2.55`](#ensemble_adobe_analytics---v1255)
 - [`ensemble_moengage` - `v1.2.55`](#ensemble_moengage---v1255)
 - [`ensemble_bracket` - `v1.2.55`](#ensemble_bracket---v1255)
 - [`ensemble_test_runner` - `v1.3.7`](#ensemble_test_runner---v137)

Packages with dependency updates only:

> Packages listed below depend on other packages in this workspace that have had changes. Their versions have been incremented to bump the minimum dependency versions of the packages they depend upon in this project.

 - `ensemble_test_runner` - `v1.3.7`

---

#### `ensemble` - `v1.2.55`

 - **FIX**: update device_info_plus dependency range. ([735a617a](https://github.com/ensembleUI/ensemble/commit/735a617a768f2a0440a0b9553cd48f54b6dc620e))

#### `ensemble_network_info` - `v1.2.55`

 - Bump "ensemble_network_info" to `1.2.55`.

#### `ensemble_stripe` - `v1.2.55`

 - Bump "ensemble_stripe" to `1.2.55`.

#### `ensemble_file_manager` - `v1.2.55`

#### `ensemble_chat` - `v1.2.55`

#### `ensemble_auth` - `v1.2.55`

#### `ensemble_bluetooth` - `v1.2.55`

#### `ensemble_wifi` - `v1.2.55`

 - Bump "ensemble_wifi" to `1.2.55`.

#### `ensemble_face_camera` - `v1.2.55`

#### `ensemble_connect` - `v1.2.55`

 - Bump "ensemble_connect" to `1.2.55`.

#### `ensemble_contacts` - `v1.2.55`

 - Bump "ensemble_contacts" to `1.2.55`.

#### `ensemble_location` - `v1.2.55`

#### `ensemble_camera` - `v1.2.55`

#### `ensemble_deeplink` - `v1.2.55`

 - Bump "ensemble_deeplink" to `1.2.55`.

#### `ensemble_remote_config` - `v1.2.55`

 - Bump "ensemble_remote_config" to `1.2.55`.

#### `ensemble_firebase_analytics` - `v1.2.55`

#### `ensemble_qr_scanner` - `v1.2.55`

 - Bump "ensemble_qr_scanner" to `1.2.55`.

#### `ensemble_adobe_analytics` - `v1.2.55`

 - Bump "ensemble_adobe_analytics" to `1.2.55`.

#### `ensemble_moengage` - `v1.2.55`

 - Bump "ensemble_moengage" to `1.2.55`.

#### `ensemble_bracket` - `v1.2.55`

 - Bump "ensemble_bracket" to `1.2.55`.


## 2026-09-14

### Changes

---

Packages with breaking changes:

 - There are no breaking changes in this release.

Packages with other changes:

 - [`ensemble_ts_interpreter` - `v1.3.1`](#ensemble_ts_interpreter---v131)
 - [`ensemble` - `v1.2.55`](#ensemble---v1255)
 - [`ensemble_location` - `v1.2.55`](#ensemble_location---v1255)
 - [`ensemble_file_manager` - `v1.2.55`](#ensemble_file_manager---v1255)
 - [`ensemble_bluetooth` - `v1.2.55`](#ensemble_bluetooth---v1255)
 - [`ensemble_camera` - `v1.2.55`](#ensemble_camera---v1255)
 - [`ensemble_chat` - `v1.2.55`](#ensemble_chat---v1255)
 - [`ensemble_face_camera` - `v1.2.55`](#ensemble_face_camera---v1255)
 - [`ensemble_auth` - `v1.2.55`](#ensemble_auth---v1255)
 - [`ensemble_test_runner` - `v1.3.7`](#ensemble_test_runner---v137)
 - [`ensemble_moengage` - `v1.2.55`](#ensemble_moengage---v1255)
 - [`ensemble_wifi` - `v1.2.55`](#ensemble_wifi---v1255)
 - [`ensemble_network_info` - `v1.2.55`](#ensemble_network_info---v1255)
 - [`ensemble_firebase_analytics` - `v1.2.55`](#ensemble_firebase_analytics---v1255)
 - [`ensemble_contacts` - `v1.2.55`](#ensemble_contacts---v1255)
 - [`ensemble_adobe_analytics` - `v1.2.55`](#ensemble_adobe_analytics---v1255)
 - [`ensemble_remote_config` - `v1.2.55`](#ensemble_remote_config---v1255)
 - [`ensemble_qr_scanner` - `v1.2.55`](#ensemble_qr_scanner---v1255)
 - [`ensemble_bracket` - `v1.2.55`](#ensemble_bracket---v1255)
 - [`ensemble_stripe` - `v1.2.55`](#ensemble_stripe---v1255)
 - [`ensemble_deeplink` - `v1.2.55`](#ensemble_deeplink---v1255)
 - [`ensemble_connect` - `v1.2.55`](#ensemble_connect---v1255)

Packages with dependency updates only:

> Packages listed below depend on other packages in this workspace that have had changes. Their versions have been incremented to bump the minimum dependency versions of the packages they depend upon in this project.

 - `ensemble` - `v1.2.55`
 - `ensemble_location` - `v1.2.55`
 - `ensemble_file_manager` - `v1.2.55`
 - `ensemble_bluetooth` - `v1.2.55`
 - `ensemble_camera` - `v1.2.55`
 - `ensemble_chat` - `v1.2.55`
 - `ensemble_face_camera` - `v1.2.55`
 - `ensemble_auth` - `v1.2.55`
 - `ensemble_test_runner` - `v1.3.7`
 - `ensemble_moengage` - `v1.2.55`
 - `ensemble_wifi` - `v1.2.55`
 - `ensemble_network_info` - `v1.2.55`
 - `ensemble_firebase_analytics` - `v1.2.55`
 - `ensemble_contacts` - `v1.2.55`
 - `ensemble_adobe_analytics` - `v1.2.55`
 - `ensemble_remote_config` - `v1.2.55`
 - `ensemble_qr_scanner` - `v1.2.55`
 - `ensemble_bracket` - `v1.2.55`
 - `ensemble_stripe` - `v1.2.55`
 - `ensemble_deeplink` - `v1.2.55`
 - `ensemble_connect` - `v1.2.55`

---

#### `ensemble_ts_interpreter` - `v1.3.1`

 - **FEAT**: Add ES6 parser and interpreter runtime support ([#2320](https://github.com/ensembleUI/ensemble/issues/2320)). ([8902b10f](https://github.com/ensembleUI/ensemble/commit/8902b10f0d842dc8a1d99ffd87f05d4ed92db8b3))
 - **DOCS**: update package and module READMEs. ([74306617](https://github.com/ensembleUI/ensemble/commit/74306617e40588dc149587bddd7a9c7ca87fc5bf))


## 2026-09-14

### Changes

---

Packages with breaking changes:

 - There are no breaking changes in this release.

Packages with other changes:

 - [`ensemble_table_calendar` - `v3.1.5`](#ensemble_table_calendar---v315)
 - [`ensemble` - `v1.2.55`](#ensemble---v1255)
 - [`ensemble_test_runner` - `v1.3.7`](#ensemble_test_runner---v137)
 - [`ensemble_moengage` - `v1.2.55`](#ensemble_moengage---v1255)
 - [`ensemble_wifi` - `v1.2.55`](#ensemble_wifi---v1255)
 - [`ensemble_location` - `v1.2.55`](#ensemble_location---v1255)
 - [`ensemble_network_info` - `v1.2.55`](#ensemble_network_info---v1255)
 - [`ensemble_file_manager` - `v1.2.55`](#ensemble_file_manager---v1255)
 - [`ensemble_bluetooth` - `v1.2.55`](#ensemble_bluetooth---v1255)
 - [`ensemble_camera` - `v1.2.55`](#ensemble_camera---v1255)
 - [`ensemble_firebase_analytics` - `v1.2.55`](#ensemble_firebase_analytics---v1255)
 - [`ensemble_chat` - `v1.2.55`](#ensemble_chat---v1255)
 - [`ensemble_contacts` - `v1.2.55`](#ensemble_contacts---v1255)
 - [`ensemble_adobe_analytics` - `v1.2.55`](#ensemble_adobe_analytics---v1255)
 - [`ensemble_remote_config` - `v1.2.55`](#ensemble_remote_config---v1255)
 - [`ensemble_face_camera` - `v1.2.55`](#ensemble_face_camera---v1255)
 - [`ensemble_auth` - `v1.2.55`](#ensemble_auth---v1255)
 - [`ensemble_qr_scanner` - `v1.2.55`](#ensemble_qr_scanner---v1255)
 - [`ensemble_bracket` - `v1.2.55`](#ensemble_bracket---v1255)
 - [`ensemble_stripe` - `v1.2.55`](#ensemble_stripe---v1255)
 - [`ensemble_deeplink` - `v1.2.55`](#ensemble_deeplink---v1255)
 - [`ensemble_connect` - `v1.2.55`](#ensemble_connect---v1255)

Packages with dependency updates only:

> Packages listed below depend on other packages in this workspace that have had changes. Their versions have been incremented to bump the minimum dependency versions of the packages they depend upon in this project.

 - `ensemble` - `v1.2.55`
 - `ensemble_test_runner` - `v1.3.7`
 - `ensemble_moengage` - `v1.2.55`
 - `ensemble_wifi` - `v1.2.55`
 - `ensemble_location` - `v1.2.55`
 - `ensemble_network_info` - `v1.2.55`
 - `ensemble_file_manager` - `v1.2.55`
 - `ensemble_bluetooth` - `v1.2.55`
 - `ensemble_camera` - `v1.2.55`
 - `ensemble_firebase_analytics` - `v1.2.55`
 - `ensemble_chat` - `v1.2.55`
 - `ensemble_contacts` - `v1.2.55`
 - `ensemble_adobe_analytics` - `v1.2.55`
 - `ensemble_remote_config` - `v1.2.55`
 - `ensemble_face_camera` - `v1.2.55`
 - `ensemble_auth` - `v1.2.55`
 - `ensemble_qr_scanner` - `v1.2.55`
 - `ensemble_bracket` - `v1.2.55`
 - `ensemble_stripe` - `v1.2.55`
 - `ensemble_deeplink` - `v1.2.55`
 - `ensemble_connect` - `v1.2.55`

---

#### `ensemble_table_calendar` - `v3.1.5`

 - **REFACTOR**: update color handling in various widget files to use withValues for opacity adjustments. ([47affb3a](https://github.com/ensembleUI/ensemble/commit/47affb3a3b8e84c092c9d912b85ed8987b828e19))
 - **FIX**(calendar): fix event widget layout and interaction. ([138f898f](https://github.com/ensembleUI/ensemble/commit/138f898f26fc43023055a5211ea098fe0355f163))
 - **DOCS**: fix README validation issues. ([8e87d5b1](https://github.com/ensembleUI/ensemble/commit/8e87d5b14967c6e01f1b8dea62755277539a1662))
 - **DOCS**: update package and module READMEs. ([74306617](https://github.com/ensembleUI/ensemble/commit/74306617e40588dc149587bddd7a9c7ca87fc5bf))


## 2026-09-14

### Changes

---

Packages with breaking changes:

 - There are no breaking changes in this release.

Packages with other changes:

 - [`ensemble_icons` - `v1.0.4`](#ensemble_icons---v104)
 - [`ensemble` - `v1.2.55`](#ensemble---v1255)
 - [`ensemble_test_runner` - `v1.3.7`](#ensemble_test_runner---v137)
 - [`ensemble_moengage` - `v1.2.55`](#ensemble_moengage---v1255)
 - [`ensemble_wifi` - `v1.2.55`](#ensemble_wifi---v1255)
 - [`ensemble_location` - `v1.2.55`](#ensemble_location---v1255)
 - [`ensemble_network_info` - `v1.2.55`](#ensemble_network_info---v1255)
 - [`ensemble_file_manager` - `v1.2.55`](#ensemble_file_manager---v1255)
 - [`ensemble_bluetooth` - `v1.2.55`](#ensemble_bluetooth---v1255)
 - [`ensemble_camera` - `v1.2.55`](#ensemble_camera---v1255)
 - [`ensemble_firebase_analytics` - `v1.2.55`](#ensemble_firebase_analytics---v1255)
 - [`ensemble_chat` - `v1.2.55`](#ensemble_chat---v1255)
 - [`ensemble_contacts` - `v1.2.55`](#ensemble_contacts---v1255)
 - [`ensemble_adobe_analytics` - `v1.2.55`](#ensemble_adobe_analytics---v1255)
 - [`ensemble_remote_config` - `v1.2.55`](#ensemble_remote_config---v1255)
 - [`ensemble_face_camera` - `v1.2.55`](#ensemble_face_camera---v1255)
 - [`ensemble_auth` - `v1.2.55`](#ensemble_auth---v1255)
 - [`ensemble_qr_scanner` - `v1.2.55`](#ensemble_qr_scanner---v1255)
 - [`ensemble_bracket` - `v1.2.55`](#ensemble_bracket---v1255)
 - [`ensemble_stripe` - `v1.2.55`](#ensemble_stripe---v1255)
 - [`ensemble_deeplink` - `v1.2.55`](#ensemble_deeplink---v1255)
 - [`ensemble_connect` - `v1.2.55`](#ensemble_connect---v1255)

Packages with dependency updates only:

> Packages listed below depend on other packages in this workspace that have had changes. Their versions have been incremented to bump the minimum dependency versions of the packages they depend upon in this project.

 - `ensemble` - `v1.2.55`
 - `ensemble_test_runner` - `v1.3.7`
 - `ensemble_moengage` - `v1.2.55`
 - `ensemble_wifi` - `v1.2.55`
 - `ensemble_location` - `v1.2.55`
 - `ensemble_network_info` - `v1.2.55`
 - `ensemble_file_manager` - `v1.2.55`
 - `ensemble_bluetooth` - `v1.2.55`
 - `ensemble_camera` - `v1.2.55`
 - `ensemble_firebase_analytics` - `v1.2.55`
 - `ensemble_chat` - `v1.2.55`
 - `ensemble_contacts` - `v1.2.55`
 - `ensemble_adobe_analytics` - `v1.2.55`
 - `ensemble_remote_config` - `v1.2.55`
 - `ensemble_face_camera` - `v1.2.55`
 - `ensemble_auth` - `v1.2.55`
 - `ensemble_qr_scanner` - `v1.2.55`
 - `ensemble_bracket` - `v1.2.55`
 - `ensemble_stripe` - `v1.2.55`
 - `ensemble_deeplink` - `v1.2.55`
 - `ensemble_connect` - `v1.2.55`

---

#### `ensemble_icons` - `v1.0.4`

 - Bump "ensemble_icons" to `1.0.4`.


## 2026-09-14

### Changes

---

Packages with breaking changes:

 - There are no breaking changes in this release.

Packages with other changes:

 - [`ensemble_icons` - `v1.0.3`](#ensemble_icons---v103)
 - [`ensemble` - `v1.2.55`](#ensemble---v1255)
 - [`ensemble_test_runner` - `v1.3.7`](#ensemble_test_runner---v137)
 - [`ensemble_moengage` - `v1.2.55`](#ensemble_moengage---v1255)
 - [`ensemble_wifi` - `v1.2.55`](#ensemble_wifi---v1255)
 - [`ensemble_location` - `v1.2.55`](#ensemble_location---v1255)
 - [`ensemble_network_info` - `v1.2.55`](#ensemble_network_info---v1255)
 - [`ensemble_file_manager` - `v1.2.55`](#ensemble_file_manager---v1255)
 - [`ensemble_bluetooth` - `v1.2.55`](#ensemble_bluetooth---v1255)
 - [`ensemble_camera` - `v1.2.55`](#ensemble_camera---v1255)
 - [`ensemble_firebase_analytics` - `v1.2.55`](#ensemble_firebase_analytics---v1255)
 - [`ensemble_chat` - `v1.2.55`](#ensemble_chat---v1255)
 - [`ensemble_contacts` - `v1.2.55`](#ensemble_contacts---v1255)
 - [`ensemble_adobe_analytics` - `v1.2.55`](#ensemble_adobe_analytics---v1255)
 - [`ensemble_remote_config` - `v1.2.55`](#ensemble_remote_config---v1255)
 - [`ensemble_face_camera` - `v1.2.55`](#ensemble_face_camera---v1255)
 - [`ensemble_auth` - `v1.2.55`](#ensemble_auth---v1255)
 - [`ensemble_qr_scanner` - `v1.2.55`](#ensemble_qr_scanner---v1255)
 - [`ensemble_bracket` - `v1.2.55`](#ensemble_bracket---v1255)
 - [`ensemble_stripe` - `v1.2.55`](#ensemble_stripe---v1255)
 - [`ensemble_deeplink` - `v1.2.55`](#ensemble_deeplink---v1255)
 - [`ensemble_connect` - `v1.2.55`](#ensemble_connect---v1255)

Packages with dependency updates only:

> Packages listed below depend on other packages in this workspace that have had changes. Their versions have been incremented to bump the minimum dependency versions of the packages they depend upon in this project.

 - `ensemble` - `v1.2.55`
 - `ensemble_test_runner` - `v1.3.7`
 - `ensemble_moengage` - `v1.2.55`
 - `ensemble_wifi` - `v1.2.55`
 - `ensemble_location` - `v1.2.55`
 - `ensemble_network_info` - `v1.2.55`
 - `ensemble_file_manager` - `v1.2.55`
 - `ensemble_bluetooth` - `v1.2.55`
 - `ensemble_camera` - `v1.2.55`
 - `ensemble_firebase_analytics` - `v1.2.55`
 - `ensemble_chat` - `v1.2.55`
 - `ensemble_contacts` - `v1.2.55`
 - `ensemble_adobe_analytics` - `v1.2.55`
 - `ensemble_remote_config` - `v1.2.55`
 - `ensemble_face_camera` - `v1.2.55`
 - `ensemble_auth` - `v1.2.55`
 - `ensemble_qr_scanner` - `v1.2.55`
 - `ensemble_bracket` - `v1.2.55`
 - `ensemble_stripe` - `v1.2.55`
 - `ensemble_deeplink` - `v1.2.55`
 - `ensemble_connect` - `v1.2.55`

---

#### `ensemble_icons` - `v1.0.3`


## 2026-09-14

### Changes

---

Packages with breaking changes:

 - There are no breaking changes in this release.

Packages with other changes:

 - [`ensemble_date` - `v1.6.4`](#ensemble_date---v164)
 - [`ensemble_ts_interpreter` - `v1.3.1`](#ensemble_ts_interpreter---v131)
 - [`ensemble` - `v1.2.55`](#ensemble---v1255)
 - [`ensemble_location` - `v1.2.55`](#ensemble_location---v1255)
 - [`ensemble_file_manager` - `v1.2.55`](#ensemble_file_manager---v1255)
 - [`ensemble_bluetooth` - `v1.2.55`](#ensemble_bluetooth---v1255)
 - [`ensemble_camera` - `v1.2.55`](#ensemble_camera---v1255)
 - [`ensemble_chat` - `v1.2.55`](#ensemble_chat---v1255)
 - [`ensemble_face_camera` - `v1.2.55`](#ensemble_face_camera---v1255)
 - [`ensemble_auth` - `v1.2.55`](#ensemble_auth---v1255)
 - [`ensemble_test_runner` - `v1.3.7`](#ensemble_test_runner---v137)
 - [`ensemble_moengage` - `v1.2.55`](#ensemble_moengage---v1255)
 - [`ensemble_wifi` - `v1.2.55`](#ensemble_wifi---v1255)
 - [`ensemble_network_info` - `v1.2.55`](#ensemble_network_info---v1255)
 - [`ensemble_firebase_analytics` - `v1.2.55`](#ensemble_firebase_analytics---v1255)
 - [`ensemble_contacts` - `v1.2.55`](#ensemble_contacts---v1255)
 - [`ensemble_adobe_analytics` - `v1.2.55`](#ensemble_adobe_analytics---v1255)
 - [`ensemble_remote_config` - `v1.2.55`](#ensemble_remote_config---v1255)
 - [`ensemble_qr_scanner` - `v1.2.55`](#ensemble_qr_scanner---v1255)
 - [`ensemble_bracket` - `v1.2.55`](#ensemble_bracket---v1255)
 - [`ensemble_stripe` - `v1.2.55`](#ensemble_stripe---v1255)
 - [`ensemble_deeplink` - `v1.2.55`](#ensemble_deeplink---v1255)
 - [`ensemble_connect` - `v1.2.55`](#ensemble_connect---v1255)

Packages with dependency updates only:

> Packages listed below depend on other packages in this workspace that have had changes. Their versions have been incremented to bump the minimum dependency versions of the packages they depend upon in this project.

 - `ensemble_ts_interpreter` - `v1.3.1`
 - `ensemble` - `v1.2.55`
 - `ensemble_location` - `v1.2.55`
 - `ensemble_file_manager` - `v1.2.55`
 - `ensemble_bluetooth` - `v1.2.55`
 - `ensemble_camera` - `v1.2.55`
 - `ensemble_chat` - `v1.2.55`
 - `ensemble_face_camera` - `v1.2.55`
 - `ensemble_auth` - `v1.2.55`
 - `ensemble_test_runner` - `v1.3.7`
 - `ensemble_moengage` - `v1.2.55`
 - `ensemble_wifi` - `v1.2.55`
 - `ensemble_network_info` - `v1.2.55`
 - `ensemble_firebase_analytics` - `v1.2.55`
 - `ensemble_contacts` - `v1.2.55`
 - `ensemble_adobe_analytics` - `v1.2.55`
 - `ensemble_remote_config` - `v1.2.55`
 - `ensemble_qr_scanner` - `v1.2.55`
 - `ensemble_bracket` - `v1.2.55`
 - `ensemble_stripe` - `v1.2.55`
 - `ensemble_deeplink` - `v1.2.55`
 - `ensemble_connect` - `v1.2.55`

---

#### `ensemble_date` - `v1.6.4`

 - Bump "ensemble_date" to `1.6.4`.


## 2026-09-14

### Changes

---

Packages with breaking changes:

 - There are no breaking changes in this release.

Packages with other changes:

 - [`ensemble_date` - `v1.6.3`](#ensemble_date---v163)
 - [`ensemble_ts_interpreter` - `v1.3.1`](#ensemble_ts_interpreter---v131)
 - [`ensemble` - `v1.2.55`](#ensemble---v1255)
 - [`ensemble_location` - `v1.2.55`](#ensemble_location---v1255)
 - [`ensemble_file_manager` - `v1.2.55`](#ensemble_file_manager---v1255)
 - [`ensemble_bluetooth` - `v1.2.55`](#ensemble_bluetooth---v1255)
 - [`ensemble_camera` - `v1.2.55`](#ensemble_camera---v1255)
 - [`ensemble_chat` - `v1.2.55`](#ensemble_chat---v1255)
 - [`ensemble_face_camera` - `v1.2.55`](#ensemble_face_camera---v1255)
 - [`ensemble_auth` - `v1.2.55`](#ensemble_auth---v1255)
 - [`ensemble_test_runner` - `v1.3.7`](#ensemble_test_runner---v137)
 - [`ensemble_moengage` - `v1.2.55`](#ensemble_moengage---v1255)
 - [`ensemble_wifi` - `v1.2.55`](#ensemble_wifi---v1255)
 - [`ensemble_network_info` - `v1.2.55`](#ensemble_network_info---v1255)
 - [`ensemble_firebase_analytics` - `v1.2.55`](#ensemble_firebase_analytics---v1255)
 - [`ensemble_contacts` - `v1.2.55`](#ensemble_contacts---v1255)
 - [`ensemble_adobe_analytics` - `v1.2.55`](#ensemble_adobe_analytics---v1255)
 - [`ensemble_remote_config` - `v1.2.55`](#ensemble_remote_config---v1255)
 - [`ensemble_qr_scanner` - `v1.2.55`](#ensemble_qr_scanner---v1255)
 - [`ensemble_bracket` - `v1.2.55`](#ensemble_bracket---v1255)
 - [`ensemble_stripe` - `v1.2.55`](#ensemble_stripe---v1255)
 - [`ensemble_deeplink` - `v1.2.55`](#ensemble_deeplink---v1255)
 - [`ensemble_connect` - `v1.2.55`](#ensemble_connect---v1255)

Packages with dependency updates only:

> Packages listed below depend on other packages in this workspace that have had changes. Their versions have been incremented to bump the minimum dependency versions of the packages they depend upon in this project.

 - `ensemble_ts_interpreter` - `v1.3.1`
 - `ensemble` - `v1.2.55`
 - `ensemble_location` - `v1.2.55`
 - `ensemble_file_manager` - `v1.2.55`
 - `ensemble_bluetooth` - `v1.2.55`
 - `ensemble_camera` - `v1.2.55`
 - `ensemble_chat` - `v1.2.55`
 - `ensemble_face_camera` - `v1.2.55`
 - `ensemble_auth` - `v1.2.55`
 - `ensemble_test_runner` - `v1.3.7`
 - `ensemble_moengage` - `v1.2.55`
 - `ensemble_wifi` - `v1.2.55`
 - `ensemble_network_info` - `v1.2.55`
 - `ensemble_firebase_analytics` - `v1.2.55`
 - `ensemble_contacts` - `v1.2.55`
 - `ensemble_adobe_analytics` - `v1.2.55`
 - `ensemble_remote_config` - `v1.2.55`
 - `ensemble_qr_scanner` - `v1.2.55`
 - `ensemble_bracket` - `v1.2.55`
 - `ensemble_stripe` - `v1.2.55`
 - `ensemble_deeplink` - `v1.2.55`
 - `ensemble_connect` - `v1.2.55`

---

#### `ensemble_date` - `v1.6.3`


## 2026-09-03

### Changes

---

Packages with breaking changes:

 - There are no breaking changes in this release.

Packages with other changes:

 - [`ensemble` - `v1.2.54`](#ensemble---v1254)
 - [`ensemble_network_info` - `v1.2.54`](#ensemble_network_info---v1254)
 - [`ensemble_stripe` - `v1.2.54`](#ensemble_stripe---v1254)
 - [`ensemble_file_manager` - `v1.2.54`](#ensemble_file_manager---v1254)
 - [`ensemble_chat` - `v1.2.54`](#ensemble_chat---v1254)
 - [`ensemble_auth` - `v1.2.54`](#ensemble_auth---v1254)
 - [`ensemble_bluetooth` - `v1.2.54`](#ensemble_bluetooth---v1254)
 - [`ensemble_wifi` - `v1.2.54`](#ensemble_wifi---v1254)
 - [`ensemble_face_camera` - `v1.2.54`](#ensemble_face_camera---v1254)
 - [`ensemble_connect` - `v1.2.54`](#ensemble_connect---v1254)
 - [`ensemble_contacts` - `v1.2.54`](#ensemble_contacts---v1254)
 - [`ensemble_location` - `v1.2.54`](#ensemble_location---v1254)
 - [`ensemble_camera` - `v1.2.54`](#ensemble_camera---v1254)
 - [`ensemble_deeplink` - `v1.2.54`](#ensemble_deeplink---v1254)
 - [`ensemble_remote_config` - `v1.2.54`](#ensemble_remote_config---v1254)
 - [`ensemble_firebase_analytics` - `v1.2.54`](#ensemble_firebase_analytics---v1254)
 - [`ensemble_qr_scanner` - `v1.2.54`](#ensemble_qr_scanner---v1254)
 - [`ensemble_adobe_analytics` - `v1.2.54`](#ensemble_adobe_analytics---v1254)
 - [`ensemble_moengage` - `v1.2.54`](#ensemble_moengage---v1254)
 - [`ensemble_bracket` - `v1.2.54`](#ensemble_bracket---v1254)
 - [`ensemble_test_runner` - `v1.3.6`](#ensemble_test_runner---v136)

Packages with dependency updates only:

> Packages listed below depend on other packages in this workspace that have had changes. Their versions have been incremented to bump the minimum dependency versions of the packages they depend upon in this project.

 - `ensemble_test_runner` - `v1.3.6`

---

#### `ensemble` - `v1.2.54`

 - **REFACTOR**(action): improve event handler registration and error handling ([#2357](https://github.com/ensembleUI/ensemble/issues/2357)). ([ecbc0b3c](https://github.com/ensembleUI/ensemble/commit/ecbc0b3c55a4a7a697c28b6a7d99d87f3dc96587))

#### `ensemble_network_info` - `v1.2.54`

 - Bump "ensemble_network_info" to `1.2.54`.

#### `ensemble_stripe` - `v1.2.54`

 - Bump "ensemble_stripe" to `1.2.54`.

#### `ensemble_file_manager` - `v1.2.54`

 - Bump "ensemble_file_manager" to `1.2.54`.

#### `ensemble_chat` - `v1.2.54`

 - Bump "ensemble_chat" to `1.2.54`.

#### `ensemble_auth` - `v1.2.54`

 - Bump "ensemble_auth" to `1.2.54`.

#### `ensemble_bluetooth` - `v1.2.54`

 - Bump "ensemble_bluetooth" to `1.2.54`.

#### `ensemble_wifi` - `v1.2.54`

 - Bump "ensemble_wifi" to `1.2.54`.

#### `ensemble_face_camera` - `v1.2.54`

 - Bump "ensemble_face_camera" to `1.2.54`.

#### `ensemble_connect` - `v1.2.54`

 - Bump "ensemble_connect" to `1.2.54`.

#### `ensemble_contacts` - `v1.2.54`

 - Bump "ensemble_contacts" to `1.2.54`.

#### `ensemble_location` - `v1.2.54`

 - Bump "ensemble_location" to `1.2.54`.

#### `ensemble_camera` - `v1.2.54`

 - Bump "ensemble_camera" to `1.2.54`.

#### `ensemble_deeplink` - `v1.2.54`

 - Bump "ensemble_deeplink" to `1.2.54`.

#### `ensemble_remote_config` - `v1.2.54`

 - Bump "ensemble_remote_config" to `1.2.54`.

#### `ensemble_firebase_analytics` - `v1.2.54`

 - Bump "ensemble_firebase_analytics" to `1.2.54`.

#### `ensemble_qr_scanner` - `v1.2.54`

 - Bump "ensemble_qr_scanner" to `1.2.54`.

#### `ensemble_adobe_analytics` - `v1.2.54`

 - Bump "ensemble_adobe_analytics" to `1.2.54`.

#### `ensemble_moengage` - `v1.2.54`

 - Bump "ensemble_moengage" to `1.2.54`.

#### `ensemble_bracket` - `v1.2.54`

 - Bump "ensemble_bracket" to `1.2.54`.


## 2026-08-31

### Changes

---

Packages with breaking changes:

 - There are no breaking changes in this release.

Packages with other changes:

 - [`ensemble` - `v1.2.53`](#ensemble---v1253)
 - [`ensemble_network_info` - `v1.2.53`](#ensemble_network_info---v1253)
 - [`ensemble_stripe` - `v1.2.53`](#ensemble_stripe---v1253)
 - [`ensemble_file_manager` - `v1.2.53`](#ensemble_file_manager---v1253)
 - [`ensemble_chat` - `v1.2.53`](#ensemble_chat---v1253)
 - [`ensemble_auth` - `v1.2.53`](#ensemble_auth---v1253)
 - [`ensemble_bluetooth` - `v1.2.53`](#ensemble_bluetooth---v1253)
 - [`ensemble_wifi` - `v1.2.53`](#ensemble_wifi---v1253)
 - [`ensemble_face_camera` - `v1.2.53`](#ensemble_face_camera---v1253)
 - [`ensemble_connect` - `v1.2.53`](#ensemble_connect---v1253)
 - [`ensemble_contacts` - `v1.2.53`](#ensemble_contacts---v1253)
 - [`ensemble_location` - `v1.2.53`](#ensemble_location---v1253)
 - [`ensemble_camera` - `v1.2.53`](#ensemble_camera---v1253)
 - [`ensemble_deeplink` - `v1.2.53`](#ensemble_deeplink---v1253)
 - [`ensemble_remote_config` - `v1.2.53`](#ensemble_remote_config---v1253)
 - [`ensemble_firebase_analytics` - `v1.2.53`](#ensemble_firebase_analytics---v1253)
 - [`ensemble_qr_scanner` - `v1.2.53`](#ensemble_qr_scanner---v1253)
 - [`ensemble_adobe_analytics` - `v1.2.53`](#ensemble_adobe_analytics---v1253)
 - [`ensemble_moengage` - `v1.2.53`](#ensemble_moengage---v1253)
 - [`ensemble_bracket` - `v1.2.53`](#ensemble_bracket---v1253)
 - [`ensemble_test_runner` - `v1.3.5`](#ensemble_test_runner---v135)

Packages with dependency updates only:

> Packages listed below depend on other packages in this workspace that have had changes. Their versions have been incremented to bump the minimum dependency versions of the packages they depend upon in this project.

 - `ensemble_test_runner` - `v1.3.5`

---

#### `ensemble` - `v1.2.53`

 - **FIX**(dependencies): pin html package version to avoid breaking changes with flutter_html. ([01d1dba0](https://github.com/ensembleUI/ensemble/commit/01d1dba0fe0d9935690257bd00d2d92b3dd7e9d5))
 - **FEAT**(wifi): enhance error handling for Wi-Fi connection failures ([#2355](https://github.com/ensembleUI/ensemble/issues/2355)). ([91e71af2](https://github.com/ensembleUI/ensemble/commit/91e71af2d404b793f11318682453efe782e5b8a1))
 - **FEAT**(border): add dashed and dotted borderStyle for container widgets ([#2356](https://github.com/ensembleUI/ensemble/issues/2356)). ([26d747ed](https://github.com/ensembleUI/ensemble/commit/26d747ed23a14d5138aa35d5833255ae337a6655))

#### `ensemble_network_info` - `v1.2.53`

 - Bump "ensemble_network_info" to `1.2.53`.

#### `ensemble_stripe` - `v1.2.53`

 - Bump "ensemble_stripe" to `1.2.53`.

#### `ensemble_file_manager` - `v1.2.53`

 - Bump "ensemble_file_manager" to `1.2.53`.

#### `ensemble_chat` - `v1.2.53`

 - Bump "ensemble_chat" to `1.2.53`.

#### `ensemble_auth` - `v1.2.53`

 - Bump "ensemble_auth" to `1.2.53`.

#### `ensemble_bluetooth` - `v1.2.53`

 - Bump "ensemble_bluetooth" to `1.2.53`.

#### `ensemble_wifi` - `v1.2.53`

 - **FEAT**(wifi): enhance error handling for Wi-Fi connection failures ([#2355](https://github.com/ensembleUI/ensemble/issues/2355)). ([91e71af2](https://github.com/ensembleUI/ensemble/commit/91e71af2d404b793f11318682453efe782e5b8a1))

#### `ensemble_face_camera` - `v1.2.53`

 - Bump "ensemble_face_camera" to `1.2.53`.

#### `ensemble_connect` - `v1.2.53`

 - Bump "ensemble_connect" to `1.2.53`.

#### `ensemble_contacts` - `v1.2.53`

 - Bump "ensemble_contacts" to `1.2.53`.

#### `ensemble_location` - `v1.2.53`

 - Bump "ensemble_location" to `1.2.53`.

#### `ensemble_camera` - `v1.2.53`

 - Bump "ensemble_camera" to `1.2.53`.

#### `ensemble_deeplink` - `v1.2.53`

 - Bump "ensemble_deeplink" to `1.2.53`.

#### `ensemble_remote_config` - `v1.2.53`

 - Bump "ensemble_remote_config" to `1.2.53`.

#### `ensemble_firebase_analytics` - `v1.2.53`

 - **FEAT**(licenses): add LICENSES.md generation script and update melos.yaml. ([64735d84](https://github.com/ensembleUI/ensemble/commit/64735d84fa81058de00d4d393fff7dbfb4eadbc7))

#### `ensemble_qr_scanner` - `v1.2.53`

 - Bump "ensemble_qr_scanner" to `1.2.53`.

#### `ensemble_adobe_analytics` - `v1.2.53`

 - Bump "ensemble_adobe_analytics" to `1.2.53`.

#### `ensemble_moengage` - `v1.2.53`

 - Bump "ensemble_moengage" to `1.2.53`.

#### `ensemble_bracket` - `v1.2.53`

 - Bump "ensemble_bracket" to `1.2.53`.


## 2026-08-26

### Changes

---

Packages with breaking changes:

 - There are no breaking changes in this release.

Packages with other changes:

 - [`ensemble` - `v1.2.52`](#ensemble---v1252)
 - [`ensemble_network_info` - `v1.2.52`](#ensemble_network_info---v1252)
 - [`ensemble_stripe` - `v1.2.52`](#ensemble_stripe---v1252)
 - [`ensemble_file_manager` - `v1.2.52`](#ensemble_file_manager---v1252)
 - [`ensemble_chat` - `v1.2.52`](#ensemble_chat---v1252)
 - [`ensemble_auth` - `v1.2.52`](#ensemble_auth---v1252)
 - [`ensemble_bluetooth` - `v1.2.52`](#ensemble_bluetooth---v1252)
 - [`ensemble_wifi` - `v1.2.52`](#ensemble_wifi---v1252)
 - [`ensemble_face_camera` - `v1.2.52`](#ensemble_face_camera---v1252)
 - [`ensemble_connect` - `v1.2.52`](#ensemble_connect---v1252)
 - [`ensemble_contacts` - `v1.2.52`](#ensemble_contacts---v1252)
 - [`ensemble_location` - `v1.2.52`](#ensemble_location---v1252)
 - [`ensemble_camera` - `v1.2.52`](#ensemble_camera---v1252)
 - [`ensemble_deeplink` - `v1.2.52`](#ensemble_deeplink---v1252)
 - [`ensemble_remote_config` - `v1.2.52`](#ensemble_remote_config---v1252)
 - [`ensemble_firebase_analytics` - `v1.2.52`](#ensemble_firebase_analytics---v1252)
 - [`ensemble_qr_scanner` - `v1.2.52`](#ensemble_qr_scanner---v1252)
 - [`ensemble_adobe_analytics` - `v1.2.52`](#ensemble_adobe_analytics---v1252)
 - [`ensemble_moengage` - `v1.2.52`](#ensemble_moengage---v1252)
 - [`ensemble_bracket` - `v1.2.52`](#ensemble_bracket---v1252)
 - [`ensemble_test_runner` - `v1.3.4`](#ensemble_test_runner---v134)

Packages with dependency updates only:

> Packages listed below depend on other packages in this workspace that have had changes. Their versions have been incremented to bump the minimum dependency versions of the packages they depend upon in this project.

 - `ensemble_test_runner` - `v1.3.4`

---

#### `ensemble` - `v1.2.52`

 - **FEAT**(navigation): add declarative navigation stack support ([#2351](https://github.com/ensembleUI/ensemble/issues/2351)). ([6e58cfb5](https://github.com/ensembleUI/ensemble/commit/6e58cfb5a211b513423056babee9ae32fcfb4cbf))

#### `ensemble_network_info` - `v1.2.52`

 - Bump "ensemble_network_info" to `1.2.52`.

#### `ensemble_stripe` - `v1.2.52`

 - Bump "ensemble_stripe" to `1.2.52`.

#### `ensemble_file_manager` - `v1.2.52`

 - Bump "ensemble_file_manager" to `1.2.52`.

#### `ensemble_chat` - `v1.2.52`

 - Bump "ensemble_chat" to `1.2.52`.

#### `ensemble_auth` - `v1.2.52`

 - Bump "ensemble_auth" to `1.2.52`.

#### `ensemble_bluetooth` - `v1.2.52`

 - Bump "ensemble_bluetooth" to `1.2.52`.

#### `ensemble_wifi` - `v1.2.52`

 - Bump "ensemble_wifi" to `1.2.52`.

#### `ensemble_face_camera` - `v1.2.52`

 - Bump "ensemble_face_camera" to `1.2.52`.

#### `ensemble_connect` - `v1.2.52`

 - Bump "ensemble_connect" to `1.2.52`.

#### `ensemble_contacts` - `v1.2.52`

 - Bump "ensemble_contacts" to `1.2.52`.

#### `ensemble_location` - `v1.2.52`

 - Bump "ensemble_location" to `1.2.52`.

#### `ensemble_camera` - `v1.2.52`

 - Bump "ensemble_camera" to `1.2.52`.

#### `ensemble_deeplink` - `v1.2.52`

 - Bump "ensemble_deeplink" to `1.2.52`.

#### `ensemble_remote_config` - `v1.2.52`

 - Bump "ensemble_remote_config" to `1.2.52`.

#### `ensemble_firebase_analytics` - `v1.2.52`

 - Bump "ensemble_firebase_analytics" to `1.2.52`.

#### `ensemble_qr_scanner` - `v1.2.52`

 - Bump "ensemble_qr_scanner" to `1.2.52`.

#### `ensemble_adobe_analytics` - `v1.2.52`

 - Bump "ensemble_adobe_analytics" to `1.2.52`.

#### `ensemble_moengage` - `v1.2.52`

 - Bump "ensemble_moengage" to `1.2.52`.

#### `ensemble_bracket` - `v1.2.52`

 - Bump "ensemble_bracket" to `1.2.52`.


## 2026-08-25

### Changes

---

Packages with breaking changes:

 - There are no breaking changes in this release.

Packages with other changes:

 - [`ensemble` - `v1.2.51`](#ensemble---v1251)
 - [`ensemble_network_info` - `v1.2.51`](#ensemble_network_info---v1251)
 - [`ensemble_stripe` - `v1.2.51`](#ensemble_stripe---v1251)
 - [`ensemble_file_manager` - `v1.2.51`](#ensemble_file_manager---v1251)
 - [`ensemble_chat` - `v1.2.51`](#ensemble_chat---v1251)
 - [`ensemble_auth` - `v1.2.51`](#ensemble_auth---v1251)
 - [`ensemble_bluetooth` - `v1.2.51`](#ensemble_bluetooth---v1251)
 - [`ensemble_wifi` - `v1.2.51`](#ensemble_wifi---v1251)
 - [`ensemble_face_camera` - `v1.2.51`](#ensemble_face_camera---v1251)
 - [`ensemble_connect` - `v1.2.51`](#ensemble_connect---v1251)
 - [`ensemble_contacts` - `v1.2.51`](#ensemble_contacts---v1251)
 - [`ensemble_location` - `v1.2.51`](#ensemble_location---v1251)
 - [`ensemble_camera` - `v1.2.51`](#ensemble_camera---v1251)
 - [`ensemble_deeplink` - `v1.2.51`](#ensemble_deeplink---v1251)
 - [`ensemble_remote_config` - `v1.2.51`](#ensemble_remote_config---v1251)
 - [`ensemble_firebase_analytics` - `v1.2.51`](#ensemble_firebase_analytics---v1251)
 - [`ensemble_qr_scanner` - `v1.2.51`](#ensemble_qr_scanner---v1251)
 - [`ensemble_adobe_analytics` - `v1.2.51`](#ensemble_adobe_analytics---v1251)
 - [`ensemble_moengage` - `v1.2.51`](#ensemble_moengage---v1251)
 - [`ensemble_bracket` - `v1.2.51`](#ensemble_bracket---v1251)
 - [`ensemble_test_runner` - `v1.3.3`](#ensemble_test_runner---v133)

Packages with dependency updates only:

> Packages listed below depend on other packages in this workspace that have had changes. Their versions have been incremented to bump the minimum dependency versions of the packages they depend upon in this project.

 - `ensemble_test_runner` - `v1.3.3`

---

#### `ensemble` - `v1.2.51`

 - **REFACTOR**: simplify modal detection logic in screen tracking ([#2339](https://github.com/ensembleUI/ensemble/issues/2339)). ([3f35c3cf](https://github.com/ensembleUI/ensemble/commit/3f35c3cf9c23009b343fa771d12193cb1ce04d85))
 - **FEAT**(action_scope): enhance event handler registration and scope prep… ([#2344](https://github.com/ensembleUI/ensemble/issues/2344)). ([33dce9cd](https://github.com/ensembleUI/ensemble/commit/33dce9cd35a82410ec2e7ed042ac238745679c02))

#### `ensemble_network_info` - `v1.2.51`

 - Bump "ensemble_network_info" to `1.2.51`.

#### `ensemble_stripe` - `v1.2.51`

 - Bump "ensemble_stripe" to `1.2.51`.

#### `ensemble_file_manager` - `v1.2.51`

 - Bump "ensemble_file_manager" to `1.2.51`.

#### `ensemble_chat` - `v1.2.51`

 - Bump "ensemble_chat" to `1.2.51`.

#### `ensemble_auth` - `v1.2.51`

 - **FEAT**(auth_manager): enhance user session management by storing provid… ([#2340](https://github.com/ensembleUI/ensemble/issues/2340)). ([82c0da1a](https://github.com/ensembleUI/ensemble/commit/82c0da1a075a44e055a2aeaafb50dce5f798e850))

#### `ensemble_bluetooth` - `v1.2.51`

 - Bump "ensemble_bluetooth" to `1.2.51`.

#### `ensemble_wifi` - `v1.2.51`

 - Bump "ensemble_wifi" to `1.2.51`.

#### `ensemble_face_camera` - `v1.2.51`

 - Bump "ensemble_face_camera" to `1.2.51`.

#### `ensemble_connect` - `v1.2.51`

 - Bump "ensemble_connect" to `1.2.51`.

#### `ensemble_contacts` - `v1.2.51`

 - Bump "ensemble_contacts" to `1.2.51`.

#### `ensemble_location` - `v1.2.51`

 - Bump "ensemble_location" to `1.2.51`.

#### `ensemble_camera` - `v1.2.51`

 - Bump "ensemble_camera" to `1.2.51`.

#### `ensemble_deeplink` - `v1.2.51`

 - Bump "ensemble_deeplink" to `1.2.51`.

#### `ensemble_remote_config` - `v1.2.51`

 - Bump "ensemble_remote_config" to `1.2.51`.

#### `ensemble_firebase_analytics` - `v1.2.51`

 - Bump "ensemble_firebase_analytics" to `1.2.51`.

#### `ensemble_qr_scanner` - `v1.2.51`

 - Bump "ensemble_qr_scanner" to `1.2.51`.

#### `ensemble_adobe_analytics` - `v1.2.51`

 - Bump "ensemble_adobe_analytics" to `1.2.51`.

#### `ensemble_moengage` - `v1.2.51`

 - Bump "ensemble_moengage" to `1.2.51`.

#### `ensemble_bracket` - `v1.2.51`

 - Bump "ensemble_bracket" to `1.2.51`.


## 2026-08-04

### Changes

---

Packages with breaking changes:

 - There are no breaking changes in this release.

Packages with other changes:

 - [`ensemble_test_runner` - `v1.3.2`](#ensemble_test_runner---v132)

---

#### `ensemble_test_runner` - `v1.3.2`

 - **FEAT**(ensemble_test_runner): add secure storage and keychain support i… ([#2335](https://github.com/ensembleUI/ensemble/issues/2335)). ([462e8dd1](https://github.com/ensembleUI/ensemble/commit/462e8dd126db4f8235397807bc04bb79c7cda640))


## 2026-08-04

### Changes

---

Packages with breaking changes:

 - There are no breaking changes in this release.

Packages with other changes:

 - [`ensemble_test_runner` - `v1.3.1`](#ensemble_test_runner---v131)

---

#### `ensemble_test_runner` - `v1.3.1`

 - **FIX**(ensemble_test_runner): update test report to display branch instead of commit hash. ([2e2de9b0](https://github.com/ensembleUI/ensemble/commit/2e2de9b0351957cc5792963e5d8abff32a140f73))
 - **FEAT**(ensemble_test_runner): implement dynamic worker count calculatio… ([#2334](https://github.com/ensembleUI/ensemble/issues/2334)). ([2041975e](https://github.com/ensembleUI/ensemble/commit/2041975e55bcf916649a21702dd689b711760dd0))


## 2026-08-03

### Changes

---

Packages with breaking changes:

 - There are no breaking changes in this release.

Packages with other changes:

 - [`ensemble_test_runner` - `v1.3.0`](#ensemble_test_runner---v130)

---

#### `ensemble_test_runner` - `v1.3.0`

 - **FEAT**(ensemble_test_runner): enhance error reporting with concise hints for missing widgets and texts ([#2333](https://github.com/ensembleUI/ensemble/issues/2333)). ([7fbd0e07](https://github.com/ensembleUI/ensemble/commit/7fbd0e07c3fadd3d35243df33efd2cd7a33bc318))


## 2026-08-01

### Changes

---

Packages with breaking changes:

 - There are no breaking changes in this release.

Packages with other changes:

 - [`ensemble_test_runner` - `v1.2.56`](#ensemble_test_runner---v1256)

---

#### `ensemble_test_runner` - `v1.2.56`

 - **FEAT**(ensemble_test_runner): improve screenshot handling and text matching logic ([#2332](https://github.com/ensembleUI/ensemble/issues/2332)). ([c1ab83bf](https://github.com/ensembleUI/ensemble/commit/c1ab83bf4d021cab239a7bf14dbb497b83d22b03))


## 2026-07-30

### Changes

---

Packages with breaking changes:

 - There are no breaking changes in this release.

Packages with other changes:

 - [`ensemble_test_runner` - `v1.2.55`](#ensemble_test_runner---v1255)

---

#### `ensemble_test_runner` - `v1.2.55`

 - **FEAT**(ensemble_test_runner): enhance test execution with single test p… ([#2330](https://github.com/ensembleUI/ensemble/issues/2330)). ([f9aef972](https://github.com/ensembleUI/ensemble/commit/f9aef9729791f1cf5e1b4c760fd28068045b214d))


## 2026-07-29

### Changes

---

Packages with breaking changes:

 - There are no breaking changes in this release.

Packages with other changes:

 - [`ensemble_test_runner` - `v1.2.54`](#ensemble_test_runner---v1254)

---

#### `ensemble_test_runner` - `v1.2.54`

 - **FEAT**(ensemble_test_runner): add profile support for test execution an… ([#2328](https://github.com/ensembleUI/ensemble/issues/2328)). ([14193802](https://github.com/ensembleUI/ensemble/commit/14193802e982a590513c86b0bf663402907101f9))


## 2026-07-29

### Changes

---

Packages with breaking changes:

 - There are no breaking changes in this release.

Packages with other changes:

 - [`ensemble_test_runner` - `v1.2.53`](#ensemble_test_runner---v1253)

---

#### `ensemble_test_runner` - `v1.2.53`


## 2026-07-23

### Changes

---

Packages with breaking changes:

 - There are no breaking changes in this release.

Packages with other changes:

 - [`ensemble` - `v1.2.50`](#ensemble---v1250)
 - [`ensemble_network_info` - `v1.2.50`](#ensemble_network_info---v1250)
 - [`ensemble_stripe` - `v1.2.50`](#ensemble_stripe---v1250)
 - [`ensemble_file_manager` - `v1.2.50`](#ensemble_file_manager---v1250)
 - [`ensemble_chat` - `v1.2.50`](#ensemble_chat---v1250)
 - [`ensemble_auth` - `v1.2.50`](#ensemble_auth---v1250)
 - [`ensemble_bluetooth` - `v1.2.50`](#ensemble_bluetooth---v1250)
 - [`ensemble_wifi` - `v1.2.50`](#ensemble_wifi---v1250)
 - [`ensemble_face_camera` - `v1.2.50`](#ensemble_face_camera---v1250)
 - [`ensemble_connect` - `v1.2.50`](#ensemble_connect---v1250)
 - [`ensemble_contacts` - `v1.2.50`](#ensemble_contacts---v1250)
 - [`ensemble_location` - `v1.2.50`](#ensemble_location---v1250)
 - [`ensemble_camera` - `v1.2.50`](#ensemble_camera---v1250)
 - [`ensemble_deeplink` - `v1.2.50`](#ensemble_deeplink---v1250)
 - [`ensemble_remote_config` - `v1.2.50`](#ensemble_remote_config---v1250)
 - [`ensemble_firebase_analytics` - `v1.2.50`](#ensemble_firebase_analytics---v1250)
 - [`ensemble_qr_scanner` - `v1.2.50`](#ensemble_qr_scanner---v1250)
 - [`ensemble_adobe_analytics` - `v1.2.50`](#ensemble_adobe_analytics---v1250)
 - [`ensemble_moengage` - `v1.2.50`](#ensemble_moengage---v1250)
 - [`ensemble_bracket` - `v1.2.50`](#ensemble_bracket---v1250)
 - [`ensemble_test_runner` - `v1.2.50`](#ensemble_test_runner---v1250)

---

#### `ensemble` - `v1.2.50`

 - **FIX**(firestore): dedupe listenForChanges subscriptions to prevent crash ([#2257](https://github.com/ensembleUI/ensemble/issues/2257)). ([3e7a0416](https://github.com/ensembleUI/ensemble/commit/3e7a0416c04e30d24af593eabcf9a49c16d0458a))
 - **FIX**(webview): set cookies for inline HTML on native ([#2298](https://github.com/ensembleUI/ensemble/issues/2298)). ([79519031](https://github.com/ensembleUI/ensemble/commit/79519031e370abe7aa146cadd523f2c83d58da3d))
 - **FEAT**(test_runner): support live Firebase and HTTP under flutter test ([#2321](https://github.com/ensembleUI/ensemble/issues/2321)). ([9ffe6994](https://github.com/ensembleUI/ensemble/commit/9ffe6994322370ca32a79f1ce75eb06bee251018))
 - **FEAT**: Add ES6 parser and interpreter runtime support ([#2320](https://github.com/ensembleUI/ensemble/issues/2320)). ([8902b10f](https://github.com/ensembleUI/ensemble/commit/8902b10f0d842dc8a1d99ffd87f05d4ed92db8b3))

#### `ensemble_network_info` - `v1.2.50`

 - Bump "ensemble_network_info" to `1.2.50`.

#### `ensemble_stripe` - `v1.2.50`

 - Bump "ensemble_stripe" to `1.2.50`.

#### `ensemble_file_manager` - `v1.2.50`

 - Bump "ensemble_file_manager" to `1.2.50`.

#### `ensemble_chat` - `v1.2.50`

 - Bump "ensemble_chat" to `1.2.50`.

#### `ensemble_auth` - `v1.2.50`

 - **FEAT**(test_runner): support live Firebase and HTTP under flutter test ([#2321](https://github.com/ensembleUI/ensemble/issues/2321)). ([9ffe6994](https://github.com/ensembleUI/ensemble/commit/9ffe6994322370ca32a79f1ce75eb06bee251018))

#### `ensemble_bluetooth` - `v1.2.50`

 - Bump "ensemble_bluetooth" to `1.2.50`.

#### `ensemble_wifi` - `v1.2.50`

 - Bump "ensemble_wifi" to `1.2.50`.

#### `ensemble_face_camera` - `v1.2.50`

 - Bump "ensemble_face_camera" to `1.2.50`.

#### `ensemble_connect` - `v1.2.50`

 - Bump "ensemble_connect" to `1.2.50`.

#### `ensemble_contacts` - `v1.2.50`

 - Bump "ensemble_contacts" to `1.2.50`.

#### `ensemble_location` - `v1.2.50`

 - Bump "ensemble_location" to `1.2.50`.

#### `ensemble_camera` - `v1.2.50`

 - Bump "ensemble_camera" to `1.2.50`.

#### `ensemble_deeplink` - `v1.2.50`

 - Bump "ensemble_deeplink" to `1.2.50`.

#### `ensemble_remote_config` - `v1.2.50`

 - Bump "ensemble_remote_config" to `1.2.50`.

#### `ensemble_firebase_analytics` - `v1.2.50`

 - Bump "ensemble_firebase_analytics" to `1.2.50`.

#### `ensemble_qr_scanner` - `v1.2.50`

 - Bump "ensemble_qr_scanner" to `1.2.50`.

#### `ensemble_adobe_analytics` - `v1.2.50`

 - Bump "ensemble_adobe_analytics" to `1.2.50`.

#### `ensemble_moengage` - `v1.2.50`

 - Bump "ensemble_moengage" to `1.2.50`.

#### `ensemble_bracket` - `v1.2.50`

 - Bump "ensemble_bracket" to `1.2.50`.

#### `ensemble_test_runner` - `v1.2.50`

 - **FEAT**(test_runner): support live Firebase and HTTP under flutter test ([#2321](https://github.com/ensembleUI/ensemble/issues/2321)). ([9ffe6994](https://github.com/ensembleUI/ensemble/commit/9ffe6994322370ca32a79f1ce75eb06bee251018))


## 2026-07-02

### Changes

---

Packages with breaking changes:

 - There are no breaking changes in this release.

Packages with other changes:

 - [`ensemble` - `v1.2.49`](#ensemble---v1249)
 - [`ensemble_network_info` - `v1.2.49`](#ensemble_network_info---v1249)
 - [`ensemble_stripe` - `v1.2.49`](#ensemble_stripe---v1249)
 - [`ensemble_file_manager` - `v1.2.49`](#ensemble_file_manager---v1249)
 - [`ensemble_chat` - `v1.2.49`](#ensemble_chat---v1249)
 - [`ensemble_auth` - `v1.2.49`](#ensemble_auth---v1249)
 - [`ensemble_bluetooth` - `v1.2.49`](#ensemble_bluetooth---v1249)
 - [`ensemble_wifi` - `v1.2.49`](#ensemble_wifi---v1249)
 - [`ensemble_face_camera` - `v1.2.49`](#ensemble_face_camera---v1249)
 - [`ensemble_connect` - `v1.2.49`](#ensemble_connect---v1249)
 - [`ensemble_contacts` - `v1.2.49`](#ensemble_contacts---v1249)
 - [`ensemble_location` - `v1.2.49`](#ensemble_location---v1249)
 - [`ensemble_camera` - `v1.2.49`](#ensemble_camera---v1249)
 - [`ensemble_deeplink` - `v1.2.49`](#ensemble_deeplink---v1249)
 - [`ensemble_remote_config` - `v1.2.49`](#ensemble_remote_config---v1249)
 - [`ensemble_firebase_analytics` - `v1.2.49`](#ensemble_firebase_analytics---v1249)
 - [`ensemble_qr_scanner` - `v1.2.49`](#ensemble_qr_scanner---v1249)
 - [`ensemble_adobe_analytics` - `v1.2.49`](#ensemble_adobe_analytics---v1249)
 - [`ensemble_moengage` - `v1.2.49`](#ensemble_moengage---v1249)
 - [`ensemble_bracket` - `v1.2.49`](#ensemble_bracket---v1249)
 - [`ensemble_test_runner` - `v1.2.49`](#ensemble_test_runner---v1249)

---

#### `ensemble` - `v1.2.49`

 - **REFACTOR**: Remove unused imports across various files to clean up code… ([#2317](https://github.com/ensembleUI/ensemble/issues/2317)). ([e68b584c](https://github.com/ensembleUI/ensemble/commit/e68b584c5d8ac9c6ecb2e014027512481c2193dd))

#### `ensemble_network_info` - `v1.2.49`

 - Bump "ensemble_network_info" to `1.2.49`.

#### `ensemble_stripe` - `v1.2.49`

 - Bump "ensemble_stripe" to `1.2.49`.

#### `ensemble_file_manager` - `v1.2.49`

 - Bump "ensemble_file_manager" to `1.2.49`.

#### `ensemble_chat` - `v1.2.49`

 - Bump "ensemble_chat" to `1.2.49`.

#### `ensemble_auth` - `v1.2.49`

 - Bump "ensemble_auth" to `1.2.49`.

#### `ensemble_bluetooth` - `v1.2.49`

 - Bump "ensemble_bluetooth" to `1.2.49`.

#### `ensemble_wifi` - `v1.2.49`

 - Bump "ensemble_wifi" to `1.2.49`.

#### `ensemble_face_camera` - `v1.2.49`

 - Bump "ensemble_face_camera" to `1.2.49`.

#### `ensemble_connect` - `v1.2.49`

 - Bump "ensemble_connect" to `1.2.49`.

#### `ensemble_contacts` - `v1.2.49`

 - Bump "ensemble_contacts" to `1.2.49`.

#### `ensemble_location` - `v1.2.49`

 - Bump "ensemble_location" to `1.2.49`.

#### `ensemble_camera` - `v1.2.49`

 - Bump "ensemble_camera" to `1.2.49`.

#### `ensemble_deeplink` - `v1.2.49`

 - Bump "ensemble_deeplink" to `1.2.49`.

#### `ensemble_remote_config` - `v1.2.49`

 - Bump "ensemble_remote_config" to `1.2.49`.

#### `ensemble_firebase_analytics` - `v1.2.49`

 - Bump "ensemble_firebase_analytics" to `1.2.49`.

#### `ensemble_qr_scanner` - `v1.2.49`

 - Bump "ensemble_qr_scanner" to `1.2.49`.

#### `ensemble_adobe_analytics` - `v1.2.49`

 - Bump "ensemble_adobe_analytics" to `1.2.49`.

#### `ensemble_moengage` - `v1.2.49`

 - Bump "ensemble_moengage" to `1.2.49`.

#### `ensemble_bracket` - `v1.2.49`

 - Bump "ensemble_bracket" to `1.2.49`.

#### `ensemble_test_runner` - `v1.2.49`

 - Bump "ensemble_test_runner" to `1.2.49`.


## 2026-06-28

### Changes

---

Packages with breaking changes:

 - There are no breaking changes in this release.

Packages with other changes:

 - [`ensemble` - `v1.2.48`](#ensemble---v1248)
 - [`ensemble_network_info` - `v1.2.48`](#ensemble_network_info---v1248)
 - [`ensemble_stripe` - `v1.2.48`](#ensemble_stripe---v1248)
 - [`ensemble_file_manager` - `v1.2.48`](#ensemble_file_manager---v1248)
 - [`ensemble_chat` - `v1.2.48`](#ensemble_chat---v1248)
 - [`ensemble_auth` - `v1.2.48`](#ensemble_auth---v1248)
 - [`ensemble_bluetooth` - `v1.2.48`](#ensemble_bluetooth---v1248)
 - [`ensemble_wifi` - `v1.2.48`](#ensemble_wifi---v1248)
 - [`ensemble_face_camera` - `v1.2.48`](#ensemble_face_camera---v1248)
 - [`ensemble_connect` - `v1.2.48`](#ensemble_connect---v1248)
 - [`ensemble_contacts` - `v1.2.48`](#ensemble_contacts---v1248)
 - [`ensemble_location` - `v1.2.48`](#ensemble_location---v1248)
 - [`ensemble_camera` - `v1.2.48`](#ensemble_camera---v1248)
 - [`ensemble_deeplink` - `v1.2.48`](#ensemble_deeplink---v1248)
 - [`ensemble_remote_config` - `v1.2.48`](#ensemble_remote_config---v1248)
 - [`ensemble_firebase_analytics` - `v1.2.48`](#ensemble_firebase_analytics---v1248)
 - [`ensemble_qr_scanner` - `v1.2.48`](#ensemble_qr_scanner---v1248)
 - [`ensemble_adobe_analytics` - `v1.2.48`](#ensemble_adobe_analytics---v1248)
 - [`ensemble_moengage` - `v1.2.48`](#ensemble_moengage---v1248)
 - [`ensemble_bracket` - `v1.2.48`](#ensemble_bracket---v1248)

---

#### `ensemble` - `v1.2.48`

 - Bump "ensemble" to `1.2.48`.

#### `ensemble_network_info` - `v1.2.48`

 - **DOCS**: update package and module READMEs. ([74306617](https://github.com/ensembleUI/ensemble/commit/74306617e40588dc149587bddd7a9c7ca87fc5bf))

#### `ensemble_stripe` - `v1.2.48`

 - **REFACTOR**(stripe): rename onComplete to onSuccess in ShowPaymentSheetAction. ([deddd07c](https://github.com/ensembleUI/ensemble/commit/deddd07cd498d249aca5b15f33319b981adace47))
 - **FEAT**(stripe): add initializeStripe action and update payment sheet functionality. ([5622bd40](https://github.com/ensembleUI/ensemble/commit/5622bd40b4b21a21b55154444e2dbe2802b1dc68))
 - **FEAT**(stripe): add automated Stripe module installation script and update README. ([b43f82cf](https://github.com/ensembleUI/ensemble/commit/b43f82cfa2c158ac4964880e3e763c679cbd05f8))
 - **FEAT**(stripe): add Stripe payment integration module. ([1f29b783](https://github.com/ensembleUI/ensemble/commit/1f29b783f640e4cd6227c8bd36fd328b0b3f3f57))
 - **DOCS**: update package and module READMEs. ([35b52c94](https://github.com/ensembleUI/ensemble/commit/35b52c94c314cb597a6fbfe32d972f428301856a))
 - **DOCS**(ensemble_stripe): update iOS and Android configuration instructions in README. ([eb0dfce4](https://github.com/ensembleUI/ensemble/commit/eb0dfce4dc839b978f3d1e75c449c74b2f800d9a))

#### `ensemble_file_manager` - `v1.2.48`

 - **DOCS**: document file manager module. ([6bd21d86](https://github.com/ensembleUI/ensemble/commit/6bd21d860c4d0d5c98371cefb2ce9a51d27fca3f))

#### `ensemble_chat` - `v1.2.48`

 - **REFACTOR**: update color handling in various widget files to use withValues for opacity adjustments. ([47affb3a](https://github.com/ensembleUI/ensemble/commit/47affb3a3b8e84c092c9d912b85ed8987b828e19))
 - **DOCS**: update package and module READMEs. ([74306617](https://github.com/ensembleUI/ensemble/commit/74306617e40588dc149587bddd7a9c7ca87fc5bf))

#### `ensemble_auth` - `v1.2.48`

 - Bump "ensemble_auth" to `1.2.48`.

#### `ensemble_bluetooth` - `v1.2.48`

 - **FIX**(security): JSON-encode BLE data passed into global script handler. ([0bebe7ba](https://github.com/ensembleUI/ensemble/commit/0bebe7baafb1e66ff97a5652221c401695d32ff4))
 - **DOCS**: update package and module READMEs. ([74306617](https://github.com/ensembleUI/ensemble/commit/74306617e40588dc149587bddd7a9c7ca87fc5bf))

#### `ensemble_wifi` - `v1.2.48`

 - **REFACTOR**(wifi): simplify WiFi operations and update permissions. ([628d9b1a](https://github.com/ensembleUI/ensemble/commit/628d9b1a52efd6312f04ab49a1f298c8dcaf4e9f))
 - **FEAT**(wifi): add WiFi connection capabilities. ([b4194289](https://github.com/ensembleUI/ensemble/commit/b41942890e2c1ea15a804eadf183b9b81d779948))
 - **DOCS**(ensemble_wifi): update README and enable script for Android permissions. ([bd1a791f](https://github.com/ensembleUI/ensemble/commit/bd1a791fea3be6be224ca7b7d5e5fe7dfce4aaff))

#### `ensemble_face_camera` - `v1.2.48`

 - **FEAT**(face_camera): separate face detection from ensemble_camera into separate module. ([9857c3cc](https://github.com/ensembleUI/ensemble/commit/9857c3cc3048f2c8879feeb07d77b084181010cd))
 - **DOCS**: update package and module READMEs. ([2f7e2dec](https://github.com/ensembleUI/ensemble/commit/2f7e2deccf3110badc169d78c22afb64870897f6))

#### `ensemble_connect` - `v1.2.48`

 - **DOCS**: update package and module READMEs. ([74306617](https://github.com/ensembleUI/ensemble/commit/74306617e40588dc149587bddd7a9c7ca87fc5bf))

#### `ensemble_contacts` - `v1.2.48`

 - **DOCS**: update package and module READMEs. ([74306617](https://github.com/ensembleUI/ensemble/commit/74306617e40588dc149587bddd7a9c7ca87fc5bf))

#### `ensemble_location` - `v1.2.48`

 - **FEAT**(maps): add draggable marker functionality. ([6da646ea](https://github.com/ensembleUI/ensemble/commit/6da646ea344a54a9434c0bcb20b3ba70e38de84b))
 - **FEAT**(maps): add fixed marker functionality to EnsembleMapWidget. ([cd7d0301](https://github.com/ensembleUI/ensemble/commit/cd7d0301221343fce148b515a017dfa35139b5eb))
 - **DOCS**: update package and module READMEs. ([74306617](https://github.com/ensembleUI/ensemble/commit/74306617e40588dc149587bddd7a9c7ca87fc5bf))

#### `ensemble_camera` - `v1.2.48`

 - **REFACTOR**: update color handling in various widget files to use withValues for opacity adjustments. ([47affb3a](https://github.com/ensembleUI/ensemble/commit/47affb3a3b8e84c092c9d912b85ed8987b828e19))
 - **FIX**: face detection camera build issues. ([cafd193e](https://github.com/ensembleUI/ensemble/commit/cafd193e78760ccb38efc42e7ee10cbd436a4bfb))
 - **FIX**: dispose existing camera controller before initializing a new one. ([762ddd4a](https://github.com/ensembleUI/ensemble/commit/762ddd4a84009eeb92be61d66b3e93d1da70e53e))
 - **FIX**: repaint issue. ([8cc4e00d](https://github.com/ensembleUI/ensemble/commit/8cc4e00d781ced5bb538e7053304388f02e4af85))
 - **FIX**: camera mobile browser. ([8e676c90](https://github.com/ensembleUI/ensemble/commit/8e676c90d1cbae022acb0bf86c364aa258e9bc74))
 - **FIX**: unreliable showpreview. ([2365d35e](https://github.com/ensembleUI/ensemble/commit/2365d35e5b44743d1924ce5c6e7875676858296b))
 - **FIX**: camera model dismiss. ([4827df14](https://github.com/ensembleUI/ensemble/commit/4827df1439f901dc8c852fdebf26ba4319a66ab3))
 - **FEAT**(face_camera): separate face detection from ensemble_camera into separate module. ([9857c3cc](https://github.com/ensembleUI/ensemble/commit/9857c3cc3048f2c8879feeb07d77b084181010cd))
 - **FEAT**: implement web face detection functionality. ([994eba49](https://github.com/ensembleUI/ensemble/commit/994eba49cd648349a5a1b1319829fc244b168627))
 - **DOCS**: update README to reflect QR code scanning module relocation. ([3a6eeb80](https://github.com/ensembleUI/ensemble/commit/3a6eeb80bbddb9561c0c64de455c2b4a981feb08))
 - **DOCS**: update package and module READMEs. ([2f7e2dec](https://github.com/ensembleUI/ensemble/commit/2f7e2deccf3110badc169d78c22afb64870897f6))
 - **DOCS**: update package and module READMEs. ([35b52c94](https://github.com/ensembleUI/ensemble/commit/35b52c94c314cb597a6fbfe32d972f428301856a))
 - **DOCS**: update package and module READMEs. ([74306617](https://github.com/ensembleUI/ensemble/commit/74306617e40588dc149587bddd7a9c7ca87fc5bf))

#### `ensemble_deeplink` - `v1.2.48`

 - **DOCS**: update package and module READMEs. ([74306617](https://github.com/ensembleUI/ensemble/commit/74306617e40588dc149587bddd7a9c7ca87fc5bf))

#### `ensemble_remote_config` - `v1.2.48`

 - **FEAT**(remote_config): enhance environment variable support for Remote Config. ([4e1f5dfe](https://github.com/ensembleUI/ensemble/commit/4e1f5dfe0cad4c19fe65667cc1139b022079ed67))
 - **FEAT**(remote_config): add Firebase Remote Config integration. ([906f0133](https://github.com/ensembleUI/ensemble/commit/906f013322dcda45a1740db24b5e21f63ea372e5))

#### `ensemble_firebase_analytics` - `v1.2.48`

 - **FIX**: revert the name to logEvent. ([e2b4abe3](https://github.com/ensembleUI/ensemble/commit/e2b4abe3744c313dbcaeb69861518348a39dd600))
 - **FEAT**: added firebase analytics rest of unsupported functions. ([04f34898](https://github.com/ensembleUI/ensemble/commit/04f34898dd4a033a130084c0656b769de99e20f1))
 - **FEAT**: implement intelligent error handling in FirebaseAnalyticsProvider. ([a8cabc2f](https://github.com/ensembleUI/ensemble/commit/a8cabc2fb2c63630045f07d0d5cb4a533c14ef3a))
 - **DOCS**: update package and module READMEs. ([35b52c94](https://github.com/ensembleUI/ensemble/commit/35b52c94c314cb597a6fbfe32d972f428301856a))

#### `ensemble_qr_scanner` - `v1.2.48`

 - **REFACTOR**(qr_scanner): improve scan window handling and layout for QR code scanner. ([a54f86b0](https://github.com/ensembleUI/ensemble/commit/a54f86b03c2d8255fad5dfb50c35d452be1a4e64))
 - **FIX**(qr_scanner): upgrade mobile_scanner dependency in qr_scanner. ([ec22c726](https://github.com/ensembleUI/ensemble/commit/ec22c726dc6b1ec5a9c687d7dfeef9aa8f7c882c))
 - **DOCS**: update package and module READMEs. ([2f7e2dec](https://github.com/ensembleUI/ensemble/commit/2f7e2deccf3110badc169d78c22afb64870897f6))

#### `ensemble_adobe_analytics` - `v1.2.48`

 - **REFACTOR**(adobe_analytics): streamline initialization and remove redundant checks. ([5714a3fc](https://github.com/ensembleUI/ensemble/commit/5714a3fc1820bb7522f3f08183d46dc727c300df))
 - **REFACTOR**: simplify event creation in AdobeAnalyticsImpl by using concise syntax. ([6a35cafb](https://github.com/ensembleUI/ensemble/commit/6a35cafb770e709eb3c3d66c289f7f547fb867ed))
 - **REFACTOR**: streamline Adobe Analytics event tracking and remove unused methods. ([d22e3aa8](https://github.com/ensembleUI/ensemble/commit/d22e3aa818a96b8b836ca88fde991b687eb2248c))
 - **FIX**: update Assurance session handling in AdobeAnalyticsImpl. ([e65d1793](https://github.com/ensembleUI/ensemble/commit/e65d1793a313ca97bc3a714008e068dd22ab46b1))
 - **FEAT**: add module configuration for Adobe Analytics. ([056c09d1](https://github.com/ensembleUI/ensemble/commit/056c09d1cf3bb504ab63554ef10ce8285180ed68))
 - **FEAT**: enhance README and core functionalities for Adobe Analytics module. ([0fa3b02f](https://github.com/ensembleUI/ensemble/commit/0fa3b02ff0e1d84b0feec9159d03bac78822113e))
 - **FEAT**: enforce initialization checks in Adobe Analytics methods. ([575d3eca](https://github.com/ensembleUI/ensemble/commit/575d3eca7c4d14578425ef961d92c670e6d2832f))
 - **FEAT**: add LICENSE and enhance README for Adobe Analytics module. ([10ceb7e2](https://github.com/ensembleUI/ensemble/commit/10ceb7e283496513067b76361f7f5dd3d1a4912e))
 - **FEAT**: enhance identity management in Adobe Analytics module. ([e8e4fed5](https://github.com/ensembleUI/ensemble/commit/e8e4fed59cbfb164c08148ed8c42a15e5a2d5cf0))
 - **FEAT**: integrate Assurance functionality into Adobe Analytics module. ([7e16c4e9](https://github.com/ensembleUI/ensemble/commit/7e16c4e9e7b7795e3b9517f264096601c32c1f69))
 - **FEAT**: integrate user profile management into Adobe Analytics module. ([e30660ee](https://github.com/ensembleUI/ensemble/commit/e30660ee8f201db10ad1a30e5c3e94c7a08e585b))
 - **FEAT**: add consent management to Adobe Analytics module. ([9a8a750f](https://github.com/ensembleUI/ensemble/commit/9a8a750f94699a20ada3d1606184df57dbee3720))
 - **FEAT**: enhance Adobe Analytics module with core, edge, and identity functionalities. ([a49e1224](https://github.com/ensembleUI/ensemble/commit/a49e1224f322b4780467d6e9b794e3896a0958fa))
 - **FEAT**: update Adobe Analytics methods to return dynamic results. ([3a9caf08](https://github.com/ensembleUI/ensemble/commit/3a9caf08fa37c03484ff3c04be4bf18bb6bd4d68))
 - **FEAT**: add setupAssurance method to Adobe Analytics module for session management. ([9d01e220](https://github.com/ensembleUI/ensemble/commit/9d01e2201f97baf1320ace14271ee70ceae3255e))
 - **FEAT**: enhance Adobe Analytics event tracking with timeout handling and parameter type adjustments. ([48d4880c](https://github.com/ensembleUI/ensemble/commit/48d4880c3138e463665b704681eec3d5f57188b7))
 - **FEAT**: add Adobe Analytics module for Ensemble integration. ([77fadddb](https://github.com/ensembleUI/ensemble/commit/77fadddb913ed20834f977db0fe78ee79c93005b))
 - **DOCS**: update package and module READMEs. ([35b52c94](https://github.com/ensembleUI/ensemble/commit/35b52c94c314cb597a6fbfe32d972f428301856a))

#### `ensemble_moengage` - `v1.2.48`

 - **DOCS**: update package and module READMEs. ([74306617](https://github.com/ensembleUI/ensemble/commit/74306617e40588dc149587bddd7a9c7ca87fc5bf))

#### `ensemble_bracket` - `v1.2.48`

 - **DOCS**: update package and module READMEs. ([74306617](https://github.com/ensembleUI/ensemble/commit/74306617e40588dc149587bddd7a9c7ca87fc5bf))


## 2026-06-27

### Changes

---

Packages with breaking changes:

 - There are no breaking changes in this release.

Packages with other changes:

 - [`ensemble_auth` - `v1.2.47`](#ensemble_auth---v1247)

---

#### `ensemble_auth` - `v1.2.47`

 - **REVERT**: downgrade Google Sign-In and Apple Sign-In dependencies to support Flutter 3.27.2. ([a9e183e6](https://github.com/ensembleUI/ensemble/commit/a9e183e62df683760de2e24a31e8bb4c1b6d2e1c))
 - **REFACTOR**: update color handling in various widget files to use withValues for opacity adjustments. ([47affb3a](https://github.com/ensembleUI/ensemble/commit/47affb3a3b8e84c092c9d912b85ed8987b828e19))
 - **REFACTOR**: remove logging statements from SignInWithVerificationCode class. ([84d402c7](https://github.com/ensembleUI/ensemble/commit/84d402c72a1ccd7408a74b2b91607eb51c312d61))
 - **REFACTOR**: rename otp verification methods. ([7e3408e0](https://github.com/ensembleUI/ensemble/commit/7e3408e01a1006700be01e1f4403395eebd13f32))
 - **FEAT**: update validateVerificationCode to return user and idToken, enhance onSuccess callback. ([33abb106](https://github.com/ensembleUI/ensemble/commit/33abb10689de2fcb5328194a44097a6757e0298d))
 - **FEAT**: add onVerificationFailure callback to handle verification errors more effectively. ([08bc0ac6](https://github.com/ensembleUI/ensemble/commit/08bc0ac676139b543e24694f290df58dd57d4f13))
 - **FEAT**: add method parameter to verification code actions for improved method handling. ([976adb71](https://github.com/ensembleUI/ensemble/commit/976adb7154ac3a8007828a6bf74e8d9c6c7d5a3c))
 - **FEAT**: add provider parameter to verification code actions for enhanced flexibility. ([440e1f32](https://github.com/ensembleUI/ensemble/commit/440e1f323706ac47243950cdceef441cc00b8694))
 - **FEAT**: add unit tests for phone sign-in functionality with mock FirebaseAuth. ([09770e6b](https://github.com/ensembleUI/ensemble/commit/09770e6ba012de025547b54803e443a02460659a))
 - **FEAT**: implement phone verification actions with firebase phone auth. ([5927c37c](https://github.com/ensembleUI/ensemble/commit/5927c37c9b636f7acf7c480d26db9c8d0217c90e))
 - **DOCS**: update package and module READMEs. ([74306617](https://github.com/ensembleUI/ensemble/commit/74306617e40588dc149587bddd7a9c7ca87fc5bf))


## 2026-06-27

### Changes

---

Packages with breaking changes:

 - There are no breaking changes in this release.

Packages with other changes:

 - [`ensemble` - `v1.2.47`](#ensemble---v1247)
 - [`ensemble_network_info` - `v0.0.1+1`](#ensemble_network_info---v0011)
 - [`ensemble_stripe` - `v1.0.1`](#ensemble_stripe---v101)
 - [`ensemble_file_manager` - `v0.0.1+1`](#ensemble_file_manager---v0011)
 - [`ensemble_chat` - `v0.0.1+1`](#ensemble_chat---v0011)
 - [`ensemble_auth` - `v1.2.47`](#ensemble_auth---v1247)
 - [`ensemble_bluetooth` - `v0.0.1+1`](#ensemble_bluetooth---v0011)
 - [`ensemble_wifi` - `v0.0.1+1`](#ensemble_wifi---v0011)
 - [`ensemble_face_camera` - `v0.0.1+1`](#ensemble_face_camera---v0011)
 - [`ensemble_connect` - `v0.0.1+1`](#ensemble_connect---v0011)
 - [`ensemble_contacts` - `v0.0.1+1`](#ensemble_contacts---v0011)
 - [`ensemble_location` - `v0.0.1+1`](#ensemble_location---v0011)
 - [`ensemble_camera` - `v0.0.1+1`](#ensemble_camera---v0011)
 - [`ensemble_deeplink` - `v0.0.1+1`](#ensemble_deeplink---v0011)

Packages with dependency updates only:

> Packages listed below depend on other packages in this workspace that have had changes. Their versions have been incremented to bump the minimum dependency versions of the packages they depend upon in this project.

 - `ensemble_network_info` - `v0.0.1+1`
 - `ensemble_stripe` - `v1.0.1`
 - `ensemble_file_manager` - `v0.0.1+1`
 - `ensemble_chat` - `v0.0.1+1`
 - `ensemble_auth` - `v1.2.47`
 - `ensemble_bluetooth` - `v0.0.1+1`
 - `ensemble_wifi` - `v0.0.1+1`
 - `ensemble_face_camera` - `v0.0.1+1`
 - `ensemble_connect` - `v0.0.1+1`
 - `ensemble_contacts` - `v0.0.1+1`
 - `ensemble_location` - `v0.0.1+1`
 - `ensemble_camera` - `v0.0.1+1`
 - `ensemble_deeplink` - `v0.0.1+1`

---

#### `ensemble` - `v1.2.47`

 - **REFACTOR**: update dependencies and improve import statements. ([712e0bb8](https://github.com/ensembleUI/ensemble/commit/712e0bb8e2c42b0cef55b2dd93d5df76ef029ad0))
 - **REFACTOR**: remove font_awesome_flutter dependency and update icon usage. ([a5d66023](https://github.com/ensembleUI/ensemble/commit/a5d66023cff5da18f5390682cfe2ee1e536572b6))
 - **FEAT**: update .gitignore and enhance ensemble module structure. ([5ec1b8eb](https://github.com/ensembleUI/ensemble/commit/5ec1b8eb926b00d2d0de4ea7f922f5f6e7e5ed9e))
 - **FEAT**: enhance LocalAssetsService with environment variable merging and asset loading. ([359793a3](https://github.com/ensembleUI/ensemble/commit/359793a3b6e801e8f97b985da1f1663213e5580b))
 - **FEAT**(cdn): improve asset cache management and cleanup. ([24f09d4c](https://github.com/ensembleUI/ensemble/commit/24f09d4cdefd1746c1700538b103769e20dc0ad4))
 - **FEAT**(cdn): enhance asset key management and prefetching. ([280d35c6](https://github.com/ensembleUI/ensemble/commit/280d35c6c09c8d191892f10d13d0c79de9c99ad2))
 - **FEAT**(cdn): enhance asset cache initialization and cleanup. ([9737308c](https://github.com/ensembleUI/ensemble/commit/9737308cd5442f4b1f489e067048ac50b8a991aa))
 - **FEAT**(cdn): implement CDN asset caching mechanism. ([7cc9f878](https://github.com/ensembleUI/ensemble/commit/7cc9f878591c71d6eb26ec2571e069e427d50e76))
 - **DOCS**: update README.md for Ensemble runtime. ([d6581847](https://github.com/ensembleUI/ensemble/commit/d6581847c621994ba6941023bcb3dc86b0706089))
 - **DOCS**: add comments to clarify asset management methods in LocalAssetsService. ([52ab49bd](https://github.com/ensembleUI/ensemble/commit/52ab49bd0a4a973fc9094393c8872d7e76db9f1a))


## 2026-06-27

### Changes

---

Packages with breaking changes:

 - There are no breaking changes in this release.

Packages with other changes:

 - [`ensemble_auth` - `v1.2.46`](#ensemble_auth---v1246)

---

#### `ensemble_auth` - `v1.2.46`

 - **REVERT**: downgrade Google Sign-In and Apple Sign-In dependencies to support Flutter 3.27.2. ([a9e183e6](https://github.com/ensembleUI/ensemble/commit/a9e183e62df683760de2e24a31e8bb4c1b6d2e1c))
 - **REFACTOR**: update color handling in various widget files to use withValues for opacity adjustments. ([47affb3a](https://github.com/ensembleUI/ensemble/commit/47affb3a3b8e84c092c9d912b85ed8987b828e19))
 - **REFACTOR**: remove logging statements from SignInWithVerificationCode class. ([84d402c7](https://github.com/ensembleUI/ensemble/commit/84d402c72a1ccd7408a74b2b91607eb51c312d61))
 - **REFACTOR**: rename otp verification methods. ([7e3408e0](https://github.com/ensembleUI/ensemble/commit/7e3408e01a1006700be01e1f4403395eebd13f32))
 - **FEAT**: update validateVerificationCode to return user and idToken, enhance onSuccess callback. ([33abb106](https://github.com/ensembleUI/ensemble/commit/33abb10689de2fcb5328194a44097a6757e0298d))
 - **FEAT**: add onVerificationFailure callback to handle verification errors more effectively. ([08bc0ac6](https://github.com/ensembleUI/ensemble/commit/08bc0ac676139b543e24694f290df58dd57d4f13))
 - **FEAT**: add method parameter to verification code actions for improved method handling. ([976adb71](https://github.com/ensembleUI/ensemble/commit/976adb7154ac3a8007828a6bf74e8d9c6c7d5a3c))
 - **FEAT**: add provider parameter to verification code actions for enhanced flexibility. ([440e1f32](https://github.com/ensembleUI/ensemble/commit/440e1f323706ac47243950cdceef441cc00b8694))
 - **FEAT**: add unit tests for phone sign-in functionality with mock FirebaseAuth. ([09770e6b](https://github.com/ensembleUI/ensemble/commit/09770e6ba012de025547b54803e443a02460659a))
 - **FEAT**: implement phone verification actions with firebase phone auth. ([5927c37c](https://github.com/ensembleUI/ensemble/commit/5927c37c9b636f7acf7c480d26db9c8d0217c90e))
 - **DOCS**: update package and module READMEs. ([74306617](https://github.com/ensembleUI/ensemble/commit/74306617e40588dc149587bddd7a9c7ca87fc5bf))


## 2026-06-18

### Changes

---

Packages with breaking changes:

 - There are no breaking changes in this release.

Packages with other changes:

 - [`ensemble` - `v1.2.46`](#ensemble---v1246)
 - [`ensemble_network_info` - `v0.0.1+1`](#ensemble_network_info---v0011)
 - [`ensemble_stripe` - `v1.0.1`](#ensemble_stripe---v101)
 - [`ensemble_file_manager` - `v0.0.1+1`](#ensemble_file_manager---v0011)
 - [`ensemble_chat` - `v0.0.1+1`](#ensemble_chat---v0011)
 - [`ensemble_auth` - `v1.0.1`](#ensemble_auth---v101)
 - [`ensemble_bluetooth` - `v0.0.1+1`](#ensemble_bluetooth---v0011)
 - [`ensemble_wifi` - `v0.0.1+1`](#ensemble_wifi---v0011)
 - [`ensemble_face_camera` - `v0.0.1+1`](#ensemble_face_camera---v0011)
 - [`ensemble_connect` - `v0.0.1+1`](#ensemble_connect---v0011)
 - [`ensemble_contacts` - `v0.0.1+1`](#ensemble_contacts---v0011)
 - [`ensemble_location` - `v0.0.1+1`](#ensemble_location---v0011)
 - [`ensemble_camera` - `v0.0.1+1`](#ensemble_camera---v0011)
 - [`ensemble_deeplink` - `v0.0.1+1`](#ensemble_deeplink---v0011)

Packages with dependency updates only:

> Packages listed below depend on other packages in this workspace that have had changes. Their versions have been incremented to bump the minimum dependency versions of the packages they depend upon in this project.

 - `ensemble_network_info` - `v0.0.1+1`
 - `ensemble_stripe` - `v1.0.1`
 - `ensemble_file_manager` - `v0.0.1+1`
 - `ensemble_chat` - `v0.0.1+1`
 - `ensemble_auth` - `v1.0.1`
 - `ensemble_bluetooth` - `v0.0.1+1`
 - `ensemble_wifi` - `v0.0.1+1`
 - `ensemble_face_camera` - `v0.0.1+1`
 - `ensemble_connect` - `v0.0.1+1`
 - `ensemble_contacts` - `v0.0.1+1`
 - `ensemble_location` - `v0.0.1+1`
 - `ensemble_camera` - `v0.0.1+1`
 - `ensemble_deeplink` - `v0.0.1+1`

---

#### `ensemble` - `v1.2.46`

 - **FEAT**(webview): add HTML content and JavaScript injection support. ([b54a3297](https://github.com/ensembleUI/ensemble/commit/b54a3297de9ca1b276542cf76887cf47eecefef7))


## 2026-06-18

### Changes

---

Packages with breaking changes:

 - There are no breaking changes in this release.

Packages with other changes:

 - [`ensemble` - `v1.2.45`](#ensemble---v1245)
 - [`ensemble_network_info` - `v0.0.1+1`](#ensemble_network_info---v0011)
 - [`ensemble_stripe` - `v1.0.1`](#ensemble_stripe---v101)
 - [`ensemble_file_manager` - `v0.0.1+1`](#ensemble_file_manager---v0011)
 - [`ensemble_chat` - `v0.0.1+1`](#ensemble_chat---v0011)
 - [`ensemble_auth` - `v1.0.1`](#ensemble_auth---v101)
 - [`ensemble_bluetooth` - `v0.0.1+1`](#ensemble_bluetooth---v0011)
 - [`ensemble_wifi` - `v0.0.1+1`](#ensemble_wifi---v0011)
 - [`ensemble_face_camera` - `v0.0.1+1`](#ensemble_face_camera---v0011)
 - [`ensemble_connect` - `v0.0.1+1`](#ensemble_connect---v0011)
 - [`ensemble_contacts` - `v0.0.1+1`](#ensemble_contacts---v0011)
 - [`ensemble_location` - `v0.0.1+1`](#ensemble_location---v0011)
 - [`ensemble_camera` - `v0.0.1+1`](#ensemble_camera---v0011)
 - [`ensemble_deeplink` - `v0.0.1+1`](#ensemble_deeplink---v0011)

Packages with dependency updates only:

> Packages listed below depend on other packages in this workspace that have had changes. Their versions have been incremented to bump the minimum dependency versions of the packages they depend upon in this project.

 - `ensemble_network_info` - `v0.0.1+1`
 - `ensemble_stripe` - `v1.0.1`
 - `ensemble_file_manager` - `v0.0.1+1`
 - `ensemble_chat` - `v0.0.1+1`
 - `ensemble_auth` - `v1.0.1`
 - `ensemble_bluetooth` - `v0.0.1+1`
 - `ensemble_wifi` - `v0.0.1+1`
 - `ensemble_face_camera` - `v0.0.1+1`
 - `ensemble_connect` - `v0.0.1+1`
 - `ensemble_contacts` - `v0.0.1+1`
 - `ensemble_location` - `v0.0.1+1`
 - `ensemble_camera` - `v0.0.1+1`
 - `ensemble_deeplink` - `v0.0.1+1`

---

#### `ensemble` - `v1.2.45`

 - **REFACTOR**(wifi): simplify WiFi operations and update permissions. ([628d9b1a](https://github.com/ensembleUI/ensemble/commit/628d9b1a52efd6312f04ab49a1f298c8dcaf4e9f))
 - **REFACTOR**(api): enhance provider resolution and improve SSE cancellation handling. ([cc167aba](https://github.com/ensembleUI/ensemble/commit/cc167abac6cbe01191c50c2c118ff2464c6d8233))
 - **FIX**(action): restore page apiMap after executeAction completes. ([d1792947](https://github.com/ensembleUI/ensemble/commit/d179294746c602ea42588191365e6ed366d616d3))
 - **FIX**(sse): honor disconnect/dispose and cap error-path reconnects. ([01e667e3](https://github.com/ensembleUI/ensemble/commit/01e667e3ecc44c0e5470b97099742880e9c58de0))
 - **FIX**(security): encode Address widget Places proxy query parameters. ([1718c914](https://github.com/ensembleUI/ensemble/commit/1718c91414c9f961681ff9e6c8bcd8c49832b978))
 - **FIX**(cdn): serialize refresh and snapshot persisted cache metadata. ([4031a3a4](https://github.com/ensembleUI/ensemble/commit/4031a3a42b949d6f35b1b68dcf045b2b110b663a))
 - **FIX**(sse): scope dispose to per-screen provider instance. ([49c0d730](https://github.com/ensembleUI/ensemble/commit/49c0d73006bf82b9f65b3a2911971a3c8ce5ed30))
 - **FEAT**(wifi): add WiFi connection capabilities. ([b4194289](https://github.com/ensembleUI/ensemble/commit/b41942890e2c1ea15a804eadf183b9b81d779948))
 - **FEAT**(cdn): enhance CDN request handling with dynamic headers and versioning. ([f6635c76](https://github.com/ensembleUI/ensemble/commit/f6635c76cced1c921a61ac9e198d4e6bbf4202ea))
 - **FEAT**(ensemble): enhance reusable Actions handling. ([00973129](https://github.com/ensembleUI/ensemble/commit/009731290782caa46ac2bef5e4ec5658714850b2))


## 2026-06-03

### Changes

---

Packages with breaking changes:

 - There are no breaking changes in this release.

Packages with other changes:

 - [`ensemble` - `v1.2.44`](#ensemble---v1244)
 - [`ensemble_bluetooth` - `v0.0.1+1`](#ensemble_bluetooth---v0011)
 - [`ensemble_location` - `v0.0.1+1`](#ensemble_location---v0011)
 - [`ensemble_camera` - `v0.0.1+1`](#ensemble_camera---v0011)
 - [`ensemble_connect` - `v0.0.1+1`](#ensemble_connect---v0011)
 - [`ensemble_face_camera` - `v0.0.1+1`](#ensemble_face_camera---v0011)
 - [`ensemble_chat` - `v0.0.1+1`](#ensemble_chat---v0011)
 - [`ensemble_stripe` - `v1.0.1`](#ensemble_stripe---v101)
 - [`ensemble_deeplink` - `v0.0.1+1`](#ensemble_deeplink---v0011)
 - [`ensemble_contacts` - `v0.0.1+1`](#ensemble_contacts---v0011)
 - [`ensemble_network_info` - `v0.0.1+1`](#ensemble_network_info---v0011)
 - [`ensemble_auth` - `v1.0.1`](#ensemble_auth---v101)
 - [`ensemble_file_manager` - `v0.0.1+1`](#ensemble_file_manager---v0011)

Packages with dependency updates only:

> Packages listed below depend on other packages in this workspace that have had changes. Their versions have been incremented to bump the minimum dependency versions of the packages they depend upon in this project.

 - `ensemble_bluetooth` - `v0.0.1+1`
 - `ensemble_location` - `v0.0.1+1`
 - `ensemble_camera` - `v0.0.1+1`
 - `ensemble_connect` - `v0.0.1+1`
 - `ensemble_face_camera` - `v0.0.1+1`
 - `ensemble_chat` - `v0.0.1+1`
 - `ensemble_stripe` - `v1.0.1`
 - `ensemble_deeplink` - `v0.0.1+1`
 - `ensemble_contacts` - `v0.0.1+1`
 - `ensemble_network_info` - `v0.0.1+1`
 - `ensemble_auth` - `v1.0.1`
 - `ensemble_file_manager` - `v0.0.1+1`

---

#### `ensemble` - `v1.2.44`

 - **FIX**(upload): scope cancelAll to upload Workmanager tags only. ([4d763ac4](https://github.com/ensembleUI/ensemble/commit/4d763ac4c883363a96a6a5b8b3c264bf8fb3f0b3))
 - **FIX**(upload): schedule every background batch with unique Workmanager names. ([33829f9b](https://github.com/ensembleUI/ensemble/commit/33829f9b49da513c587a2e603609cf8d1af49723))
 - **FIX**(navigation): clamp navigateViewGroup index before PageController.jumpToPage. ([0ce6723a](https://github.com/ensembleUI/ensemble/commit/0ce6723a14095823fb5d2f1ba3938c45f76c289d))
 - **FIX**(upload): complete cancelAll when some tasks are already completed. ([93cfc387](https://github.com/ensembleUI/ensemble/commit/93cfc387e700a5a1cb1c327b85f68a8ac56011d2))
 - **FIX**(storage): defer binding dispatches until public storage clear completes. ([8c2a52de](https://github.com/ensembleUI/ensemble/commit/8c2a52de1e84c078ff01905c3bce07428f5dc5ba))
 - **FIX**(listview): sync ListViewCore scroll controller when parent swaps it. ([c792a8a6](https://github.com/ensembleUI/ensemble/commit/c792a8a673196a1ae2eedf92ef488be438644602))
 - **FIX**(page): cancel header timers and dedupe storage event listeners. ([2c45e427](https://github.com/ensembleUI/ensemble/commit/2c45e4273678ff91007d486137e264dedc9c2251))
 - **FIX**(navigation): clamp ViewGroup tab index when payloads shrink. ([2b62b4a2](https://github.com/ensembleUI/ensemble/commit/2b62b4a2072862c27e9292ca0d38cefa1d1d9fad))
 - **DOCS**(ensemble): document storage.clear and multipart upload paths. ([d88fb624](https://github.com/ensembleUI/ensemble/commit/d88fb624b68136d3f006eac5ea7c6bc78752e1e2))


## 2026-05-18

### Changes

---

Packages with breaking changes:

 - There are no breaking changes in this release.

Packages with other changes:

 - [`ensemble` - `v1.2.43`](#ensemble---v1243)
 - [`ensemble_face_camera` - `v0.0.1+1`](#ensemble_face_camera---v0011)
 - [`ensemble_deeplink` - `v0.0.1+1`](#ensemble_deeplink---v0011)
 - [`ensemble_location` - `v0.0.1+1`](#ensemble_location---v0011)
 - [`ensemble_connect` - `v0.0.1+1`](#ensemble_connect---v0011)
 - [`ensemble_auth` - `v1.0.1`](#ensemble_auth---v101)
 - [`ensemble_bluetooth` - `v0.0.1+1`](#ensemble_bluetooth---v0011)
 - [`ensemble_camera` - `v0.0.1+1`](#ensemble_camera---v0011)
 - [`ensemble_network_info` - `v0.0.1+1`](#ensemble_network_info---v0011)
 - [`ensemble_contacts` - `v0.0.1+1`](#ensemble_contacts---v0011)
 - [`ensemble_stripe` - `v1.0.1`](#ensemble_stripe---v101)
 - [`ensemble_chat` - `v0.0.1+1`](#ensemble_chat---v0011)
 - [`ensemble_file_manager` - `v0.0.1+1`](#ensemble_file_manager---v0011)

Packages with dependency updates only:

> Packages listed below depend on other packages in this workspace that have had changes. Their versions have been incremented to bump the minimum dependency versions of the packages they depend upon in this project.

 - `ensemble_face_camera` - `v0.0.1+1`
 - `ensemble_deeplink` - `v0.0.1+1`
 - `ensemble_location` - `v0.0.1+1`
 - `ensemble_connect` - `v0.0.1+1`
 - `ensemble_auth` - `v1.0.1`
 - `ensemble_bluetooth` - `v0.0.1+1`
 - `ensemble_camera` - `v0.0.1+1`
 - `ensemble_network_info` - `v0.0.1+1`
 - `ensemble_contacts` - `v0.0.1+1`
 - `ensemble_stripe` - `v1.0.1`
 - `ensemble_chat` - `v0.0.1+1`
 - `ensemble_file_manager` - `v0.0.1+1`

---

#### `ensemble` - `v1.2.43`

 - **FIX**(security): block path traversal in local bundled screen resolution. ([b317c925](https://github.com/ensembleUI/ensemble/commit/b317c9256d96cd01f3183866d3f5e38bfe9b6ff7))
 - **FIX**(layout): restore scroll controller when leaving footer scope. ([9f20ea43](https://github.com/ensembleUI/ensemble/commit/9f20ea43ddb389d6a718122dc01240fc5d3d3932))
 - **FIX**(listview): dispose owned scroll controller. ([e5d1c101](https://github.com/ensembleUI/ensemble/commit/e5d1c101080f49ac0596f09d93c1d2df4e4dff22))
 - **FIX**(security): reject unsafe screen selectors in remote definition fetches. ([db7de5b2](https://github.com/ensembleUI/ensemble/commit/db7de5b28f45c0dd2438ff7d0e1bea61bba1da6d))
 - **FIX**(security): sanitize saveFile names before writing to storage. ([a3db4674](https://github.com/ensembleUI/ensemble/commit/a3db467427bd473e3b1a02c113369bcdaa75b6a4))
 - **FIX**(security): stop WebView from bypassing TLS and unsafe-browsing defaults. ([a51ba979](https://github.com/ensembleUI/ensemble/commit/a51ba979ddb12fa3cb48af0f436e5a1cb1057fc7))
 - **DOCS**(ensemble): document runtime security and device metric bindings. ([b7087842](https://github.com/ensembleUI/ensemble/commit/b7087842440ae498e11e1f088ddbfcc3f8d7dc5b))


## 2026-05-15

### Changes

---

Packages with breaking changes:

 - There are no breaking changes in this release.

Packages with other changes:

 - [`ensemble` - `v1.2.42`](#ensemble---v1242)
 - [`ensemble_file_manager` - `v0.0.1+1`](#ensemble_file_manager---v0011)
 - [`ensemble_location` - `v0.0.1+1`](#ensemble_location---v0011)
 - [`ensemble_deeplink` - `v0.0.1+1`](#ensemble_deeplink---v0011)
 - [`ensemble_camera` - `v0.0.1+1`](#ensemble_camera---v0011)
 - [`ensemble_stripe` - `v1.0.1`](#ensemble_stripe---v101)
 - [`ensemble_face_camera` - `v0.0.1+1`](#ensemble_face_camera---v0011)
 - [`ensemble_contacts` - `v0.0.1+1`](#ensemble_contacts---v0011)
 - [`ensemble_connect` - `v0.0.1+1`](#ensemble_connect---v0011)
 - [`ensemble_auth` - `v1.0.1`](#ensemble_auth---v101)
 - [`ensemble_network_info` - `v0.0.1+1`](#ensemble_network_info---v0011)
 - [`ensemble_bluetooth` - `v0.0.1+1`](#ensemble_bluetooth---v0011)
 - [`ensemble_chat` - `v0.0.1+1`](#ensemble_chat---v0011)

Packages with dependency updates only:

> Packages listed below depend on other packages in this workspace that have had changes. Their versions have been incremented to bump the minimum dependency versions of the packages they depend upon in this project.

 - `ensemble_file_manager` - `v0.0.1+1`
 - `ensemble_location` - `v0.0.1+1`
 - `ensemble_deeplink` - `v0.0.1+1`
 - `ensemble_camera` - `v0.0.1+1`
 - `ensemble_stripe` - `v1.0.1`
 - `ensemble_face_camera` - `v0.0.1+1`
 - `ensemble_contacts` - `v0.0.1+1`
 - `ensemble_connect` - `v0.0.1+1`
 - `ensemble_auth` - `v1.0.1`
 - `ensemble_network_info` - `v0.0.1+1`
 - `ensemble_bluetooth` - `v0.0.1+1`
 - `ensemble_chat` - `v0.0.1+1`

---

#### `ensemble` - `v1.2.42`

 - **FIX**(device): update screenOrientation to use enum name for clarity. ([41b9dee0](https://github.com/ensembleUI/ensemble/commit/41b9dee0c974a06882db5edbd1219084ad81fc9c))
 - **FIX**(cdn): reset invalid manifest cache state. ([4e060421](https://github.com/ensembleUI/ensemble/commit/4e060421ebf7ba2121284ba93c825db7370b8f2d))
 - **FEAT**(device): streamline MediaQuery capability and add device metric notifications. ([991650b6](https://github.com/ensembleUI/ensemble/commit/991650b6666e615eca2e9b7f8418af847a08d3d0))
 - **DOCS**: update package and module READMEs. ([74306617](https://github.com/ensembleUI/ensemble/commit/74306617e40588dc149587bddd7a9c7ca87fc5bf))
 - **DOCS**: move layout widget notes out of package readme. ([fc901707](https://github.com/ensembleUI/ensemble/commit/fc9017078bd2147c6486352e886a347a04ef6dcc))
 - **DOCS**: document layout widget scroll and tab behavior. ([ba64173e](https://github.com/ensembleUI/ensemble/commit/ba64173e4433c49d6907c78494970639d5a93748))


## 2026-05-04

### Changes

---

Packages with breaking changes:

 - There are no breaking changes in this release.

Packages with other changes:

 - [`ensemble` - `v1.2.41`](#ensemble---v1241)
 - [`ensemble_file_manager` - `v0.0.1+1`](#ensemble_file_manager---v0011)
 - [`ensemble_location` - `v0.0.1+1`](#ensemble_location---v0011)
 - [`ensemble_deeplink` - `v0.0.1+1`](#ensemble_deeplink---v0011)
 - [`ensemble_camera` - `v0.0.1+1`](#ensemble_camera---v0011)
 - [`ensemble_stripe` - `v1.0.1`](#ensemble_stripe---v101)
 - [`ensemble_face_camera` - `v0.0.1+1`](#ensemble_face_camera---v0011)
 - [`ensemble_contacts` - `v0.0.1+1`](#ensemble_contacts---v0011)
 - [`ensemble_connect` - `v0.0.1+1`](#ensemble_connect---v0011)
 - [`ensemble_auth` - `v1.0.1`](#ensemble_auth---v101)
 - [`ensemble_network_info` - `v0.0.1+1`](#ensemble_network_info---v0011)
 - [`ensemble_bluetooth` - `v0.0.1+1`](#ensemble_bluetooth---v0011)
 - [`ensemble_chat` - `v0.0.1+1`](#ensemble_chat---v0011)

Packages with dependency updates only:

> Packages listed below depend on other packages in this workspace that have had changes. Their versions have been incremented to bump the minimum dependency versions of the packages they depend upon in this project.

 - `ensemble_file_manager` - `v0.0.1+1`
 - `ensemble_location` - `v0.0.1+1`
 - `ensemble_deeplink` - `v0.0.1+1`
 - `ensemble_camera` - `v0.0.1+1`
 - `ensemble_stripe` - `v1.0.1`
 - `ensemble_face_camera` - `v0.0.1+1`
 - `ensemble_contacts` - `v0.0.1+1`
 - `ensemble_connect` - `v0.0.1+1`
 - `ensemble_auth` - `v1.0.1`
 - `ensemble_network_info` - `v0.0.1+1`
 - `ensemble_bluetooth` - `v0.0.1+1`
 - `ensemble_chat` - `v0.0.1+1`

---

#### `ensemble` - `v1.2.41`

 - **REFACTOR**(tabbar): remove useIndexedTab setter  duplication from TabBarController. ([faafd299](https://github.com/ensembleUI/ensemble/commit/faafd2996c3f0a9b9609acfba4e3286165e2ca80))
 - **FEAT**(tab): fix persistentTabBar behavior with listview. ([ed51255a](https://github.com/ensembleUI/ensemble/commit/ed51255a0b8456c9ec3654f6ddce1e315cae9d77))
 - **FEAT**(tabbar): add indexed tab mode with on-demand tab building and caching. ([93cd430b](https://github.com/ensembleUI/ensemble/commit/93cd430b0b700ae123ddf378f627ab884067f515))
 - **FEAT**(tab): add persistentTabBar option for keep the tab pinned. ([bbafb0d1](https://github.com/ensembleUI/ensemble/commit/bbafb0d1c3be1f321cbe92f3cc0d8598e476dde0))


## 2026-04-28

### Changes

---

Packages with breaking changes:

 - There are no breaking changes in this release.

Packages with other changes:

 - [`ensemble` - `v1.2.40`](#ensemble---v1240)
 - [`ensemble_file_manager` - `v0.0.1+1`](#ensemble_file_manager---v0011)
 - [`ensemble_location` - `v0.0.1+1`](#ensemble_location---v0011)
 - [`ensemble_deeplink` - `v0.0.1+1`](#ensemble_deeplink---v0011)
 - [`ensemble_camera` - `v0.0.1+1`](#ensemble_camera---v0011)
 - [`ensemble_stripe` - `v1.0.1`](#ensemble_stripe---v101)
 - [`ensemble_face_camera` - `v0.0.1+1`](#ensemble_face_camera---v0011)
 - [`ensemble_contacts` - `v0.0.1+1`](#ensemble_contacts---v0011)
 - [`ensemble_connect` - `v0.0.1+1`](#ensemble_connect---v0011)
 - [`ensemble_auth` - `v1.0.1`](#ensemble_auth---v101)
 - [`ensemble_network_info` - `v0.0.1+1`](#ensemble_network_info---v0011)
 - [`ensemble_bluetooth` - `v0.0.1+1`](#ensemble_bluetooth---v0011)
 - [`ensemble_chat` - `v0.0.1+1`](#ensemble_chat---v0011)

Packages with dependency updates only:

> Packages listed below depend on other packages in this workspace that have had changes. Their versions have been incremented to bump the minimum dependency versions of the packages they depend upon in this project.

 - `ensemble_file_manager` - `v0.0.1+1`
 - `ensemble_location` - `v0.0.1+1`
 - `ensemble_deeplink` - `v0.0.1+1`
 - `ensemble_camera` - `v0.0.1+1`
 - `ensemble_stripe` - `v1.0.1`
 - `ensemble_face_camera` - `v0.0.1+1`
 - `ensemble_contacts` - `v0.0.1+1`
 - `ensemble_connect` - `v0.0.1+1`
 - `ensemble_auth` - `v1.0.1`
 - `ensemble_network_info` - `v0.0.1+1`
 - `ensemble_bluetooth` - `v0.0.1+1`
 - `ensemble_chat` - `v0.0.1+1`

---

#### `ensemble` - `v1.2.40`

 - **REFACTOR**(cdn): improve secret management and artifact handling in CdnDefinitionProvider. ([a2c87792](https://github.com/ensembleUI/ensemble/commit/a2c877925a4d2ac489aab8c5a89f3e66e4dd5a98))
 - **FEAT**(cdn): enhance CdnDefinitionProvider with environment variable handling and secret management. ([42669188](https://github.com/ensembleUI/ensemble/commit/42669188ea423c9dba5beac449ee38853f01b88b))


## 2026-04-06

### Changes

---

Packages with breaking changes:

 - There are no breaking changes in this release.

Packages with other changes:

 - [`ensemble` - `v1.2.39`](#ensemble---v1239)
 - [`ensemble_file_manager` - `v0.0.1+1`](#ensemble_file_manager---v0011)
 - [`ensemble_stripe` - `v1.0.1`](#ensemble_stripe---v101)
 - [`ensemble_bluetooth` - `v0.0.1+1`](#ensemble_bluetooth---v0011)
 - [`ensemble_location` - `v0.0.1+1`](#ensemble_location---v0011)
 - [`ensemble_face_camera` - `v0.0.1+1`](#ensemble_face_camera---v0011)
 - [`ensemble_connect` - `v0.0.1+1`](#ensemble_connect---v0011)
 - [`ensemble_auth` - `v1.0.1`](#ensemble_auth---v101)
 - [`ensemble_contacts` - `v0.0.1+1`](#ensemble_contacts---v0011)
 - [`ensemble_chat` - `v0.0.1+1`](#ensemble_chat---v0011)
 - [`ensemble_network_info` - `v0.0.1+1`](#ensemble_network_info---v0011)
 - [`ensemble_deeplink` - `v0.0.1+1`](#ensemble_deeplink---v0011)
 - [`ensemble_camera` - `v0.0.1+1`](#ensemble_camera---v0011)

Packages with dependency updates only:

> Packages listed below depend on other packages in this workspace that have had changes. Their versions have been incremented to bump the minimum dependency versions of the packages they depend upon in this project.

 - `ensemble_file_manager` - `v0.0.1+1`
 - `ensemble_stripe` - `v1.0.1`
 - `ensemble_bluetooth` - `v0.0.1+1`
 - `ensemble_location` - `v0.0.1+1`
 - `ensemble_face_camera` - `v0.0.1+1`
 - `ensemble_connect` - `v0.0.1+1`
 - `ensemble_auth` - `v1.0.1`
 - `ensemble_contacts` - `v0.0.1+1`
 - `ensemble_chat` - `v0.0.1+1`
 - `ensemble_network_info` - `v0.0.1+1`
 - `ensemble_deeplink` - `v0.0.1+1`
 - `ensemble_camera` - `v0.0.1+1`

---

#### `ensemble` - `v1.2.39`

 - **FIX**(incorrect header format): explicit convertion of header entry into string. ([84ead788](https://github.com/ensembleUI/ensemble/commit/84ead788a7cd0b1aee50292eabf07bc8ae3c490d))
 - **FIX**(invoke_api_action): handle FirestoreResponse in error handling. ([c8cb1c7b](https://github.com/ensembleUI/ensemble/commit/c8cb1c7b1bb97405bc61893338b1aeab53838a8f))
 - **FIX**(phone_contact): replace RuntimeError with debugPrint for missing contact photo. ([b36b399d](https://github.com/ensembleUI/ensemble/commit/b36b399d91fad26e46e14f0845c624a3f8b768c9))
 - **FEAT**(image): enhance header evaluation for dynamic HTTP headers in image requests. ([e24544fe](https://github.com/ensembleUI/ensemble/commit/e24544fe2587a4119f6c4a8242e9b51948eef57c))
 - **FEAT**(image): add support for custom HTTP headers in image requests. ([3a304a2c](https://github.com/ensembleUI/ensemble/commit/3a304a2cd01a2af6046a327a9380cf259cb1e37e))
 - **FEAT**(dotenv): implement dotenv bundle parsing and refactor config loading. ([0a987c94](https://github.com/ensembleUI/ensemble/commit/0a987c94aef06e2b220fca85c1d8f43c707fd506))
 - **FEAT**(action): add ActionType.executeAction to ActionInvokable class. ([b5cc5a4a](https://github.com/ensembleUI/ensemble/commit/b5cc5a4af5ac95b0ed4971349f5cf5ab9a481672))
 - **FEAT**(lottie): add custom Lottie decoder for .lottie file ext support. ([cc73e7cf](https://github.com/ensembleUI/ensemble/commit/cc73e7cf87475a7e538b0c88a099a90c5c63af21))


## 2026-03-18

### Changes

---

Packages with breaking changes:

 - There are no breaking changes in this release.

Packages with other changes:

 - [`ensemble` - `v1.2.38`](#ensemble---v1238)
 - [`ensemble_auth` - `v1.0.1`](#ensemble_auth---v101)
 - [`ensemble_stripe` - `v1.0.1`](#ensemble_stripe---v101)
 - [`ensemble_chat` - `v0.0.1+1`](#ensemble_chat---v0011)
 - [`ensemble_network_info` - `v0.0.1+1`](#ensemble_network_info---v0011)
 - [`ensemble_deeplink` - `v0.0.1+1`](#ensemble_deeplink---v0011)
 - [`ensemble_face_camera` - `v0.0.1+1`](#ensemble_face_camera---v0011)
 - [`ensemble_connect` - `v0.0.1+1`](#ensemble_connect---v0011)
 - [`ensemble_camera` - `v0.0.1+1`](#ensemble_camera---v0011)
 - [`ensemble_location` - `v0.0.1+1`](#ensemble_location---v0011)
 - [`ensemble_file_manager` - `v0.0.1+1`](#ensemble_file_manager---v0011)
 - [`ensemble_bluetooth` - `v0.0.1+1`](#ensemble_bluetooth---v0011)
 - [`ensemble_contacts` - `v0.0.1+1`](#ensemble_contacts---v0011)

Packages with dependency updates only:

> Packages listed below depend on other packages in this workspace that have had changes. Their versions have been incremented to bump the minimum dependency versions of the packages they depend upon in this project.

 - `ensemble_auth` - `v1.0.1`
 - `ensemble_stripe` - `v1.0.1`
 - `ensemble_chat` - `v0.0.1+1`
 - `ensemble_network_info` - `v0.0.1+1`
 - `ensemble_deeplink` - `v0.0.1+1`
 - `ensemble_face_camera` - `v0.0.1+1`
 - `ensemble_connect` - `v0.0.1+1`
 - `ensemble_camera` - `v0.0.1+1`
 - `ensemble_location` - `v0.0.1+1`
 - `ensemble_file_manager` - `v0.0.1+1`
 - `ensemble_bluetooth` - `v0.0.1+1`
 - `ensemble_contacts` - `v0.0.1+1`

---

#### `ensemble` - `v1.2.38`

 - **FEAT**(env): enhance environment variable loading and parsing. ([b7666ceb](https://github.com/ensembleUI/ensemble/commit/b7666ceb292427ad24445cc3080a68e9aca8c47a))
 - **FEAT**(cdn_provider): add runtime translation refresh and testing capabilities. ([c9ba1fd2](https://github.com/ensembleUI/ensemble/commit/c9ba1fd23c34031c96e2248f1b05cf2ba2b4bc88))


## 2026-03-15

### Changes

---

Packages with breaking changes:

 - There are no breaking changes in this release.

Packages with other changes:

 - [`ensemble` - `v1.2.37`](#ensemble---v1237)
 - [`ensemble_stripe` - `v1.0.1`](#ensemble_stripe---v101)
 - [`ensemble_chat` - `v0.0.1+1`](#ensemble_chat---v0011)
 - [`ensemble_auth` - `v1.0.1`](#ensemble_auth---v101)
 - [`ensemble_location` - `v0.0.1+1`](#ensemble_location---v0011)
 - [`ensemble_contacts` - `v0.0.1+1`](#ensemble_contacts---v0011)
 - [`ensemble_file_manager` - `v0.0.1+1`](#ensemble_file_manager---v0011)
 - [`ensemble_camera` - `v0.0.1+1`](#ensemble_camera---v0011)
 - [`ensemble_bluetooth` - `v0.0.1+1`](#ensemble_bluetooth---v0011)
 - [`ensemble_face_camera` - `v0.0.1+1`](#ensemble_face_camera---v0011)
 - [`ensemble_connect` - `v0.0.1+1`](#ensemble_connect---v0011)
 - [`ensemble_deeplink` - `v0.0.1+1`](#ensemble_deeplink---v0011)
 - [`ensemble_network_info` - `v0.0.1+1`](#ensemble_network_info---v0011)

Packages with dependency updates only:

> Packages listed below depend on other packages in this workspace that have had changes. Their versions have been incremented to bump the minimum dependency versions of the packages they depend upon in this project.

 - `ensemble_stripe` - `v1.0.1`
 - `ensemble_chat` - `v0.0.1+1`
 - `ensemble_auth` - `v1.0.1`
 - `ensemble_location` - `v0.0.1+1`
 - `ensemble_contacts` - `v0.0.1+1`
 - `ensemble_file_manager` - `v0.0.1+1`
 - `ensemble_camera` - `v0.0.1+1`
 - `ensemble_bluetooth` - `v0.0.1+1`
 - `ensemble_face_camera` - `v0.0.1+1`
 - `ensemble_connect` - `v0.0.1+1`
 - `ensemble_deeplink` - `v0.0.1+1`
 - `ensemble_network_info` - `v0.0.1+1`

---

#### `ensemble` - `v1.2.37`

 - **FIX**(firestore_types): handle FirestoreTimestamp conversion in EnsembleFieldValue class. ([a4e8dba0](https://github.com/ensembleUI/ensemble/commit/a4e8dba0142250eee12b09fd012ae85e5ac18f2f))


## 2026-03-11

### Changes

---

Packages with breaking changes:

 - There are no breaking changes in this release.

Packages with other changes:

 - [`ensemble` - `v1.2.36`](#ensemble---v1236)
 - [`ensemble_chat` - `v0.0.1+1`](#ensemble_chat---v0011)
 - [`ensemble_stripe` - `v1.0.1`](#ensemble_stripe---v101)
 - [`ensemble_camera` - `v0.0.1+1`](#ensemble_camera---v0011)
 - [`ensemble_face_camera` - `v0.0.1+1`](#ensemble_face_camera---v0011)
 - [`ensemble_auth` - `v1.0.1`](#ensemble_auth---v101)
 - [`ensemble_contacts` - `v0.0.1+1`](#ensemble_contacts---v0011)
 - [`ensemble_file_manager` - `v0.0.1+1`](#ensemble_file_manager---v0011)
 - [`ensemble_bluetooth` - `v0.0.1+1`](#ensemble_bluetooth---v0011)
 - [`ensemble_location` - `v0.0.1+1`](#ensemble_location---v0011)
 - [`ensemble_connect` - `v0.0.1+1`](#ensemble_connect---v0011)
 - [`ensemble_deeplink` - `v0.0.1+1`](#ensemble_deeplink---v0011)
 - [`ensemble_network_info` - `v0.0.1+1`](#ensemble_network_info---v0011)

Packages with dependency updates only:

> Packages listed below depend on other packages in this workspace that have had changes. Their versions have been incremented to bump the minimum dependency versions of the packages they depend upon in this project.

 - `ensemble_chat` - `v0.0.1+1`
 - `ensemble_stripe` - `v1.0.1`
 - `ensemble_camera` - `v0.0.1+1`
 - `ensemble_face_camera` - `v0.0.1+1`
 - `ensemble_auth` - `v1.0.1`
 - `ensemble_contacts` - `v0.0.1+1`
 - `ensemble_file_manager` - `v0.0.1+1`
 - `ensemble_bluetooth` - `v0.0.1+1`
 - `ensemble_location` - `v0.0.1+1`
 - `ensemble_connect` - `v0.0.1+1`
 - `ensemble_deeplink` - `v0.0.1+1`
 - `ensemble_network_info` - `v0.0.1+1`

---

#### `ensemble` - `v1.2.36`

 - **FIX**(page_model): convert keys to strings in merged global actions. ([4dcb7e4a](https://github.com/ensembleUI/ensemble/commit/4dcb7e4a888a6259cb4f1a8daceb6338731ec6c8))
 - **FEAT**(secure_storage): enhance secure storage actions with optional encryption parameters. ([dee0bb57](https://github.com/ensembleUI/ensemble/commit/dee0bb571152e95b4cdc658924b2399c6b4f58b4))


## 2026-03-08

### Changes

---

Packages with breaking changes:

 - There are no breaking changes in this release.

Packages with other changes:

 - [`ensemble` - `v1.2.35`](#ensemble---v1235)
 - [`ensemble_stripe` - `v1.0.1`](#ensemble_stripe---v101)
 - [`ensemble_location` - `v0.0.1+1`](#ensemble_location---v0011)
 - [`ensemble_auth` - `v1.0.1`](#ensemble_auth---v101)
 - [`ensemble_chat` - `v0.0.1+1`](#ensemble_chat---v0011)
 - [`ensemble_file_manager` - `v0.0.1+1`](#ensemble_file_manager---v0011)
 - [`ensemble_bluetooth` - `v0.0.1+1`](#ensemble_bluetooth---v0011)
 - [`ensemble_camera` - `v0.0.1+1`](#ensemble_camera---v0011)
 - [`ensemble_contacts` - `v0.0.1+1`](#ensemble_contacts---v0011)
 - [`ensemble_connect` - `v0.0.1+1`](#ensemble_connect---v0011)
 - [`ensemble_deeplink` - `v0.0.1+1`](#ensemble_deeplink---v0011)
 - [`ensemble_network_info` - `v0.0.1+1`](#ensemble_network_info---v0011)
 - [`ensemble_face_camera` - `v0.0.1+1`](#ensemble_face_camera---v0011)

Packages with dependency updates only:

> Packages listed below depend on other packages in this workspace that have had changes. Their versions have been incremented to bump the minimum dependency versions of the packages they depend upon in this project.

 - `ensemble_stripe` - `v1.0.1`
 - `ensemble_location` - `v0.0.1+1`
 - `ensemble_auth` - `v1.0.1`
 - `ensemble_chat` - `v0.0.1+1`
 - `ensemble_file_manager` - `v0.0.1+1`
 - `ensemble_bluetooth` - `v0.0.1+1`
 - `ensemble_camera` - `v0.0.1+1`
 - `ensemble_contacts` - `v0.0.1+1`
 - `ensemble_connect` - `v0.0.1+1`
 - `ensemble_deeplink` - `v0.0.1+1`
 - `ensemble_network_info` - `v0.0.1+1`
 - `ensemble_face_camera` - `v0.0.1+1`

---

#### `ensemble` - `v1.2.35`

 - **FIX**(page_model): convert keys to strings in merged global actions. ([4dcb7e4a](https://github.com/ensembleUI/ensemble/commit/4dcb7e4a888a6259cb4f1a8daceb6338731ec6c8))


## 2026-03-08

### Changes

---

Packages with breaking changes:

 - There are no breaking changes in this release.

Packages with other changes:

 - [`ensemble` - `v1.2.35`](#ensemble---v1235)
 - [`ensemble_stripe` - `v1.0.1`](#ensemble_stripe---v101)
 - [`ensemble_bluetooth` - `v0.0.1+1`](#ensemble_bluetooth---v0011)
 - [`ensemble_location` - `v0.0.1+1`](#ensemble_location---v0011)
 - [`ensemble_face_camera` - `v0.0.1+1`](#ensemble_face_camera---v0011)
 - [`ensemble_file_manager` - `v0.0.1+1`](#ensemble_file_manager---v0011)
 - [`ensemble_chat` - `v0.0.1+1`](#ensemble_chat---v0011)
 - [`ensemble_connect` - `v0.0.1+1`](#ensemble_connect---v0011)
 - [`ensemble_contacts` - `v0.0.1+1`](#ensemble_contacts---v0011)
 - [`ensemble_auth` - `v1.0.1`](#ensemble_auth---v101)
 - [`ensemble_deeplink` - `v0.0.1+1`](#ensemble_deeplink---v0011)
 - [`ensemble_camera` - `v0.0.1+1`](#ensemble_camera---v0011)
 - [`ensemble_network_info` - `v0.0.1+1`](#ensemble_network_info---v0011)

Packages with dependency updates only:

> Packages listed below depend on other packages in this workspace that have had changes. Their versions have been incremented to bump the minimum dependency versions of the packages they depend upon in this project.

 - `ensemble_stripe` - `v1.0.1`
 - `ensemble_bluetooth` - `v0.0.1+1`
 - `ensemble_location` - `v0.0.1+1`
 - `ensemble_face_camera` - `v0.0.1+1`
 - `ensemble_file_manager` - `v0.0.1+1`
 - `ensemble_chat` - `v0.0.1+1`
 - `ensemble_connect` - `v0.0.1+1`
 - `ensemble_contacts` - `v0.0.1+1`
 - `ensemble_auth` - `v1.0.1`
 - `ensemble_deeplink` - `v0.0.1+1`
 - `ensemble_camera` - `v0.0.1+1`
 - `ensemble_network_info` - `v0.0.1+1`

---

#### `ensemble` - `v1.2.35`

 - **FIX**(execute_action): update payload key from 'action' to 'body' in ExecuteActionAction class. ([7e1b8466](https://github.com/ensembleUI/ensemble/commit/7e1b846611b4da27f21fa3474d8a6de05b40b768))
 - **FIX**(page_model): add 'Actions' to the list of available types in PageModel. ([6dc07f06](https://github.com/ensembleUI/ensemble/commit/6dc07f06e447c5cdbf49be6f29a54e74fa6987e5))
 - **FEAT**(actions): introduce reusable action execution framework. ([482d7de9](https://github.com/ensembleUI/ensemble/commit/482d7de922433bb41a282cfdd018f13866fe511f))


## 2026-03-02

### Changes

---

Packages with breaking changes:

 - There are no breaking changes in this release.

Packages with other changes:

 - [`ensemble` - `v1.2.34`](#ensemble---v1234)
 - [`ensemble_chat` - `v0.0.1+1`](#ensemble_chat---v0011)
 - [`ensemble_stripe` - `v1.0.1`](#ensemble_stripe---v101)
 - [`ensemble_location` - `v0.0.1+1`](#ensemble_location---v0011)
 - [`ensemble_auth` - `v1.0.1`](#ensemble_auth---v101)
 - [`ensemble_contacts` - `v0.0.1+1`](#ensemble_contacts---v0011)
 - [`ensemble_connect` - `v0.0.1+1`](#ensemble_connect---v0011)
 - [`ensemble_bluetooth` - `v0.0.1+1`](#ensemble_bluetooth---v0011)
 - [`ensemble_deeplink` - `v0.0.1+1`](#ensemble_deeplink---v0011)
 - [`ensemble_file_manager` - `v0.0.1+1`](#ensemble_file_manager---v0011)
 - [`ensemble_camera` - `v0.0.1+1`](#ensemble_camera---v0011)
 - [`ensemble_network_info` - `v0.0.1+1`](#ensemble_network_info---v0011)
 - [`ensemble_face_camera` - `v0.0.1+1`](#ensemble_face_camera---v0011)

Packages with dependency updates only:

> Packages listed below depend on other packages in this workspace that have had changes. Their versions have been incremented to bump the minimum dependency versions of the packages they depend upon in this project.

 - `ensemble_chat` - `v0.0.1+1`
 - `ensemble_stripe` - `v1.0.1`
 - `ensemble_location` - `v0.0.1+1`
 - `ensemble_auth` - `v1.0.1`
 - `ensemble_contacts` - `v0.0.1+1`
 - `ensemble_connect` - `v0.0.1+1`
 - `ensemble_bluetooth` - `v0.0.1+1`
 - `ensemble_deeplink` - `v0.0.1+1`
 - `ensemble_file_manager` - `v0.0.1+1`
 - `ensemble_camera` - `v0.0.1+1`
 - `ensemble_network_info` - `v0.0.1+1`
 - `ensemble_face_camera` - `v0.0.1+1`

---

#### `ensemble` - `v1.2.34`

 - **FEAT**(remote_config): add Firebase Remote Config integration. ([906f0133](https://github.com/ensembleUI/ensemble/commit/906f013322dcda45a1740db24b5e21f63ea372e5))


## 2026-02-27

### Changes

---

Packages with breaking changes:

 - There are no breaking changes in this release.

Packages with other changes:

 - [`ensemble` - `v1.2.33`](#ensemble---v1233)
 - [`ensemble_camera` - `v0.0.1+1`](#ensemble_camera---v0011)
 - [`ensemble_face_camera` - `v0.0.1+1`](#ensemble_face_camera---v0011)
 - [`ensemble_stripe` - `v1.0.1`](#ensemble_stripe---v101)
 - [`ensemble_auth` - `v1.0.1`](#ensemble_auth---v101)
 - [`ensemble_contacts` - `v0.0.1+1`](#ensemble_contacts---v0011)
 - [`ensemble_network_info` - `v0.0.1+1`](#ensemble_network_info---v0011)
 - [`ensemble_connect` - `v0.0.1+1`](#ensemble_connect---v0011)
 - [`ensemble_chat` - `v0.0.1+1`](#ensemble_chat---v0011)
 - [`ensemble_deeplink` - `v0.0.1+1`](#ensemble_deeplink---v0011)
 - [`ensemble_file_manager` - `v0.0.1+1`](#ensemble_file_manager---v0011)
 - [`ensemble_location` - `v0.0.1+1`](#ensemble_location---v0011)
 - [`ensemble_bluetooth` - `v0.0.1+1`](#ensemble_bluetooth---v0011)

Packages with dependency updates only:

> Packages listed below depend on other packages in this workspace that have had changes. Their versions have been incremented to bump the minimum dependency versions of the packages they depend upon in this project.

 - `ensemble_camera` - `v0.0.1+1`
 - `ensemble_face_camera` - `v0.0.1+1`
 - `ensemble_stripe` - `v1.0.1`
 - `ensemble_auth` - `v1.0.1`
 - `ensemble_contacts` - `v0.0.1+1`
 - `ensemble_network_info` - `v0.0.1+1`
 - `ensemble_connect` - `v0.0.1+1`
 - `ensemble_chat` - `v0.0.1+1`
 - `ensemble_deeplink` - `v0.0.1+1`
 - `ensemble_file_manager` - `v0.0.1+1`
 - `ensemble_location` - `v0.0.1+1`
 - `ensemble_bluetooth` - `v0.0.1+1`

---

#### `ensemble` - `v1.2.33`

 - **FEAT**(face_camera): separate face detection from ensemble_camera into separate module. ([9857c3cc](https://github.com/ensembleUI/ensemble/commit/9857c3cc3048f2c8879feeb07d77b084181010cd))


## 2026-02-21

### Changes

---

Packages with breaking changes:

 - There are no breaking changes in this release.

Packages with other changes:

 - [`ensemble` - `v1.2.32`](#ensemble---v1232)
 - [`ensemble_stripe` - `v1.0.1`](#ensemble_stripe---v101)
 - [`ensemble_chat` - `v0.0.1+1`](#ensemble_chat---v0011)
 - [`ensemble_connect` - `v0.0.1+1`](#ensemble_connect---v0011)
 - [`ensemble_contacts` - `v0.0.1+1`](#ensemble_contacts---v0011)
 - [`ensemble_file_manager` - `v0.0.1+1`](#ensemble_file_manager---v0011)
 - [`ensemble_camera` - `v0.0.1+1`](#ensemble_camera---v0011)
 - [`ensemble_bluetooth` - `v0.0.1+1`](#ensemble_bluetooth---v0011)
 - [`ensemble_deeplink` - `v0.0.1+1`](#ensemble_deeplink---v0011)
 - [`ensemble_auth` - `v1.0.1`](#ensemble_auth---v101)
 - [`ensemble_location` - `v0.0.1+1`](#ensemble_location---v0011)
 - [`ensemble_network_info` - `v0.0.1+1`](#ensemble_network_info---v0011)

Packages with dependency updates only:

> Packages listed below depend on other packages in this workspace that have had changes. Their versions have been incremented to bump the minimum dependency versions of the packages they depend upon in this project.

 - `ensemble_stripe` - `v1.0.1`
 - `ensemble_chat` - `v0.0.1+1`
 - `ensemble_connect` - `v0.0.1+1`
 - `ensemble_contacts` - `v0.0.1+1`
 - `ensemble_file_manager` - `v0.0.1+1`
 - `ensemble_camera` - `v0.0.1+1`
 - `ensemble_bluetooth` - `v0.0.1+1`
 - `ensemble_deeplink` - `v0.0.1+1`
 - `ensemble_auth` - `v1.0.1`
 - `ensemble_location` - `v0.0.1+1`
 - `ensemble_network_info` - `v0.0.1+1`

---

#### `ensemble` - `v1.2.32`

 - Upgrading ensemble version to 1.2.32


## 2026-02-07

### Changes

---

Packages with breaking changes:

 - There are no breaking changes in this release.

Packages with other changes:

 - [`ensemble` - `v1.2.31`](#ensemble---v1231)
 - [`ensemble_chat` - `v0.0.1+1`](#ensemble_chat---v0011)
 - [`ensemble_stripe` - `v1.0.1`](#ensemble_stripe---v101)
 - [`ensemble_camera` - `v0.0.1+1`](#ensemble_camera---v0011)
 - [`ensemble_contacts` - `v0.0.1+1`](#ensemble_contacts---v0011)
 - [`ensemble_location` - `v0.0.1+1`](#ensemble_location---v0011)
 - [`ensemble_file_manager` - `v0.0.1+1`](#ensemble_file_manager---v0011)
 - [`ensemble_auth` - `v1.0.1`](#ensemble_auth---v101)
 - [`ensemble_bluetooth` - `v0.0.1+1`](#ensemble_bluetooth---v0011)
 - [`ensemble_connect` - `v0.0.1+1`](#ensemble_connect---v0011)
 - [`ensemble_deeplink` - `v0.0.1+1`](#ensemble_deeplink---v0011)
 - [`ensemble_network_info` - `v0.0.1+1`](#ensemble_network_info---v0011)

Packages with dependency updates only:

> Packages listed below depend on other packages in this workspace that have had changes. Their versions have been incremented to bump the minimum dependency versions of the packages they depend upon in this project.

 - `ensemble_chat` - `v0.0.1+1`
 - `ensemble_stripe` - `v1.0.1`
 - `ensemble_camera` - `v0.0.1+1`
 - `ensemble_contacts` - `v0.0.1+1`
 - `ensemble_location` - `v0.0.1+1`
 - `ensemble_file_manager` - `v0.0.1+1`
 - `ensemble_auth` - `v1.0.1`
 - `ensemble_bluetooth` - `v0.0.1+1`
 - `ensemble_connect` - `v0.0.1+1`
 - `ensemble_deeplink` - `v0.0.1+1`
 - `ensemble_network_info` - `v0.0.1+1`

---

#### `ensemble` - `v1.2.31`

 - **FEAT**: add spans support to Text widget for inline rich text and widget embedding. ([69f92b19](https://github.com/ensembleUI/ensemble/commit/69f92b19502c9b7db8248123e192f808b64d1869))


## 2026-02-05

### Changes

---

Packages with breaking changes:

 - There are no breaking changes in this release.

Packages with other changes:

 - [`ensemble` - `v1.2.30`](#ensemble---v1230)
 - [`ensemble_stripe` - `v1.0.1`](#ensemble_stripe---v101)
 - [`ensemble_chat` - `v0.0.1+1`](#ensemble_chat---v0011)
 - [`ensemble_auth` - `v1.0.1`](#ensemble_auth---v101)
 - [`ensemble_camera` - `v0.0.1+1`](#ensemble_camera---v0011)
 - [`ensemble_contacts` - `v0.0.1+1`](#ensemble_contacts---v0011)
 - [`ensemble_location` - `v0.0.1+1`](#ensemble_location---v0011)
 - [`ensemble_file_manager` - `v0.0.1+1`](#ensemble_file_manager---v0011)
 - [`ensemble_bluetooth` - `v0.0.1+1`](#ensemble_bluetooth---v0011)
 - [`ensemble_connect` - `v0.0.1+1`](#ensemble_connect---v0011)
 - [`ensemble_deeplink` - `v0.0.1+1`](#ensemble_deeplink---v0011)
 - [`ensemble_network_info` - `v0.0.1+1`](#ensemble_network_info---v0011)

Packages with dependency updates only:

> Packages listed below depend on other packages in this workspace that have had changes. Their versions have been incremented to bump the minimum dependency versions of the packages they depend upon in this project.

 - `ensemble_stripe` - `v1.0.1`
 - `ensemble_chat` - `v0.0.1+1`
 - `ensemble_auth` - `v1.0.1`
 - `ensemble_camera` - `v0.0.1+1`
 - `ensemble_contacts` - `v0.0.1+1`
 - `ensemble_location` - `v0.0.1+1`
 - `ensemble_file_manager` - `v0.0.1+1`
 - `ensemble_bluetooth` - `v0.0.1+1`
 - `ensemble_connect` - `v0.0.1+1`
 - `ensemble_deeplink` - `v0.0.1+1`
 - `ensemble_network_info` - `v0.0.1+1`

---

#### `ensemble` - `v1.2.30`

 - Bump "ensemble" to `1.2.30`


## 2026-01-14

### Changes

---

Packages with breaking changes:

 - There are no breaking changes in this release.

Packages with other changes:

 - [`ensemble` - `v1.2.29`](#ensemble---v1229)
 - [`ensemble_stripe` - `v1.0.1`](#ensemble_stripe---v101)
 - [`ensemble_chat` - `v0.0.1+1`](#ensemble_chat---v0011)
 - [`ensemble_location` - `v0.0.1+1`](#ensemble_location---v0011)
 - [`ensemble_camera` - `v0.0.1+1`](#ensemble_camera---v0011)
 - [`ensemble_network_info` - `v0.0.1+1`](#ensemble_network_info---v0011)
 - [`ensemble_file_manager` - `v0.0.1+1`](#ensemble_file_manager---v0011)
 - [`ensemble_bluetooth` - `v0.0.1+1`](#ensemble_bluetooth---v0011)
 - [`ensemble_auth` - `v1.0.1`](#ensemble_auth---v101)
 - [`ensemble_connect` - `v0.0.1+1`](#ensemble_connect---v0011)
 - [`ensemble_deeplink` - `v0.0.1+1`](#ensemble_deeplink---v0011)
 - [`ensemble_contacts` - `v0.0.1+1`](#ensemble_contacts---v0011)

Packages with dependency updates only:

> Packages listed below depend on other packages in this workspace that have had changes. Their versions have been incremented to bump the minimum dependency versions of the packages they depend upon in this project.

 - `ensemble_stripe` - `v1.0.1`
 - `ensemble_chat` - `v0.0.1+1`
 - `ensemble_location` - `v0.0.1+1`
 - `ensemble_camera` - `v0.0.1+1`
 - `ensemble_network_info` - `v0.0.1+1`
 - `ensemble_file_manager` - `v0.0.1+1`
 - `ensemble_bluetooth` - `v0.0.1+1`
 - `ensemble_auth` - `v1.0.1`
 - `ensemble_connect` - `v0.0.1+1`
 - `ensemble_deeplink` - `v0.0.1+1`
 - `ensemble_contacts` - `v0.0.1+1`

---

#### `ensemble` - `v1.2.29`

 - **FIX**(api): correct apiState assignment in HttpResponse class. ([07766dc5](https://github.com/ensembleUI/ensemble/commit/07766dc5d67ebc886b81482fd71fefffadebea15))
 - **FEAT**(navigation): add static navigatorKey to EnsembleApp and update dismissBottomSheet logic. ([4ec3f9b9](https://github.com/ensembleUI/ensemble/commit/4ec3f9b9dd61f99e1eeb42781309452f036b1ab7))


## 2025-12-30

### Changes

---

Packages with breaking changes:

 - There are no breaking changes in this release.

Packages with other changes:

 - [`ensemble` - `v1.2.28`](#ensemble---v1228)
 - [`ensemble_chat` - `v0.0.1+1`](#ensemble_chat---v0011)
 - [`ensemble_auth` - `v1.0.1`](#ensemble_auth---v101)
 - [`ensemble_camera` - `v0.0.1+1`](#ensemble_camera---v0011)
 - [`ensemble_stripe` - `v1.0.1`](#ensemble_stripe---v101)
 - [`ensemble_location` - `v0.0.1+1`](#ensemble_location---v0011)
 - [`ensemble_contacts` - `v0.0.1+1`](#ensemble_contacts---v0011)
 - [`ensemble_file_manager` - `v0.0.1+1`](#ensemble_file_manager---v0011)
 - [`ensemble_bluetooth` - `v0.0.1+1`](#ensemble_bluetooth---v0011)
 - [`ensemble_connect` - `v0.0.1+1`](#ensemble_connect---v0011)
 - [`ensemble_deeplink` - `v0.0.1+1`](#ensemble_deeplink---v0011)
 - [`ensemble_network_info` - `v0.0.1+1`](#ensemble_network_info---v0011)

Packages with dependency updates only:

> Packages listed below depend on other packages in this workspace that have had changes. Their versions have been incremented to bump the minimum dependency versions of the packages they depend upon in this project.

 - `ensemble_chat` - `v0.0.1+1`
 - `ensemble_auth` - `v1.0.1`
 - `ensemble_camera` - `v0.0.1+1`
 - `ensemble_stripe` - `v1.0.1`
 - `ensemble_location` - `v0.0.1+1`
 - `ensemble_contacts` - `v0.0.1+1`
 - `ensemble_file_manager` - `v0.0.1+1`
 - `ensemble_bluetooth` - `v0.0.1+1`
 - `ensemble_connect` - `v0.0.1+1`
 - `ensemble_deeplink` - `v0.0.1+1`
 - `ensemble_network_info` - `v0.0.1+1`

---

#### `ensemble` - `v1.2.28`

 - Bump "ensemble" to `1.2.28`.


## 2025-12-24

### Changes

---

Packages with breaking changes:

 - There are no breaking changes in this release.

Packages with other changes:

 - [`ensemble` - `v1.2.27`](#ensemble---v1227)
 - [`ensemble_chat` - `v0.0.1+1`](#ensemble_chat---v0011)
 - [`ensemble_location` - `v0.0.1+1`](#ensemble_location---v0011)
 - [`ensemble_stripe` - `v1.0.1`](#ensemble_stripe---v101)
 - [`ensemble_file_manager` - `v0.0.1+1`](#ensemble_file_manager---v0011)
 - [`ensemble_camera` - `v0.0.1+1`](#ensemble_camera---v0011)
 - [`ensemble_auth` - `v1.0.1`](#ensemble_auth---v101)
 - [`ensemble_contacts` - `v0.0.1+1`](#ensemble_contacts---v0011)
 - [`ensemble_connect` - `v0.0.1+1`](#ensemble_connect---v0011)
 - [`ensemble_bluetooth` - `v0.0.1+1`](#ensemble_bluetooth---v0011)
 - [`ensemble_deeplink` - `v0.0.1+1`](#ensemble_deeplink---v0011)
 - [`ensemble_network_info` - `v0.0.1+1`](#ensemble_network_info---v0011)

Packages with dependency updates only:

> Packages listed below depend on other packages in this workspace that have had changes. Their versions have been incremented to bump the minimum dependency versions of the packages they depend upon in this project.

 - `ensemble_chat` - `v0.0.1+1`
 - `ensemble_location` - `v0.0.1+1`
 - `ensemble_stripe` - `v1.0.1`
 - `ensemble_file_manager` - `v0.0.1+1`
 - `ensemble_camera` - `v0.0.1+1`
 - `ensemble_auth` - `v1.0.1`
 - `ensemble_contacts` - `v0.0.1+1`
 - `ensemble_connect` - `v0.0.1+1`
 - `ensemble_bluetooth` - `v0.0.1+1`
 - `ensemble_deeplink` - `v0.0.1+1`
 - `ensemble_network_info` - `v0.0.1+1`

---

#### `ensemble` - `v1.2.27`

 - **FEAT**(api): implement DisconnectSSEAction and enhance SSE management. ([e75dce32](https://github.com/ensembleUI/ensemble/commit/e75dce323021aaa7797b63222d1fee7f700a8627))


## 2025-12-24

### Changes

---

Packages with breaking changes:

 - There are no breaking changes in this release.

Packages with other changes:

 - [`ensemble` - `v1.2.26`](#ensemble---v1226)
 - [`ensemble_location` - `v0.0.1+1`](#ensemble_location---v0011)
 - [`ensemble_file_manager` - `v0.0.1+1`](#ensemble_file_manager---v0011)
 - [`ensemble_bluetooth` - `v0.0.1+1`](#ensemble_bluetooth---v0011)
 - [`ensemble_chat` - `v0.0.1+1`](#ensemble_chat---v0011)
 - [`ensemble_camera` - `v0.0.1+1`](#ensemble_camera---v0011)
 - [`ensemble_auth` - `v1.0.1`](#ensemble_auth---v101)
 - [`ensemble_contacts` - `v0.0.1+1`](#ensemble_contacts---v0011)
 - [`ensemble_deeplink` - `v0.0.1+1`](#ensemble_deeplink---v0011)
 - [`ensemble_network_info` - `v0.0.1+1`](#ensemble_network_info---v0011)
 - [`ensemble_stripe` - `v1.0.1`](#ensemble_stripe---v101)
 - [`ensemble_connect` - `v0.0.1+1`](#ensemble_connect---v0011)

Packages with dependency updates only:

> Packages listed below depend on other packages in this workspace that have had changes. Their versions have been incremented to bump the minimum dependency versions of the packages they depend upon in this project.

 - `ensemble_location` - `v0.0.1+1`
 - `ensemble_file_manager` - `v0.0.1+1`
 - `ensemble_bluetooth` - `v0.0.1+1`
 - `ensemble_chat` - `v0.0.1+1`
 - `ensemble_camera` - `v0.0.1+1`
 - `ensemble_auth` - `v1.0.1`
 - `ensemble_contacts` - `v0.0.1+1`
 - `ensemble_deeplink` - `v0.0.1+1`
 - `ensemble_network_info` - `v0.0.1+1`
 - `ensemble_stripe` - `v1.0.1`
 - `ensemble_connect` - `v0.0.1+1`

---

#### `ensemble` - `v1.2.26`

 - **FEAT**(api): add Server-Sent Events (SSE) API provider. ([c95b8789](https://github.com/ensembleUI/ensemble/commit/c95b87894108ed32de833fa6d83dc52ba3b0cf1e))


## 2025-12-22

### Changes

---

Packages with breaking changes:

 - There are no breaking changes in this release.

Packages with other changes:

 - [`ensemble` - `v1.2.25`](#ensemble---v1225)
 - [`ensemble_chat` - `v0.0.1+1`](#ensemble_chat---v0011)
 - [`ensemble_location` - `v0.0.1+1`](#ensemble_location---v0011)
 - [`ensemble_file_manager` - `v0.0.1+1`](#ensemble_file_manager---v0011)
 - [`ensemble_stripe` - `v1.0.1`](#ensemble_stripe---v101)
 - [`ensemble_auth` - `v1.0.1`](#ensemble_auth---v101)
 - [`ensemble_camera` - `v0.0.1+1`](#ensemble_camera---v0011)
 - [`ensemble_bluetooth` - `v0.0.1+1`](#ensemble_bluetooth---v0011)
 - [`ensemble_deeplink` - `v0.0.1+1`](#ensemble_deeplink---v0011)
 - [`ensemble_contacts` - `v0.0.1+1`](#ensemble_contacts---v0011)
 - [`ensemble_network_info` - `v0.0.1+1`](#ensemble_network_info---v0011)
 - [`ensemble_connect` - `v0.0.1+1`](#ensemble_connect---v0011)

Packages with dependency updates only:

> Packages listed below depend on other packages in this workspace that have had changes. Their versions have been incremented to bump the minimum dependency versions of the packages they depend upon in this project.

 - `ensemble_chat` - `v0.0.1+1`
 - `ensemble_location` - `v0.0.1+1`
 - `ensemble_file_manager` - `v0.0.1+1`
 - `ensemble_stripe` - `v1.0.1`
 - `ensemble_auth` - `v1.0.1`
 - `ensemble_camera` - `v0.0.1+1`
 - `ensemble_bluetooth` - `v0.0.1+1`
 - `ensemble_deeplink` - `v0.0.1+1`
 - `ensemble_contacts` - `v0.0.1+1`
 - `ensemble_network_info` - `v0.0.1+1`
 - `ensemble_connect` - `v0.0.1+1`

---

#### `ensemble` - `v1.2.25`

 - Bump "ensemble" to `1.2.25`.


## 2025-12-12

### Changes

---

Packages with breaking changes:

 - There are no breaking changes in this release.

Packages with other changes:

 - [`ensemble` - `v1.2.24`](#ensemble---v1224)
 - [`ensemble_auth` - `v1.0.1`](#ensemble_auth---v101)
 - [`ensemble_chat` - `v0.0.1+1`](#ensemble_chat---v0011)
 - [`ensemble_stripe` - `v1.0.1`](#ensemble_stripe---v101)
 - [`ensemble_file_manager` - `v0.0.1+1`](#ensemble_file_manager---v0011)
 - [`ensemble_location` - `v0.0.1+1`](#ensemble_location---v0011)
 - [`ensemble_contacts` - `v0.0.1+1`](#ensemble_contacts---v0011)
 - [`ensemble_connect` - `v0.0.1+1`](#ensemble_connect---v0011)
 - [`ensemble_camera` - `v0.0.1+1`](#ensemble_camera---v0011)
 - [`ensemble_deeplink` - `v0.0.1+1`](#ensemble_deeplink---v0011)
 - [`ensemble_bluetooth` - `v0.0.1+1`](#ensemble_bluetooth---v0011)
 - [`ensemble_network_info` - `v0.0.1+1`](#ensemble_network_info---v0011)

Packages with dependency updates only:

> Packages listed below depend on other packages in this workspace that have had changes. Their versions have been incremented to bump the minimum dependency versions of the packages they depend upon in this project.

 - `ensemble_auth` - `v1.0.1`
 - `ensemble_chat` - `v0.0.1+1`
 - `ensemble_stripe` - `v1.0.1`
 - `ensemble_file_manager` - `v0.0.1+1`
 - `ensemble_location` - `v0.0.1+1`
 - `ensemble_contacts` - `v0.0.1+1`
 - `ensemble_connect` - `v0.0.1+1`
 - `ensemble_camera` - `v0.0.1+1`
 - `ensemble_deeplink` - `v0.0.1+1`
 - `ensemble_bluetooth` - `v0.0.1+1`
 - `ensemble_network_info` - `v0.0.1+1`

---

#### `ensemble` - `v1.2.24`


## 2025-12-08

### Changes

---

Packages with breaking changes:

 - There are no breaking changes in this release.

Packages with other changes:

 - [`ensemble` - `v1.2.23`](#ensemble---v1223)
 - [`ensemble_file_manager` - `v0.0.1+1`](#ensemble_file_manager---v0011)
 - [`ensemble_location` - `v0.0.1+1`](#ensemble_location---v0011)
 - [`ensemble_stripe` - `v1.0.1`](#ensemble_stripe---v101)
 - [`ensemble_bluetooth` - `v0.0.1+1`](#ensemble_bluetooth---v0011)
 - [`ensemble_deeplink` - `v0.0.1+1`](#ensemble_deeplink---v0011)
 - [`ensemble_network_info` - `v0.0.1+1`](#ensemble_network_info---v0011)
 - [`ensemble_chat` - `v0.0.1+1`](#ensemble_chat---v0011)
 - [`ensemble_auth` - `v1.0.1`](#ensemble_auth---v101)
 - [`ensemble_connect` - `v0.0.1+1`](#ensemble_connect---v0011)
 - [`ensemble_camera` - `v0.0.1+1`](#ensemble_camera---v0011)
 - [`ensemble_contacts` - `v0.0.1+1`](#ensemble_contacts---v0011)

Packages with dependency updates only:

> Packages listed below depend on other packages in this workspace that have had changes. Their versions have been incremented to bump the minimum dependency versions of the packages they depend upon in this project.

 - `ensemble_file_manager` - `v0.0.1+1`
 - `ensemble_location` - `v0.0.1+1`
 - `ensemble_stripe` - `v1.0.1`
 - `ensemble_bluetooth` - `v0.0.1+1`
 - `ensemble_deeplink` - `v0.0.1+1`
 - `ensemble_network_info` - `v0.0.1+1`
 - `ensemble_chat` - `v0.0.1+1`
 - `ensemble_auth` - `v1.0.1`
 - `ensemble_connect` - `v0.0.1+1`
 - `ensemble_camera` - `v0.0.1+1`
 - `ensemble_contacts` - `v0.0.1+1`

---

#### `ensemble` - `v1.2.23`

 - Bump "ensemble" to `1.2.23`.


## 2025-12-02

### Changes

---

Packages with breaking changes:

 - There are no breaking changes in this release.

Packages with other changes:

 - [`ensemble` - `v1.2.22`](#ensemble---v1222)
 - [`ensemble_stripe` - `v1.0.1`](#ensemble_stripe---v101)
 - [`ensemble_auth` - `v1.0.1`](#ensemble_auth---v101)
 - [`ensemble_chat` - `v0.0.1+1`](#ensemble_chat---v0011)
 - [`ensemble_camera` - `v0.0.1+1`](#ensemble_camera---v0011)
 - [`ensemble_contacts` - `v0.0.1+1`](#ensemble_contacts---v0011)
 - [`ensemble_location` - `v0.0.1+1`](#ensemble_location---v0011)
 - [`ensemble_bluetooth` - `v0.0.1+1`](#ensemble_bluetooth---v0011)
 - [`ensemble_connect` - `v0.0.1+1`](#ensemble_connect---v0011)
 - [`ensemble_file_manager` - `v0.0.1+1`](#ensemble_file_manager---v0011)
 - [`ensemble_deeplink` - `v0.0.1+1`](#ensemble_deeplink---v0011)
 - [`ensemble_network_info` - `v0.0.1+1`](#ensemble_network_info---v0011)

Packages with dependency updates only:

> Packages listed below depend on other packages in this workspace that have had changes. Their versions have been incremented to bump the minimum dependency versions of the packages they depend upon in this project.

 - `ensemble_stripe` - `v1.0.1`
 - `ensemble_auth` - `v1.0.1`
 - `ensemble_chat` - `v0.0.1+1`
 - `ensemble_camera` - `v0.0.1+1`
 - `ensemble_contacts` - `v0.0.1+1`
 - `ensemble_location` - `v0.0.1+1`
 - `ensemble_bluetooth` - `v0.0.1+1`
 - `ensemble_connect` - `v0.0.1+1`
 - `ensemble_file_manager` - `v0.0.1+1`
 - `ensemble_deeplink` - `v0.0.1+1`
 - `ensemble_network_info` - `v0.0.1+1`

---

#### `ensemble` - `v1.2.22`

 - y


## 2025-12-01

### Changes

---

Packages with breaking changes:

 - There are no breaking changes in this release.

Packages with other changes:

 - [`ensemble` - `v1.2.21`](#ensemble---v1221)
 - [`ensemble_stripe` - `v1.0.1`](#ensemble_stripe---v101)
 - [`ensemble_chat` - `v0.0.1+1`](#ensemble_chat---v0011)
 - [`ensemble_auth` - `v1.0.1`](#ensemble_auth---v101)
 - [`ensemble_camera` - `v0.0.1+1`](#ensemble_camera---v0011)
 - [`ensemble_location` - `v0.0.1+1`](#ensemble_location---v0011)
 - [`ensemble_file_manager` - `v0.0.1+1`](#ensemble_file_manager---v0011)
 - [`ensemble_contacts` - `v0.0.1+1`](#ensemble_contacts---v0011)
 - [`ensemble_bluetooth` - `v0.0.1+1`](#ensemble_bluetooth---v0011)
 - [`ensemble_connect` - `v0.0.1+1`](#ensemble_connect---v0011)
 - [`ensemble_network_info` - `v0.0.1+1`](#ensemble_network_info---v0011)
 - [`ensemble_deeplink` - `v0.0.1+1`](#ensemble_deeplink---v0011)

Packages with dependency updates only:

> Packages listed below depend on other packages in this workspace that have had changes. Their versions have been incremented to bump the minimum dependency versions of the packages they depend upon in this project.

 - `ensemble_stripe` - `v1.0.1`
 - `ensemble_chat` - `v0.0.1+1`
 - `ensemble_auth` - `v1.0.1`
 - `ensemble_camera` - `v0.0.1+1`
 - `ensemble_location` - `v0.0.1+1`
 - `ensemble_file_manager` - `v0.0.1+1`
 - `ensemble_contacts` - `v0.0.1+1`
 - `ensemble_bluetooth` - `v0.0.1+1`
 - `ensemble_connect` - `v0.0.1+1`
 - `ensemble_network_info` - `v0.0.1+1`
 - `ensemble_deeplink` - `v0.0.1+1`

---

#### `ensemble` - `v1.2.21`


## 2025-11-25

### Changes

---

Packages with breaking changes:

 - There are no breaking changes in this release.

Packages with other changes:

 - [`ensemble` - `v1.2.20`](#ensemble---v1220)
 - [`ensemble_chat` - `v0.0.1+1`](#ensemble_chat---v0011)
 - [`ensemble_stripe` - `v1.0.1`](#ensemble_stripe---v101)
 - [`ensemble_location` - `v0.0.1+1`](#ensemble_location---v0011)
 - [`ensemble_contacts` - `v0.0.1+1`](#ensemble_contacts---v0011)
 - [`ensemble_camera` - `v0.0.1+1`](#ensemble_camera---v0011)
 - [`ensemble_auth` - `v1.0.1`](#ensemble_auth---v101)
 - [`ensemble_bluetooth` - `v0.0.1+1`](#ensemble_bluetooth---v0011)
 - [`ensemble_deeplink` - `v0.0.1+1`](#ensemble_deeplink---v0011)
 - [`ensemble_network_info` - `v0.0.1+1`](#ensemble_network_info---v0011)
 - [`ensemble_file_manager` - `v0.0.1+1`](#ensemble_file_manager---v0011)
 - [`ensemble_connect` - `v0.0.1+1`](#ensemble_connect---v0011)

Packages with dependency updates only:

> Packages listed below depend on other packages in this workspace that have had changes. Their versions have been incremented to bump the minimum dependency versions of the packages they depend upon in this project.

 - `ensemble_chat` - `v0.0.1+1`
 - `ensemble_stripe` - `v1.0.1`
 - `ensemble_location` - `v0.0.1+1`
 - `ensemble_contacts` - `v0.0.1+1`
 - `ensemble_camera` - `v0.0.1+1`
 - `ensemble_auth` - `v1.0.1`
 - `ensemble_bluetooth` - `v0.0.1+1`
 - `ensemble_deeplink` - `v0.0.1+1`
 - `ensemble_network_info` - `v0.0.1+1`
 - `ensemble_file_manager` - `v0.0.1+1`
 - `ensemble_connect` - `v0.0.1+1`

---

#### `ensemble` - `v1.2.20`

 - Bump "ensemble" to `1.2.20`.


## 2025-11-24

### Changes

---

Packages with breaking changes:

 - There are no breaking changes in this release.

Packages with other changes:

 - [`ensemble` - `v1.2.19`](#ensemble---v1219)
 - [`ensemble_chat` - `v0.0.1+1`](#ensemble_chat---v0011)
 - [`ensemble_camera` - `v0.0.1+1`](#ensemble_camera---v0011)
 - [`ensemble_contacts` - `v0.0.1+1`](#ensemble_contacts---v0011)
 - [`ensemble_auth` - `v1.0.1`](#ensemble_auth---v101)
 - [`ensemble_file_manager` - `v0.0.1+1`](#ensemble_file_manager---v0011)
 - [`ensemble_bluetooth` - `v0.0.1+1`](#ensemble_bluetooth---v0011)
 - [`ensemble_stripe` - `v1.0.1`](#ensemble_stripe---v101)
 - [`ensemble_location` - `v0.0.1+1`](#ensemble_location---v0011)
 - [`ensemble_connect` - `v0.0.1+1`](#ensemble_connect---v0011)
 - [`ensemble_network_info` - `v0.0.1+1`](#ensemble_network_info---v0011)
 - [`ensemble_deeplink` - `v0.0.1+1`](#ensemble_deeplink---v0011)

Packages with dependency updates only:

> Packages listed below depend on other packages in this workspace that have had changes. Their versions have been incremented to bump the minimum dependency versions of the packages they depend upon in this project.

 - `ensemble_chat` - `v0.0.1+1`
 - `ensemble_camera` - `v0.0.1+1`
 - `ensemble_contacts` - `v0.0.1+1`
 - `ensemble_auth` - `v1.0.1`
 - `ensemble_file_manager` - `v0.0.1+1`
 - `ensemble_bluetooth` - `v0.0.1+1`
 - `ensemble_stripe` - `v1.0.1`
 - `ensemble_location` - `v0.0.1+1`
 - `ensemble_connect` - `v0.0.1+1`
 - `ensemble_network_info` - `v0.0.1+1`
 - `ensemble_deeplink` - `v0.0.1+1`

---

#### `ensemble` - `v1.2.19`

 - Bump "ensemble" to `1.2.19`.


## 2025-11-24

### Changes

---

Packages with breaking changes:

 - There are no breaking changes in this release.

Packages with other changes:

 - [`ensemble` - `v1.2.18`](#ensemble---v1218)
 - [`ensemble_location` - `v0.0.1+1`](#ensemble_location---v0011)
 - [`ensemble_file_manager` - `v0.0.1+1`](#ensemble_file_manager---v0011)
 - [`ensemble_stripe` - `v1.0.1`](#ensemble_stripe---v101)
 - [`ensemble_contacts` - `v0.0.1+1`](#ensemble_contacts---v0011)
 - [`ensemble_camera` - `v0.0.1+1`](#ensemble_camera---v0011)
 - [`ensemble_chat` - `v0.0.1+1`](#ensemble_chat---v0011)
 - [`ensemble_auth` - `v1.0.1`](#ensemble_auth---v101)
 - [`ensemble_connect` - `v0.0.1+1`](#ensemble_connect---v0011)
 - [`ensemble_bluetooth` - `v0.0.1+1`](#ensemble_bluetooth---v0011)
 - [`ensemble_network_info` - `v0.0.1+1`](#ensemble_network_info---v0011)
 - [`ensemble_deeplink` - `v0.0.1+1`](#ensemble_deeplink---v0011)

Packages with dependency updates only:

> Packages listed below depend on other packages in this workspace that have had changes. Their versions have been incremented to bump the minimum dependency versions of the packages they depend upon in this project.

 - `ensemble_location` - `v0.0.1+1`
 - `ensemble_file_manager` - `v0.0.1+1`
 - `ensemble_stripe` - `v1.0.1`
 - `ensemble_contacts` - `v0.0.1+1`
 - `ensemble_camera` - `v0.0.1+1`
 - `ensemble_chat` - `v0.0.1+1`
 - `ensemble_auth` - `v1.0.1`
 - `ensemble_connect` - `v0.0.1+1`
 - `ensemble_bluetooth` - `v0.0.1+1`
 - `ensemble_network_info` - `v0.0.1+1`
 - `ensemble_deeplink` - `v0.0.1+1`

---

#### `ensemble` - `v1.2.18`

 - Bump "ensemble" to `1.2.18`.


## 2025-11-11

### Changes

---

Packages with breaking changes:

 - There are no breaking changes in this release.

Packages with other changes:

 - [`ensemble` - `v1.2.17`](#ensemble---v1217)
 - [`ensemble_stripe` - `v1.0.1`](#ensemble_stripe---v101)
 - [`ensemble_chat` - `v0.0.1+1`](#ensemble_chat---v0011)
 - [`ensemble_camera` - `v0.0.1+1`](#ensemble_camera---v0011)
 - [`ensemble_deeplink` - `v0.0.1+1`](#ensemble_deeplink---v0011)
 - [`ensemble_contacts` - `v0.0.1+1`](#ensemble_contacts---v0011)
 - [`ensemble_connect` - `v0.0.1+1`](#ensemble_connect---v0011)
 - [`ensemble_file_manager` - `v0.0.1+1`](#ensemble_file_manager---v0011)
 - [`ensemble_bluetooth` - `v0.0.1+1`](#ensemble_bluetooth---v0011)
 - [`ensemble_location` - `v0.0.1+1`](#ensemble_location---v0011)
 - [`ensemble_network_info` - `v0.0.1+1`](#ensemble_network_info---v0011)
 - [`ensemble_auth` - `v1.0.1`](#ensemble_auth---v101)

Packages with dependency updates only:

> Packages listed below depend on other packages in this workspace that have had changes. Their versions have been incremented to bump the minimum dependency versions of the packages they depend upon in this project.

 - `ensemble_stripe` - `v1.0.1`
 - `ensemble_chat` - `v0.0.1+1`
 - `ensemble_camera` - `v0.0.1+1`
 - `ensemble_deeplink` - `v0.0.1+1`
 - `ensemble_contacts` - `v0.0.1+1`
 - `ensemble_connect` - `v0.0.1+1`
 - `ensemble_file_manager` - `v0.0.1+1`
 - `ensemble_bluetooth` - `v0.0.1+1`
 - `ensemble_location` - `v0.0.1+1`
 - `ensemble_network_info` - `v0.0.1+1`
 - `ensemble_auth` - `v1.0.1`

---

#### `ensemble` - `v1.2.17`

 - Bump "ensemble" to `1.2.17`.


## 2025-11-11

### Changes

---

Packages with breaking changes:

 - There are no breaking changes in this release.

Packages with other changes:

 - [`ensemble` - `v1.2.16`](#ensemble---v1216)
 - [`ensemble_stripe` - `v1.0.1`](#ensemble_stripe---v101)
 - [`ensemble_chat` - `v0.0.1+1`](#ensemble_chat---v0011)
 - [`ensemble_auth` - `v1.0.1`](#ensemble_auth---v101)
 - [`ensemble_camera` - `v0.0.1+1`](#ensemble_camera---v0011)
 - [`ensemble_location` - `v0.0.1+1`](#ensemble_location---v0011)
 - [`ensemble_contacts` - `v0.0.1+1`](#ensemble_contacts---v0011)
 - [`ensemble_file_manager` - `v0.0.1+1`](#ensemble_file_manager---v0011)
 - [`ensemble_connect` - `v0.0.1+1`](#ensemble_connect---v0011)
 - [`ensemble_bluetooth` - `v0.0.1+1`](#ensemble_bluetooth---v0011)
 - [`ensemble_deeplink` - `v0.0.1+1`](#ensemble_deeplink---v0011)
 - [`ensemble_network_info` - `v0.0.1+1`](#ensemble_network_info---v0011)

Packages with dependency updates only:

> Packages listed below depend on other packages in this workspace that have had changes. Their versions have been incremented to bump the minimum dependency versions of the packages they depend upon in this project.

 - `ensemble_stripe` - `v1.0.1`
 - `ensemble_chat` - `v0.0.1+1`
 - `ensemble_auth` - `v1.0.1`
 - `ensemble_camera` - `v0.0.1+1`
 - `ensemble_location` - `v0.0.1+1`
 - `ensemble_contacts` - `v0.0.1+1`
 - `ensemble_file_manager` - `v0.0.1+1`
 - `ensemble_connect` - `v0.0.1+1`
 - `ensemble_bluetooth` - `v0.0.1+1`
 - `ensemble_deeplink` - `v0.0.1+1`
 - `ensemble_network_info` - `v0.0.1+1`

---

#### `ensemble` - `v1.2.16`

 - Bump "ensemble" to `1.2.16`.


## 2025-11-11

### Changes

---

Packages with breaking changes:

 - There are no breaking changes in this release.

Packages with other changes:

 - [`ensemble` - `v1.2.16`](#ensemble---v1216)
 - [`ensemble_chat` - `v0.0.1+1`](#ensemble_chat---v0011)
 - [`ensemble_auth` - `v1.0.1`](#ensemble_auth---v101)
 - [`ensemble_camera` - `v0.0.1+1`](#ensemble_camera---v0011)
 - [`ensemble_deeplink` - `v0.0.1+1`](#ensemble_deeplink---v0011)
 - [`ensemble_network_info` - `v0.0.1+1`](#ensemble_network_info---v0011)
 - [`ensemble_stripe` - `v1.0.1`](#ensemble_stripe---v101)
 - [`ensemble_connect` - `v0.0.1+1`](#ensemble_connect---v0011)
 - [`ensemble_bluetooth` - `v0.0.1+1`](#ensemble_bluetooth---v0011)
 - [`ensemble_contacts` - `v0.0.1+1`](#ensemble_contacts---v0011)
 - [`ensemble_location` - `v0.0.1+1`](#ensemble_location---v0011)
 - [`ensemble_file_manager` - `v0.0.1+1`](#ensemble_file_manager---v0011)

Packages with dependency updates only:

> Packages listed below depend on other packages in this workspace that have had changes. Their versions have been incremented to bump the minimum dependency versions of the packages they depend upon in this project.

 - `ensemble_chat` - `v0.0.1+1`
 - `ensemble_auth` - `v1.0.1`
 - `ensemble_camera` - `v0.0.1+1`
 - `ensemble_deeplink` - `v0.0.1+1`
 - `ensemble_network_info` - `v0.0.1+1`
 - `ensemble_stripe` - `v1.0.1`
 - `ensemble_connect` - `v0.0.1+1`
 - `ensemble_bluetooth` - `v0.0.1+1`
 - `ensemble_contacts` - `v0.0.1+1`
 - `ensemble_location` - `v0.0.1+1`
 - `ensemble_file_manager` - `v0.0.1+1`

---

#### `ensemble` - `v1.2.16`

 - Bump "ensemble" to `1.2.16`.


## 2025-11-03

### Changes

---

Packages with breaking changes:

 - There are no breaking changes in this release.

Packages with other changes:

 - [`ensemble` - `v1.2.15`](#ensemble---v1215)
 - [`ensemble_auth` - `v1.0.1`](#ensemble_auth---v101)
 - [`ensemble_contacts` - `v0.0.1+1`](#ensemble_contacts---v0011)
 - [`ensemble_location` - `v0.0.1+1`](#ensemble_location---v0011)
 - [`ensemble_stripe` - `v1.0.1`](#ensemble_stripe---v101)
 - [`ensemble_camera` - `v0.0.1+1`](#ensemble_camera---v0011)
 - [`ensemble_chat` - `v0.0.1+1`](#ensemble_chat---v0011)
 - [`ensemble_file_manager` - `v0.0.1+1`](#ensemble_file_manager---v0011)
 - [`ensemble_bluetooth` - `v0.0.1+1`](#ensemble_bluetooth---v0011)
 - [`ensemble_connect` - `v0.0.1+1`](#ensemble_connect---v0011)
 - [`ensemble_network_info` - `v0.0.1+1`](#ensemble_network_info---v0011)
 - [`ensemble_deeplink` - `v0.0.1+1`](#ensemble_deeplink---v0011)

Packages with dependency updates only:

> Packages listed below depend on other packages in this workspace that have had changes. Their versions have been incremented to bump the minimum dependency versions of the packages they depend upon in this project.

 - `ensemble_auth` - `v1.0.1`
 - `ensemble_contacts` - `v0.0.1+1`
 - `ensemble_location` - `v0.0.1+1`
 - `ensemble_stripe` - `v1.0.1`
 - `ensemble_camera` - `v0.0.1+1`
 - `ensemble_chat` - `v0.0.1+1`
 - `ensemble_file_manager` - `v0.0.1+1`
 - `ensemble_bluetooth` - `v0.0.1+1`
 - `ensemble_connect` - `v0.0.1+1`
 - `ensemble_network_info` - `v0.0.1+1`
 - `ensemble_deeplink` - `v0.0.1+1`

---

#### `ensemble` - `v1.2.15`


## 2025-10-21

### Changes

---

Packages with breaking changes:

 - There are no breaking changes in this release.

Packages with other changes:

 - [`ensemble` - `v1.2.14`](#ensemble---v1214)
 - [`ensemble_chat` - `v0.0.1+1`](#ensemble_chat---v0011)
 - [`ensemble_auth` - `v1.0.1`](#ensemble_auth---v101)
 - [`ensemble_stripe` - `v1.0.1`](#ensemble_stripe---v101)
 - [`ensemble_file_manager` - `v0.0.1+1`](#ensemble_file_manager---v0011)
 - [`ensemble_contacts` - `v0.0.1+1`](#ensemble_contacts---v0011)
 - [`ensemble_location` - `v0.0.1+1`](#ensemble_location---v0011)
 - [`ensemble_bluetooth` - `v0.0.1+1`](#ensemble_bluetooth---v0011)
 - [`ensemble_connect` - `v0.0.1+1`](#ensemble_connect---v0011)
 - [`ensemble_deeplink` - `v0.0.1+1`](#ensemble_deeplink---v0011)
 - [`ensemble_camera` - `v0.0.1+1`](#ensemble_camera---v0011)
 - [`ensemble_network_info` - `v0.0.1+1`](#ensemble_network_info---v0011)

Packages with dependency updates only:

> Packages listed below depend on other packages in this workspace that have had changes. Their versions have been incremented to bump the minimum dependency versions of the packages they depend upon in this project.

 - `ensemble_chat` - `v0.0.1+1`
 - `ensemble_auth` - `v1.0.1`
 - `ensemble_stripe` - `v1.0.1`
 - `ensemble_file_manager` - `v0.0.1+1`
 - `ensemble_contacts` - `v0.0.1+1`
 - `ensemble_location` - `v0.0.1+1`
 - `ensemble_bluetooth` - `v0.0.1+1`
 - `ensemble_connect` - `v0.0.1+1`
 - `ensemble_deeplink` - `v0.0.1+1`
 - `ensemble_camera` - `v0.0.1+1`
 - `ensemble_network_info` - `v0.0.1+1`

---

#### `ensemble` - `v1.2.14`

 - [Feature] QR scanner module separation


## 2025-10-16

### Changes

---

Packages with breaking changes:

 - There are no breaking changes in this release.

Packages with other changes:

 - [`ensemble` - `v1.2.13`](#ensemble---v1213)
 - [`ensemble_stripe` - `v1.0.1`](#ensemble_stripe---v101)
 - [`ensemble_chat` - `v0.0.1+1`](#ensemble_chat---v0011)
 - [`ensemble_contacts` - `v0.0.1+1`](#ensemble_contacts---v0011)
 - [`ensemble_auth` - `v1.0.1`](#ensemble_auth---v101)
 - [`ensemble_camera` - `v0.0.1+1`](#ensemble_camera---v0011)
 - [`ensemble_location` - `v0.0.1+1`](#ensemble_location---v0011)
 - [`ensemble_file_manager` - `v0.0.1+1`](#ensemble_file_manager---v0011)
 - [`ensemble_connect` - `v0.0.1+1`](#ensemble_connect---v0011)
 - [`ensemble_bluetooth` - `v0.0.1+1`](#ensemble_bluetooth---v0011)
 - [`ensemble_deeplink` - `v0.0.1+1`](#ensemble_deeplink---v0011)
 - [`ensemble_network_info` - `v0.0.1+1`](#ensemble_network_info---v0011)

Packages with dependency updates only:

> Packages listed below depend on other packages in this workspace that have had changes. Their versions have been incremented to bump the minimum dependency versions of the packages they depend upon in this project.

 - `ensemble_stripe` - `v1.0.1`
 - `ensemble_chat` - `v0.0.1+1`
 - `ensemble_contacts` - `v0.0.1+1`
 - `ensemble_auth` - `v1.0.1`
 - `ensemble_camera` - `v0.0.1+1`
 - `ensemble_location` - `v0.0.1+1`
 - `ensemble_file_manager` - `v0.0.1+1`
 - `ensemble_connect` - `v0.0.1+1`
 - `ensemble_bluetooth` - `v0.0.1+1`
 - `ensemble_deeplink` - `v0.0.1+1`
 - `ensemble_network_info` - `v0.0.1+1`

---

#### `ensemble` - `v1.2.13`


## 2025-10-10

### Changes

---

Packages with breaking changes:

 - There are no breaking changes in this release.

Packages with other changes:

 - [`ensemble` - `v1.2.12`](#ensemble---v1212)
 - [`ensemble_stripe` - `v1.0.1`](#ensemble_stripe---v101)
 - [`ensemble_chat` - `v0.0.1+1`](#ensemble_chat---v0011)
 - [`ensemble_auth` - `v1.0.1`](#ensemble_auth---v101)
 - [`ensemble_contacts` - `v0.0.1+1`](#ensemble_contacts---v0011)
 - [`ensemble_camera` - `v0.0.1+1`](#ensemble_camera---v0011)
 - [`ensemble_location` - `v0.0.1+1`](#ensemble_location---v0011)
 - [`ensemble_bluetooth` - `v0.0.1+1`](#ensemble_bluetooth---v0011)
 - [`ensemble_file_manager` - `v0.0.1+1`](#ensemble_file_manager---v0011)
 - [`ensemble_network_info` - `v0.0.1+1`](#ensemble_network_info---v0011)
 - [`ensemble_connect` - `v0.0.1+1`](#ensemble_connect---v0011)
 - [`ensemble_deeplink` - `v0.0.1+1`](#ensemble_deeplink---v0011)

Packages with dependency updates only:

> Packages listed below depend on other packages in this workspace that have had changes. Their versions have been incremented to bump the minimum dependency versions of the packages they depend upon in this project.

 - `ensemble_stripe` - `v1.0.1`
 - `ensemble_chat` - `v0.0.1+1`
 - `ensemble_auth` - `v1.0.1`
 - `ensemble_contacts` - `v0.0.1+1`
 - `ensemble_camera` - `v0.0.1+1`
 - `ensemble_location` - `v0.0.1+1`
 - `ensemble_bluetooth` - `v0.0.1+1`
 - `ensemble_file_manager` - `v0.0.1+1`
 - `ensemble_network_info` - `v0.0.1+1`
 - `ensemble_connect` - `v0.0.1+1`
 - `ensemble_deeplink` - `v0.0.1+1`

---

#### `ensemble` - `v1.2.12`


## 2025-10-08

### Changes

---

Packages with breaking changes:

 - There are no breaking changes in this release.

Packages with other changes:

 - [`ensemble` - `v1.2.11`](#ensemble---v1211)
 - [`ensemble_stripe` - `v1.0.1`](#ensemble_stripe---v101)
 - [`ensemble_chat` - `v0.0.1+1`](#ensemble_chat---v0011)
 - [`ensemble_auth` - `v1.0.1`](#ensemble_auth---v101)
 - [`ensemble_file_manager` - `v0.0.1+1`](#ensemble_file_manager---v0011)
 - [`ensemble_network_info` - `v0.0.1+1`](#ensemble_network_info---v0011)
 - [`ensemble_camera` - `v0.0.1+1`](#ensemble_camera---v0011)
 - [`ensemble_contacts` - `v0.0.1+1`](#ensemble_contacts---v0011)
 - [`ensemble_bluetooth` - `v0.0.1+1`](#ensemble_bluetooth---v0011)
 - [`ensemble_location` - `v0.0.1+1`](#ensemble_location---v0011)
 - [`ensemble_connect` - `v0.0.1+1`](#ensemble_connect---v0011)
 - [`ensemble_deeplink` - `v0.0.1+1`](#ensemble_deeplink---v0011)

Packages with dependency updates only:

> Packages listed below depend on other packages in this workspace that have had changes. Their versions have been incremented to bump the minimum dependency versions of the packages they depend upon in this project.

 - `ensemble_stripe` - `v1.0.1`
 - `ensemble_chat` - `v0.0.1+1`
 - `ensemble_auth` - `v1.0.1`
 - `ensemble_file_manager` - `v0.0.1+1`
 - `ensemble_network_info` - `v0.0.1+1`
 - `ensemble_camera` - `v0.0.1+1`
 - `ensemble_contacts` - `v0.0.1+1`
 - `ensemble_bluetooth` - `v0.0.1+1`
 - `ensemble_location` - `v0.0.1+1`
 - `ensemble_connect` - `v0.0.1+1`
 - `ensemble_deeplink` - `v0.0.1+1`

---

#### `ensemble` - `v1.2.11`


## 2025-10-07

### Changes

---

Packages with breaking changes:

 - There are no breaking changes in this release.

Packages with other changes:

 - [`ensemble` - `v1.2.10`](#ensemble---v1210)
 - [`ensemble_chat` - `v0.0.1+1`](#ensemble_chat---v0011)
 - [`ensemble_auth` - `v1.0.1`](#ensemble_auth---v101)
 - [`ensemble_stripe` - `v1.0.1`](#ensemble_stripe---v101)
 - [`ensemble_location` - `v0.0.1+1`](#ensemble_location---v0011)
 - [`ensemble_file_manager` - `v0.0.1+1`](#ensemble_file_manager---v0011)
 - [`ensemble_bluetooth` - `v0.0.1+1`](#ensemble_bluetooth---v0011)
 - [`ensemble_deeplink` - `v0.0.1+1`](#ensemble_deeplink---v0011)
 - [`ensemble_camera` - `v0.0.1+1`](#ensemble_camera---v0011)
 - [`ensemble_contacts` - `v0.0.1+1`](#ensemble_contacts---v0011)
 - [`ensemble_connect` - `v0.0.1+1`](#ensemble_connect---v0011)
 - [`ensemble_network_info` - `v0.0.1+1`](#ensemble_network_info---v0011)

Packages with dependency updates only:

> Packages listed below depend on other packages in this workspace that have had changes. Their versions have been incremented to bump the minimum dependency versions of the packages they depend upon in this project.

 - `ensemble_chat` - `v0.0.1+1`
 - `ensemble_auth` - `v1.0.1`
 - `ensemble_stripe` - `v1.0.1`
 - `ensemble_location` - `v0.0.1+1`
 - `ensemble_file_manager` - `v0.0.1+1`
 - `ensemble_bluetooth` - `v0.0.1+1`
 - `ensemble_deeplink` - `v0.0.1+1`
 - `ensemble_camera` - `v0.0.1+1`
 - `ensemble_contacts` - `v0.0.1+1`
 - `ensemble_connect` - `v0.0.1+1`
 - `ensemble_network_info` - `v0.0.1+1`

---

#### `ensemble` - `v1.2.10`

 - **FEAT**: load secrets from .env.secrets file in SecretsStore class. ([16adc60b](https://github.com/ensembleUI/ensemble/commit/16adc60bb426a9a71e146d986d4332107dc4f388))
 - **FEAT**: enhance secrets management by loading from .env.secrets file and refactor getSecrets method in CdnDefinitionProvider. ([2278ce84](https://github.com/ensembleUI/ensemble/commit/2278ce849745495d1c0f0fdae9f96e86624968c8))


## 2025-10-06

### Changes

---

Packages with breaking changes:

 - There are no breaking changes in this release.

Packages with other changes:

 - [`ensemble` - `v1.2.9`](#ensemble---v129)
 - [`ensemble_stripe` - `v1.0.1`](#ensemble_stripe---v101)
 - [`ensemble_chat` - `v0.0.1+1`](#ensemble_chat---v0011)
 - [`ensemble_camera` - `v0.0.1+1`](#ensemble_camera---v0011)
 - [`ensemble_auth` - `v1.0.1`](#ensemble_auth---v101)
 - [`ensemble_location` - `v0.0.1+1`](#ensemble_location---v0011)
 - [`ensemble_contacts` - `v0.0.1+1`](#ensemble_contacts---v0011)
 - [`ensemble_file_manager` - `v0.0.1+1`](#ensemble_file_manager---v0011)
 - [`ensemble_bluetooth` - `v0.0.1+1`](#ensemble_bluetooth---v0011)
 - [`ensemble_connect` - `v0.0.1+1`](#ensemble_connect---v0011)
 - [`ensemble_deeplink` - `v0.0.1+1`](#ensemble_deeplink---v0011)
 - [`ensemble_network_info` - `v0.0.1+1`](#ensemble_network_info---v0011)

Packages with dependency updates only:

> Packages listed below depend on other packages in this workspace that have had changes. Their versions have been incremented to bump the minimum dependency versions of the packages they depend upon in this project.

 - `ensemble_stripe` - `v1.0.1`
 - `ensemble_chat` - `v0.0.1+1`
 - `ensemble_camera` - `v0.0.1+1`
 - `ensemble_auth` - `v1.0.1`
 - `ensemble_location` - `v0.0.1+1`
 - `ensemble_contacts` - `v0.0.1+1`
 - `ensemble_file_manager` - `v0.0.1+1`
 - `ensemble_bluetooth` - `v0.0.1+1`
 - `ensemble_connect` - `v0.0.1+1`
 - `ensemble_deeplink` - `v0.0.1+1`
 - `ensemble_network_info` - `v0.0.1+1`

---

#### `ensemble` - `v1.2.9`

 - **FIX**: homeScreen mapping for CDN provider. ([d333c165](https://github.com/ensembleUI/ensemble/commit/d333c165f43f8c68dc838fd1a9acfa5041b05b51))
 - **FIX**: updated the ensemble artifacts logic to have presistent storage. ([bd9b5957](https://github.com/ensembleUI/ensemble/commit/bd9b5957fb85c2f6cada8243b25dc499b6f8bc2d))


## 2025-10-01

### Changes

---

Packages with breaking changes:

 - There are no breaking changes in this release.

Packages with other changes:

 - [`ensemble` - `v1.2.8`](#ensemble---v128)
 - [`ensemble_stripe` - `v1.0.1`](#ensemble_stripe---v101)
 - [`ensemble_auth` - `v1.0.1`](#ensemble_auth---v101)
 - [`ensemble_location` - `v0.0.1+1`](#ensemble_location---v0011)
 - [`ensemble_contacts` - `v0.0.1+1`](#ensemble_contacts---v0011)
 - [`ensemble_chat` - `v0.0.1+1`](#ensemble_chat---v0011)
 - [`ensemble_camera` - `v0.0.1+1`](#ensemble_camera---v0011)
 - [`ensemble_file_manager` - `v0.0.1+1`](#ensemble_file_manager---v0011)
 - [`ensemble_bluetooth` - `v0.0.1+1`](#ensemble_bluetooth---v0011)
 - [`ensemble_connect` - `v0.0.1+1`](#ensemble_connect---v0011)
 - [`ensemble_deeplink` - `v0.0.1+1`](#ensemble_deeplink---v0011)
 - [`ensemble_network_info` - `v0.0.1+1`](#ensemble_network_info---v0011)

Packages with dependency updates only:

> Packages listed below depend on other packages in this workspace that have had changes. Their versions have been incremented to bump the minimum dependency versions of the packages they depend upon in this project.

 - `ensemble_stripe` - `v1.0.1`
 - `ensemble_auth` - `v1.0.1`
 - `ensemble_location` - `v0.0.1+1`
 - `ensemble_contacts` - `v0.0.1+1`
 - `ensemble_chat` - `v0.0.1+1`
 - `ensemble_camera` - `v0.0.1+1`
 - `ensemble_file_manager` - `v0.0.1+1`
 - `ensemble_bluetooth` - `v0.0.1+1`
 - `ensemble_connect` - `v0.0.1+1`
 - `ensemble_deeplink` - `v0.0.1+1`
 - `ensemble_network_info` - `v0.0.1+1`

---

#### `ensemble` - `v1.2.8`

 - **REFACTOR**: enhance navigation logic by evaluating payloads and improving menu item visibility handling. ([9992099b](https://github.com/ensembleUI/ensemble/commit/9992099b36504db84662eb7e2c4e51157b78d105))
 - **REFACTOR**: update color handling in various widget files to use withValues for opacity adjustments. ([47affb3a](https://github.com/ensembleUI/ensemble/commit/47affb3a3b8e84c092c9d912b85ed8987b828e19))
 - **REFACTOR**: update color handling in widget files to use withValues for opacity adjustments. ([562d8e9e](https://github.com/ensembleUI/ensemble/commit/562d8e9e5247d56362a783f6752a3c801016d1a6))
 - **REFACTOR**: replace MaterialState with WidgetState in theme and widget files for improved state management. ([77ece02f](https://github.com/ensembleUI/ensemble/commit/77ece02fecf121320e5f62e042ec993e5f7fd178))
 - **REFACTOR**: streamline caching mechanism in CdnDefinitionProvider by consolidating persistent cache keys and improving state management. ([9be858b0](https://github.com/ensembleUI/ensemble/commit/9be858b0265fc8c197c08d61d269b9bfdbd7a3ce))


## 2025-09-28

### Changes

---

Packages with breaking changes:

 - There are no breaking changes in this release.

Packages with other changes:

 - [`ensemble` - `v1.2.7`](#ensemble---v127)
 - [`ensemble_stripe` - `v1.0.1`](#ensemble_stripe---v101)
 - [`ensemble_chat` - `v0.0.1+1`](#ensemble_chat---v0011)
 - [`ensemble_camera` - `v0.0.1+1`](#ensemble_camera---v0011)
 - [`ensemble_location` - `v0.0.1+1`](#ensemble_location---v0011)
 - [`ensemble_file_manager` - `v0.0.1+1`](#ensemble_file_manager---v0011)
 - [`ensemble_network_info` - `v0.0.1+1`](#ensemble_network_info---v0011)
 - [`ensemble_contacts` - `v0.0.1+1`](#ensemble_contacts---v0011)
 - [`ensemble_deeplink` - `v0.0.1+1`](#ensemble_deeplink---v0011)
 - [`ensemble_bluetooth` - `v0.0.1+1`](#ensemble_bluetooth---v0011)
 - [`ensemble_connect` - `v0.0.1+1`](#ensemble_connect---v0011)
 - [`ensemble_auth` - `v1.0.1`](#ensemble_auth---v101)

Packages with dependency updates only:

> Packages listed below depend on other packages in this workspace that have had changes. Their versions have been incremented to bump the minimum dependency versions of the packages they depend upon in this project.

 - `ensemble_stripe` - `v1.0.1`
 - `ensemble_chat` - `v0.0.1+1`
 - `ensemble_camera` - `v0.0.1+1`
 - `ensemble_location` - `v0.0.1+1`
 - `ensemble_file_manager` - `v0.0.1+1`
 - `ensemble_network_info` - `v0.0.1+1`
 - `ensemble_contacts` - `v0.0.1+1`
 - `ensemble_deeplink` - `v0.0.1+1`
 - `ensemble_bluetooth` - `v0.0.1+1`
 - `ensemble_connect` - `v0.0.1+1`
 - `ensemble_auth` - `v1.0.1`

---

#### `ensemble` - `v1.2.7`

 - **REFACTOR**: update CdnDefinitionProvider documentation and clean up comment formatting for improved readability. ([59ae2e98](https://github.com/ensembleUI/ensemble/commit/59ae2e98ffae67e1e3d7d638d9c6fb8a3056a33e))
 - **REFACTOR**: enhance CdnDefinitionProvider by improving error messages, simplifying asset parsing, and refining translation handling. ([f58353c9](https://github.com/ensembleUI/ensemble/commit/f58353c960eedd8eeb1f1edbe14492c54acbc59a))
 - **REFACTOR**: update CdnDefinitionProvider to use a base URL and improve URL construction; change configuration to support CDN hosting. ([3c783cb5](https://github.com/ensembleUI/ensemble/commit/3c783cb5004a2123a8f8e448e30665fd6efa7038))
 - **REFACTOR**: update _parseTheme method to accept a Map and improve theme data handling. ([86110ff9](https://github.com/ensembleUI/ensemble/commit/86110ff9e619e88765b04a31cde0fab2683f0b0e))
 - **REFACTOR**: simplify lastUpdatedAt extraction in CdnDefinitionProvider. ([83f34d09](https://github.com/ensembleUI/ensemble/commit/83f34d097632009811482a2bae70902e991f3d37))
 - **FEAT**: implement XChaCha20-Poly1305 decryption for secrets in CdnDefinitionProvider, enhancing security and payload handling. ([94ec0b19](https://github.com/ensembleUI/ensemble/commit/94ec0b1905ae903d83618c50a828238ba65f6a05))
 - **FEAT**: add CDN definition provider. ([c1746d87](https://github.com/ensembleUI/ensemble/commit/c1746d87bd7886a6a20a087f772c5a5efd363804))


## 2025-09-22

### Changes

---

Packages with breaking changes:

 - There are no breaking changes in this release.

Packages with other changes:

 - [`ensemble` - `v1.2.6`](#ensemble---v126)
 - [`ensemble_chat` - `v0.0.1+1`](#ensemble_chat---v0011)
 - [`ensemble_stripe` - `v1.0.1`](#ensemble_stripe---v101)
 - [`ensemble_contacts` - `v0.0.1+1`](#ensemble_contacts---v0011)
 - [`ensemble_connect` - `v0.0.1+1`](#ensemble_connect---v0011)
 - [`ensemble_camera` - `v0.0.1+1`](#ensemble_camera---v0011)
 - [`ensemble_auth` - `v1.0.1`](#ensemble_auth---v101)
 - [`ensemble_location` - `v0.0.1+1`](#ensemble_location---v0011)
 - [`ensemble_file_manager` - `v0.0.1+1`](#ensemble_file_manager---v0011)
 - [`ensemble_bluetooth` - `v0.0.1+1`](#ensemble_bluetooth---v0011)
 - [`ensemble_network_info` - `v0.0.1+1`](#ensemble_network_info---v0011)
 - [`ensemble_deeplink` - `v0.0.1+1`](#ensemble_deeplink---v0011)

Packages with dependency updates only:

> Packages listed below depend on other packages in this workspace that have had changes. Their versions have been incremented to bump the minimum dependency versions of the packages they depend upon in this project.

 - `ensemble_chat` - `v0.0.1+1`
 - `ensemble_stripe` - `v1.0.1`
 - `ensemble_contacts` - `v0.0.1+1`
 - `ensemble_connect` - `v0.0.1+1`
 - `ensemble_camera` - `v0.0.1+1`
 - `ensemble_auth` - `v1.0.1`
 - `ensemble_location` - `v0.0.1+1`
 - `ensemble_file_manager` - `v0.0.1+1`
 - `ensemble_bluetooth` - `v0.0.1+1`
 - `ensemble_network_info` - `v0.0.1+1`
 - `ensemble_deeplink` - `v0.0.1+1`

---

#### `ensemble` - `v1.2.6`

 - **FIX**: converted Date objects to Timestamps. ([f59d69d3](https://github.com/ensembleUI/ensemble/commit/f59d69d37154e82a7e195275def76c0f69b19da9))
 - **FEAT**: added firebase analytics rest of unsupported functions. ([04f34898](https://github.com/ensembleUI/ensemble/commit/04f34898dd4a033a130084c0656b769de99e20f1))


## 2025-09-05

### Changes

---

Packages with breaking changes:

 - There are no breaking changes in this release.

Packages with other changes:

 - [`ensemble` - `v1.2.5`](#ensemble---v125)
 - [`ensemble_stripe` - `v1.0.1`](#ensemble_stripe---v101)
 - [`ensemble_chat` - `v0.0.1+1`](#ensemble_chat---v0011)
 - [`ensemble_auth` - `v1.0.1`](#ensemble_auth---v101)
 - [`ensemble_camera` - `v0.0.1+1`](#ensemble_camera---v0011)
 - [`ensemble_location` - `v0.0.1+1`](#ensemble_location---v0011)
 - [`ensemble_connect` - `v0.0.1+1`](#ensemble_connect---v0011)
 - [`ensemble_file_manager` - `v0.0.1+1`](#ensemble_file_manager---v0011)
 - [`ensemble_bluetooth` - `v0.0.1+1`](#ensemble_bluetooth---v0011)
 - [`ensemble_contacts` - `v0.0.1+1`](#ensemble_contacts---v0011)
 - [`ensemble_network_info` - `v0.0.1+1`](#ensemble_network_info---v0011)
 - [`ensemble_deeplink` - `v0.0.1+1`](#ensemble_deeplink---v0011)

Packages with dependency updates only:

> Packages listed below depend on other packages in this workspace that have had changes. Their versions have been incremented to bump the minimum dependency versions of the packages they depend upon in this project.

 - `ensemble_stripe` - `v1.0.1`
 - `ensemble_chat` - `v0.0.1+1`
 - `ensemble_auth` - `v1.0.1`
 - `ensemble_camera` - `v0.0.1+1`
 - `ensemble_location` - `v0.0.1+1`
 - `ensemble_connect` - `v0.0.1+1`
 - `ensemble_file_manager` - `v0.0.1+1`
 - `ensemble_bluetooth` - `v0.0.1+1`
 - `ensemble_contacts` - `v0.0.1+1`
 - `ensemble_network_info` - `v0.0.1+1`
 - `ensemble_deeplink` - `v0.0.1+1`

---

#### `ensemble` - `v1.2.5`

 - **FIX**: storage updates to page group as well. ([ab6e3c61](https://github.com/ensembleUI/ensemble/commit/ab6e3c613e4e33b7f5f12fe2c4cb517c75cba25c))


## 2025-08-27

### Changes

---

Packages with breaking changes:

 - There are no breaking changes in this release.

Packages with other changes:

 - [`ensemble` - `v1.2.4`](#ensemble---v124)
 - [`ensemble_auth` - `v1.0.1`](#ensemble_auth---v101)
 - [`ensemble_camera` - `v0.0.1+1`](#ensemble_camera---v0011)
 - [`ensemble_contacts` - `v0.0.1+1`](#ensemble_contacts---v0011)
 - [`ensemble_chat` - `v0.0.1+1`](#ensemble_chat---v0011)
 - [`ensemble_connect` - `v0.0.1+1`](#ensemble_connect---v0011)
 - [`ensemble_file_manager` - `v0.0.1+1`](#ensemble_file_manager---v0011)
 - [`ensemble_stripe` - `v1.0.1`](#ensemble_stripe---v101)
 - [`ensemble_network_info` - `v0.0.1+1`](#ensemble_network_info---v0011)
 - [`ensemble_deeplink` - `v0.0.1+1`](#ensemble_deeplink---v0011)
 - [`ensemble_location` - `v0.0.1+1`](#ensemble_location---v0011)
 - [`ensemble_bluetooth` - `v0.0.1+1`](#ensemble_bluetooth---v0011)

Packages with dependency updates only:

> Packages listed below depend on other packages in this workspace that have had changes. Their versions have been incremented to bump the minimum dependency versions of the packages they depend upon in this project.

 - `ensemble_auth` - `v1.0.1`
 - `ensemble_camera` - `v0.0.1+1`
 - `ensemble_contacts` - `v0.0.1+1`
 - `ensemble_chat` - `v0.0.1+1`
 - `ensemble_connect` - `v0.0.1+1`
 - `ensemble_file_manager` - `v0.0.1+1`
 - `ensemble_stripe` - `v1.0.1`
 - `ensemble_network_info` - `v0.0.1+1`
 - `ensemble_deeplink` - `v0.0.1+1`
 - `ensemble_location` - `v0.0.1+1`
 - `ensemble_bluetooth` - `v0.0.1+1`

---

#### `ensemble` - `v1.2.4`

 - **FEAT**(page): add collapsible header support and dynamic title bar height updates. ([d35eba01](https://github.com/ensembleUI/ensemble/commit/d35eba015c0a26429aa4201504bed7c686ed096b))


## 2025-08-21

### Changes

---

Packages with breaking changes:

 - There are no breaking changes in this release.

Packages with other changes:

 - [`ensemble` - `v1.2.3`](#ensemble---v123)
 - [`ensemble_chat` - `v0.0.1+1`](#ensemble_chat---v0011)
 - [`ensemble_stripe` - `v1.0.1`](#ensemble_stripe---v101)
 - [`ensemble_camera` - `v0.0.1+1`](#ensemble_camera---v0011)
 - [`ensemble_file_manager` - `v0.0.1+1`](#ensemble_file_manager---v0011)
 - [`ensemble_contacts` - `v0.0.1+1`](#ensemble_contacts---v0011)
 - [`ensemble_auth` - `v1.0.1`](#ensemble_auth---v101)
 - [`ensemble_bluetooth` - `v0.0.1+1`](#ensemble_bluetooth---v0011)
 - [`ensemble_location` - `v0.0.1+1`](#ensemble_location---v0011)
 - [`ensemble_connect` - `v0.0.1+1`](#ensemble_connect---v0011)
 - [`ensemble_deeplink` - `v0.0.1+1`](#ensemble_deeplink---v0011)
 - [`ensemble_network_info` - `v0.0.1+1`](#ensemble_network_info---v0011)

Packages with dependency updates only:

> Packages listed below depend on other packages in this workspace that have had changes. Their versions have been incremented to bump the minimum dependency versions of the packages they depend upon in this project.

 - `ensemble_chat` - `v0.0.1+1`
 - `ensemble_stripe` - `v1.0.1`
 - `ensemble_camera` - `v0.0.1+1`
 - `ensemble_file_manager` - `v0.0.1+1`
 - `ensemble_contacts` - `v0.0.1+1`
 - `ensemble_auth` - `v1.0.1`
 - `ensemble_bluetooth` - `v0.0.1+1`
 - `ensemble_location` - `v0.0.1+1`
 - `ensemble_connect` - `v0.0.1+1`
 - `ensemble_deeplink` - `v0.0.1+1`
 - `ensemble_network_info` - `v0.0.1+1`

---

#### `ensemble` - `v1.2.3`

 - **FIX**(page-group): notify selected page on ViewGroup resume. ([ff4cbfc4](https://github.com/ensembleUI/ensemble/commit/ff4cbfc4321635db54cf70bfc4650005fb9aa1de))


## 2025-08-20

### Changes

---

Packages with breaking changes:

 - There are no breaking changes in this release.

Packages with other changes:

 - [`ensemble` - `v1.2.2`](#ensemble---v122)
 - [`ensemble_file_manager` - `v0.0.1+1`](#ensemble_file_manager---v0011)
 - [`ensemble_network_info` - `v0.0.1+1`](#ensemble_network_info---v0011)
 - [`ensemble_stripe` - `v1.0.1`](#ensemble_stripe---v101)
 - [`ensemble_auth` - `v1.0.1`](#ensemble_auth---v101)
 - [`ensemble_location` - `v0.0.1+1`](#ensemble_location---v0011)
 - [`ensemble_bluetooth` - `v0.0.1+1`](#ensemble_bluetooth---v0011)
 - [`ensemble_contacts` - `v0.0.1+1`](#ensemble_contacts---v0011)
 - [`ensemble_chat` - `v0.0.1+1`](#ensemble_chat---v0011)
 - [`ensemble_camera` - `v0.0.1+1`](#ensemble_camera---v0011)
 - [`ensemble_deeplink` - `v0.0.1+1`](#ensemble_deeplink---v0011)
 - [`ensemble_connect` - `v0.0.1+1`](#ensemble_connect---v0011)

Packages with dependency updates only:

> Packages listed below depend on other packages in this workspace that have had changes. Their versions have been incremented to bump the minimum dependency versions of the packages they depend upon in this project.

 - `ensemble_file_manager` - `v0.0.1+1`
 - `ensemble_network_info` - `v0.0.1+1`
 - `ensemble_stripe` - `v1.0.1`
 - `ensemble_auth` - `v1.0.1`
 - `ensemble_location` - `v0.0.1+1`
 - `ensemble_bluetooth` - `v0.0.1+1`
 - `ensemble_contacts` - `v0.0.1+1`
 - `ensemble_chat` - `v0.0.1+1`
 - `ensemble_camera` - `v0.0.1+1`
 - `ensemble_deeplink` - `v0.0.1+1`
 - `ensemble_connect` - `v0.0.1+1`

---

#### `ensemble` - `v1.2.2`


## 2025-08-19

### Changes

---

Packages with breaking changes:

 - There are no breaking changes in this release.

Packages with other changes:

 - [`ensemble` - `v1.2.1`](#ensemble---v121)
 - [`ensemble_auth` - `v1.0.1`](#ensemble_auth---v101)
 - [`ensemble_location` - `v0.0.1+1`](#ensemble_location---v0011)
 - [`ensemble_bluetooth` - `v0.0.1+1`](#ensemble_bluetooth---v0011)
 - [`ensemble_connect` - `v0.0.1+1`](#ensemble_connect---v0011)
 - [`ensemble_contacts` - `v0.0.1+1`](#ensemble_contacts---v0011)
 - [`ensemble_file_manager` - `v0.0.1+1`](#ensemble_file_manager---v0011)
 - [`ensemble_camera` - `v0.0.1+1`](#ensemble_camera---v0011)
 - [`ensemble_stripe` - `v1.0.1`](#ensemble_stripe---v101)
 - [`ensemble_chat` - `v0.0.1+1`](#ensemble_chat---v0011)
 - [`ensemble_deeplink` - `v0.0.1+1`](#ensemble_deeplink---v0011)
 - [`ensemble_network_info` - `v0.0.1+1`](#ensemble_network_info---v0011)

Packages with dependency updates only:

> Packages listed below depend on other packages in this workspace that have had changes. Their versions have been incremented to bump the minimum dependency versions of the packages they depend upon in this project.

 - `ensemble_auth` - `v1.0.1`
 - `ensemble_location` - `v0.0.1+1`
 - `ensemble_bluetooth` - `v0.0.1+1`
 - `ensemble_connect` - `v0.0.1+1`
 - `ensemble_contacts` - `v0.0.1+1`
 - `ensemble_file_manager` - `v0.0.1+1`
 - `ensemble_camera` - `v0.0.1+1`
 - `ensemble_stripe` - `v1.0.1`
 - `ensemble_chat` - `v0.0.1+1`
 - `ensemble_deeplink` - `v0.0.1+1`
 - `ensemble_network_info` - `v0.0.1+1`

---

#### `ensemble` - `v1.2.1`

 - **FIX**: correct typo in calendar widget tooltip property. ([dc6d7312](https://github.com/ensembleUI/ensemble/commit/dc6d7312fe0712f41b81dd3c0888215146c6d173))


## 2025-08-15

### Changes

---

Packages with breaking changes:

 - There are no breaking changes in this release.

Packages with other changes:

 - [`ensemble` - `v1.2.0`](#ensemble---v120)
 - [`ensemble_stripe` - `v1.0.1`](#ensemble_stripe---v101)
 - [`ensemble_chat` - `v0.0.1+1`](#ensemble_chat---v0011)
 - [`ensemble_camera` - `v0.0.1+1`](#ensemble_camera---v0011)
 - [`ensemble_auth` - `v1.0.1`](#ensemble_auth---v101)
 - [`ensemble_location` - `v0.0.1+1`](#ensemble_location---v0011)
 - [`ensemble_contacts` - `v0.0.1+1`](#ensemble_contacts---v0011)
 - [`ensemble_file_manager` - `v0.0.1+1`](#ensemble_file_manager---v0011)
 - [`ensemble_bluetooth` - `v0.0.1+1`](#ensemble_bluetooth---v0011)
 - [`ensemble_connect` - `v0.0.1+1`](#ensemble_connect---v0011)
 - [`ensemble_deeplink` - `v0.0.1+1`](#ensemble_deeplink---v0011)
 - [`ensemble_network_info` - `v0.0.1+1`](#ensemble_network_info---v0011)

Packages with dependency updates only:

> Packages listed below depend on other packages in this workspace that have had changes. Their versions have been incremented to bump the minimum dependency versions of the packages they depend upon in this project.

 - `ensemble_stripe` - `v1.0.1`
 - `ensemble_chat` - `v0.0.1+1`
 - `ensemble_camera` - `v0.0.1+1`
 - `ensemble_auth` - `v1.0.1`
 - `ensemble_location` - `v0.0.1+1`
 - `ensemble_contacts` - `v0.0.1+1`
 - `ensemble_file_manager` - `v0.0.1+1`
 - `ensemble_bluetooth` - `v0.0.1+1`
 - `ensemble_connect` - `v0.0.1+1`
 - `ensemble_deeplink` - `v0.0.1+1`
 - `ensemble_network_info` - `v0.0.1+1`

---

#### `ensemble` - `v1.2.0`

 - **FEAT**(widget): enhance semantics label retrieval logic. ([7ddb5d55](https://github.com/ensembleUI/ensemble/commit/7ddb5d55634fe7aa0c4a3000671e37dc8f9b9e73))


## 2025-08-07

### Changes

---

Packages with breaking changes:

 - There are no breaking changes in this release.

Packages with other changes:

 - [`ensemble` - `v1.1.80`](#ensemble---v1180)
 - [`ensemble_stripe` - `v1.0.1`](#ensemble_stripe---v101)
 - [`ensemble_chat` - `v0.0.1+1`](#ensemble_chat---v0011)
 - [`ensemble_auth` - `v1.0.1`](#ensemble_auth---v101)
 - [`ensemble_camera` - `v0.0.1+1`](#ensemble_camera---v0011)
 - [`ensemble_location` - `v0.0.1+1`](#ensemble_location---v0011)
 - [`ensemble_contacts` - `v0.0.1+1`](#ensemble_contacts---v0011)
 - [`ensemble_bluetooth` - `v0.0.1+1`](#ensemble_bluetooth---v0011)
 - [`ensemble_connect` - `v0.0.1+1`](#ensemble_connect---v0011)
 - [`ensemble_deeplink` - `v0.0.1+1`](#ensemble_deeplink---v0011)
 - [`ensemble_network_info` - `v0.0.1+1`](#ensemble_network_info---v0011)
 - [`ensemble_file_manager` - `v0.0.1+1`](#ensemble_file_manager---v0011)

Packages with dependency updates only:

> Packages listed below depend on other packages in this workspace that have had changes. Their versions have been incremented to bump the minimum dependency versions of the packages they depend upon in this project.

 - `ensemble_stripe` - `v1.0.1`
 - `ensemble_chat` - `v0.0.1+1`
 - `ensemble_auth` - `v1.0.1`
 - `ensemble_camera` - `v0.0.1+1`
 - `ensemble_location` - `v0.0.1+1`
 - `ensemble_contacts` - `v0.0.1+1`
 - `ensemble_bluetooth` - `v0.0.1+1`
 - `ensemble_connect` - `v0.0.1+1`
 - `ensemble_deeplink` - `v0.0.1+1`
 - `ensemble_network_info` - `v0.0.1+1`
 - `ensemble_file_manager` - `v0.0.1+1`

---

#### `ensemble` - `v1.1.80`

 - Bump "ensemble" to `1.1.80`.


## 2025-08-05

### Changes

---

Packages with breaking changes:

 - There are no breaking changes in this release.

Packages with other changes:

 - [`ensemble` - `v1.1.79`](#ensemble---v1179)
 - [`ensemble_stripe` - `v1.0.1`](#ensemble_stripe---v101)
 - [`ensemble_chat` - `v0.0.1+1`](#ensemble_chat---v0011)
 - [`ensemble_camera` - `v0.0.1+1`](#ensemble_camera---v0011)
 - [`ensemble_location` - `v0.0.1+1`](#ensemble_location---v0011)
 - [`ensemble_file_manager` - `v0.0.1+1`](#ensemble_file_manager---v0011)
 - [`ensemble_network_info` - `v0.0.1+1`](#ensemble_network_info---v0011)
 - [`ensemble_auth` - `v1.0.1`](#ensemble_auth---v101)
 - [`ensemble_contacts` - `v0.0.1+1`](#ensemble_contacts---v0011)
 - [`ensemble_bluetooth` - `v0.0.1+1`](#ensemble_bluetooth---v0011)
 - [`ensemble_connect` - `v0.0.1+1`](#ensemble_connect---v0011)
 - [`ensemble_deeplink` - `v0.0.1+1`](#ensemble_deeplink---v0011)

Packages with dependency updates only:

> Packages listed below depend on other packages in this workspace that have had changes. Their versions have been incremented to bump the minimum dependency versions of the packages they depend upon in this project.

 - `ensemble_stripe` - `v1.0.1`
 - `ensemble_chat` - `v0.0.1+1`
 - `ensemble_camera` - `v0.0.1+1`
 - `ensemble_location` - `v0.0.1+1`
 - `ensemble_file_manager` - `v0.0.1+1`
 - `ensemble_network_info` - `v0.0.1+1`
 - `ensemble_auth` - `v1.0.1`
 - `ensemble_contacts` - `v0.0.1+1`
 - `ensemble_bluetooth` - `v0.0.1+1`
 - `ensemble_connect` - `v0.0.1+1`
 - `ensemble_deeplink` - `v0.0.1+1`

---

#### `ensemble` - `v1.1.79`

 - **FIX**: evaluating the saveFile action properties. ([dedb9658](https://github.com/ensembleUI/ensemble/commit/dedb9658a8ba16c443de6abce0f3130256f19ad9))


## 2025-07-31

### Changes

---

Packages with breaking changes:

 - There are no breaking changes in this release.

Packages with other changes:

 - [`ensemble` - `v1.1.78`](#ensemble---v1178)
 - [`ensemble_chat` - `v0.0.1+1`](#ensemble_chat---v0011)
 - [`ensemble_stripe` - `v1.0.1`](#ensemble_stripe---v101)
 - [`ensemble_location` - `v0.0.1+1`](#ensemble_location---v0011)
 - [`ensemble_auth` - `v1.0.1`](#ensemble_auth---v101)
 - [`ensemble_contacts` - `v0.0.1+1`](#ensemble_contacts---v0011)
 - [`ensemble_camera` - `v0.0.1+1`](#ensemble_camera---v0011)
 - [`ensemble_file_manager` - `v0.0.1+1`](#ensemble_file_manager---v0011)
 - [`ensemble_bluetooth` - `v0.0.1+1`](#ensemble_bluetooth---v0011)
 - [`ensemble_connect` - `v0.0.1+1`](#ensemble_connect---v0011)
 - [`ensemble_deeplink` - `v0.0.1+1`](#ensemble_deeplink---v0011)
 - [`ensemble_network_info` - `v0.0.1+1`](#ensemble_network_info---v0011)

Packages with dependency updates only:

> Packages listed below depend on other packages in this workspace that have had changes. Their versions have been incremented to bump the minimum dependency versions of the packages they depend upon in this project.

 - `ensemble_chat` - `v0.0.1+1`
 - `ensemble_stripe` - `v1.0.1`
 - `ensemble_location` - `v0.0.1+1`
 - `ensemble_auth` - `v1.0.1`
 - `ensemble_contacts` - `v0.0.1+1`
 - `ensemble_camera` - `v0.0.1+1`
 - `ensemble_file_manager` - `v0.0.1+1`
 - `ensemble_bluetooth` - `v0.0.1+1`
 - `ensemble_connect` - `v0.0.1+1`
 - `ensemble_deeplink` - `v0.0.1+1`
 - `ensemble_network_info` - `v0.0.1+1`

---

#### `ensemble` - `v1.1.78`

 - **FIX**(stripe): correct onSuccess callback reference in ShowPaymentSheetAction. ([60ce6612](https://github.com/ensembleUI/ensemble/commit/60ce661276fadee0d8ae863680d4a28c603597ca))


## 2025-07-31

### Changes

---

Packages with breaking changes:

 - There are no breaking changes in this release.

Packages with other changes:

 - [`ensemble` - `v1.1.77`](#ensemble---v1177)
 - [`ensemble_camera` - `v0.0.1+1`](#ensemble_camera---v0011)
 - [`ensemble_contacts` - `v0.0.1+1`](#ensemble_contacts---v0011)
 - [`ensemble_network_info` - `v0.0.1+1`](#ensemble_network_info---v0011)
 - [`ensemble_location` - `v0.0.1+1`](#ensemble_location---v0011)
 - [`ensemble_bluetooth` - `v0.0.1+1`](#ensemble_bluetooth---v0011)
 - [`ensemble_file_manager` - `v0.0.1+1`](#ensemble_file_manager---v0011)
 - [`ensemble_deeplink` - `v0.0.1+1`](#ensemble_deeplink---v0011)
 - [`ensemble_connect` - `v0.0.1+1`](#ensemble_connect---v0011)
 - [`ensemble_stripe` - `v1.0.1`](#ensemble_stripe---v101)
 - [`ensemble_chat` - `v0.0.1+1`](#ensemble_chat---v0011)
 - [`ensemble_auth` - `v1.0.1`](#ensemble_auth---v101)

Packages with dependency updates only:

> Packages listed below depend on other packages in this workspace that have had changes. Their versions have been incremented to bump the minimum dependency versions of the packages they depend upon in this project.

 - `ensemble_camera` - `v0.0.1+1`
 - `ensemble_contacts` - `v0.0.1+1`
 - `ensemble_network_info` - `v0.0.1+1`
 - `ensemble_location` - `v0.0.1+1`
 - `ensemble_bluetooth` - `v0.0.1+1`
 - `ensemble_file_manager` - `v0.0.1+1`
 - `ensemble_deeplink` - `v0.0.1+1`
 - `ensemble_connect` - `v0.0.1+1`
 - `ensemble_stripe` - `v1.0.1`
 - `ensemble_chat` - `v0.0.1+1`
 - `ensemble_auth` - `v1.0.1`

---

#### `ensemble` - `v1.1.77`

 - **FEAT**(stripe): add initializeStripe action and update payment sheet functionality. ([5622bd40](https://github.com/ensembleUI/ensemble/commit/5622bd40b4b21a21b55154444e2dbe2802b1dc68))


## 2025-07-30

### Changes

---

Packages with breaking changes:

 - There are no breaking changes in this release.

Packages with other changes:

 - [`ensemble` - `v1.1.76`](#ensemble---v1176)
 - [`ensemble_stripe` - `v1.0.1`](#ensemble_stripe---v101)
 - [`ensemble_chat` - `v0.0.1+1`](#ensemble_chat---v0011)
 - [`ensemble_auth` - `v1.0.1`](#ensemble_auth---v101)
 - [`ensemble_camera` - `v0.0.1+1`](#ensemble_camera---v0011)
 - [`ensemble_location` - `v0.0.1+1`](#ensemble_location---v0011)
 - [`ensemble_contacts` - `v0.0.1+1`](#ensemble_contacts---v0011)
 - [`ensemble_file_manager` - `v0.0.1+1`](#ensemble_file_manager---v0011)
 - [`ensemble_bluetooth` - `v0.0.1+1`](#ensemble_bluetooth---v0011)
 - [`ensemble_connect` - `v0.0.1+1`](#ensemble_connect---v0011)
 - [`ensemble_deeplink` - `v0.0.1+1`](#ensemble_deeplink---v0011)
 - [`ensemble_network_info` - `v0.0.1+1`](#ensemble_network_info---v0011)

Packages with dependency updates only:

> Packages listed below depend on other packages in this workspace that have had changes. Their versions have been incremented to bump the minimum dependency versions of the packages they depend upon in this project.

 - `ensemble_stripe` - `v1.0.1`
 - `ensemble_chat` - `v0.0.1+1`
 - `ensemble_auth` - `v1.0.1`
 - `ensemble_camera` - `v0.0.1+1`
 - `ensemble_location` - `v0.0.1+1`
 - `ensemble_contacts` - `v0.0.1+1`
 - `ensemble_file_manager` - `v0.0.1+1`
 - `ensemble_bluetooth` - `v0.0.1+1`
 - `ensemble_connect` - `v0.0.1+1`
 - `ensemble_deeplink` - `v0.0.1+1`
 - `ensemble_network_info` - `v0.0.1+1`

---

#### `ensemble` - `v1.1.76`

 - **REFACTOR**(stripe): rename onComplete to onSuccess in ShowPaymentSheetAction. ([deddd07c](https://github.com/ensembleUI/ensemble/commit/deddd07cd498d249aca5b15f33319b981adace47))
 - **FEAT**(stripe): add Stripe payment integration module. ([1f29b783](https://github.com/ensembleUI/ensemble/commit/1f29b783f640e4cd6227c8bd36fd328b0b3f3f57))


## 2025-07-25

### Changes

---

Packages with breaking changes:

 - There are no breaking changes in this release.

Packages with other changes:

 - [`ensemble` - `v1.1.75`](#ensemble---v1175)
 - [`ensemble_chat` - `v0.0.1+1`](#ensemble_chat---v0011)
 - [`ensemble_connect` - `v0.0.1+1`](#ensemble_connect---v0011)
 - [`ensemble_camera` - `v0.0.1+1`](#ensemble_camera---v0011)
 - [`ensemble_deeplink` - `v0.0.1+1`](#ensemble_deeplink---v0011)
 - [`ensemble_contacts` - `v0.0.1+1`](#ensemble_contacts---v0011)
 - [`ensemble_file_manager` - `v0.0.1+1`](#ensemble_file_manager---v0011)
 - [`ensemble_location` - `v0.0.1+1`](#ensemble_location---v0011)
 - [`ensemble_bluetooth` - `v0.0.1+1`](#ensemble_bluetooth---v0011)
 - [`ensemble_network_info` - `v0.0.1+1`](#ensemble_network_info---v0011)
 - [`ensemble_auth` - `v1.0.1`](#ensemble_auth---v101)

Packages with dependency updates only:

> Packages listed below depend on other packages in this workspace that have had changes. Their versions have been incremented to bump the minimum dependency versions of the packages they depend upon in this project.

 - `ensemble_chat` - `v0.0.1+1`
 - `ensemble_connect` - `v0.0.1+1`
 - `ensemble_camera` - `v0.0.1+1`
 - `ensemble_deeplink` - `v0.0.1+1`
 - `ensemble_contacts` - `v0.0.1+1`
 - `ensemble_file_manager` - `v0.0.1+1`
 - `ensemble_location` - `v0.0.1+1`
 - `ensemble_bluetooth` - `v0.0.1+1`
 - `ensemble_network_info` - `v0.0.1+1`
 - `ensemble_auth` - `v1.0.1`

---

#### `ensemble` - `v1.1.75`

 - **FIX**(widget): improve semantics label handling in EWidgetState. ([24fe4bd9](https://github.com/ensembleUI/ensemble/commit/24fe4bd914a98f3cf10bd3113bd2d0fd599f067b))


## 2025-07-25

### Changes

---

Packages with breaking changes:

 - There are no breaking changes in this release.

Packages with other changes:

 - [`ensemble` - `v1.1.74`](#ensemble---v1174)
 - [`ensemble_chat` - `v0.0.1+1`](#ensemble_chat---v0011)
 - [`ensemble_auth` - `v1.0.1`](#ensemble_auth---v101)
 - [`ensemble_contacts` - `v0.0.1+1`](#ensemble_contacts---v0011)
 - [`ensemble_camera` - `v0.0.1+1`](#ensemble_camera---v0011)
 - [`ensemble_location` - `v0.0.1+1`](#ensemble_location---v0011)
 - [`ensemble_file_manager` - `v0.0.1+1`](#ensemble_file_manager---v0011)
 - [`ensemble_bluetooth` - `v0.0.1+1`](#ensemble_bluetooth---v0011)
 - [`ensemble_connect` - `v0.0.1+1`](#ensemble_connect---v0011)
 - [`ensemble_deeplink` - `v0.0.1+1`](#ensemble_deeplink---v0011)
 - [`ensemble_network_info` - `v0.0.1+1`](#ensemble_network_info---v0011)

Packages with dependency updates only:

> Packages listed below depend on other packages in this workspace that have had changes. Their versions have been incremented to bump the minimum dependency versions of the packages they depend upon in this project.

 - `ensemble_chat` - `v0.0.1+1`
 - `ensemble_auth` - `v1.0.1`
 - `ensemble_contacts` - `v0.0.1+1`
 - `ensemble_camera` - `v0.0.1+1`
 - `ensemble_location` - `v0.0.1+1`
 - `ensemble_file_manager` - `v0.0.1+1`
 - `ensemble_bluetooth` - `v0.0.1+1`
 - `ensemble_connect` - `v0.0.1+1`
 - `ensemble_deeplink` - `v0.0.1+1`
 - `ensemble_network_info` - `v0.0.1+1`

---

#### `ensemble` - `v1.1.74`

 - **FIX**(page_group): ensure default value for switchScreen in condition. ([eb222828](https://github.com/ensembleUI/ensemble/commit/eb222828e52f61c144db05a4cdb6c74f8ab52521))


## 2025-07-25

### Changes

---

Packages with breaking changes:

 - There are no breaking changes in this release.

Packages with other changes:

 - [`ensemble` - `v1.1.73`](#ensemble---v1173)
 - [`ensemble_camera` - `v0.0.1+1`](#ensemble_camera---v0011)
 - [`ensemble_chat` - `v0.0.1+1`](#ensemble_chat---v0011)
 - [`ensemble_auth` - `v1.0.1`](#ensemble_auth---v101)
 - [`ensemble_contacts` - `v0.0.1+1`](#ensemble_contacts---v0011)
 - [`ensemble_location` - `v0.0.1+1`](#ensemble_location---v0011)
 - [`ensemble_file_manager` - `v0.0.1+1`](#ensemble_file_manager---v0011)
 - [`ensemble_bluetooth` - `v0.0.1+1`](#ensemble_bluetooth---v0011)
 - [`ensemble_connect` - `v0.0.1+1`](#ensemble_connect---v0011)
 - [`ensemble_deeplink` - `v0.0.1+1`](#ensemble_deeplink---v0011)
 - [`ensemble_network_info` - `v0.0.1+1`](#ensemble_network_info---v0011)

Packages with dependency updates only:

> Packages listed below depend on other packages in this workspace that have had changes. Their versions have been incremented to bump the minimum dependency versions of the packages they depend upon in this project.

 - `ensemble_camera` - `v0.0.1+1`
 - `ensemble_chat` - `v0.0.1+1`
 - `ensemble_auth` - `v1.0.1`
 - `ensemble_contacts` - `v0.0.1+1`
 - `ensemble_location` - `v0.0.1+1`
 - `ensemble_file_manager` - `v0.0.1+1`
 - `ensemble_bluetooth` - `v0.0.1+1`
 - `ensemble_connect` - `v0.0.1+1`
 - `ensemble_deeplink` - `v0.0.1+1`
 - `ensemble_network_info` - `v0.0.1+1`

---

#### `ensemble` - `v1.1.73`

 - **FIX**(page_group): ensure default value for switchScreen in condition. ([eb222828](https://github.com/ensembleUI/ensemble/commit/eb222828e52f61c144db05a4cdb6c74f8ab52521))


## 2025-07-25

### Changes

---

Packages with breaking changes:

 - There are no breaking changes in this release.

Packages with other changes:

 - [`ensemble` - `v1.1.73`](#ensemble---v1173)
 - [`ensemble_chat` - `v0.0.1+1`](#ensemble_chat---v0011)
 - [`ensemble_auth` - `v1.0.1`](#ensemble_auth---v101)
 - [`ensemble_camera` - `v0.0.1+1`](#ensemble_camera---v0011)
 - [`ensemble_location` - `v0.0.1+1`](#ensemble_location---v0011)
 - [`ensemble_contacts` - `v0.0.1+1`](#ensemble_contacts---v0011)
 - [`ensemble_file_manager` - `v0.0.1+1`](#ensemble_file_manager---v0011)
 - [`ensemble_bluetooth` - `v0.0.1+1`](#ensemble_bluetooth---v0011)
 - [`ensemble_connect` - `v0.0.1+1`](#ensemble_connect---v0011)
 - [`ensemble_deeplink` - `v0.0.1+1`](#ensemble_deeplink---v0011)
 - [`ensemble_network_info` - `v0.0.1+1`](#ensemble_network_info---v0011)

Packages with dependency updates only:

> Packages listed below depend on other packages in this workspace that have had changes. Their versions have been incremented to bump the minimum dependency versions of the packages they depend upon in this project.

 - `ensemble_chat` - `v0.0.1+1`
 - `ensemble_auth` - `v1.0.1`
 - `ensemble_camera` - `v0.0.1+1`
 - `ensemble_location` - `v0.0.1+1`
 - `ensemble_contacts` - `v0.0.1+1`
 - `ensemble_file_manager` - `v0.0.1+1`
 - `ensemble_bluetooth` - `v0.0.1+1`
 - `ensemble_connect` - `v0.0.1+1`
 - `ensemble_deeplink` - `v0.0.1+1`
 - `ensemble_network_info` - `v0.0.1+1`

---

#### `ensemble` - `v1.1.73`

 - **FIX**(page_group): ensure default value for switchScreen in condition. ([eb222828](https://github.com/ensembleUI/ensemble/commit/eb222828e52f61c144db05a4cdb6c74f8ab52521))


## 2025-07-25

### Changes

---

Packages with breaking changes:

 - There are no breaking changes in this release.

Packages with other changes:

 - [`ensemble` - `v1.1.73`](#ensemble---v1173)
 - [`ensemble_chat` - `v0.0.1+1`](#ensemble_chat---v0011)
 - [`ensemble_auth` - `v1.0.1`](#ensemble_auth---v101)
 - [`ensemble_camera` - `v0.0.1+1`](#ensemble_camera---v0011)
 - [`ensemble_contacts` - `v0.0.1+1`](#ensemble_contacts---v0011)
 - [`ensemble_location` - `v0.0.1+1`](#ensemble_location---v0011)
 - [`ensemble_bluetooth` - `v0.0.1+1`](#ensemble_bluetooth---v0011)
 - [`ensemble_file_manager` - `v0.0.1+1`](#ensemble_file_manager---v0011)
 - [`ensemble_connect` - `v0.0.1+1`](#ensemble_connect---v0011)
 - [`ensemble_deeplink` - `v0.0.1+1`](#ensemble_deeplink---v0011)
 - [`ensemble_network_info` - `v0.0.1+1`](#ensemble_network_info---v0011)

Packages with dependency updates only:

> Packages listed below depend on other packages in this workspace that have had changes. Their versions have been incremented to bump the minimum dependency versions of the packages they depend upon in this project.

 - `ensemble_chat` - `v0.0.1+1`
 - `ensemble_auth` - `v1.0.1`
 - `ensemble_camera` - `v0.0.1+1`
 - `ensemble_contacts` - `v0.0.1+1`
 - `ensemble_location` - `v0.0.1+1`
 - `ensemble_bluetooth` - `v0.0.1+1`
 - `ensemble_file_manager` - `v0.0.1+1`
 - `ensemble_connect` - `v0.0.1+1`
 - `ensemble_deeplink` - `v0.0.1+1`
 - `ensemble_network_info` - `v0.0.1+1`

---

#### `ensemble` - `v1.1.73`

 - **FIX**: semantics handling for aria-label. ([1ef42542](https://github.com/ensembleUI/ensemble/commit/1ef42542757da00f3f86b449764a94d7badb9eba))
 - **FIX**: refine route change subscription logic in PageGroupState. ([02e03f33](https://github.com/ensembleUI/ensemble/commit/02e03f3321539a01e8dafa776060395f8106a6bd))


## 2025-07-24

### Changes

---

Packages with breaking changes:

 - There are no breaking changes in this release.

Packages with other changes:

 - [`ensemble` - `v1.1.72`](#ensemble---v1172)
 - [`ensemble_chat` - `v0.0.1+1`](#ensemble_chat---v0011)
 - [`ensemble_location` - `v0.0.1+1`](#ensemble_location---v0011)
 - [`ensemble_connect` - `v0.0.1+1`](#ensemble_connect---v0011)
 - [`ensemble_contacts` - `v0.0.1+1`](#ensemble_contacts---v0011)
 - [`ensemble_deeplink` - `v0.0.1+1`](#ensemble_deeplink---v0011)
 - [`ensemble_camera` - `v0.0.1+1`](#ensemble_camera---v0011)
 - [`ensemble_bluetooth` - `v0.0.1+1`](#ensemble_bluetooth---v0011)
 - [`ensemble_auth` - `v1.0.1`](#ensemble_auth---v101)
 - [`ensemble_network_info` - `v0.0.1+1`](#ensemble_network_info---v0011)
 - [`ensemble_file_manager` - `v0.0.1+1`](#ensemble_file_manager---v0011)

Packages with dependency updates only:

> Packages listed below depend on other packages in this workspace that have had changes. Their versions have been incremented to bump the minimum dependency versions of the packages they depend upon in this project.

 - `ensemble_chat` - `v0.0.1+1`
 - `ensemble_location` - `v0.0.1+1`
 - `ensemble_connect` - `v0.0.1+1`
 - `ensemble_contacts` - `v0.0.1+1`
 - `ensemble_deeplink` - `v0.0.1+1`
 - `ensemble_camera` - `v0.0.1+1`
 - `ensemble_bluetooth` - `v0.0.1+1`
 - `ensemble_auth` - `v1.0.1`
 - `ensemble_network_info` - `v0.0.1+1`
 - `ensemble_file_manager` - `v0.0.1+1`

---

#### `ensemble` - `v1.1.72`

 - **FIX**: update ensemble_app_badger dependency to version 1.6.1. ([9df43b5f](https://github.com/ensembleUI/ensemble/commit/9df43b5fb063b9dcafb25d571267b6799980965c))


## 2025-07-11

### Changes

---

Packages with breaking changes:

 - There are no breaking changes in this release.

Packages with other changes:

 - [`ensemble` - `v1.1.71`](#ensemble---v1171)
 - [`ensemble_chat` - `v0.0.1+1`](#ensemble_chat---v0011)
 - [`ensemble_auth` - `v1.0.1`](#ensemble_auth---v101)
 - [`ensemble_location` - `v0.0.1+1`](#ensemble_location---v0011)
 - [`ensemble_camera` - `v0.0.1+1`](#ensemble_camera---v0011)
 - [`ensemble_contacts` - `v0.0.1+1`](#ensemble_contacts---v0011)
 - [`ensemble_file_manager` - `v0.0.1+1`](#ensemble_file_manager---v0011)
 - [`ensemble_bluetooth` - `v0.0.1+1`](#ensemble_bluetooth---v0011)
 - [`ensemble_connect` - `v0.0.1+1`](#ensemble_connect---v0011)
 - [`ensemble_deeplink` - `v0.0.1+1`](#ensemble_deeplink---v0011)
 - [`ensemble_network_info` - `v0.0.1+1`](#ensemble_network_info---v0011)

Packages with dependency updates only:

> Packages listed below depend on other packages in this workspace that have had changes. Their versions have been incremented to bump the minimum dependency versions of the packages they depend upon in this project.

 - `ensemble_chat` - `v0.0.1+1`
 - `ensemble_auth` - `v1.0.1`
 - `ensemble_location` - `v0.0.1+1`
 - `ensemble_camera` - `v0.0.1+1`
 - `ensemble_contacts` - `v0.0.1+1`
 - `ensemble_file_manager` - `v0.0.1+1`
 - `ensemble_bluetooth` - `v0.0.1+1`
 - `ensemble_connect` - `v0.0.1+1`
 - `ensemble_deeplink` - `v0.0.1+1`
 - `ensemble_network_info` - `v0.0.1+1`

---

#### `ensemble` - `v1.1.71`


## 2025-07-01

### Changes

---

Packages with breaking changes:

 - There are no breaking changes in this release.

Packages with other changes:

 - [`ensemble` - `v1.1.70`](#ensemble---v1170)
 - [`ensemble_contacts` - `v0.0.1+1`](#ensemble_contacts---v0011)
 - [`ensemble_chat` - `v0.0.1+1`](#ensemble_chat---v0011)
 - [`ensemble_auth` - `v1.0.1`](#ensemble_auth---v101)
 - [`ensemble_camera` - `v0.0.1+1`](#ensemble_camera---v0011)
 - [`ensemble_connect` - `v0.0.1+1`](#ensemble_connect---v0011)
 - [`ensemble_file_manager` - `v0.0.1+1`](#ensemble_file_manager---v0011)
 - [`ensemble_deeplink` - `v0.0.1+1`](#ensemble_deeplink---v0011)
 - [`ensemble_bluetooth` - `v0.0.1+1`](#ensemble_bluetooth---v0011)
 - [`ensemble_location` - `v0.0.1+1`](#ensemble_location---v0011)
 - [`ensemble_network_info` - `v0.0.1+1`](#ensemble_network_info---v0011)

Packages with dependency updates only:

> Packages listed below depend on other packages in this workspace that have had changes. Their versions have been incremented to bump the minimum dependency versions of the packages they depend upon in this project.

 - `ensemble_contacts` - `v0.0.1+1`
 - `ensemble_chat` - `v0.0.1+1`
 - `ensemble_auth` - `v1.0.1`
 - `ensemble_camera` - `v0.0.1+1`
 - `ensemble_connect` - `v0.0.1+1`
 - `ensemble_file_manager` - `v0.0.1+1`
 - `ensemble_deeplink` - `v0.0.1+1`
 - `ensemble_bluetooth` - `v0.0.1+1`
 - `ensemble_location` - `v0.0.1+1`
 - `ensemble_network_info` - `v0.0.1+1`

---

#### `ensemble` - `v1.1.70`

 - n


## 2025-07-01

### Changes

---

Packages with breaking changes:

 - There are no breaking changes in this release.

Packages with other changes:

 - [`ensemble` - `v1.1.69`](#ensemble---v1169)
 - [`ensemble_chat` - `v0.0.1+1`](#ensemble_chat---v0011)
 - [`ensemble_camera` - `v0.0.1+1`](#ensemble_camera---v0011)
 - [`ensemble_auth` - `v1.0.1`](#ensemble_auth---v101)
 - [`ensemble_location` - `v0.0.1+1`](#ensemble_location---v0011)
 - [`ensemble_file_manager` - `v0.0.1+1`](#ensemble_file_manager---v0011)
 - [`ensemble_contacts` - `v0.0.1+1`](#ensemble_contacts---v0011)
 - [`ensemble_bluetooth` - `v0.0.1+1`](#ensemble_bluetooth---v0011)
 - [`ensemble_connect` - `v0.0.1+1`](#ensemble_connect---v0011)
 - [`ensemble_deeplink` - `v0.0.1+1`](#ensemble_deeplink---v0011)
 - [`ensemble_network_info` - `v0.0.1+1`](#ensemble_network_info---v0011)

Packages with dependency updates only:

> Packages listed below depend on other packages in this workspace that have had changes. Their versions have been incremented to bump the minimum dependency versions of the packages they depend upon in this project.

 - `ensemble_chat` - `v0.0.1+1`
 - `ensemble_camera` - `v0.0.1+1`
 - `ensemble_auth` - `v1.0.1`
 - `ensemble_location` - `v0.0.1+1`
 - `ensemble_file_manager` - `v0.0.1+1`
 - `ensemble_contacts` - `v0.0.1+1`
 - `ensemble_bluetooth` - `v0.0.1+1`
 - `ensemble_connect` - `v0.0.1+1`
 - `ensemble_deeplink` - `v0.0.1+1`
 - `ensemble_network_info` - `v0.0.1+1`

---

#### `ensemble` - `v1.1.69`


## 2025-07-01

### Changes

---

Packages with breaking changes:

 - There are no breaking changes in this release.

Packages with other changes:

 - [`ensemble` - `v1.1.68`](#ensemble---v1168)
 - [`ensemble_contacts` - `v0.0.1+1`](#ensemble_contacts---v0011)
 - [`ensemble_camera` - `v0.0.1+1`](#ensemble_camera---v0011)
 - [`ensemble_chat` - `v0.0.1+1`](#ensemble_chat---v0011)
 - [`ensemble_file_manager` - `v0.0.1+1`](#ensemble_file_manager---v0011)
 - [`ensemble_auth` - `v1.0.1`](#ensemble_auth---v101)
 - [`ensemble_location` - `v0.0.1+1`](#ensemble_location---v0011)
 - [`ensemble_bluetooth` - `v0.0.1+1`](#ensemble_bluetooth---v0011)
 - [`ensemble_connect` - `v0.0.1+1`](#ensemble_connect---v0011)
 - [`ensemble_deeplink` - `v0.0.1+1`](#ensemble_deeplink---v0011)
 - [`ensemble_network_info` - `v0.0.1+1`](#ensemble_network_info---v0011)

Packages with dependency updates only:

> Packages listed below depend on other packages in this workspace that have had changes. Their versions have been incremented to bump the minimum dependency versions of the packages they depend upon in this project.

 - `ensemble_contacts` - `v0.0.1+1`
 - `ensemble_camera` - `v0.0.1+1`
 - `ensemble_chat` - `v0.0.1+1`
 - `ensemble_file_manager` - `v0.0.1+1`
 - `ensemble_auth` - `v1.0.1`
 - `ensemble_location` - `v0.0.1+1`
 - `ensemble_bluetooth` - `v0.0.1+1`
 - `ensemble_connect` - `v0.0.1+1`
 - `ensemble_deeplink` - `v0.0.1+1`
 - `ensemble_network_info` - `v0.0.1+1`

---

#### `ensemble` - `v1.1.68`


## 2025-06-29

### Changes

---

Packages with breaking changes:

 - There are no breaking changes in this release.

Packages with other changes:

 - [`ensemble` - `v1.1.67`](#ensemble---v1167)
 - [`ensemble_chat` - `v0.0.1+1`](#ensemble_chat---v0011)
 - [`ensemble_auth` - `v1.0.1`](#ensemble_auth---v101)
 - [`ensemble_camera` - `v0.0.1+1`](#ensemble_camera---v0011)
 - [`ensemble_location` - `v0.0.1+1`](#ensemble_location---v0011)
 - [`ensemble_file_manager` - `v0.0.1+1`](#ensemble_file_manager---v0011)
 - [`ensemble_contacts` - `v0.0.1+1`](#ensemble_contacts---v0011)
 - [`ensemble_bluetooth` - `v0.0.1+1`](#ensemble_bluetooth---v0011)
 - [`ensemble_connect` - `v0.0.1+1`](#ensemble_connect---v0011)
 - [`ensemble_deeplink` - `v0.0.1+1`](#ensemble_deeplink---v0011)
 - [`ensemble_network_info` - `v0.0.1+1`](#ensemble_network_info---v0011)

Packages with dependency updates only:

> Packages listed below depend on other packages in this workspace that have had changes. Their versions have been incremented to bump the minimum dependency versions of the packages they depend upon in this project.

 - `ensemble_chat` - `v0.0.1+1`
 - `ensemble_auth` - `v1.0.1`
 - `ensemble_camera` - `v0.0.1+1`
 - `ensemble_location` - `v0.0.1+1`
 - `ensemble_file_manager` - `v0.0.1+1`
 - `ensemble_contacts` - `v0.0.1+1`
 - `ensemble_bluetooth` - `v0.0.1+1`
 - `ensemble_connect` - `v0.0.1+1`
 - `ensemble_deeplink` - `v0.0.1+1`
 - `ensemble_network_info` - `v0.0.1+1`

---

#### `ensemble` - `v1.1.67`

 - 1.1.67


## 2025-06-16

### Changes

---

Packages with breaking changes:

 - There are no breaking changes in this release.

Packages with other changes:

 - [`ensemble` - `v1.1.66`](#ensemble---v1166)
 - [`ensemble_chat` - `v0.0.1+1`](#ensemble_chat---v0011)
 - [`ensemble_auth` - `v1.0.1`](#ensemble_auth---v101)
 - [`ensemble_camera` - `v0.0.1+1`](#ensemble_camera---v0011)
 - [`ensemble_location` - `v0.0.1+1`](#ensemble_location---v0011)
 - [`ensemble_contacts` - `v0.0.1+1`](#ensemble_contacts---v0011)
 - [`ensemble_file_manager` - `v0.0.1+1`](#ensemble_file_manager---v0011)
 - [`ensemble_connect` - `v0.0.1+1`](#ensemble_connect---v0011)
 - [`ensemble_deeplink` - `v0.0.1+1`](#ensemble_deeplink---v0011)
 - [`ensemble_bluetooth` - `v0.0.1+1`](#ensemble_bluetooth---v0011)
 - [`ensemble_network_info` - `v0.0.1+1`](#ensemble_network_info---v0011)

Packages with dependency updates only:

> Packages listed below depend on other packages in this workspace that have had changes. Their versions have been incremented to bump the minimum dependency versions of the packages they depend upon in this project.

 - `ensemble_chat` - `v0.0.1+1`
 - `ensemble_auth` - `v1.0.1`
 - `ensemble_camera` - `v0.0.1+1`
 - `ensemble_location` - `v0.0.1+1`
 - `ensemble_contacts` - `v0.0.1+1`
 - `ensemble_file_manager` - `v0.0.1+1`
 - `ensemble_connect` - `v0.0.1+1`
 - `ensemble_deeplink` - `v0.0.1+1`
 - `ensemble_bluetooth` - `v0.0.1+1`
 - `ensemble_network_info` - `v0.0.1+1`

---

#### `ensemble` - `v1.1.66`

 - updating


## 2025-06-13

### Changes

---

Packages with breaking changes:

 - There are no breaking changes in this release.

Packages with other changes:

 - [`ensemble` - `v1.1.65`](#ensemble---v1165)
 - [`ensemble_auth` - `v1.0.1`](#ensemble_auth---v101)
 - [`ensemble_camera` - `v0.0.1+1`](#ensemble_camera---v0011)
 - [`ensemble_location` - `v0.0.1+1`](#ensemble_location---v0011)
 - [`ensemble_chat` - `v0.0.1+1`](#ensemble_chat---v0011)
 - [`ensemble_connect` - `v0.0.1+1`](#ensemble_connect---v0011)
 - [`ensemble_network_info` - `v0.0.1+1`](#ensemble_network_info---v0011)
 - [`ensemble_deeplink` - `v0.0.1+1`](#ensemble_deeplink---v0011)
 - [`ensemble_file_manager` - `v0.0.1+1`](#ensemble_file_manager---v0011)
 - [`ensemble_bluetooth` - `v0.0.1+1`](#ensemble_bluetooth---v0011)
 - [`ensemble_contacts` - `v0.0.1+1`](#ensemble_contacts---v0011)

Packages with dependency updates only:

> Packages listed below depend on other packages in this workspace that have had changes. Their versions have been incremented to bump the minimum dependency versions of the packages they depend upon in this project.

 - `ensemble_auth` - `v1.0.1`
 - `ensemble_camera` - `v0.0.1+1`
 - `ensemble_location` - `v0.0.1+1`
 - `ensemble_chat` - `v0.0.1+1`
 - `ensemble_connect` - `v0.0.1+1`
 - `ensemble_network_info` - `v0.0.1+1`
 - `ensemble_deeplink` - `v0.0.1+1`
 - `ensemble_file_manager` - `v0.0.1+1`
 - `ensemble_bluetooth` - `v0.0.1+1`
 - `ensemble_contacts` - `v0.0.1+1`

---

#### `ensemble` - `v1.1.65`

 - **REFACTOR**(adobe_analytics): streamline initialization and remove redundant checks. ([5714a3fc](https://github.com/ensembleUI/ensemble/commit/5714a3fc1820bb7522f3f08183d46dc727c300df))


## 2025-06-13

### Changes

---

Packages with breaking changes:

 - There are no breaking changes in this release.

Packages with other changes:

 - [`ensemble` - `v1.1.64`](#ensemble---v1164)
 - [`ensemble_chat` - `v0.0.1+1`](#ensemble_chat---v0011)
 - [`ensemble_camera` - `v0.0.1+1`](#ensemble_camera---v0011)
 - [`ensemble_auth` - `v1.0.1`](#ensemble_auth---v101)
 - [`ensemble_location` - `v0.0.1+1`](#ensemble_location---v0011)
 - [`ensemble_contacts` - `v0.0.1+1`](#ensemble_contacts---v0011)
 - [`ensemble_file_manager` - `v0.0.1+1`](#ensemble_file_manager---v0011)
 - [`ensemble_bluetooth` - `v0.0.1+1`](#ensemble_bluetooth---v0011)
 - [`ensemble_connect` - `v0.0.1+1`](#ensemble_connect---v0011)
 - [`ensemble_deeplink` - `v0.0.1+1`](#ensemble_deeplink---v0011)
 - [`ensemble_network_info` - `v0.0.1+1`](#ensemble_network_info---v0011)

Packages with dependency updates only:

> Packages listed below depend on other packages in this workspace that have had changes. Their versions have been incremented to bump the minimum dependency versions of the packages they depend upon in this project.

 - `ensemble_chat` - `v0.0.1+1`
 - `ensemble_camera` - `v0.0.1+1`
 - `ensemble_auth` - `v1.0.1`
 - `ensemble_location` - `v0.0.1+1`
 - `ensemble_contacts` - `v0.0.1+1`
 - `ensemble_file_manager` - `v0.0.1+1`
 - `ensemble_bluetooth` - `v0.0.1+1`
 - `ensemble_connect` - `v0.0.1+1`
 - `ensemble_deeplink` - `v0.0.1+1`
 - `ensemble_network_info` - `v0.0.1+1`

---

#### `ensemble` - `v1.1.64`

 - **REFACTOR**(adobe_analytics): streamline initialization and remove redundant checks. ([5714a3fc](https://github.com/ensembleUI/ensemble/commit/5714a3fc1820bb7522f3f08183d46dc727c300df))


## 2025-06-12

### Changes

---

Packages with breaking changes:

 - There are no breaking changes in this release.

Packages with other changes:

 - [`ensemble` - `v1.1.64`](#ensemble---v1164)
 - [`ensemble_contacts` - `v0.0.1+1`](#ensemble_contacts---v0011)
 - [`ensemble_chat` - `v0.0.1+1`](#ensemble_chat---v0011)
 - [`ensemble_deeplink` - `v0.0.1+1`](#ensemble_deeplink---v0011)
 - [`ensemble_network_info` - `v0.0.1+1`](#ensemble_network_info---v0011)
 - [`ensemble_camera` - `v0.0.1+1`](#ensemble_camera---v0011)
 - [`ensemble_auth` - `v1.0.1`](#ensemble_auth---v101)
 - [`ensemble_connect` - `v0.0.1+1`](#ensemble_connect---v0011)
 - [`ensemble_location` - `v0.0.1+1`](#ensemble_location---v0011)
 - [`ensemble_file_manager` - `v0.0.1+1`](#ensemble_file_manager---v0011)
 - [`ensemble_bluetooth` - `v0.0.1+1`](#ensemble_bluetooth---v0011)

Packages with dependency updates only:

> Packages listed below depend on other packages in this workspace that have had changes. Their versions have been incremented to bump the minimum dependency versions of the packages they depend upon in this project.

 - `ensemble_contacts` - `v0.0.1+1`
 - `ensemble_chat` - `v0.0.1+1`
 - `ensemble_deeplink` - `v0.0.1+1`
 - `ensemble_network_info` - `v0.0.1+1`
 - `ensemble_camera` - `v0.0.1+1`
 - `ensemble_auth` - `v1.0.1`
 - `ensemble_connect` - `v0.0.1+1`
 - `ensemble_location` - `v0.0.1+1`
 - `ensemble_file_manager` - `v0.0.1+1`
 - `ensemble_bluetooth` - `v0.0.1+1`

---

#### `ensemble` - `v1.1.64`

 - version build => enabling adobe analytics for build system


## 2025-06-12

### Changes

---

Packages with breaking changes:

 - There are no breaking changes in this release.

Packages with other changes:

 - [`ensemble` - `v1.1.63`](#ensemble---v1163)
 - [`ensemble_camera` - `v0.0.1+1`](#ensemble_camera---v0011)
 - [`ensemble_chat` - `v0.0.1+1`](#ensemble_chat---v0011)
 - [`ensemble_location` - `v0.0.1+1`](#ensemble_location---v0011)
 - [`ensemble_contacts` - `v0.0.1+1`](#ensemble_contacts---v0011)
 - [`ensemble_auth` - `v1.0.1`](#ensemble_auth---v101)
 - [`ensemble_file_manager` - `v0.0.1+1`](#ensemble_file_manager---v0011)
 - [`ensemble_bluetooth` - `v0.0.1+1`](#ensemble_bluetooth---v0011)
 - [`ensemble_connect` - `v0.0.1+1`](#ensemble_connect---v0011)
 - [`ensemble_network_info` - `v0.0.1+1`](#ensemble_network_info---v0011)
 - [`ensemble_deeplink` - `v0.0.1+1`](#ensemble_deeplink---v0011)

Packages with dependency updates only:

> Packages listed below depend on other packages in this workspace that have had changes. Their versions have been incremented to bump the minimum dependency versions of the packages they depend upon in this project.

 - `ensemble_camera` - `v0.0.1+1`
 - `ensemble_chat` - `v0.0.1+1`
 - `ensemble_location` - `v0.0.1+1`
 - `ensemble_contacts` - `v0.0.1+1`
 - `ensemble_auth` - `v1.0.1`
 - `ensemble_file_manager` - `v0.0.1+1`
 - `ensemble_bluetooth` - `v0.0.1+1`
 - `ensemble_connect` - `v0.0.1+1`
 - `ensemble_network_info` - `v0.0.1+1`
 - `ensemble_deeplink` - `v0.0.1+1`

---

#### `ensemble` - `v1.1.63`

 - **REFACTOR**: remove redundant event name checks in LogEvent class. ([09001583](https://github.com/ensembleUI/ensemble/commit/09001583522736c3c6876500ce24041ef47c8438))
 - **REFACTOR**: streamline Adobe Analytics event tracking and remove unused methods. ([d22e3aa8](https://github.com/ensembleUI/ensemble/commit/d22e3aa818a96b8b836ca88fde991b687eb2248c))
 - **FEAT**: integrate Assurance functionality into Adobe Analytics module. ([7e16c4e9](https://github.com/ensembleUI/ensemble/commit/7e16c4e9e7b7795e3b9517f264096601c32c1f69))
 - **FEAT**: integrate user profile management into Adobe Analytics module. ([e30660ee](https://github.com/ensembleUI/ensemble/commit/e30660ee8f201db10ad1a30e5c3e94c7a08e585b))
 - **FEAT**: add consent management to Adobe Analytics module. ([9a8a750f](https://github.com/ensembleUI/ensemble/commit/9a8a750f94699a20ada3d1606184df57dbee3720))
 - **FEAT**: enhance Adobe Analytics module with core, edge, and identity functionalities. ([a49e1224](https://github.com/ensembleUI/ensemble/commit/a49e1224f322b4780467d6e9b794e3896a0958fa))
 - **FEAT**: update Adobe Analytics methods to return dynamic results. ([3a9caf08](https://github.com/ensembleUI/ensemble/commit/3a9caf08fa37c03484ff3c04be4bf18bb6bd4d68))
 - **FEAT**: add setupAssurance method to Adobe Analytics module for session management. ([9d01e220](https://github.com/ensembleUI/ensemble/commit/9d01e2201f97baf1320ace14271ee70ceae3255e))
 - **FEAT**: enhance Adobe Analytics event tracking with timeout handling and parameter type adjustments. ([48d4880c](https://github.com/ensembleUI/ensemble/commit/48d4880c3138e463665b704681eec3d5f57188b7))
 - **FEAT**: add Adobe Analytics module for Ensemble integration. ([77fadddb](https://github.com/ensembleUI/ensemble/commit/77fadddb913ed20834f977db0fe78ee79c93005b))


## 2025-06-11

### Changes

---

Packages with breaking changes:

 - There are no breaking changes in this release.

Packages with other changes:

 - [`ensemble` - `v1.1.62`](#ensemble---v1162)
 - [`ensemble_location` - `v0.0.1+1`](#ensemble_location---v0011)
 - [`ensemble_auth` - `v1.0.1`](#ensemble_auth---v101)
 - [`ensemble_contacts` - `v0.0.1+1`](#ensemble_contacts---v0011)
 - [`ensemble_camera` - `v0.0.1+1`](#ensemble_camera---v0011)
 - [`ensemble_file_manager` - `v0.0.1+1`](#ensemble_file_manager---v0011)
 - [`ensemble_chat` - `v0.0.1+1`](#ensemble_chat---v0011)
 - [`ensemble_connect` - `v0.0.1+1`](#ensemble_connect---v0011)
 - [`ensemble_bluetooth` - `v0.0.1+1`](#ensemble_bluetooth---v0011)
 - [`ensemble_deeplink` - `v0.0.1+1`](#ensemble_deeplink---v0011)
 - [`ensemble_network_info` - `v0.0.1+1`](#ensemble_network_info---v0011)

Packages with dependency updates only:

> Packages listed below depend on other packages in this workspace that have had changes. Their versions have been incremented to bump the minimum dependency versions of the packages they depend upon in this project.

 - `ensemble_location` - `v0.0.1+1`
 - `ensemble_auth` - `v1.0.1`
 - `ensemble_contacts` - `v0.0.1+1`
 - `ensemble_camera` - `v0.0.1+1`
 - `ensemble_file_manager` - `v0.0.1+1`
 - `ensemble_chat` - `v0.0.1+1`
 - `ensemble_connect` - `v0.0.1+1`
 - `ensemble_bluetooth` - `v0.0.1+1`
 - `ensemble_deeplink` - `v0.0.1+1`
 - `ensemble_network_info` - `v0.0.1+1`

---

#### `ensemble` - `v1.1.62`


## 2025-06-06

### Changes

---

Packages with breaking changes:

 - There are no breaking changes in this release.

Packages with other changes:

 - [`ensemble` - `v1.1.61`](#ensemble---v1161)
 - [`ensemble_chat` - `v0.0.1+1`](#ensemble_chat---v0011)
 - [`ensemble_contacts` - `v0.0.1+1`](#ensemble_contacts---v0011)
 - [`ensemble_file_manager` - `v0.0.1+1`](#ensemble_file_manager---v0011)
 - [`ensemble_location` - `v0.0.1+1`](#ensemble_location---v0011)
 - [`ensemble_camera` - `v0.0.1+1`](#ensemble_camera---v0011)
 - [`ensemble_auth` - `v1.0.1`](#ensemble_auth---v101)
 - [`ensemble_bluetooth` - `v0.0.1+1`](#ensemble_bluetooth---v0011)
 - [`ensemble_connect` - `v0.0.1+1`](#ensemble_connect---v0011)
 - [`ensemble_deeplink` - `v0.0.1+1`](#ensemble_deeplink---v0011)
 - [`ensemble_network_info` - `v0.0.1+1`](#ensemble_network_info---v0011)

Packages with dependency updates only:

> Packages listed below depend on other packages in this workspace that have had changes. Their versions have been incremented to bump the minimum dependency versions of the packages they depend upon in this project.

 - `ensemble_chat` - `v0.0.1+1`
 - `ensemble_contacts` - `v0.0.1+1`
 - `ensemble_file_manager` - `v0.0.1+1`
 - `ensemble_location` - `v0.0.1+1`
 - `ensemble_camera` - `v0.0.1+1`
 - `ensemble_auth` - `v1.0.1`
 - `ensemble_bluetooth` - `v0.0.1+1`
 - `ensemble_connect` - `v0.0.1+1`
 - `ensemble_deeplink` - `v0.0.1+1`
 - `ensemble_network_info` - `v0.0.1+1`

---

#### `ensemble` - `v1.1.61`

 - Updating ensemble version to 1.1.61


## 2025-06-04

### Changes

---

Packages with breaking changes:

 - There are no breaking changes in this release.

Packages with other changes:

 - [`ensemble` - `v1.1.60`](#ensemble---v1160)
 - [`ensemble_chat` - `v0.0.1+1`](#ensemble_chat---v0011)
 - [`ensemble_auth` - `v1.0.1`](#ensemble_auth---v101)
 - [`ensemble_camera` - `v0.0.1+1`](#ensemble_camera---v0011)
 - [`ensemble_contacts` - `v0.0.1+1`](#ensemble_contacts---v0011)
 - [`ensemble_location` - `v0.0.1+1`](#ensemble_location---v0011)
 - [`ensemble_connect` - `v0.0.1+1`](#ensemble_connect---v0011)
 - [`ensemble_network_info` - `v0.0.1+1`](#ensemble_network_info---v0011)
 - [`ensemble_deeplink` - `v0.0.1+1`](#ensemble_deeplink---v0011)
 - [`ensemble_file_manager` - `v0.0.1+1`](#ensemble_file_manager---v0011)
 - [`ensemble_bluetooth` - `v0.0.1+1`](#ensemble_bluetooth---v0011)

Packages with dependency updates only:

> Packages listed below depend on other packages in this workspace that have had changes. Their versions have been incremented to bump the minimum dependency versions of the packages they depend upon in this project.

 - `ensemble_chat` - `v0.0.1+1`
 - `ensemble_auth` - `v1.0.1`
 - `ensemble_camera` - `v0.0.1+1`
 - `ensemble_contacts` - `v0.0.1+1`
 - `ensemble_location` - `v0.0.1+1`
 - `ensemble_connect` - `v0.0.1+1`
 - `ensemble_network_info` - `v0.0.1+1`
 - `ensemble_deeplink` - `v0.0.1+1`
 - `ensemble_file_manager` - `v0.0.1+1`
 - `ensemble_bluetooth` - `v0.0.1+1`

---

#### `ensemble` - `v1.1.60`


## 2025-06-03

### Changes

---

Packages with breaking changes:

 - There are no breaking changes in this release.

Packages with other changes:

 - [`ensemble` - `v1.1.59`](#ensemble---v1159)
 - [`ensemble_chat` - `v0.0.1+1`](#ensemble_chat---v0011)
 - [`ensemble_location` - `v0.0.1+1`](#ensemble_location---v0011)
 - [`ensemble_contacts` - `v0.0.1+1`](#ensemble_contacts---v0011)
 - [`ensemble_camera` - `v0.0.1+1`](#ensemble_camera---v0011)
 - [`ensemble_auth` - `v1.0.1`](#ensemble_auth---v101)
 - [`ensemble_file_manager` - `v0.0.1+1`](#ensemble_file_manager---v0011)
 - [`ensemble_connect` - `v0.0.1+1`](#ensemble_connect---v0011)
 - [`ensemble_bluetooth` - `v0.0.1+1`](#ensemble_bluetooth---v0011)
 - [`ensemble_deeplink` - `v0.0.1+1`](#ensemble_deeplink---v0011)
 - [`ensemble_network_info` - `v0.0.1+1`](#ensemble_network_info---v0011)

Packages with dependency updates only:

> Packages listed below depend on other packages in this workspace that have had changes. Their versions have been incremented to bump the minimum dependency versions of the packages they depend upon in this project.

 - `ensemble_chat` - `v0.0.1+1`
 - `ensemble_location` - `v0.0.1+1`
 - `ensemble_contacts` - `v0.0.1+1`
 - `ensemble_camera` - `v0.0.1+1`
 - `ensemble_auth` - `v1.0.1`
 - `ensemble_file_manager` - `v0.0.1+1`
 - `ensemble_connect` - `v0.0.1+1`
 - `ensemble_bluetooth` - `v0.0.1+1`
 - `ensemble_deeplink` - `v0.0.1+1`
 - `ensemble_network_info` - `v0.0.1+1`

---

#### `ensemble` - `v1.1.59`


## 2025-06-02

### Changes

---

Packages with breaking changes:

 - There are no breaking changes in this release.

Packages with other changes:

 - [`ensemble` - `v1.1.58`](#ensemble---v1158)
 - [`ensemble_auth` - `v1.0.1`](#ensemble_auth---v101)
 - [`ensemble_camera` - `v0.0.1+1`](#ensemble_camera---v0011)
 - [`ensemble_chat` - `v0.0.1+1`](#ensemble_chat---v0011)
 - [`ensemble_connect` - `v0.0.1+1`](#ensemble_connect---v0011)
 - [`ensemble_deeplink` - `v0.0.1+1`](#ensemble_deeplink---v0011)
 - [`ensemble_contacts` - `v0.0.1+1`](#ensemble_contacts---v0011)
 - [`ensemble_bluetooth` - `v0.0.1+1`](#ensemble_bluetooth---v0011)
 - [`ensemble_network_info` - `v0.0.1+1`](#ensemble_network_info---v0011)
 - [`ensemble_file_manager` - `v0.0.1+1`](#ensemble_file_manager---v0011)
 - [`ensemble_location` - `v0.0.1+1`](#ensemble_location---v0011)

Packages with dependency updates only:

> Packages listed below depend on other packages in this workspace that have had changes. Their versions have been incremented to bump the minimum dependency versions of the packages they depend upon in this project.

 - `ensemble_auth` - `v1.0.1`
 - `ensemble_camera` - `v0.0.1+1`
 - `ensemble_chat` - `v0.0.1+1`
 - `ensemble_connect` - `v0.0.1+1`
 - `ensemble_deeplink` - `v0.0.1+1`
 - `ensemble_contacts` - `v0.0.1+1`
 - `ensemble_bluetooth` - `v0.0.1+1`
 - `ensemble_network_info` - `v0.0.1+1`
 - `ensemble_file_manager` - `v0.0.1+1`
 - `ensemble_location` - `v0.0.1+1`

---

#### `ensemble` - `v1.1.58`

 - n

# Change Log

All notable changes to this project will be documented in this file.
See [Conventional Commits](https://conventionalcommits.org) for commit guidelines.

## 2025-06-02

### Changes

---

Packages with breaking changes:

 - There are no breaking changes in this release.

Packages with other changes:

 - [`ensemble` - `v1.1.57`](#ensemble---v1157)
 - [`ensemble_auth` - `v1.0.1`](#ensemble_auth---v101)
 - [`ensemble_camera` - `v0.0.1+1`](#ensemble_camera---v0011)
 - [`ensemble_chat` - `v0.0.1+1`](#ensemble_chat---v0011)
 - [`ensemble_connect` - `v0.0.1+1`](#ensemble_connect---v0011)
 - [`ensemble_contacts` - `v0.0.1+1`](#ensemble_contacts---v0011)
 - [`ensemble_deeplink` - `v0.0.1+1`](#ensemble_deeplink---v0011)
 - [`ensemble_bluetooth` - `v0.0.1+1`](#ensemble_bluetooth---v0011)
 - [`ensemble_network_info` - `v0.0.1+1`](#ensemble_network_info---v0011)
 - [`ensemble_file_manager` - `v0.0.1+1`](#ensemble_file_manager---v0011)
 - [`ensemble_location` - `v0.0.1+1`](#ensemble_location---v0011)

Packages with dependency updates only:

> Packages listed below depend on other packages in this workspace that have had changes. Their versions have been incremented to bump the minimum dependency versions of the packages they depend upon in this project.

 - `ensemble_auth` - `v1.0.1`
 - `ensemble_camera` - `v0.0.1+1`
 - `ensemble_chat` - `v0.0.1+1`
 - `ensemble_connect` - `v0.0.1+1`
 - `ensemble_contacts` - `v0.0.1+1`
 - `ensemble_deeplink` - `v0.0.1+1`
 - `ensemble_bluetooth` - `v0.0.1+1`
 - `ensemble_network_info` - `v0.0.1+1`
 - `ensemble_file_manager` - `v0.0.1+1`
 - `ensemble_location` - `v0.0.1+1`

---

#### `ensemble` - `v1.1.57`

# Change Log

All notable changes to this project will be documented in this file.
See [Conventional Commits](https://conventionalcommits.org) for commit guidelines.

## 2025-05-29

### Changes

---

Packages with breaking changes:

 - There are no breaking changes in this release.

Packages with other changes:

 - [`ensemble` - `v1.1.56`](#ensemble---v1156)
 - [`ensemble_chat` - `v0.0.1+1`](#ensemble_chat---v0011)
 - [`ensemble_auth` - `v1.0.1`](#ensemble_auth---v101)
 - [`ensemble_camera` - `v0.0.1+1`](#ensemble_camera---v0011)
 - [`ensemble_contacts` - `v0.0.1+1`](#ensemble_contacts---v0011)
 - [`ensemble_location` - `v0.0.1+1`](#ensemble_location---v0011)
 - [`ensemble_file_manager` - `v0.0.1+1`](#ensemble_file_manager---v0011)
 - [`ensemble_bluetooth` - `v0.0.1+1`](#ensemble_bluetooth---v0011)
 - [`ensemble_connect` - `v0.0.1+1`](#ensemble_connect---v0011)
 - [`ensemble_deeplink` - `v0.0.1+1`](#ensemble_deeplink---v0011)
 - [`ensemble_network_info` - `v0.0.1+1`](#ensemble_network_info---v0011)

Packages with dependency updates only:

> Packages listed below depend on other packages in this workspace that have had changes. Their versions have been incremented to bump the minimum dependency versions of the packages they depend upon in this project.

 - `ensemble_chat` - `v0.0.1+1`
 - `ensemble_auth` - `v1.0.1`
 - `ensemble_camera` - `v0.0.1+1`
 - `ensemble_contacts` - `v0.0.1+1`
 - `ensemble_location` - `v0.0.1+1`
 - `ensemble_file_manager` - `v0.0.1+1`
 - `ensemble_bluetooth` - `v0.0.1+1`
 - `ensemble_connect` - `v0.0.1+1`
 - `ensemble_deeplink` - `v0.0.1+1`
 - `ensemble_network_info` - `v0.0.1+1`

---

#### `ensemble` - `v1.1.56`


## 2025-05-27

### Changes

---

Packages with breaking changes:

 - There are no breaking changes in this release.

Packages with other changes:

 - [`ensemble` - `v1.1.55`](#ensemble---v1155)
 - [`ensemble_auth` - `v1.0.1`](#ensemble_auth---v101)
 - [`ensemble_camera` - `v0.0.1+1`](#ensemble_camera---v0011)
 - [`ensemble_chat` - `v0.0.1+1`](#ensemble_chat---v0011)
 - [`ensemble_connect` - `v0.0.1+1`](#ensemble_connect---v0011)
 - [`ensemble_deeplink` - `v0.0.1+1`](#ensemble_deeplink---v0011)
 - [`ensemble_contacts` - `v0.0.1+1`](#ensemble_contacts---v0011)
 - [`ensemble_bluetooth` - `v0.0.1+1`](#ensemble_bluetooth---v0011)
 - [`ensemble_network_info` - `v0.0.1+1`](#ensemble_network_info---v0011)
 - [`ensemble_file_manager` - `v0.0.1+1`](#ensemble_file_manager---v0011)
 - [`ensemble_location` - `v0.0.1+1`](#ensemble_location---v0011)

Packages with dependency updates only:

> Packages listed below depend on other packages in this workspace that have had changes. Their versions have been incremented to bump the minimum dependency versions of the packages they depend upon in this project.

 - `ensemble_auth` - `v1.0.1`
 - `ensemble_camera` - `v0.0.1+1`
 - `ensemble_chat` - `v0.0.1+1`
 - `ensemble_connect` - `v0.0.1+1`
 - `ensemble_deeplink` - `v0.0.1+1`
 - `ensemble_contacts` - `v0.0.1+1`
 - `ensemble_bluetooth` - `v0.0.1+1`
 - `ensemble_network_info` - `v0.0.1+1`
 - `ensemble_file_manager` - `v0.0.1+1`
 - `ensemble_location` - `v0.0.1+1`

---

#### `ensemble` - `v1.1.55`

# Change Log

All notable changes to this project will be documented in this file.
See [Conventional Commits](https://conventionalcommits.org) for commit guidelines.

## 2025-05-26

### Changes

---

Packages with breaking changes:

 - There are no breaking changes in this release.

Packages with other changes:

 - [`ensemble` - `v1.1.54`](#ensemble---v1154)
 - [`ensemble_chat` - `v0.0.1+1`](#ensemble_chat---v0011)
 - [`ensemble_auth` - `v1.0.1`](#ensemble_auth---v101)
 - [`ensemble_camera` - `v0.0.1+1`](#ensemble_camera---v0011)
 - [`ensemble_location` - `v0.0.1+1`](#ensemble_location---v0011)
 - [`ensemble_contacts` - `v0.0.1+1`](#ensemble_contacts---v0011)
 - [`ensemble_file_manager` - `v0.0.1+1`](#ensemble_file_manager---v0011)
 - [`ensemble_bluetooth` - `v0.0.1+1`](#ensemble_bluetooth---v0011)
 - [`ensemble_connect` - `v0.0.1+1`](#ensemble_connect---v0011)
 - [`ensemble_deeplink` - `v0.0.1+1`](#ensemble_deeplink---v0011)
 - [`ensemble_network_info` - `v0.0.1+1`](#ensemble_network_info---v0011)

Packages with dependency updates only:

> Packages listed below depend on other packages in this workspace that have had changes. Their versions have been incremented to bump the minimum dependency versions of the packages they depend upon in this project.

 - `ensemble_chat` - `v0.0.1+1`
 - `ensemble_auth` - `v1.0.1`
 - `ensemble_camera` - `v0.0.1+1`
 - `ensemble_location` - `v0.0.1+1`
 - `ensemble_contacts` - `v0.0.1+1`
 - `ensemble_file_manager` - `v0.0.1+1`
 - `ensemble_bluetooth` - `v0.0.1+1`
 - `ensemble_connect` - `v0.0.1+1`
 - `ensemble_deeplink` - `v0.0.1+1`
 - `ensemble_network_info` - `v0.0.1+1`

---

#### `ensemble` - `v1.1.54`


## 2025-05-17

### Changes

---

Packages with breaking changes:

 - There are no breaking changes in this release.

Packages with other changes:

 - [`ensemble` - `v1.1.53`](#ensemble---v1153)
 - [`ensemble_auth` - `v1.0.1`](#ensemble_auth---v101)
 - [`ensemble_chat` - `v0.0.1+1`](#ensemble_chat---v0011)
 - [`ensemble_camera` - `v0.0.1+1`](#ensemble_camera---v0011)
 - [`ensemble_connect` - `v0.0.1+1`](#ensemble_connect---v0011)
 - [`ensemble_contacts` - `v0.0.1+1`](#ensemble_contacts---v0011)
 - [`ensemble_deeplink` - `v0.0.1+1`](#ensemble_deeplink---v0011)
 - [`ensemble_bluetooth` - `v0.0.1+1`](#ensemble_bluetooth---v0011)
 - [`ensemble_network_info` - `v0.0.1+1`](#ensemble_network_info---v0011)
 - [`ensemble_file_manager` - `v0.0.1+1`](#ensemble_file_manager---v0011)
 - [`ensemble_location` - `v0.0.1+1`](#ensemble_location---v0011)

Packages with dependency updates only:

> Packages listed below depend on other packages in this workspace that have had changes. Their versions have been incremented to bump the minimum dependency versions of the packages they depend upon in this project.

 - `ensemble_auth` - `v1.0.1`
 - `ensemble_chat` - `v0.0.1+1`
 - `ensemble_camera` - `v0.0.1+1`
 - `ensemble_connect` - `v0.0.1+1`
 - `ensemble_contacts` - `v0.0.1+1`
 - `ensemble_deeplink` - `v0.0.1+1`
 - `ensemble_bluetooth` - `v0.0.1+1`
 - `ensemble_network_info` - `v0.0.1+1`
 - `ensemble_file_manager` - `v0.0.1+1`
 - `ensemble_location` - `v0.0.1+1`

---

#### `ensemble` - `v1.1.53`

# Change Log

All notable changes to this project will be documented in this file.
See [Conventional Commits](https://conventionalcommits.org) for commit guidelines.

## 2025-05-15

### Changes

---

Packages with breaking changes:

 - There are no breaking changes in this release.

Packages with other changes:

 - [`ensemble` - `v1.1.52`](#ensemble---v1152)
 - [`ensemble_chat` - `v0.0.1+1`](#ensemble_chat---v0011)
 - [`ensemble_auth` - `v1.0.1`](#ensemble_auth---v101)
 - [`ensemble_camera` - `v0.0.1+1`](#ensemble_camera---v0011)
 - [`ensemble_contacts` - `v0.0.1+1`](#ensemble_contacts---v0011)
 - [`ensemble_file_manager` - `v0.0.1+1`](#ensemble_file_manager---v0011)
 - [`ensemble_bluetooth` - `v0.0.1+1`](#ensemble_bluetooth---v0011)
 - [`ensemble_connect` - `v0.0.1+1`](#ensemble_connect---v0011)
 - [`ensemble_location` - `v0.0.1+1`](#ensemble_location---v0011)
 - [`ensemble_network_info` - `v0.0.1+1`](#ensemble_network_info---v0011)
 - [`ensemble_deeplink` - `v0.0.1+1`](#ensemble_deeplink---v0011)

Packages with dependency updates only:

> Packages listed below depend on other packages in this workspace that have had changes. Their versions have been incremented to bump the minimum dependency versions of the packages they depend upon in this project.

 - `ensemble_chat` - `v0.0.1+1`
 - `ensemble_auth` - `v1.0.1`
 - `ensemble_camera` - `v0.0.1+1`
 - `ensemble_contacts` - `v0.0.1+1`
 - `ensemble_file_manager` - `v0.0.1+1`
 - `ensemble_bluetooth` - `v0.0.1+1`
 - `ensemble_connect` - `v0.0.1+1`
 - `ensemble_location` - `v0.0.1+1`
 - `ensemble_network_info` - `v0.0.1+1`
 - `ensemble_deeplink` - `v0.0.1+1`

---

#### `ensemble` - `v1.1.52`


## 2025-05-15

### Changes

---

Packages with breaking changes:

 - There are no breaking changes in this release.

Packages with other changes:

 - [`ensemble` - `v1.1.51`](#ensemble---v1151)
 - [`ensemble_chat` - `v0.0.1+1`](#ensemble_chat---v0011)
 - [`ensemble_auth` - `v1.0.1`](#ensemble_auth---v101)
 - [`ensemble_camera` - `v0.0.1+1`](#ensemble_camera---v0011)
 - [`ensemble_connect` - `v0.0.1+1`](#ensemble_connect---v0011)
 - [`ensemble_contacts` - `v0.0.1+1`](#ensemble_contacts---v0011)
 - [`ensemble_deeplink` - `v0.0.1+1`](#ensemble_deeplink---v0011)
 - [`ensemble_bluetooth` - `v0.0.1+1`](#ensemble_bluetooth---v0011)
 - [`ensemble_network_info` - `v0.0.1+1`](#ensemble_network_info---v0011)
 - [`ensemble_file_manager` - `v0.0.1+1`](#ensemble_file_manager---v0011)
 - [`ensemble_location` - `v0.0.1+1`](#ensemble_location---v0011)

Packages with dependency updates only:

> Packages listed below depend on other packages in this workspace that have had changes. Their versions have been incremented to bump the minimum dependency versions of the packages they depend upon in this project.

 - `ensemble_chat` - `v0.0.1+1`
 - `ensemble_auth` - `v1.0.1`
 - `ensemble_camera` - `v0.0.1+1`
 - `ensemble_connect` - `v0.0.1+1`
 - `ensemble_contacts` - `v0.0.1+1`
 - `ensemble_deeplink` - `v0.0.1+1`
 - `ensemble_bluetooth` - `v0.0.1+1`
 - `ensemble_network_info` - `v0.0.1+1`
 - `ensemble_file_manager` - `v0.0.1+1`
 - `ensemble_location` - `v0.0.1+1`

---

#### `ensemble` - `v1.1.51`

 - n

# Change Log

All notable changes to this project will be documented in this file.
See [Conventional Commits](https://conventionalcommits.org) for commit guidelines.

## 2025-05-09

### Changes

---

Packages with breaking changes:

 - There are no breaking changes in this release.

Packages with other changes:

 - [`ensemble` - `v1.1.50`](#ensemble---v1150)
 - [`ensemble_camera` - `v0.0.1+1`](#ensemble_camera---v0011)
 - [`ensemble_contacts` - `v0.0.1+1`](#ensemble_contacts---v0011)
 - [`ensemble_connect` - `v0.0.1+1`](#ensemble_connect---v0011)
 - [`ensemble_bluetooth` - `v0.0.1+1`](#ensemble_bluetooth---v0011)
 - [`ensemble_deeplink` - `v0.0.1+1`](#ensemble_deeplink---v0011)
 - [`ensemble_network_info` - `v0.0.1+1`](#ensemble_network_info---v0011)
 - [`ensemble_auth` - `v1.0.1`](#ensemble_auth---v101)
 - [`ensemble_file_manager` - `v0.0.1+1`](#ensemble_file_manager---v0011)
 - [`ensemble_chat` - `v0.0.1+1`](#ensemble_chat---v0011)
 - [`ensemble_location` - `v0.0.1+1`](#ensemble_location---v0011)

Packages with dependency updates only:

> Packages listed below depend on other packages in this workspace that have had changes. Their versions have been incremented to bump the minimum dependency versions of the packages they depend upon in this project.

 - `ensemble_camera` - `v0.0.1+1`
 - `ensemble_contacts` - `v0.0.1+1`
 - `ensemble_connect` - `v0.0.1+1`
 - `ensemble_bluetooth` - `v0.0.1+1`
 - `ensemble_deeplink` - `v0.0.1+1`
 - `ensemble_network_info` - `v0.0.1+1`
 - `ensemble_auth` - `v1.0.1`
 - `ensemble_file_manager` - `v0.0.1+1`
 - `ensemble_chat` - `v0.0.1+1`
 - `ensemble_location` - `v0.0.1+1`

---

#### `ensemble` - `v1.1.50`

 - **FIX**: add Bluetooth action types to ActionInvokable. ([8e662847](https://github.com/ensembleUI/ensemble/commit/8e662847ced9033b8cdbffebfec14dcb98e55f18))
 - **FIX**: firebase phone auth actions invokable. ([fe94ae21](https://github.com/ensembleUI/ensemble/commit/fe94ae21627c8460028860a8452b71dd99c18cf6))
 - **FIX**: CheckPermission action execution logic. ([b0af7e40](https://github.com/ensembleUI/ensemble/commit/b0af7e406e5504dc45443091a9657723242f363c))
 - **FIX**: add ActionType.getNetworkInfo to ActionInvokable. ([c7091665](https://github.com/ensembleUI/ensemble/commit/c7091665da2b933cab6aca8161c46ca16760c621))
 - **FEAT**: add new action types for badge management. ([71c98763](https://github.com/ensembleUI/ensemble/commit/71c987631dbc0d82f1f206e8607cc9abc5a5df34))
 - **FEAT**: implement PlaidLinkAction execution logic. ([0db8e85a](https://github.com/ensembleUI/ensemble/commit/0db8e85af03ec8275b1d30137789230518a2dedd))


## 2025-05-06

### Changes

---

Packages with breaking changes:

 - There are no breaking changes in this release.

Packages with other changes:

 - [`ensemble` - `v1.1.49`](#ensemble---v1149)
 - [`ensemble_auth` - `v1.0.1`](#ensemble_auth---v101)
 - [`ensemble_file_manager` - `v0.0.1+1`](#ensemble_file_manager---v0011)
 - [`ensemble_contacts` - `v0.0.1+1`](#ensemble_contacts---v0011)
 - [`ensemble_bluetooth` - `v0.0.1+1`](#ensemble_bluetooth---v0011)
 - [`ensemble_location` - `v0.0.1+1`](#ensemble_location---v0011)
 - [`ensemble_chat` - `v0.0.1+1`](#ensemble_chat---v0011)
 - [`ensemble_camera` - `v0.0.1+1`](#ensemble_camera---v0011)
 - [`ensemble_connect` - `v0.0.1+1`](#ensemble_connect---v0011)
 - [`ensemble_deeplink` - `v0.0.1+1`](#ensemble_deeplink---v0011)
 - [`ensemble_network_info` - `v0.0.1+1`](#ensemble_network_info---v0011)

Packages with dependency updates only:

> Packages listed below depend on other packages in this workspace that have had changes. Their versions have been incremented to bump the minimum dependency versions of the packages they depend upon in this project.

 - `ensemble_auth` - `v1.0.1`
 - `ensemble_file_manager` - `v0.0.1+1`
 - `ensemble_contacts` - `v0.0.1+1`
 - `ensemble_bluetooth` - `v0.0.1+1`
 - `ensemble_location` - `v0.0.1+1`
 - `ensemble_chat` - `v0.0.1+1`
 - `ensemble_camera` - `v0.0.1+1`
 - `ensemble_connect` - `v0.0.1+1`
 - `ensemble_deeplink` - `v0.0.1+1`
 - `ensemble_network_info` - `v0.0.1+1`

---

#### `ensemble` - `v1.1.49`

 - CHnaging to 1.1.49


## 2025-04-22

### Changes

---

Packages with breaking changes:

 - There are no breaking changes in this release.

Packages with other changes:

 - [`ensemble` - `v1.1.48`](#ensemble---v1148)
 - [`ensemble_auth` - `v1.0.1`](#ensemble_auth---v101)
 - [`ensemble_chat` - `v0.0.1+1`](#ensemble_chat---v0011)
 - [`ensemble_camera` - `v0.0.1+1`](#ensemble_camera---v0011)
 - [`ensemble_contacts` - `v0.0.1+1`](#ensemble_contacts---v0011)
 - [`ensemble_location` - `v0.0.1+1`](#ensemble_location---v0011)
 - [`ensemble_file_manager` - `v0.0.1+1`](#ensemble_file_manager---v0011)
 - [`ensemble_bluetooth` - `v0.0.1+1`](#ensemble_bluetooth---v0011)
 - [`ensemble_connect` - `v0.0.1+1`](#ensemble_connect---v0011)
 - [`ensemble_deeplink` - `v0.0.1+1`](#ensemble_deeplink---v0011)
 - [`ensemble_network_info` - `v0.0.1+1`](#ensemble_network_info---v0011)

Packages with dependency updates only:

> Packages listed below depend on other packages in this workspace that have had changes. Their versions have been incremented to bump the minimum dependency versions of the packages they depend upon in this project.

 - `ensemble_auth` - `v1.0.1`
 - `ensemble_chat` - `v0.0.1+1`
 - `ensemble_camera` - `v0.0.1+1`
 - `ensemble_contacts` - `v0.0.1+1`
 - `ensemble_location` - `v0.0.1+1`
 - `ensemble_file_manager` - `v0.0.1+1`
 - `ensemble_bluetooth` - `v0.0.1+1`
 - `ensemble_connect` - `v0.0.1+1`
 - `ensemble_deeplink` - `v0.0.1+1`
 - `ensemble_network_info` - `v0.0.1+1`

---

#### `ensemble` - `v1.1.48`

 - **FIX**: enhance package name and signature validation in DeviceSecurity class. ([1cecfd8e](https://github.com/ensembleUI/ensemble/commit/1cecfd8ee3f94f071eb292e1b450166f8244ba22))


## 2025-04-22

### Changes

---

Packages with breaking changes:

 - There are no breaking changes in this release.

Packages with other changes:

 - [`ensemble` - `v1.1.47`](#ensemble---v1147)
 - [`ensemble_chat` - `v0.0.1+1`](#ensemble_chat---v0011)
 - [`ensemble_contacts` - `v0.0.1+1`](#ensemble_contacts---v0011)
 - [`ensemble_auth` - `v1.0.1`](#ensemble_auth---v101)
 - [`ensemble_camera` - `v0.0.1+1`](#ensemble_camera---v0011)
 - [`ensemble_file_manager` - `v0.0.1+1`](#ensemble_file_manager---v0011)
 - [`ensemble_location` - `v0.0.1+1`](#ensemble_location---v0011)
 - [`ensemble_bluetooth` - `v0.0.1+1`](#ensemble_bluetooth---v0011)
 - [`ensemble_connect` - `v0.0.1+1`](#ensemble_connect---v0011)
 - [`ensemble_deeplink` - `v0.0.1+1`](#ensemble_deeplink---v0011)
 - [`ensemble_network_info` - `v0.0.1+1`](#ensemble_network_info---v0011)

Packages with dependency updates only:

> Packages listed below depend on other packages in this workspace that have had changes. Their versions have been incremented to bump the minimum dependency versions of the packages they depend upon in this project.

 - `ensemble_chat` - `v0.0.1+1`
 - `ensemble_contacts` - `v0.0.1+1`
 - `ensemble_auth` - `v1.0.1`
 - `ensemble_camera` - `v0.0.1+1`
 - `ensemble_file_manager` - `v0.0.1+1`
 - `ensemble_location` - `v0.0.1+1`
 - `ensemble_bluetooth` - `v0.0.1+1`
 - `ensemble_connect` - `v0.0.1+1`
 - `ensemble_deeplink` - `v0.0.1+1`
 - `ensemble_network_info` - `v0.0.1+1`

---

#### `ensemble` - `v1.1.47`

 - Ensemble to 1.1.47


## 2025-04-18

### Changes

---

Packages with breaking changes:

 - There are no breaking changes in this release.

Packages with other changes:

 - [`ensemble` - `v1.1.45`](#ensemble---v1145)
 - [`ensemble_auth` - `v1.0.1`](#ensemble_auth---v101)
 - [`ensemble_contacts` - `v0.0.1+1`](#ensemble_contacts---v0011)
 - [`ensemble_location` - `v0.0.1+1`](#ensemble_location---v0011)
 - [`ensemble_chat` - `v0.0.1+1`](#ensemble_chat---v0011)
 - [`ensemble_camera` - `v0.0.1+1`](#ensemble_camera---v0011)
 - [`ensemble_connect` - `v0.0.1+1`](#ensemble_connect---v0011)
 - [`ensemble_file_manager` - `v0.0.1+1`](#ensemble_file_manager---v0011)
 - [`ensemble_bluetooth` - `v0.0.1+1`](#ensemble_bluetooth---v0011)
 - [`ensemble_deeplink` - `v0.0.1+1`](#ensemble_deeplink---v0011)
 - [`ensemble_network_info` - `v0.0.1+1`](#ensemble_network_info---v0011)

Packages with dependency updates only:

> Packages listed below depend on other packages in this workspace that have had changes. Their versions have been incremented to bump the minimum dependency versions of the packages they depend upon in this project.

 - `ensemble_auth` - `v1.0.1`
 - `ensemble_contacts` - `v0.0.1+1`
 - `ensemble_location` - `v0.0.1+1`
 - `ensemble_chat` - `v0.0.1+1`
 - `ensemble_camera` - `v0.0.1+1`
 - `ensemble_connect` - `v0.0.1+1`
 - `ensemble_file_manager` - `v0.0.1+1`
 - `ensemble_bluetooth` - `v0.0.1+1`
 - `ensemble_deeplink` - `v0.0.1+1`
 - `ensemble_network_info` - `v0.0.1+1`

---

#### `ensemble` - `v1.1.45`


## 2025-04-18

### Changes

---

Packages with breaking changes:

 - There are no breaking changes in this release.

Packages with other changes:

 - [`ensemble` - `v1.1.44`](#ensemble---v1144)
 - [`ensemble_chat` - `v0.0.1+1`](#ensemble_chat---v0011)
 - [`ensemble_auth` - `v1.0.1`](#ensemble_auth---v101)
 - [`ensemble_camera` - `v0.0.1+1`](#ensemble_camera---v0011)
 - [`ensemble_location` - `v0.0.1+1`](#ensemble_location---v0011)
 - [`ensemble_contacts` - `v0.0.1+1`](#ensemble_contacts---v0011)
 - [`ensemble_file_manager` - `v0.0.1+1`](#ensemble_file_manager---v0011)
 - [`ensemble_bluetooth` - `v0.0.1+1`](#ensemble_bluetooth---v0011)
 - [`ensemble_connect` - `v0.0.1+1`](#ensemble_connect---v0011)
 - [`ensemble_deeplink` - `v0.0.1+1`](#ensemble_deeplink---v0011)
 - [`ensemble_network_info` - `v0.0.1+1`](#ensemble_network_info---v0011)

Packages with dependency updates only:

> Packages listed below depend on other packages in this workspace that have had changes. Their versions have been incremented to bump the minimum dependency versions of the packages they depend upon in this project.

 - `ensemble_chat` - `v0.0.1+1`
 - `ensemble_auth` - `v1.0.1`
 - `ensemble_camera` - `v0.0.1+1`
 - `ensemble_location` - `v0.0.1+1`
 - `ensemble_contacts` - `v0.0.1+1`
 - `ensemble_file_manager` - `v0.0.1+1`
 - `ensemble_bluetooth` - `v0.0.1+1`
 - `ensemble_connect` - `v0.0.1+1`
 - `ensemble_deeplink` - `v0.0.1+1`
 - `ensemble_network_info` - `v0.0.1+1`

---

#### `ensemble` - `v1.1.44`

 - **REFACTOR**: replace root_jailbreak_sniffer with safe_device for enhanced device security checks. ([2b873f56](https://github.com/ensembleUI/ensemble/commit/2b873f56083dc7c16e79efabe4addc25e66ea327))


## 2025-04-11

### Changes

---

Packages with breaking changes:

 - There are no breaking changes in this release.

Packages with other changes:

 - [`ensemble` - `v1.1.43`](#ensemble---v1143)
 - [`ensemble_auth` - `v1.0.1`](#ensemble_auth---v101)
 - [`ensemble_file_manager` - `v0.0.1+1`](#ensemble_file_manager---v0011)
 - [`ensemble_connect` - `v0.0.1+1`](#ensemble_connect---v0011)
 - [`ensemble_bluetooth` - `v0.0.1+1`](#ensemble_bluetooth---v0011)
 - [`ensemble_contacts` - `v0.0.1+1`](#ensemble_contacts---v0011)
 - [`ensemble_camera` - `v0.0.1+1`](#ensemble_camera---v0011)
 - [`ensemble_location` - `v0.0.1+1`](#ensemble_location---v0011)
 - [`ensemble_chat` - `v0.0.1+1`](#ensemble_chat---v0011)
 - [`ensemble_network_info` - `v0.0.1+1`](#ensemble_network_info---v0011)
 - [`ensemble_deeplink` - `v0.0.1+1`](#ensemble_deeplink---v0011)

Packages with dependency updates only:

> Packages listed below depend on other packages in this workspace that have had changes. Their versions have been incremented to bump the minimum dependency versions of the packages they depend upon in this project.

 - `ensemble_auth` - `v1.0.1`
 - `ensemble_file_manager` - `v0.0.1+1`
 - `ensemble_connect` - `v0.0.1+1`
 - `ensemble_bluetooth` - `v0.0.1+1`
 - `ensemble_contacts` - `v0.0.1+1`
 - `ensemble_camera` - `v0.0.1+1`
 - `ensemble_location` - `v0.0.1+1`
 - `ensemble_chat` - `v0.0.1+1`
 - `ensemble_network_info` - `v0.0.1+1`
 - `ensemble_deeplink` - `v0.0.1+1`

---

#### `ensemble` - `v1.1.43`


## 2025-04-09

### Changes

---

Packages with breaking changes:

 - There are no breaking changes in this release.

Packages with other changes:

 - [`ensemble` - `v1.1.42`](#ensemble---v1142)
 - [`ensemble_chat` - `v0.0.1+1`](#ensemble_chat---v0011)
 - [`ensemble_auth` - `v1.0.1`](#ensemble_auth---v101)
 - [`ensemble_camera` - `v0.0.1+1`](#ensemble_camera---v0011)
 - [`ensemble_location` - `v0.0.1+1`](#ensemble_location---v0011)
 - [`ensemble_contacts` - `v0.0.1+1`](#ensemble_contacts---v0011)
 - [`ensemble_file_manager` - `v0.0.1+1`](#ensemble_file_manager---v0011)
 - [`ensemble_bluetooth` - `v0.0.1+1`](#ensemble_bluetooth---v0011)
 - [`ensemble_connect` - `v0.0.1+1`](#ensemble_connect---v0011)
 - [`ensemble_deeplink` - `v0.0.1+1`](#ensemble_deeplink---v0011)
 - [`ensemble_network_info` - `v0.0.1+1`](#ensemble_network_info---v0011)

Packages with dependency updates only:

> Packages listed below depend on other packages in this workspace that have had changes. Their versions have been incremented to bump the minimum dependency versions of the packages they depend upon in this project.

 - `ensemble_chat` - `v0.0.1+1`
 - `ensemble_auth` - `v1.0.1`
 - `ensemble_camera` - `v0.0.1+1`
 - `ensemble_location` - `v0.0.1+1`
 - `ensemble_contacts` - `v0.0.1+1`
 - `ensemble_file_manager` - `v0.0.1+1`
 - `ensemble_bluetooth` - `v0.0.1+1`
 - `ensemble_connect` - `v0.0.1+1`
 - `ensemble_deeplink` - `v0.0.1+1`
 - `ensemble_network_info` - `v0.0.1+1`

---

#### `ensemble` - `v1.1.42`

 - **REFACTOR**: update validateJsCode method to include DataContext parameter. ([cfee0493](https://github.com/ensembleUI/ensemble/commit/cfee049346da5a82528360b37bbbeb4ce0ff9cd2))
 - **REFACTOR**: update validateJsCode method to remove DataContext parameter. ([ab6bc651](https://github.com/ensembleUI/ensemble/commit/ab6bc651ad44cc07954cd408d72a1f19d977f384))
 - **FEAT**: simplify EnsembleStorage method mappings and enhance JSValidator property access error handling. ([05661a5e](https://github.com/ensembleUI/ensemble/commit/05661a5e0d132cbc0342a88f90d8da5521185ec6))
 - **FEAT**: update EnsembleStorage methods to accept dynamic values for setProperty and implement property access checks. ([1e3373a5](https://github.com/ensembleUI/ensemble/commit/1e3373a50185a2732c8468c4f4743da25e72a279))
 - **FEAT**: refactor JSInterpreter validation logic into JSValidator for improved error handling and context-aware checks. ([b47d93ac](https://github.com/ensembleUI/ensemble/commit/b47d93ac1db79e65dc77082c127ca867c5f437a4))
 - **FEAT**: enhance JS code validation in DevMode and add detailed error handling. ([00d0f617](https://github.com/ensembleUI/ensemble/commit/00d0f6172ff96eb2368aca85c6199da12d937db5))
 - **FEAT**: add JS code validation method in DevMode class. ([6006ffcb](https://github.com/ensembleUI/ensemble/commit/6006ffcbd1e10044d25109f0574bd858a1db43dd))


## 2025-04-09

### Changes

---

Packages with breaking changes:

 - There are no breaking changes in this release.

Packages with other changes:

 - [`ensemble` - `v1.1.41`](#ensemble---v1141)
 - [`ensemble_auth` - `v1.0.1`](#ensemble_auth---v101)
 - [`ensemble_camera` - `v0.0.1+1`](#ensemble_camera---v0011)
 - [`ensemble_chat` - `v0.0.1+1`](#ensemble_chat---v0011)
 - [`ensemble_contacts` - `v0.0.1+1`](#ensemble_contacts---v0011)
 - [`ensemble_location` - `v0.0.1+1`](#ensemble_location---v0011)
 - [`ensemble_file_manager` - `v0.0.1+1`](#ensemble_file_manager---v0011)
 - [`ensemble_bluetooth` - `v0.0.1+1`](#ensemble_bluetooth---v0011)
 - [`ensemble_connect` - `v0.0.1+1`](#ensemble_connect---v0011)
 - [`ensemble_network_info` - `v0.0.1+1`](#ensemble_network_info---v0011)
 - [`ensemble_deeplink` - `v0.0.1+1`](#ensemble_deeplink---v0011)

Packages with dependency updates only:

> Packages listed below depend on other packages in this workspace that have had changes. Their versions have been incremented to bump the minimum dependency versions of the packages they depend upon in this project.

 - `ensemble_auth` - `v1.0.1`
 - `ensemble_camera` - `v0.0.1+1`
 - `ensemble_chat` - `v0.0.1+1`
 - `ensemble_contacts` - `v0.0.1+1`
 - `ensemble_location` - `v0.0.1+1`
 - `ensemble_file_manager` - `v0.0.1+1`
 - `ensemble_bluetooth` - `v0.0.1+1`
 - `ensemble_connect` - `v0.0.1+1`
 - `ensemble_network_info` - `v0.0.1+1`
 - `ensemble_deeplink` - `v0.0.1+1`

---

#### `ensemble` - `v1.1.41`

 - Updating Ensemble to 1.1.41


## 2025-04-03

### Changes

---

Packages with breaking changes:

 - There are no breaking changes in this release.

Packages with other changes:

 - [`ensemble` - `v1.1.40`](#ensemble---v1140)
 - [`ensemble_chat` - `v0.0.1+1`](#ensemble_chat---v0011)
 - [`ensemble_connect` - `v0.0.1+1`](#ensemble_connect---v0011)
 - [`ensemble_file_manager` - `v0.0.1+1`](#ensemble_file_manager---v0011)
 - [`ensemble_auth` - `v1.0.1`](#ensemble_auth---v101)
 - [`ensemble_bluetooth` - `v0.0.1+1`](#ensemble_bluetooth---v0011)
 - [`ensemble_location` - `v0.0.1+1`](#ensemble_location---v0011)
 - [`ensemble_camera` - `v0.0.1+1`](#ensemble_camera---v0011)
 - [`ensemble_contacts` - `v0.0.1+1`](#ensemble_contacts---v0011)
 - [`ensemble_network_info` - `v0.0.1+1`](#ensemble_network_info---v0011)
 - [`ensemble_deeplink` - `v0.0.1+1`](#ensemble_deeplink---v0011)

Packages with dependency updates only:

> Packages listed below depend on other packages in this workspace that have had changes. Their versions have been incremented to bump the minimum dependency versions of the packages they depend upon in this project.

 - `ensemble_chat` - `v0.0.1+1`
 - `ensemble_connect` - `v0.0.1+1`
 - `ensemble_file_manager` - `v0.0.1+1`
 - `ensemble_auth` - `v1.0.1`
 - `ensemble_bluetooth` - `v0.0.1+1`
 - `ensemble_location` - `v0.0.1+1`
 - `ensemble_camera` - `v0.0.1+1`
 - `ensemble_contacts` - `v0.0.1+1`
 - `ensemble_network_info` - `v0.0.1+1`
 - `ensemble_deeplink` - `v0.0.1+1`

---

#### `ensemble` - `v1.1.40`


## 2025-03-26

### Changes

---

Packages with breaking changes:

 - There are no breaking changes in this release.

Packages with other changes:

 - [`ensemble` - `v1.1.39`](#ensemble---v1139)
 - [`ensemble_auth` - `v1.0.1`](#ensemble_auth---v101)
 - [`ensemble_chat` - `v0.0.1+1`](#ensemble_chat---v0011)
 - [`ensemble_camera` - `v0.0.1+1`](#ensemble_camera---v0011)
 - [`ensemble_contacts` - `v0.0.1+1`](#ensemble_contacts---v0011)
 - [`ensemble_connect` - `v0.0.1+1`](#ensemble_connect---v0011)
 - [`ensemble_deeplink` - `v0.0.1+1`](#ensemble_deeplink---v0011)
 - [`ensemble_bluetooth` - `v0.0.1+1`](#ensemble_bluetooth---v0011)
 - [`ensemble_network_info` - `v0.0.1+1`](#ensemble_network_info---v0011)
 - [`ensemble_file_manager` - `v0.0.1+1`](#ensemble_file_manager---v0011)
 - [`ensemble_location` - `v0.0.1+1`](#ensemble_location---v0011)

Packages with dependency updates only:

> Packages listed below depend on other packages in this workspace that have had changes. Their versions have been incremented to bump the minimum dependency versions of the packages they depend upon in this project.

 - `ensemble_auth` - `v1.0.1`
 - `ensemble_chat` - `v0.0.1+1`
 - `ensemble_camera` - `v0.0.1+1`
 - `ensemble_contacts` - `v0.0.1+1`
 - `ensemble_connect` - `v0.0.1+1`
 - `ensemble_deeplink` - `v0.0.1+1`
 - `ensemble_bluetooth` - `v0.0.1+1`
 - `ensemble_network_info` - `v0.0.1+1`
 - `ensemble_file_manager` - `v0.0.1+1`
 - `ensemble_location` - `v0.0.1+1`

---

#### `ensemble` - `v1.1.39`

# Change Log

All notable changes to this project will be documented in this file.
See [Conventional Commits](https://conventionalcommits.org) for commit guidelines.

## 2025-03-24

### Changes

---

Packages with breaking changes:

 - There are no breaking changes in this release.

Packages with other changes:

 - [`ensemble` - `v1.1.38`](#ensemble---v1138)
 - [`ensemble_chat` - `v0.0.1+1`](#ensemble_chat---v0011)
 - [`ensemble_auth` - `v1.0.1`](#ensemble_auth---v101)
 - [`ensemble_camera` - `v0.0.1+1`](#ensemble_camera---v0011)
 - [`ensemble_location` - `v0.0.1+1`](#ensemble_location---v0011)
 - [`ensemble_contacts` - `v0.0.1+1`](#ensemble_contacts---v0011)
 - [`ensemble_file_manager` - `v0.0.1+1`](#ensemble_file_manager---v0011)
 - [`ensemble_bluetooth` - `v0.0.1+1`](#ensemble_bluetooth---v0011)
 - [`ensemble_connect` - `v0.0.1+1`](#ensemble_connect---v0011)
 - [`ensemble_deeplink` - `v0.0.1+1`](#ensemble_deeplink---v0011)
 - [`ensemble_network_info` - `v0.0.1+1`](#ensemble_network_info---v0011)

Packages with dependency updates only:

> Packages listed below depend on other packages in this workspace that have had changes. Their versions have been incremented to bump the minimum dependency versions of the packages they depend upon in this project.

 - `ensemble_chat` - `v0.0.1+1`
 - `ensemble_auth` - `v1.0.1`
 - `ensemble_camera` - `v0.0.1+1`
 - `ensemble_location` - `v0.0.1+1`
 - `ensemble_contacts` - `v0.0.1+1`
 - `ensemble_file_manager` - `v0.0.1+1`
 - `ensemble_bluetooth` - `v0.0.1+1`
 - `ensemble_connect` - `v0.0.1+1`
 - `ensemble_deeplink` - `v0.0.1+1`
 - `ensemble_network_info` - `v0.0.1+1`

---

#### `ensemble` - `v1.1.38`

 - Bump "ensemble" to `1.1.38`.


## 2025-03-24

### Changes

---

Packages with breaking changes:

 - There are no breaking changes in this release.

Packages with other changes:

 - [`ensemble` - `v1.1.37`](#ensemble---v1137)
 - [`ensemble_auth` - `v1.0.1`](#ensemble_auth---v101)
 - [`ensemble_camera` - `v0.0.1+1`](#ensemble_camera---v0011)
 - [`ensemble_chat` - `v0.0.1+1`](#ensemble_chat---v0011)
 - [`ensemble_connect` - `v0.0.1+1`](#ensemble_connect---v0011)
 - [`ensemble_contacts` - `v0.0.1+1`](#ensemble_contacts---v0011)
 - [`ensemble_deeplink` - `v0.0.1+1`](#ensemble_deeplink---v0011)
 - [`ensemble_bluetooth` - `v0.0.1+1`](#ensemble_bluetooth---v0011)
 - [`ensemble_network_info` - `v0.0.1+1`](#ensemble_network_info---v0011)
 - [`ensemble_file_manager` - `v0.0.1+1`](#ensemble_file_manager---v0011)
 - [`ensemble_location` - `v0.0.1+1`](#ensemble_location---v0011)

Packages with dependency updates only:

> Packages listed below depend on other packages in this workspace that have had changes. Their versions have been incremented to bump the minimum dependency versions of the packages they depend upon in this project.

 - `ensemble_auth` - `v1.0.1`
 - `ensemble_camera` - `v0.0.1+1`
 - `ensemble_chat` - `v0.0.1+1`
 - `ensemble_connect` - `v0.0.1+1`
 - `ensemble_contacts` - `v0.0.1+1`
 - `ensemble_deeplink` - `v0.0.1+1`
 - `ensemble_bluetooth` - `v0.0.1+1`
 - `ensemble_network_info` - `v0.0.1+1`
 - `ensemble_file_manager` - `v0.0.1+1`
 - `ensemble_location` - `v0.0.1+1`

---

#### `ensemble` - `v1.1.37`

 - Bump "ensemble" to `1.1.37`.

# Change Log

All notable changes to this project will be documented in this file.
See [Conventional Commits](https://conventionalcommits.org) for commit guidelines.

## 2025-03-22

### Changes

---

Packages with breaking changes:

 - There are no breaking changes in this release.

Packages with other changes:

 - [`ensemble` - `v1.1.36`](#ensemble---v1136)
 - [`ensemble_chat` - `v0.0.1+1`](#ensemble_chat---v0011)
 - [`ensemble_auth` - `v1.0.1`](#ensemble_auth---v101)
 - [`ensemble_location` - `v0.0.1+1`](#ensemble_location---v0011)
 - [`ensemble_camera` - `v0.0.1+1`](#ensemble_camera---v0011)
 - [`ensemble_contacts` - `v0.0.1+1`](#ensemble_contacts---v0011)
 - [`ensemble_file_manager` - `v0.0.1+1`](#ensemble_file_manager---v0011)
 - [`ensemble_bluetooth` - `v0.0.1+1`](#ensemble_bluetooth---v0011)
 - [`ensemble_connect` - `v0.0.1+1`](#ensemble_connect---v0011)
 - [`ensemble_deeplink` - `v0.0.1+1`](#ensemble_deeplink---v0011)
 - [`ensemble_network_info` - `v0.0.1+1`](#ensemble_network_info---v0011)

Packages with dependency updates only:

> Packages listed below depend on other packages in this workspace that have had changes. Their versions have been incremented to bump the minimum dependency versions of the packages they depend upon in this project.

 - `ensemble_chat` - `v0.0.1+1`
 - `ensemble_auth` - `v1.0.1`
 - `ensemble_location` - `v0.0.1+1`
 - `ensemble_camera` - `v0.0.1+1`
 - `ensemble_contacts` - `v0.0.1+1`
 - `ensemble_file_manager` - `v0.0.1+1`
 - `ensemble_bluetooth` - `v0.0.1+1`
 - `ensemble_connect` - `v0.0.1+1`
 - `ensemble_deeplink` - `v0.0.1+1`
 - `ensemble_network_info` - `v0.0.1+1`

---

#### `ensemble` - `v1.1.36`


## 2025-03-14

### Changes

---

Packages with breaking changes:

 - There are no breaking changes in this release.

Packages with other changes:

 - [`ensemble` - `v1.1.35`](#ensemble---v1135)
 - [`ensemble_chat` - `v0.0.1+1`](#ensemble_chat---v0011)
 - [`ensemble_auth` - `v1.0.1`](#ensemble_auth---v101)
 - [`ensemble_camera` - `v0.0.1+1`](#ensemble_camera---v0011)
 - [`ensemble_location` - `v0.0.1+1`](#ensemble_location---v0011)
 - [`ensemble_contacts` - `v0.0.1+1`](#ensemble_contacts---v0011)
 - [`ensemble_file_manager` - `v0.0.1+1`](#ensemble_file_manager---v0011)
 - [`ensemble_bluetooth` - `v0.0.1+1`](#ensemble_bluetooth---v0011)
 - [`ensemble_connect` - `v0.0.1+1`](#ensemble_connect---v0011)
 - [`ensemble_deeplink` - `v0.0.1+1`](#ensemble_deeplink---v0011)
 - [`ensemble_network_info` - `v0.0.1+1`](#ensemble_network_info---v0011)

Packages with dependency updates only:

> Packages listed below depend on other packages in this workspace that have had changes. Their versions have been incremented to bump the minimum dependency versions of the packages they depend upon in this project.

 - `ensemble_chat` - `v0.0.1+1`
 - `ensemble_auth` - `v1.0.1`
 - `ensemble_camera` - `v0.0.1+1`
 - `ensemble_location` - `v0.0.1+1`
 - `ensemble_contacts` - `v0.0.1+1`
 - `ensemble_file_manager` - `v0.0.1+1`
 - `ensemble_bluetooth` - `v0.0.1+1`
 - `ensemble_connect` - `v0.0.1+1`
 - `ensemble_deeplink` - `v0.0.1+1`
 - `ensemble_network_info` - `v0.0.1+1`

---

#### `ensemble` - `v1.1.35`


## 2025-03-13

### Changes

---

Packages with breaking changes:

 - There are no breaking changes in this release.

Packages with other changes:

 - [`ensemble` - `v1.1.34`](#ensemble---v1134)
 - [`ensemble_chat` - `v0.0.1+1`](#ensemble_chat---v0011)
 - [`ensemble_auth` - `v1.0.1`](#ensemble_auth---v101)
 - [`ensemble_camera` - `v0.0.1+1`](#ensemble_camera---v0011)
 - [`ensemble_location` - `v0.0.1+1`](#ensemble_location---v0011)
 - [`ensemble_contacts` - `v0.0.1+1`](#ensemble_contacts---v0011)
 - [`ensemble_file_manager` - `v0.0.1+1`](#ensemble_file_manager---v0011)
 - [`ensemble_bluetooth` - `v0.0.1+1`](#ensemble_bluetooth---v0011)
 - [`ensemble_connect` - `v0.0.1+1`](#ensemble_connect---v0011)
 - [`ensemble_deeplink` - `v0.0.1+1`](#ensemble_deeplink---v0011)
 - [`ensemble_network_info` - `v0.0.1+1`](#ensemble_network_info---v0011)

Packages with dependency updates only:

> Packages listed below depend on other packages in this workspace that have had changes. Their versions have been incremented to bump the minimum dependency versions of the packages they depend upon in this project.

 - `ensemble_chat` - `v0.0.1+1`
 - `ensemble_auth` - `v1.0.1`
 - `ensemble_camera` - `v0.0.1+1`
 - `ensemble_location` - `v0.0.1+1`
 - `ensemble_contacts` - `v0.0.1+1`
 - `ensemble_file_manager` - `v0.0.1+1`
 - `ensemble_bluetooth` - `v0.0.1+1`
 - `ensemble_connect` - `v0.0.1+1`
 - `ensemble_deeplink` - `v0.0.1+1`
 - `ensemble_network_info` - `v0.0.1+1`

---

#### `ensemble` - `v1.1.34`

 - Bump "ensemble" to `1.1.34`.


## 2025-03-12

### Changes

---

Packages with breaking changes:

 - There are no breaking changes in this release.

Packages with other changes:

 - [`ensemble` - `v1.1.33`](#ensemble---v1133)
 - [`ensemble_chat` - `v0.0.1+1`](#ensemble_chat---v0011)
 - [`ensemble_location` - `v0.0.1+1`](#ensemble_location---v0011)
 - [`ensemble_contacts` - `v0.0.1+1`](#ensemble_contacts---v0011)
 - [`ensemble_auth` - `v1.0.1`](#ensemble_auth---v101)
 - [`ensemble_camera` - `v0.0.1+1`](#ensemble_camera---v0011)
 - [`ensemble_file_manager` - `v0.0.1+1`](#ensemble_file_manager---v0011)
 - [`ensemble_bluetooth` - `v0.0.1+1`](#ensemble_bluetooth---v0011)
 - [`ensemble_connect` - `v0.0.1+1`](#ensemble_connect---v0011)
 - [`ensemble_network_info` - `v0.0.1+1`](#ensemble_network_info---v0011)
 - [`ensemble_deeplink` - `v0.0.1+1`](#ensemble_deeplink---v0011)

Packages with dependency updates only:

> Packages listed below depend on other packages in this workspace that have had changes. Their versions have been incremented to bump the minimum dependency versions of the packages they depend upon in this project.

 - `ensemble_chat` - `v0.0.1+1`
 - `ensemble_location` - `v0.0.1+1`
 - `ensemble_contacts` - `v0.0.1+1`
 - `ensemble_auth` - `v1.0.1`
 - `ensemble_camera` - `v0.0.1+1`
 - `ensemble_file_manager` - `v0.0.1+1`
 - `ensemble_bluetooth` - `v0.0.1+1`
 - `ensemble_connect` - `v0.0.1+1`
 - `ensemble_network_info` - `v0.0.1+1`
 - `ensemble_deeplink` - `v0.0.1+1`

---

#### `ensemble` - `v1.1.33`

 - **FIX**: keep the focus sensitive field focused on dialog open. ([efc94638](https://github.com/ensembleUI/ensemble/commit/efc94638254ed69c55f8bf8d1192cd5d2c51d6ba))


## 2025-03-06

### Changes

---

Packages with breaking changes:

 - There are no breaking changes in this release.

Packages with other changes:

 - [`ensemble` - `v1.1.31`](#ensemble---v1131)
 - [`ensemble_chat` - `v0.0.1+1`](#ensemble_chat---v0011)
 - [`ensemble_location` - `v0.0.1+1`](#ensemble_location---v0011)
 - [`ensemble_file_manager` - `v0.0.1+1`](#ensemble_file_manager---v0011)
 - [`ensemble_auth` - `v1.0.1`](#ensemble_auth---v101)
 - [`ensemble_contacts` - `v0.0.1+1`](#ensemble_contacts---v0011)
 - [`ensemble_connect` - `v0.0.1+1`](#ensemble_connect---v0011)
 - [`ensemble_deeplink` - `v0.0.1+1`](#ensemble_deeplink---v0011)
 - [`ensemble_bluetooth` - `v0.0.1+1`](#ensemble_bluetooth---v0011)
 - [`ensemble_camera` - `v0.0.1+1`](#ensemble_camera---v0011)
 - [`ensemble_network_info` - `v0.0.1+1`](#ensemble_network_info---v0011)

Packages with dependency updates only:

> Packages listed below depend on other packages in this workspace that have had changes. Their versions have been incremented to bump the minimum dependency versions of the packages they depend upon in this project.

 - `ensemble_chat` - `v0.0.1+1`
 - `ensemble_location` - `v0.0.1+1`
 - `ensemble_file_manager` - `v0.0.1+1`
 - `ensemble_auth` - `v1.0.1`
 - `ensemble_contacts` - `v0.0.1+1`
 - `ensemble_connect` - `v0.0.1+1`
 - `ensemble_deeplink` - `v0.0.1+1`
 - `ensemble_bluetooth` - `v0.0.1+1`
 - `ensemble_camera` - `v0.0.1+1`
 - `ensemble_network_info` - `v0.0.1+1`

---

#### `ensemble` - `v1.1.31`

 - Changing version


## 2025-03-03

### Changes

---

Packages with breaking changes:

 - There are no breaking changes in this release.

Packages with other changes:

 - [`ensemble` - `v1.1.30`](#ensemble---v1130)
 - [`ensemble_chat` - `v0.0.1+1`](#ensemble_chat---v0011)
 - [`ensemble_auth` - `v1.0.1`](#ensemble_auth---v101)
 - [`ensemble_camera` - `v0.0.1+1`](#ensemble_camera---v0011)
 - [`ensemble_location` - `v0.0.1+1`](#ensemble_location---v0011)
 - [`ensemble_file_manager` - `v0.0.1+1`](#ensemble_file_manager---v0011)
 - [`ensemble_bluetooth` - `v0.0.1+1`](#ensemble_bluetooth---v0011)
 - [`ensemble_connect` - `v0.0.1+1`](#ensemble_connect---v0011)
 - [`ensemble_deeplink` - `v0.0.1+1`](#ensemble_deeplink---v0011)
 - [`ensemble_network_info` - `v0.0.1+1`](#ensemble_network_info---v0011)
 - [`ensemble_contacts` - `v0.0.1+1`](#ensemble_contacts---v0011)

Packages with dependency updates only:

> Packages listed below depend on other packages in this workspace that have had changes. Their versions have been incremented to bump the minimum dependency versions of the packages they depend upon in this project.

 - `ensemble_chat` - `v0.0.1+1`
 - `ensemble_auth` - `v1.0.1`
 - `ensemble_camera` - `v0.0.1+1`
 - `ensemble_location` - `v0.0.1+1`
 - `ensemble_file_manager` - `v0.0.1+1`
 - `ensemble_bluetooth` - `v0.0.1+1`
 - `ensemble_connect` - `v0.0.1+1`
 - `ensemble_deeplink` - `v0.0.1+1`
 - `ensemble_network_info` - `v0.0.1+1`
 - `ensemble_contacts` - `v0.0.1+1`

---

#### `ensemble` - `v1.1.30`


## 2025-03-03

### Changes

---

Packages with breaking changes:

 - There are no breaking changes in this release.

Packages with other changes:

 - [`ensemble` - `v1.1.29`](#ensemble---v1129)
 - [`ensemble_auth` - `v1.0.1`](#ensemble_auth---v101)
 - [`ensemble_chat` - `v0.0.1+1`](#ensemble_chat---v0011)
 - [`ensemble_file_manager` - `v0.0.1+1`](#ensemble_file_manager---v0011)
 - [`ensemble_camera` - `v0.0.1+1`](#ensemble_camera---v0011)
 - [`ensemble_deeplink` - `v0.0.1+1`](#ensemble_deeplink---v0011)
 - [`ensemble_bluetooth` - `v0.0.1+1`](#ensemble_bluetooth---v0011)
 - [`ensemble_network_info` - `v0.0.1+1`](#ensemble_network_info---v0011)
 - [`ensemble_location` - `v0.0.1+1`](#ensemble_location---v0011)
 - [`ensemble_contacts` - `v0.0.1+1`](#ensemble_contacts---v0011)
 - [`ensemble_connect` - `v0.0.1+1`](#ensemble_connect---v0011)

Packages with dependency updates only:

> Packages listed below depend on other packages in this workspace that have had changes. Their versions have been incremented to bump the minimum dependency versions of the packages they depend upon in this project.

 - `ensemble_auth` - `v1.0.1`
 - `ensemble_chat` - `v0.0.1+1`
 - `ensemble_file_manager` - `v0.0.1+1`
 - `ensemble_camera` - `v0.0.1+1`
 - `ensemble_deeplink` - `v0.0.1+1`
 - `ensemble_bluetooth` - `v0.0.1+1`
 - `ensemble_network_info` - `v0.0.1+1`
 - `ensemble_location` - `v0.0.1+1`
 - `ensemble_contacts` - `v0.0.1+1`
 - `ensemble_connect` - `v0.0.1+1`

---

#### `ensemble` - `v1.1.29`

 - **FIX**(notification_manager): initialize message handling on startup. ([9ca35acb](https://github.com/ensembleUI/ensemble/commit/9ca35acbd9b868198acb29fa618841b362ac8d19))


## 2025-02-28

### Changes

---

Packages with breaking changes:

 - There are no breaking changes in this release.

Packages with other changes:

 - [`ensemble` - `v1.1.28`](#ensemble---v1128)
 - [`ensemble_location` - `v0.0.1+1`](#ensemble_location---v0011)
 - [`ensemble_file_manager` - `v0.0.1+1`](#ensemble_file_manager---v0011)
 - [`ensemble_bluetooth` - `v0.0.1+1`](#ensemble_bluetooth---v0011)
 - [`ensemble_chat` - `v0.0.1+1`](#ensemble_chat---v0011)
 - [`ensemble_auth` - `v1.0.1`](#ensemble_auth---v101)
 - [`ensemble_contacts` - `v0.0.1+1`](#ensemble_contacts---v0011)
 - [`ensemble_connect` - `v0.0.1+1`](#ensemble_connect---v0011)
 - [`ensemble_camera` - `v0.0.1+1`](#ensemble_camera---v0011)
 - [`ensemble_network_info` - `v0.0.1+1`](#ensemble_network_info---v0011)
 - [`ensemble_deeplink` - `v0.0.1+1`](#ensemble_deeplink---v0011)

Packages with dependency updates only:

> Packages listed below depend on other packages in this workspace that have had changes. Their versions have been incremented to bump the minimum dependency versions of the packages they depend upon in this project.

 - `ensemble_location` - `v0.0.1+1`
 - `ensemble_file_manager` - `v0.0.1+1`
 - `ensemble_bluetooth` - `v0.0.1+1`
 - `ensemble_chat` - `v0.0.1+1`
 - `ensemble_auth` - `v1.0.1`
 - `ensemble_contacts` - `v0.0.1+1`
 - `ensemble_connect` - `v0.0.1+1`
 - `ensemble_camera` - `v0.0.1+1`
 - `ensemble_network_info` - `v0.0.1+1`
 - `ensemble_deeplink` - `v0.0.1+1`

---

#### `ensemble` - `v1.1.28`


## 2025-02-24

### Changes

---

Packages with breaking changes:

 - There are no breaking changes in this release.

Packages with other changes:

 - [`ensemble` - `v1.1.27`](#ensemble---v1127)
 - [`ensemble_chat` - `v0.0.1+1`](#ensemble_chat---v0011)
 - [`ensemble_camera` - `v0.0.1+1`](#ensemble_camera---v0011)
 - [`ensemble_auth` - `v1.0.1`](#ensemble_auth---v101)
 - [`ensemble_contacts` - `v0.0.1+1`](#ensemble_contacts---v0011)
 - [`ensemble_location` - `v0.0.1+1`](#ensemble_location---v0011)
 - [`ensemble_file_manager` - `v0.0.1+1`](#ensemble_file_manager---v0011)
 - [`ensemble_connect` - `v0.0.1+1`](#ensemble_connect---v0011)
 - [`ensemble_bluetooth` - `v0.0.1+1`](#ensemble_bluetooth---v0011)
 - [`ensemble_deeplink` - `v0.0.1+1`](#ensemble_deeplink---v0011)
 - [`ensemble_network_info` - `v0.0.1+1`](#ensemble_network_info---v0011)

Packages with dependency updates only:

> Packages listed below depend on other packages in this workspace that have had changes. Their versions have been incremented to bump the minimum dependency versions of the packages they depend upon in this project.

 - `ensemble_chat` - `v0.0.1+1`
 - `ensemble_camera` - `v0.0.1+1`
 - `ensemble_auth` - `v1.0.1`
 - `ensemble_contacts` - `v0.0.1+1`
 - `ensemble_location` - `v0.0.1+1`
 - `ensemble_file_manager` - `v0.0.1+1`
 - `ensemble_connect` - `v0.0.1+1`
 - `ensemble_bluetooth` - `v0.0.1+1`
 - `ensemble_deeplink` - `v0.0.1+1`
 - `ensemble_network_info` - `v0.0.1+1`

---

#### `ensemble` - `v1.1.27`

 - **FIX**: handle exceptions in getLocalAssetFullPath. ([8844d487](https://github.com/ensembleUI/ensemble/commit/8844d4874ddde3e7a3244e663c5cdcf0ee6520b7))


## 2025-02-21

### Changes

---

Packages with breaking changes:

 - There are no breaking changes in this release.

Packages with other changes:

 - [`ensemble` - `v1.1.26`](#ensemble---v1126)
 - [`ensemble_auth` - `v1.0.1`](#ensemble_auth---v101)
 - [`ensemble_file_manager` - `v0.0.1+1`](#ensemble_file_manager---v0011)
 - [`ensemble_bluetooth` - `v0.0.1+1`](#ensemble_bluetooth---v0011)
 - [`ensemble_location` - `v0.0.1+1`](#ensemble_location---v0011)
 - [`ensemble_camera` - `v0.0.1+1`](#ensemble_camera---v0011)
 - [`ensemble_connect` - `v0.0.1+1`](#ensemble_connect---v0011)
 - [`ensemble_deeplink` - `v0.0.1+1`](#ensemble_deeplink---v0011)
 - [`ensemble_network_info` - `v0.0.1+1`](#ensemble_network_info---v0011)
 - [`ensemble_chat` - `v0.0.1+1`](#ensemble_chat---v0011)
 - [`ensemble_contacts` - `v0.0.1+1`](#ensemble_contacts---v0011)

Packages with dependency updates only:

> Packages listed below depend on other packages in this workspace that have had changes. Their versions have been incremented to bump the minimum dependency versions of the packages they depend upon in this project.

 - `ensemble_auth` - `v1.0.1`
 - `ensemble_file_manager` - `v0.0.1+1`
 - `ensemble_bluetooth` - `v0.0.1+1`
 - `ensemble_location` - `v0.0.1+1`
 - `ensemble_camera` - `v0.0.1+1`
 - `ensemble_connect` - `v0.0.1+1`
 - `ensemble_deeplink` - `v0.0.1+1`
 - `ensemble_network_info` - `v0.0.1+1`
 - `ensemble_chat` - `v0.0.1+1`
 - `ensemble_contacts` - `v0.0.1+1`

---

#### `ensemble` - `v1.1.26`

 - **FIX**: ensure EnsembleConfigService is initialized before accessing config. ([1f8df899](https://github.com/ensembleUI/ensemble/commit/1f8df8997f7a9ab2dffae88ad96ac898cb49fa0a))


## 2025-02-21

### Changes

---

Packages with breaking changes:

 - There are no breaking changes in this release.

Packages with other changes:

 - [`ensemble` - `v1.1.25`](#ensemble---v1125)
 - [`ensemble_auth` - `v1.0.1`](#ensemble_auth---v101)
 - [`ensemble_chat` - `v0.0.1+1`](#ensemble_chat---v0011)
 - [`ensemble_location` - `v0.0.1+1`](#ensemble_location---v0011)
 - [`ensemble_camera` - `v0.0.1+1`](#ensemble_camera---v0011)
 - [`ensemble_bluetooth` - `v0.0.1+1`](#ensemble_bluetooth---v0011)
 - [`ensemble_file_manager` - `v0.0.1+1`](#ensemble_file_manager---v0011)
 - [`ensemble_deeplink` - `v0.0.1+1`](#ensemble_deeplink---v0011)
 - [`ensemble_contacts` - `v0.0.1+1`](#ensemble_contacts---v0011)
 - [`ensemble_connect` - `v0.0.1+1`](#ensemble_connect---v0011)
 - [`ensemble_network_info` - `v0.0.1+1`](#ensemble_network_info---v0011)

Packages with dependency updates only:

> Packages listed below depend on other packages in this workspace that have had changes. Their versions have been incremented to bump the minimum dependency versions of the packages they depend upon in this project.

 - `ensemble_auth` - `v1.0.1`
 - `ensemble_chat` - `v0.0.1+1`
 - `ensemble_location` - `v0.0.1+1`
 - `ensemble_camera` - `v0.0.1+1`
 - `ensemble_bluetooth` - `v0.0.1+1`
 - `ensemble_file_manager` - `v0.0.1+1`
 - `ensemble_deeplink` - `v0.0.1+1`
 - `ensemble_contacts` - `v0.0.1+1`
 - `ensemble_connect` - `v0.0.1+1`
 - `ensemble_network_info` - `v0.0.1+1`

---

#### `ensemble` - `v1.1.25`


## 2025-02-20

### Changes

---

Packages with breaking changes:

 - There are no breaking changes in this release.

Packages with other changes:

 - [`ensemble` - `v1.1.24`](#ensemble---v1124)
 - [`ensemble_contacts` - `v0.0.1+1`](#ensemble_contacts---v0011)
 - [`ensemble_location` - `v0.0.1+1`](#ensemble_location---v0011)
 - [`ensemble_chat` - `v0.0.1+1`](#ensemble_chat---v0011)
 - [`ensemble_file_manager` - `v0.0.1+1`](#ensemble_file_manager---v0011)
 - [`ensemble_auth` - `v1.0.1`](#ensemble_auth---v101)
 - [`ensemble_connect` - `v0.0.1+1`](#ensemble_connect---v0011)
 - [`ensemble_deeplink` - `v0.0.1+1`](#ensemble_deeplink---v0011)
 - [`ensemble_network_info` - `v0.0.1+1`](#ensemble_network_info---v0011)
 - [`ensemble_camera` - `v0.0.1+1`](#ensemble_camera---v0011)
 - [`ensemble_bluetooth` - `v0.0.1+1`](#ensemble_bluetooth---v0011)

Packages with dependency updates only:

> Packages listed below depend on other packages in this workspace that have had changes. Their versions have been incremented to bump the minimum dependency versions of the packages they depend upon in this project.

 - `ensemble_contacts` - `v0.0.1+1`
 - `ensemble_location` - `v0.0.1+1`
 - `ensemble_chat` - `v0.0.1+1`
 - `ensemble_file_manager` - `v0.0.1+1`
 - `ensemble_auth` - `v1.0.1`
 - `ensemble_connect` - `v0.0.1+1`
 - `ensemble_deeplink` - `v0.0.1+1`
 - `ensemble_network_info` - `v0.0.1+1`
 - `ensemble_camera` - `v0.0.1+1`
 - `ensemble_bluetooth` - `v0.0.1+1`

---

#### `ensemble` - `v1.1.24`

 - Bump "ensemble" to `1.1.24`.


## 2025-02-19

### Changes

---

Packages with breaking changes:

 - There are no breaking changes in this release.

Packages with other changes:

 - [`ensemble` - `v1.1.23`](#ensemble---v1123)
 - [`ensemble_file_manager` - `v0.0.1+1`](#ensemble_file_manager---v0011)
 - [`ensemble_bluetooth` - `v0.0.1+1`](#ensemble_bluetooth---v0011)
 - [`ensemble_auth` - `v1.0.1`](#ensemble_auth---v101)
 - [`ensemble_chat` - `v0.0.1+1`](#ensemble_chat---v0011)
 - [`ensemble_contacts` - `v0.0.1+1`](#ensemble_contacts---v0011)
 - [`ensemble_location` - `v0.0.1+1`](#ensemble_location---v0011)
 - [`ensemble_camera` - `v0.0.1+1`](#ensemble_camera---v0011)
 - [`ensemble_connect` - `v0.0.1+1`](#ensemble_connect---v0011)
 - [`ensemble_deeplink` - `v0.0.1+1`](#ensemble_deeplink---v0011)
 - [`ensemble_network_info` - `v0.0.1+1`](#ensemble_network_info---v0011)

Packages with dependency updates only:

> Packages listed below depend on other packages in this workspace that have had changes. Their versions have been incremented to bump the minimum dependency versions of the packages they depend upon in this project.

 - `ensemble_file_manager` - `v0.0.1+1`
 - `ensemble_bluetooth` - `v0.0.1+1`
 - `ensemble_auth` - `v1.0.1`
 - `ensemble_chat` - `v0.0.1+1`
 - `ensemble_contacts` - `v0.0.1+1`
 - `ensemble_location` - `v0.0.1+1`
 - `ensemble_camera` - `v0.0.1+1`
 - `ensemble_connect` - `v0.0.1+1`
 - `ensemble_deeplink` - `v0.0.1+1`
 - `ensemble_network_info` - `v0.0.1+1`

---

#### `ensemble` - `v1.1.23`


## 2025-02-13

### Changes

---

Packages with breaking changes:

 - There are no breaking changes in this release.

Packages with other changes:

 - [`ensemble` - `v1.1.22`](#ensemble---v1122)
 - [`ensemble_chat` - `v0.0.1+1`](#ensemble_chat---v0011)
 - [`ensemble_auth` - `v1.0.1`](#ensemble_auth---v101)
 - [`ensemble_location` - `v0.0.1+1`](#ensemble_location---v0011)
 - [`ensemble_camera` - `v0.0.1+1`](#ensemble_camera---v0011)
 - [`ensemble_contacts` - `v0.0.1+1`](#ensemble_contacts---v0011)
 - [`ensemble_file_manager` - `v0.0.1+1`](#ensemble_file_manager---v0011)
 - [`ensemble_bluetooth` - `v0.0.1+1`](#ensemble_bluetooth---v0011)
 - [`ensemble_connect` - `v0.0.1+1`](#ensemble_connect---v0011)
 - [`ensemble_deeplink` - `v0.0.1+1`](#ensemble_deeplink---v0011)
 - [`ensemble_network_info` - `v0.0.1+1`](#ensemble_network_info---v0011)

Packages with dependency updates only:

> Packages listed below depend on other packages in this workspace that have had changes. Their versions have been incremented to bump the minimum dependency versions of the packages they depend upon in this project.

 - `ensemble_chat` - `v0.0.1+1`
 - `ensemble_auth` - `v1.0.1`
 - `ensemble_location` - `v0.0.1+1`
 - `ensemble_camera` - `v0.0.1+1`
 - `ensemble_contacts` - `v0.0.1+1`
 - `ensemble_file_manager` - `v0.0.1+1`
 - `ensemble_bluetooth` - `v0.0.1+1`
 - `ensemble_connect` - `v0.0.1+1`
 - `ensemble_deeplink` - `v0.0.1+1`
 - `ensemble_network_info` - `v0.0.1+1`

---

#### `ensemble` - `v1.1.22`

 - **REFACTOR**: remove no internet widget. ([e03359b2](https://github.com/ensembleUI/ensemble/commit/e03359b2dd6b1290bea39c71c69e2a3d5ad27c13))
 - **REFACTOR**: replace offline widget with error screen for no internet connection. ([b0163a1b](https://github.com/ensembleUI/ensemble/commit/b0163a1ba20eb72c7a459afb3dfa59e1729cf9bf))
 - **FIX**: auto complete dropdown selected label. ([80b9c8f5](https://github.com/ensembleUI/ensemble/commit/80b9c8f54c753aca7884fd12ed449c5f019d981b))
 - **FEAT**: reinitialize app state when internet connectivity is restored. ([e914e337](https://github.com/ensembleUI/ensemble/commit/e914e337e54bbe539f08aa192b0a50b118708a00))
 - **FEAT**: implement internet connectivity check in runtime. ([30204d3b](https://github.com/ensembleUI/ensemble/commit/30204d3bb29324d9ae44380fc919b450cf30cfd0))


## 2025-02-07

### Changes

---

Packages with breaking changes:

 - There are no breaking changes in this release.

Packages with other changes:

 - [`ensemble` - `v1.1.21`](#ensemble---v1121)
 - [`ensemble_chat` - `v0.0.1+1`](#ensemble_chat---v0011)
 - [`ensemble_location` - `v0.0.1+1`](#ensemble_location---v0011)
 - [`ensemble_contacts` - `v0.0.1+1`](#ensemble_contacts---v0011)
 - [`ensemble_auth` - `v1.0.1`](#ensemble_auth---v101)
 - [`ensemble_camera` - `v0.0.1+1`](#ensemble_camera---v0011)
 - [`ensemble_file_manager` - `v0.0.1+1`](#ensemble_file_manager---v0011)
 - [`ensemble_bluetooth` - `v0.0.1+1`](#ensemble_bluetooth---v0011)
 - [`ensemble_connect` - `v0.0.1+1`](#ensemble_connect---v0011)
 - [`ensemble_deeplink` - `v0.0.1+1`](#ensemble_deeplink---v0011)
 - [`ensemble_network_info` - `v0.0.1+1`](#ensemble_network_info---v0011)

Packages with dependency updates only:

> Packages listed below depend on other packages in this workspace that have had changes. Their versions have been incremented to bump the minimum dependency versions of the packages they depend upon in this project.

 - `ensemble_chat` - `v0.0.1+1`
 - `ensemble_location` - `v0.0.1+1`
 - `ensemble_contacts` - `v0.0.1+1`
 - `ensemble_auth` - `v1.0.1`
 - `ensemble_camera` - `v0.0.1+1`
 - `ensemble_file_manager` - `v0.0.1+1`
 - `ensemble_bluetooth` - `v0.0.1+1`
 - `ensemble_connect` - `v0.0.1+1`
 - `ensemble_deeplink` - `v0.0.1+1`
 - `ensemble_network_info` - `v0.0.1+1`

---

#### `ensemble` - `v1.1.21`


## 2025-02-07

### Changes

---

Packages with breaking changes:

 - There are no breaking changes in this release.

Packages with other changes:

 - [`ensemble` - `v1.1.20`](#ensemble---v1120)
 - [`ensemble_chat` - `v0.0.1+1`](#ensemble_chat---v0011)
 - [`ensemble_auth` - `v1.0.1`](#ensemble_auth---v101)
 - [`ensemble_camera` - `v0.0.1+1`](#ensemble_camera---v0011)
 - [`ensemble_location` - `v0.0.1+1`](#ensemble_location---v0011)
 - [`ensemble_contacts` - `v0.0.1+1`](#ensemble_contacts---v0011)
 - [`ensemble_file_manager` - `v0.0.1+1`](#ensemble_file_manager---v0011)
 - [`ensemble_bluetooth` - `v0.0.1+1`](#ensemble_bluetooth---v0011)
 - [`ensemble_connect` - `v0.0.1+1`](#ensemble_connect---v0011)
 - [`ensemble_deeplink` - `v0.0.1+1`](#ensemble_deeplink---v0011)
 - [`ensemble_network_info` - `v0.0.1+1`](#ensemble_network_info---v0011)

Packages with dependency updates only:

> Packages listed below depend on other packages in this workspace that have had changes. Their versions have been incremented to bump the minimum dependency versions of the packages they depend upon in this project.

 - `ensemble_chat` - `v0.0.1+1`
 - `ensemble_auth` - `v1.0.1`
 - `ensemble_camera` - `v0.0.1+1`
 - `ensemble_location` - `v0.0.1+1`
 - `ensemble_contacts` - `v0.0.1+1`
 - `ensemble_file_manager` - `v0.0.1+1`
 - `ensemble_bluetooth` - `v0.0.1+1`
 - `ensemble_connect` - `v0.0.1+1`
 - `ensemble_deeplink` - `v0.0.1+1`
 - `ensemble_network_info` - `v0.0.1+1`

---

#### `ensemble` - `v1.1.20`

 - Bump "ensemble" to `1.1.20`.


## 2025-02-06

### Changes

---

Packages with breaking changes:

 - There are no breaking changes in this release.

Packages with other changes:

 - [`ensemble` - `v1.1.19`](#ensemble---v1119)
 - [`ensemble_auth` - `v1.0.1`](#ensemble_auth---v101)
 - [`ensemble_camera` - `v0.0.1+1`](#ensemble_camera---v0011)
 - [`ensemble_chat` - `v0.0.1+1`](#ensemble_chat---v0011)
 - [`ensemble_file_manager` - `v0.0.1+1`](#ensemble_file_manager---v0011)
 - [`ensemble_contacts` - `v0.0.1+1`](#ensemble_contacts---v0011)
 - [`ensemble_bluetooth` - `v0.0.1+1`](#ensemble_bluetooth---v0011)
 - [`ensemble_deeplink` - `v0.0.1+1`](#ensemble_deeplink---v0011)
 - [`ensemble_connect` - `v0.0.1+1`](#ensemble_connect---v0011)
 - [`ensemble_location` - `v0.0.1+1`](#ensemble_location---v0011)
 - [`ensemble_network_info` - `v0.0.1+1`](#ensemble_network_info---v0011)

Packages with dependency updates only:

> Packages listed below depend on other packages in this workspace that have had changes. Their versions have been incremented to bump the minimum dependency versions of the packages they depend upon in this project.

 - `ensemble_auth` - `v1.0.1`
 - `ensemble_camera` - `v0.0.1+1`
 - `ensemble_chat` - `v0.0.1+1`
 - `ensemble_file_manager` - `v0.0.1+1`
 - `ensemble_contacts` - `v0.0.1+1`
 - `ensemble_bluetooth` - `v0.0.1+1`
 - `ensemble_deeplink` - `v0.0.1+1`
 - `ensemble_connect` - `v0.0.1+1`
 - `ensemble_location` - `v0.0.1+1`
 - `ensemble_network_info` - `v0.0.1+1`

---

#### `ensemble` - `v1.1.19`


## 2025-01-30

### Changes

---

Packages with breaking changes:

 - There are no breaking changes in this release.

Packages with other changes:

 - [`ensemble` - `v1.1.18`](#ensemble---v1118)
 - [`ensemble_chat` - `v0.0.1+1`](#ensemble_chat---v0011)
 - [`ensemble_auth` - `v1.0.1`](#ensemble_auth---v101)
 - [`ensemble_camera` - `v0.0.1+1`](#ensemble_camera---v0011)
 - [`ensemble_location` - `v0.0.1+1`](#ensemble_location---v0011)
 - [`ensemble_contacts` - `v0.0.1+1`](#ensemble_contacts---v0011)
 - [`ensemble_file_manager` - `v0.0.1+1`](#ensemble_file_manager---v0011)
 - [`ensemble_bluetooth` - `v0.0.1+1`](#ensemble_bluetooth---v0011)
 - [`ensemble_connect` - `v0.0.1+1`](#ensemble_connect---v0011)
 - [`ensemble_deeplink` - `v0.0.1+1`](#ensemble_deeplink---v0011)
 - [`ensemble_network_info` - `v0.0.1+1`](#ensemble_network_info---v0011)

Packages with dependency updates only:

> Packages listed below depend on other packages in this workspace that have had changes. Their versions have been incremented to bump the minimum dependency versions of the packages they depend upon in this project.

 - `ensemble_chat` - `v0.0.1+1`
 - `ensemble_auth` - `v1.0.1`
 - `ensemble_camera` - `v0.0.1+1`
 - `ensemble_location` - `v0.0.1+1`
 - `ensemble_contacts` - `v0.0.1+1`
 - `ensemble_file_manager` - `v0.0.1+1`
 - `ensemble_bluetooth` - `v0.0.1+1`
 - `ensemble_connect` - `v0.0.1+1`
 - `ensemble_deeplink` - `v0.0.1+1`
 - `ensemble_network_info` - `v0.0.1+1`

---

#### `ensemble` - `v1.1.18`


## 2025-01-23

### Changes

---

Packages with breaking changes:

 - There are no breaking changes in this release.

Packages with other changes:

 - [`ensemble` - `v1.1.17`](#ensemble---v1117)
 - [`ensemble_chat` - `v0.0.1+1`](#ensemble_chat---v0011)
 - [`ensemble_auth` - `v1.0.1`](#ensemble_auth---v101)
 - [`ensemble_camera` - `v0.0.1+1`](#ensemble_camera---v0011)
 - [`ensemble_location` - `v0.0.1+1`](#ensemble_location---v0011)
 - [`ensemble_contacts` - `v0.0.1+1`](#ensemble_contacts---v0011)
 - [`ensemble_file_manager` - `v0.0.1+1`](#ensemble_file_manager---v0011)
 - [`ensemble_bluetooth` - `v0.0.1+1`](#ensemble_bluetooth---v0011)
 - [`ensemble_connect` - `v0.0.1+1`](#ensemble_connect---v0011)
 - [`ensemble_deeplink` - `v0.0.1+1`](#ensemble_deeplink---v0011)
 - [`ensemble_network_info` - `v0.0.1+1`](#ensemble_network_info---v0011)

Packages with dependency updates only:

> Packages listed below depend on other packages in this workspace that have had changes. Their versions have been incremented to bump the minimum dependency versions of the packages they depend upon in this project.

 - `ensemble_chat` - `v0.0.1+1`
 - `ensemble_auth` - `v1.0.1`
 - `ensemble_camera` - `v0.0.1+1`
 - `ensemble_location` - `v0.0.1+1`
 - `ensemble_contacts` - `v0.0.1+1`
 - `ensemble_file_manager` - `v0.0.1+1`
 - `ensemble_bluetooth` - `v0.0.1+1`
 - `ensemble_connect` - `v0.0.1+1`
 - `ensemble_deeplink` - `v0.0.1+1`
 - `ensemble_network_info` - `v0.0.1+1`

---

#### `ensemble` - `v1.1.17`

 - **FIX**: bad state no element on scrollabletabbar. ([f45b71e6](https://github.com/ensembleUI/ensemble/commit/f45b71e67caef2fc7753a837a7c1f27db0eeb4a2))


## 2025-01-23

### Changes

---

Packages with breaking changes:

 - There are no breaking changes in this release.

Packages with other changes:

 - [`ensemble` - `v1.1.16`](#ensemble---v1116)
 - [`ensemble_auth` - `v1.0.1`](#ensemble_auth---v101)
 - [`ensemble_chat` - `v0.0.1+1`](#ensemble_chat---v0011)
 - [`ensemble_location` - `v0.0.1+1`](#ensemble_location---v0011)
 - [`ensemble_camera` - `v0.0.1+1`](#ensemble_camera---v0011)
 - [`ensemble_bluetooth` - `v0.0.1+1`](#ensemble_bluetooth---v0011)
 - [`ensemble_file_manager` - `v0.0.1+1`](#ensemble_file_manager---v0011)
 - [`ensemble_contacts` - `v0.0.1+1`](#ensemble_contacts---v0011)
 - [`ensemble_connect` - `v0.0.1+1`](#ensemble_connect---v0011)
 - [`ensemble_deeplink` - `v0.0.1+1`](#ensemble_deeplink---v0011)
 - [`ensemble_network_info` - `v0.0.1+1`](#ensemble_network_info---v0011)

Packages with dependency updates only:

> Packages listed below depend on other packages in this workspace that have had changes. Their versions have been incremented to bump the minimum dependency versions of the packages they depend upon in this project.

 - `ensemble_auth` - `v1.0.1`
 - `ensemble_chat` - `v0.0.1+1`
 - `ensemble_location` - `v0.0.1+1`
 - `ensemble_camera` - `v0.0.1+1`
 - `ensemble_bluetooth` - `v0.0.1+1`
 - `ensemble_file_manager` - `v0.0.1+1`
 - `ensemble_contacts` - `v0.0.1+1`
 - `ensemble_connect` - `v0.0.1+1`
 - `ensemble_deeplink` - `v0.0.1+1`
 - `ensemble_network_info` - `v0.0.1+1`

---

#### `ensemble` - `v1.1.16`

 - **REFACTOR**: make phoneNumber optional and handle empty values in verification actions. ([49810b31](https://github.com/ensembleUI/ensemble/commit/49810b315fb461964d8839b5b619538611f63cbb))
 - **REFACTOR**: simplify payload handling in verification code actions. ([0441b40c](https://github.com/ensembleUI/ensemble/commit/0441b40c7e355eae9e7960f9ea15b41571d5d19d))
 - **REFACTOR**: rename otp verification methods. ([7e3408e0](https://github.com/ensembleUI/ensemble/commit/7e3408e01a1006700be01e1f4403395eebd13f32))
 - **FEAT**: update validateVerificationCode to return user and idToken, enhance onSuccess callback. ([33abb106](https://github.com/ensembleUI/ensemble/commit/33abb10689de2fcb5328194a44097a6757e0298d))
 - **FEAT**: add onVerificationFailure callback to handle verification errors more effectively. ([08bc0ac6](https://github.com/ensembleUI/ensemble/commit/08bc0ac676139b543e24694f290df58dd57d4f13))
 - **FEAT**: add method parameter to verification code actions for improved method handling. ([976adb71](https://github.com/ensembleUI/ensemble/commit/976adb7154ac3a8007828a6bf74e8d9c6c7d5a3c))
 - **FEAT**: add provider parameter to verification code actions for enhanced flexibility. ([440e1f32](https://github.com/ensembleUI/ensemble/commit/440e1f323706ac47243950cdceef441cc00b8694))
 - **FEAT**: implement phone verification actions with firebase phone auth. ([5927c37c](https://github.com/ensembleUI/ensemble/commit/5927c37c9b636f7acf7c480d26db9c8d0217c90e))


## 2025-01-16

### Changes

---

Packages with breaking changes:

 - There are no breaking changes in this release.

Packages with other changes:

 - [`ensemble` - `v1.1.15`](#ensemble---v1115)
 - [`ensemble_chat` - `v0.0.1+1`](#ensemble_chat---v0011)
 - [`ensemble_auth` - `v1.0.1`](#ensemble_auth---v101)
 - [`ensemble_camera` - `v0.0.1+1`](#ensemble_camera---v0011)
 - [`ensemble_location` - `v0.0.1+1`](#ensemble_location---v0011)
 - [`ensemble_contacts` - `v0.0.1+1`](#ensemble_contacts---v0011)
 - [`ensemble_file_manager` - `v0.0.1+1`](#ensemble_file_manager---v0011)
 - [`ensemble_bluetooth` - `v0.0.1+1`](#ensemble_bluetooth---v0011)
 - [`ensemble_connect` - `v0.0.1+1`](#ensemble_connect---v0011)
 - [`ensemble_deeplink` - `v0.0.1+1`](#ensemble_deeplink---v0011)
 - [`ensemble_network_info` - `v0.0.1+1`](#ensemble_network_info---v0011)

Packages with dependency updates only:

> Packages listed below depend on other packages in this workspace that have had changes. Their versions have been incremented to bump the minimum dependency versions of the packages they depend upon in this project.

 - `ensemble_chat` - `v0.0.1+1`
 - `ensemble_auth` - `v1.0.1`
 - `ensemble_camera` - `v0.0.1+1`
 - `ensemble_location` - `v0.0.1+1`
 - `ensemble_contacts` - `v0.0.1+1`
 - `ensemble_file_manager` - `v0.0.1+1`
 - `ensemble_bluetooth` - `v0.0.1+1`
 - `ensemble_connect` - `v0.0.1+1`
 - `ensemble_deeplink` - `v0.0.1+1`
 - `ensemble_network_info` - `v0.0.1+1`

---

#### `ensemble` - `v1.1.15`

 - **FIX**: type comma. ([f0749e36](https://github.com/ensembleUI/ensemble/commit/f0749e36da3e1f3e39866039b1062bd8f81319ee))
 - **FIX**: typo missing semi-colon. ([76d0d99a](https://github.com/ensembleUI/ensemble/commit/76d0d99a8a7f0a2b0f583cb7888c649cfd0b3282))


## 2025-01-07

### Changes

---

Packages with breaking changes:

 - There are no breaking changes in this release.

Packages with other changes:

 - [`ensemble` - `v1.1.14`](#ensemble---v1114)
 - [`ensemble_auth` - `v1.0.1`](#ensemble_auth---v101)
 - [`ensemble_camera` - `v0.0.1+1`](#ensemble_camera---v0011)
 - [`ensemble_chat` - `v0.0.1+1`](#ensemble_chat---v0011)
 - [`ensemble_connect` - `v0.0.1+1`](#ensemble_connect---v0011)
 - [`ensemble_contacts` - `v0.0.1+1`](#ensemble_contacts---v0011)
 - [`ensemble_deeplink` - `v0.0.1+1`](#ensemble_deeplink---v0011)
 - [`ensemble_bluetooth` - `v0.0.1+1`](#ensemble_bluetooth---v0011)
 - [`ensemble_network_info` - `v0.0.1+1`](#ensemble_network_info---v0011)
 - [`ensemble_file_manager` - `v0.0.1+1`](#ensemble_file_manager---v0011)
 - [`ensemble_location` - `v0.0.1+1`](#ensemble_location---v0011)

Packages with dependency updates only:

> Packages listed below depend on other packages in this workspace that have had changes. Their versions have been incremented to bump the minimum dependency versions of the packages they depend upon in this project.

 - `ensemble_auth` - `v1.0.1`
 - `ensemble_camera` - `v0.0.1+1`
 - `ensemble_chat` - `v0.0.1+1`
 - `ensemble_connect` - `v0.0.1+1`
 - `ensemble_contacts` - `v0.0.1+1`
 - `ensemble_deeplink` - `v0.0.1+1`
 - `ensemble_bluetooth` - `v0.0.1+1`
 - `ensemble_network_info` - `v0.0.1+1`
 - `ensemble_file_manager` - `v0.0.1+1`
 - `ensemble_location` - `v0.0.1+1`

---

#### `ensemble` - `v1.1.14`

# Change Log

All notable changes to this project will be documented in this file.
See [Conventional Commits](https://conventionalcommits.org) for commit guidelines.

## 2025-01-03

### Changes

---

Packages with breaking changes:

 - There are no breaking changes in this release.

Packages with other changes:

 - [`ensemble` - `v1.1.13`](#ensemble---v1113)
 - [`ensemble_chat` - `v0.0.1+1`](#ensemble_chat---v0011)
 - [`ensemble_auth` - `v1.0.1`](#ensemble_auth---v101)
 - [`ensemble_location` - `v0.0.1+1`](#ensemble_location---v0011)
 - [`ensemble_camera` - `v0.0.1+1`](#ensemble_camera---v0011)
 - [`ensemble_contacts` - `v0.0.1+1`](#ensemble_contacts---v0011)
 - [`ensemble_bluetooth` - `v0.0.1+1`](#ensemble_bluetooth---v0011)
 - [`ensemble_file_manager` - `v0.0.1+1`](#ensemble_file_manager---v0011)
 - [`ensemble_connect` - `v0.0.1+1`](#ensemble_connect---v0011)
 - [`ensemble_deeplink` - `v0.0.1+1`](#ensemble_deeplink---v0011)
 - [`ensemble_network_info` - `v0.0.1+1`](#ensemble_network_info---v0011)

Packages with dependency updates only:

> Packages listed below depend on other packages in this workspace that have had changes. Their versions have been incremented to bump the minimum dependency versions of the packages they depend upon in this project.

 - `ensemble_chat` - `v0.0.1+1`
 - `ensemble_auth` - `v1.0.1`
 - `ensemble_location` - `v0.0.1+1`
 - `ensemble_camera` - `v0.0.1+1`
 - `ensemble_contacts` - `v0.0.1+1`
 - `ensemble_bluetooth` - `v0.0.1+1`
 - `ensemble_file_manager` - `v0.0.1+1`
 - `ensemble_connect` - `v0.0.1+1`
 - `ensemble_deeplink` - `v0.0.1+1`
 - `ensemble_network_info` - `v0.0.1+1`

---

#### `ensemble` - `v1.1.13`

 - Moengage Module Release

 - **FIX**: unreliable showpreview. ([2365d35e](https://github.com/ensembleUI/ensemble/commit/2365d35e5b44743d1924ce5c6e7875676858296b))


## 2024-12-16

### Changes

---

Packages with breaking changes:

 - There are no breaking changes in this release.

Packages with other changes:

 - [`ensemble` - `v1.1.12`](#ensemble---v1112)
 - [`ensemble_auth` - `v1.0.1`](#ensemble_auth---v101)
 - [`ensemble_chat` - `v0.0.1+1`](#ensemble_chat---v0011)
 - [`ensemble_camera` - `v0.0.1+1`](#ensemble_camera---v0011)
 - [`ensemble_connect` - `v0.0.1+1`](#ensemble_connect---v0011)
 - [`ensemble_contacts` - `v0.0.1+1`](#ensemble_contacts---v0011)
 - [`ensemble_file_manager` - `v0.0.1+1`](#ensemble_file_manager---v0011)
 - [`ensemble_location` - `v0.0.1+1`](#ensemble_location---v0011)
 - [`ensemble_bluetooth` - `v0.0.1+1`](#ensemble_bluetooth---v0011)
 - [`ensemble_network_info` - `v0.0.1+1`](#ensemble_network_info---v0011)
 - [`ensemble_deeplink` - `v0.0.1+1`](#ensemble_deeplink---v0011)

Packages with dependency updates only:

> Packages listed below depend on other packages in this workspace that have had changes. Their versions have been incremented to bump the minimum dependency versions of the packages they depend upon in this project.

 - `ensemble_auth` - `v1.0.1`
 - `ensemble_chat` - `v0.0.1+1`
 - `ensemble_camera` - `v0.0.1+1`
 - `ensemble_connect` - `v0.0.1+1`
 - `ensemble_contacts` - `v0.0.1+1`
 - `ensemble_file_manager` - `v0.0.1+1`
 - `ensemble_location` - `v0.0.1+1`
 - `ensemble_bluetooth` - `v0.0.1+1`
 - `ensemble_network_info` - `v0.0.1+1`
 - `ensemble_deeplink` - `v0.0.1+1`

---

#### `ensemble` - `v1.1.12`

 - **FIX**: fluttertoast breaking changes. ([d29696d3](https://github.com/ensembleUI/ensemble/commit/d29696d3a4869ce0837c1f200e5ccfe7aa1449f7))


## 2024-12-11

### Changes

---

Packages with breaking changes:

 - There are no breaking changes in this release.

Packages with other changes:

 - [`ensemble` - `v1.1.11`](#ensemble---v1111)
 - [`ensemble_chat` - `v0.0.1+1`](#ensemble_chat---v0011)
 - [`ensemble_auth` - `v1.0.1`](#ensemble_auth---v101)
 - [`ensemble_camera` - `v0.0.1+1`](#ensemble_camera---v0011)
 - [`ensemble_contacts` - `v0.0.1+1`](#ensemble_contacts---v0011)
 - [`ensemble_location` - `v0.0.1+1`](#ensemble_location---v0011)
 - [`ensemble_file_manager` - `v0.0.1+1`](#ensemble_file_manager---v0011)
 - [`ensemble_connect` - `v0.0.1+1`](#ensemble_connect---v0011)
 - [`ensemble_bluetooth` - `v0.0.1+1`](#ensemble_bluetooth---v0011)
 - [`ensemble_deeplink` - `v0.0.1+1`](#ensemble_deeplink---v0011)
 - [`ensemble_network_info` - `v0.0.1+1`](#ensemble_network_info---v0011)

Packages with dependency updates only:

> Packages listed below depend on other packages in this workspace that have had changes. Their versions have been incremented to bump the minimum dependency versions of the packages they depend upon in this project.

 - `ensemble_chat` - `v0.0.1+1`
 - `ensemble_auth` - `v1.0.1`
 - `ensemble_camera` - `v0.0.1+1`
 - `ensemble_contacts` - `v0.0.1+1`
 - `ensemble_location` - `v0.0.1+1`
 - `ensemble_file_manager` - `v0.0.1+1`
 - `ensemble_connect` - `v0.0.1+1`
 - `ensemble_bluetooth` - `v0.0.1+1`
 - `ensemble_deeplink` - `v0.0.1+1`
 - `ensemble_network_info` - `v0.0.1+1`

---

#### `ensemble` - `v1.1.11`


## 2024-12-09

### Changes

---

Packages with breaking changes:

 - There are no breaking changes in this release.

Packages with other changes:

 - [`ensemble` - `v1.1.10`](#ensemble---v1110)
 - [`ensemble_chat` - `v0.0.1+1`](#ensemble_chat---v0011)
 - [`ensemble_camera` - `v0.0.1+1`](#ensemble_camera---v0011)
 - [`ensemble_auth` - `v1.0.1`](#ensemble_auth---v101)
 - [`ensemble_file_manager` - `v0.0.1+1`](#ensemble_file_manager---v0011)
 - [`ensemble_location` - `v0.0.1+1`](#ensemble_location---v0011)
 - [`ensemble_bluetooth` - `v0.0.1+1`](#ensemble_bluetooth---v0011)
 - [`ensemble_contacts` - `v0.0.1+1`](#ensemble_contacts---v0011)
 - [`ensemble_connect` - `v0.0.1+1`](#ensemble_connect---v0011)
 - [`ensemble_network_info` - `v0.0.1+1`](#ensemble_network_info---v0011)
 - [`ensemble_deeplink` - `v0.0.1+1`](#ensemble_deeplink---v0011)

Packages with dependency updates only:

> Packages listed below depend on other packages in this workspace that have had changes. Their versions have been incremented to bump the minimum dependency versions of the packages they depend upon in this project.

 - `ensemble_chat` - `v0.0.1+1`
 - `ensemble_camera` - `v0.0.1+1`
 - `ensemble_auth` - `v1.0.1`
 - `ensemble_file_manager` - `v0.0.1+1`
 - `ensemble_location` - `v0.0.1+1`
 - `ensemble_bluetooth` - `v0.0.1+1`
 - `ensemble_contacts` - `v0.0.1+1`
 - `ensemble_connect` - `v0.0.1+1`
 - `ensemble_network_info` - `v0.0.1+1`
 - `ensemble_deeplink` - `v0.0.1+1`

---

#### `ensemble` - `v1.1.10`

 - **FIX**: multiple navigator key. ([7ae53f25](https://github.com/ensembleUI/ensemble/commit/7ae53f2542790c5fe0ec616d98f7aba69f277e3b))


## 2024-11-28

### Changes

---

Packages with breaking changes:

 - There are no breaking changes in this release.

Packages with other changes:

 - [`ensemble` - `v1.1.8`](#ensemble---v118)
 - [`ensemble_chat` - `v0.0.1+1`](#ensemble_chat---v0011)
 - [`ensemble_location` - `v0.0.1+1`](#ensemble_location---v0011)
 - [`ensemble_contacts` - `v0.0.1+1`](#ensemble_contacts---v0011)
 - [`ensemble_auth` - `v1.0.1`](#ensemble_auth---v101)
 - [`ensemble_camera` - `v0.0.1+1`](#ensemble_camera---v0011)
 - [`ensemble_file_manager` - `v0.0.1+1`](#ensemble_file_manager---v0011)
 - [`ensemble_connect` - `v0.0.1+1`](#ensemble_connect---v0011)
 - [`ensemble_bluetooth` - `v0.0.1+1`](#ensemble_bluetooth---v0011)
 - [`ensemble_deeplink` - `v0.0.1+1`](#ensemble_deeplink---v0011)
 - [`ensemble_network_info` - `v0.0.1+1`](#ensemble_network_info---v0011)

Packages with dependency updates only:

> Packages listed below depend on other packages in this workspace that have had changes. Their versions have been incremented to bump the minimum dependency versions of the packages they depend upon in this project.

 - `ensemble_chat` - `v0.0.1+1`
 - `ensemble_location` - `v0.0.1+1`
 - `ensemble_contacts` - `v0.0.1+1`
 - `ensemble_auth` - `v1.0.1`
 - `ensemble_camera` - `v0.0.1+1`
 - `ensemble_file_manager` - `v0.0.1+1`
 - `ensemble_connect` - `v0.0.1+1`
 - `ensemble_bluetooth` - `v0.0.1+1`
 - `ensemble_deeplink` - `v0.0.1+1`
 - `ensemble_network_info` - `v0.0.1+1`

---

#### `ensemble` - `v1.1.8`

 - Bump "ensemble" to `1.1.8`.


## 2024-11-27

### Changes

---

Packages with breaking changes:

 - There are no breaking changes in this release.

Packages with other changes:

 - [`ensemble` - `v1.1.6`](#ensemble---v116)
 - [`ensemble_camera` - `v0.0.1+1`](#ensemble_camera---v0011)
 - [`ensemble_chat` - `v0.0.1+1`](#ensemble_chat---v0011)
 - [`ensemble_auth` - `v1.0.1`](#ensemble_auth---v101)
 - [`ensemble_location` - `v0.0.1+1`](#ensemble_location---v0011)
 - [`ensemble_contacts` - `v0.0.1+1`](#ensemble_contacts---v0011)
 - [`ensemble_file_manager` - `v0.0.1+1`](#ensemble_file_manager---v0011)
 - [`ensemble_bluetooth` - `v0.0.1+1`](#ensemble_bluetooth---v0011)
 - [`ensemble_connect` - `v0.0.1+1`](#ensemble_connect---v0011)
 - [`ensemble_deeplink` - `v0.0.1+1`](#ensemble_deeplink---v0011)
 - [`ensemble_network_info` - `v0.0.1+1`](#ensemble_network_info---v0011)

Packages with dependency updates only:

> Packages listed below depend on other packages in this workspace that have had changes. Their versions have been incremented to bump the minimum dependency versions of the packages they depend upon in this project.

 - `ensemble_camera` - `v0.0.1+1`
 - `ensemble_chat` - `v0.0.1+1`
 - `ensemble_auth` - `v1.0.1`
 - `ensemble_location` - `v0.0.1+1`
 - `ensemble_contacts` - `v0.0.1+1`
 - `ensemble_file_manager` - `v0.0.1+1`
 - `ensemble_bluetooth` - `v0.0.1+1`
 - `ensemble_connect` - `v0.0.1+1`
 - `ensemble_deeplink` - `v0.0.1+1`
 - `ensemble_network_info` - `v0.0.1+1`

---

#### `ensemble` - `v1.1.6`

 - Bump "ensemble" to `1.1.6`.


## 2024-11-26

### Changes

---

Packages with breaking changes:

 - There are no breaking changes in this release.

Packages with other changes:

 - [`ensemble` - `v1.1.5`](#ensemble---v115)
 - [`ensemble_chat` - `v0.0.1+1`](#ensemble_chat---v0011)
 - [`ensemble_auth` - `v1.0.1`](#ensemble_auth---v101)
 - [`ensemble_camera` - `v0.0.1+1`](#ensemble_camera---v0011)
 - [`ensemble_contacts` - `v0.0.1+1`](#ensemble_contacts---v0011)
 - [`ensemble_location` - `v0.0.1+1`](#ensemble_location---v0011)
 - [`ensemble_file_manager` - `v0.0.1+1`](#ensemble_file_manager---v0011)
 - [`ensemble_bluetooth` - `v0.0.1+1`](#ensemble_bluetooth---v0011)
 - [`ensemble_connect` - `v0.0.1+1`](#ensemble_connect---v0011)
 - [`ensemble_network_info` - `v0.0.1+1`](#ensemble_network_info---v0011)
 - [`ensemble_deeplink` - `v0.0.1+1`](#ensemble_deeplink---v0011)

Packages with dependency updates only:

> Packages listed below depend on other packages in this workspace that have had changes. Their versions have been incremented to bump the minimum dependency versions of the packages they depend upon in this project.

 - `ensemble_chat` - `v0.0.1+1`
 - `ensemble_auth` - `v1.0.1`
 - `ensemble_camera` - `v0.0.1+1`
 - `ensemble_contacts` - `v0.0.1+1`
 - `ensemble_location` - `v0.0.1+1`
 - `ensemble_file_manager` - `v0.0.1+1`
 - `ensemble_bluetooth` - `v0.0.1+1`
 - `ensemble_connect` - `v0.0.1+1`
 - `ensemble_network_info` - `v0.0.1+1`
 - `ensemble_deeplink` - `v0.0.1+1`

---

#### `ensemble` - `v1.1.5`

 - **FIX**: uninitialized getIt and handle externalKey properly. ([9b46738a](https://github.com/ensembleUI/ensemble/commit/9b46738a4a9cde57f09db7f40d174baed9e57550))


## 2024-11-18

### Changes

---

Packages with breaking changes:

 - There are no breaking changes in this release.

Packages with other changes:

 - [`ensemble` - `v1.1.4`](#ensemble---v114)
 - [`ensemble_auth` - `v1.0.1`](#ensemble_auth---v101)
 - [`ensemble_chat` - `v0.0.1+1`](#ensemble_chat---v0011)
 - [`ensemble_camera` - `v0.0.1+1`](#ensemble_camera---v0011)
 - [`ensemble_location` - `v0.0.1+1`](#ensemble_location---v0011)
 - [`ensemble_contacts` - `v0.0.1+1`](#ensemble_contacts---v0011)
 - [`ensemble_file_manager` - `v0.0.1+1`](#ensemble_file_manager---v0011)
 - [`ensemble_bluetooth` - `v0.0.1+1`](#ensemble_bluetooth---v0011)
 - [`ensemble_connect` - `v0.0.1+1`](#ensemble_connect---v0011)
 - [`ensemble_deeplink` - `v0.0.1+1`](#ensemble_deeplink---v0011)
 - [`ensemble_network_info` - `v0.0.1+1`](#ensemble_network_info---v0011)

Packages with dependency updates only:

> Packages listed below depend on other packages in this workspace that have had changes. Their versions have been incremented to bump the minimum dependency versions of the packages they depend upon in this project.

 - `ensemble_auth` - `v1.0.1`
 - `ensemble_chat` - `v0.0.1+1`
 - `ensemble_camera` - `v0.0.1+1`
 - `ensemble_location` - `v0.0.1+1`
 - `ensemble_contacts` - `v0.0.1+1`
 - `ensemble_file_manager` - `v0.0.1+1`
 - `ensemble_bluetooth` - `v0.0.1+1`
 - `ensemble_connect` - `v0.0.1+1`
 - `ensemble_deeplink` - `v0.0.1+1`
 - `ensemble_network_info` - `v0.0.1+1`

---

#### `ensemble` - `v1.1.4`

 - Ensemble version with flutter 3.24.3 support


## 2024-11-18

### Changes

---

Packages with breaking changes:

 - There are no breaking changes in this release.

Packages with other changes:

 - [`ensemble` - `v1.1.3`](#ensemble---v113)
 - [`ensemble_chat` - `v0.0.1+1`](#ensemble_chat---v0011)
 - [`ensemble_auth` - `v1.0.1`](#ensemble_auth---v101)
 - [`ensemble_camera` - `v0.0.1+1`](#ensemble_camera---v0011)
 - [`ensemble_location` - `v0.0.1+1`](#ensemble_location---v0011)
 - [`ensemble_contacts` - `v0.0.1+1`](#ensemble_contacts---v0011)
 - [`ensemble_file_manager` - `v0.0.1+1`](#ensemble_file_manager---v0011)
 - [`ensemble_bluetooth` - `v0.0.1+1`](#ensemble_bluetooth---v0011)
 - [`ensemble_connect` - `v0.0.1+1`](#ensemble_connect---v0011)
 - [`ensemble_deeplink` - `v0.0.1+1`](#ensemble_deeplink---v0011)
 - [`ensemble_network_info` - `v0.0.1+1`](#ensemble_network_info---v0011)

Packages with dependency updates only:

> Packages listed below depend on other packages in this workspace that have had changes. Their versions have been incremented to bump the minimum dependency versions of the packages they depend upon in this project.

 - `ensemble_chat` - `v0.0.1+1`
 - `ensemble_auth` - `v1.0.1`
 - `ensemble_camera` - `v0.0.1+1`
 - `ensemble_location` - `v0.0.1+1`
 - `ensemble_contacts` - `v0.0.1+1`
 - `ensemble_file_manager` - `v0.0.1+1`
 - `ensemble_bluetooth` - `v0.0.1+1`
 - `ensemble_connect` - `v0.0.1+1`
 - `ensemble_deeplink` - `v0.0.1+1`
 - `ensemble_network_info` - `v0.0.1+1`

---

#### `ensemble` - `v1.1.3`

 - last ensemble version to support flutter 3.19.5

 - **FEAT**: Add reactive orientation support to Device class. ([47fc9314](https://github.com/ensembleUI/ensemble/commit/47fc93148c1eeaea7e87c4eb4131aa368726e9f7))


## 2024-11-14

### Changes

---

Packages with breaking changes:

 - There are no breaking changes in this release.

Packages with other changes:

 - [`ensemble` - `v1.1.2`](#ensemble---v112)
 - [`ensemble_auth` - `v1.0.1`](#ensemble_auth---v101)
 - [`ensemble_camera` - `v0.0.1+1`](#ensemble_camera---v0011)
 - [`ensemble_contacts` - `v0.0.1+1`](#ensemble_contacts---v0011)
 - [`ensemble_bluetooth` - `v0.0.1+1`](#ensemble_bluetooth---v0011)
 - [`ensemble_chat` - `v0.0.1+1`](#ensemble_chat---v0011)
 - [`ensemble_location` - `v0.0.1+1`](#ensemble_location---v0011)
 - [`ensemble_connect` - `v0.0.1+1`](#ensemble_connect---v0011)
 - [`ensemble_network_info` - `v0.0.1+1`](#ensemble_network_info---v0011)
 - [`ensemble_deeplink` - `v0.0.1+1`](#ensemble_deeplink---v0011)
 - [`ensemble_file_manager` - `v0.0.1+1`](#ensemble_file_manager---v0011)

Packages with dependency updates only:

> Packages listed below depend on other packages in this workspace that have had changes. Their versions have been incremented to bump the minimum dependency versions of the packages they depend upon in this project.

 - `ensemble_auth` - `v1.0.1`
 - `ensemble_camera` - `v0.0.1+1`
 - `ensemble_contacts` - `v0.0.1+1`
 - `ensemble_bluetooth` - `v0.0.1+1`
 - `ensemble_chat` - `v0.0.1+1`
 - `ensemble_location` - `v0.0.1+1`
 - `ensemble_connect` - `v0.0.1+1`
 - `ensemble_network_info` - `v0.0.1+1`
 - `ensemble_deeplink` - `v0.0.1+1`
 - `ensemble_file_manager` - `v0.0.1+1`

---

#### `ensemble` - `v1.1.2`

 - last ensemble support for 3.19.5


## 2024-11-08

### Changes

---

Packages with breaking changes:

 - There are no breaking changes in this release.

Packages with other changes:

 - [`ensemble` - `v1.1.1`](#ensemble---v111)
 - [`ensemble_chat` - `v0.0.1+1`](#ensemble_chat---v0011)
 - [`ensemble_auth` - `v1.0.1`](#ensemble_auth---v101)
 - [`ensemble_contacts` - `v0.0.1+1`](#ensemble_contacts---v0011)
 - [`ensemble_camera` - `v0.0.1+1`](#ensemble_camera---v0011)
 - [`ensemble_location` - `v0.0.1+1`](#ensemble_location---v0011)
 - [`ensemble_file_manager` - `v0.0.1+1`](#ensemble_file_manager---v0011)
 - [`ensemble_bluetooth` - `v0.0.1+1`](#ensemble_bluetooth---v0011)
 - [`ensemble_connect` - `v0.0.1+1`](#ensemble_connect---v0011)
 - [`ensemble_deeplink` - `v0.0.1+1`](#ensemble_deeplink---v0011)
 - [`ensemble_network_info` - `v0.0.1+1`](#ensemble_network_info---v0011)

Packages with dependency updates only:

> Packages listed below depend on other packages in this workspace that have had changes. Their versions have been incremented to bump the minimum dependency versions of the packages they depend upon in this project.

 - `ensemble_chat` - `v0.0.1+1`
 - `ensemble_auth` - `v1.0.1`
 - `ensemble_contacts` - `v0.0.1+1`
 - `ensemble_camera` - `v0.0.1+1`
 - `ensemble_location` - `v0.0.1+1`
 - `ensemble_file_manager` - `v0.0.1+1`
 - `ensemble_bluetooth` - `v0.0.1+1`
 - `ensemble_connect` - `v0.0.1+1`
 - `ensemble_deeplink` - `v0.0.1+1`
 - `ensemble_network_info` - `v0.0.1+1`

---

#### `ensemble` - `v1.1.1`


## 2024-10-08

### Changes

---

Packages with breaking changes:

 - There are no breaking changes in this release.

Packages with other changes:

 - [`ensemble` - `v1.1.0`](#ensemble---v110)
 - [`ensemble_chat` - `v0.0.1+1`](#ensemble_chat---v0011)
 - [`ensemble_auth` - `v1.0.1`](#ensemble_auth---v101)
 - [`ensemble_camera` - `v0.0.1+1`](#ensemble_camera---v0011)
 - [`ensemble_contacts` - `v0.0.1+1`](#ensemble_contacts---v0011)
 - [`ensemble_location` - `v0.0.1+1`](#ensemble_location---v0011)
 - [`ensemble_connect` - `v0.0.1+1`](#ensemble_connect---v0011)
 - [`ensemble_file_manager` - `v0.0.1+1`](#ensemble_file_manager---v0011)
 - [`ensemble_network_info` - `v0.0.1+1`](#ensemble_network_info---v0011)
 - [`ensemble_deeplink` - `v0.0.1+1`](#ensemble_deeplink---v0011)

Packages with dependency updates only:

> Packages listed below depend on other packages in this workspace that have had changes. Their versions have been incremented to bump the minimum dependency versions of the packages they depend upon in this project.

 - `ensemble_chat` - `v0.0.1+1`
 - `ensemble_auth` - `v1.0.1`
 - `ensemble_camera` - `v0.0.1+1`
 - `ensemble_contacts` - `v0.0.1+1`
 - `ensemble_location` - `v0.0.1+1`
 - `ensemble_connect` - `v0.0.1+1`
 - `ensemble_file_manager` - `v0.0.1+1`
 - `ensemble_network_info` - `v0.0.1+1`
 - `ensemble_deeplink` - `v0.0.1+1`

---

#### `ensemble` - `v1.1.0`


## 2024-10-03

### Changes

---

Packages with breaking changes:

 - There are no breaking changes in this release.

Packages with other changes:

 - [`ensemble` - `v1.0.9`](#ensemble---v109)
 - [`ensemble_chat` - `v0.0.1+1`](#ensemble_chat---v0011)
 - [`ensemble_auth` - `v1.0.1`](#ensemble_auth---v101)
 - [`ensemble_camera` - `v0.0.1+1`](#ensemble_camera---v0011)
 - [`ensemble_location` - `v0.0.1+1`](#ensemble_location---v0011)
 - [`ensemble_contacts` - `v0.0.1+1`](#ensemble_contacts---v0011)
 - [`ensemble_file_manager` - `v0.0.1+1`](#ensemble_file_manager---v0011)
 - [`ensemble_connect` - `v0.0.1+1`](#ensemble_connect---v0011)
 - [`ensemble_deeplink` - `v0.0.1+1`](#ensemble_deeplink---v0011)
 - [`ensemble_network_info` - `v0.0.1+1`](#ensemble_network_info---v0011)

Packages with dependency updates only:

> Packages listed below depend on other packages in this workspace that have had changes. Their versions have been incremented to bump the minimum dependency versions of the packages they depend upon in this project.

 - `ensemble_chat` - `v0.0.1+1`
 - `ensemble_auth` - `v1.0.1`
 - `ensemble_camera` - `v0.0.1+1`
 - `ensemble_location` - `v0.0.1+1`
 - `ensemble_contacts` - `v0.0.1+1`
 - `ensemble_file_manager` - `v0.0.1+1`
 - `ensemble_connect` - `v0.0.1+1`
 - `ensemble_deeplink` - `v0.0.1+1`
 - `ensemble_network_info` - `v0.0.1+1`

---

#### `ensemble` - `v1.0.9`


## 2024-10-01

### Changes

---

Packages with breaking changes:

 - There are no breaking changes in this release.

Packages with other changes:

 - [`ensemble` - `v1.0.8`](#ensemble---v108)
 - [`ensemble_auth` - `v1.0.1`](#ensemble_auth---v101)
 - [`ensemble_camera` - `v0.0.1+1`](#ensemble_camera---v0011)
 - [`ensemble_chat` - `v0.0.1+1`](#ensemble_chat---v0011)
 - [`ensemble_file_manager` - `v0.0.1+1`](#ensemble_file_manager---v0011)
 - [`ensemble_contacts` - `v0.0.1+1`](#ensemble_contacts---v0011)
 - [`ensemble_connect` - `v0.0.1+1`](#ensemble_connect---v0011)
 - [`ensemble_deeplink` - `v0.0.1+1`](#ensemble_deeplink---v0011)
 - [`ensemble_network_info` - `v0.0.1+1`](#ensemble_network_info---v0011)
 - [`ensemble_location` - `v0.0.1+1`](#ensemble_location---v0011)

Packages with dependency updates only:

> Packages listed below depend on other packages in this workspace that have had changes. Their versions have been incremented to bump the minimum dependency versions of the packages they depend upon in this project.

 - `ensemble_auth` - `v1.0.1`
 - `ensemble_camera` - `v0.0.1+1`
 - `ensemble_chat` - `v0.0.1+1`
 - `ensemble_file_manager` - `v0.0.1+1`
 - `ensemble_contacts` - `v0.0.1+1`
 - `ensemble_connect` - `v0.0.1+1`
 - `ensemble_deeplink` - `v0.0.1+1`
 - `ensemble_network_info` - `v0.0.1+1`
 - `ensemble_location` - `v0.0.1+1`

---

#### `ensemble` - `v1.0.8`


## 2024-10-01

### Changes

---

Packages with breaking changes:

 - There are no breaking changes in this release.

Packages with other changes:

 - [`ensemble` - `v1.0.7`](#ensemble---v107)
 - [`ensemble_auth` - `v1.0.1`](#ensemble_auth---v101)
 - [`ensemble_camera` - `v0.0.1+1`](#ensemble_camera---v0011)
 - [`ensemble_chat` - `v0.0.1+1`](#ensemble_chat---v0011)
 - [`ensemble_file_manager` - `v0.0.1+1`](#ensemble_file_manager---v0011)
 - [`ensemble_contacts` - `v0.0.1+1`](#ensemble_contacts---v0011)
 - [`ensemble_connect` - `v0.0.1+1`](#ensemble_connect---v0011)
 - [`ensemble_deeplink` - `v0.0.1+1`](#ensemble_deeplink---v0011)
 - [`ensemble_network_info` - `v0.0.1+1`](#ensemble_network_info---v0011)
 - [`ensemble_location` - `v0.0.1+1`](#ensemble_location---v0011)

Packages with dependency updates only:

> Packages listed below depend on other packages in this workspace that have had changes. Their versions have been incremented to bump the minimum dependency versions of the packages they depend upon in this project.

 - `ensemble_auth` - `v1.0.1`
 - `ensemble_camera` - `v0.0.1+1`
 - `ensemble_chat` - `v0.0.1+1`
 - `ensemble_file_manager` - `v0.0.1+1`
 - `ensemble_contacts` - `v0.0.1+1`
 - `ensemble_connect` - `v0.0.1+1`
 - `ensemble_deeplink` - `v0.0.1+1`
 - `ensemble_network_info` - `v0.0.1+1`
 - `ensemble_location` - `v0.0.1+1`

---

#### `ensemble` - `v1.0.7`


## 2024-10-01

### Changes

---

Packages with breaking changes:

 - There are no breaking changes in this release.

Packages with other changes:

 - [`ensemble` - `v1.0.7`](#ensemble---v107)
 - [`ensemble_chat` - `v0.0.1+1`](#ensemble_chat---v0011)
 - [`ensemble_location` - `v0.0.1+1`](#ensemble_location---v0011)
 - [`ensemble_auth` - `v1.0.1`](#ensemble_auth---v101)
 - [`ensemble_file_manager` - `v0.0.1+1`](#ensemble_file_manager---v0011)
 - [`ensemble_connect` - `v0.0.1+1`](#ensemble_connect---v0011)
 - [`ensemble_deeplink` - `v0.0.1+1`](#ensemble_deeplink---v0011)
 - [`ensemble_network_info` - `v0.0.1+1`](#ensemble_network_info---v0011)
 - [`ensemble_contacts` - `v0.0.1+1`](#ensemble_contacts---v0011)
 - [`ensemble_camera` - `v0.0.1+1`](#ensemble_camera---v0011)

Packages with dependency updates only:

> Packages listed below depend on other packages in this workspace that have had changes. Their versions have been incremented to bump the minimum dependency versions of the packages they depend upon in this project.

 - `ensemble_chat` - `v0.0.1+1`
 - `ensemble_location` - `v0.0.1+1`
 - `ensemble_auth` - `v1.0.1`
 - `ensemble_file_manager` - `v0.0.1+1`
 - `ensemble_connect` - `v0.0.1+1`
 - `ensemble_deeplink` - `v0.0.1+1`
 - `ensemble_network_info` - `v0.0.1+1`
 - `ensemble_contacts` - `v0.0.1+1`
 - `ensemble_camera` - `v0.0.1+1`

---

#### `ensemble` - `v1.0.7`


## 2024-10-01

### Changes

---

Packages with breaking changes:

 - There are no breaking changes in this release.

Packages with other changes:

 - [`ensemble` - `v1.0.7`](#ensemble---v107)
 - [`ensemble_chat` - `v0.0.1+1`](#ensemble_chat---v0011)
 - [`ensemble_location` - `v0.0.1+1`](#ensemble_location---v0011)
 - [`ensemble_file_manager` - `v0.0.1+1`](#ensemble_file_manager---v0011)
 - [`ensemble_auth` - `v1.0.1`](#ensemble_auth---v101)
 - [`ensemble_camera` - `v0.0.1+1`](#ensemble_camera---v0011)
 - [`ensemble_contacts` - `v0.0.1+1`](#ensemble_contacts---v0011)
 - [`ensemble_connect` - `v0.0.1+1`](#ensemble_connect---v0011)
 - [`ensemble_network_info` - `v0.0.1+1`](#ensemble_network_info---v0011)
 - [`ensemble_deeplink` - `v0.0.1+1`](#ensemble_deeplink---v0011)

Packages with dependency updates only:

> Packages listed below depend on other packages in this workspace that have had changes. Their versions have been incremented to bump the minimum dependency versions of the packages they depend upon in this project.

 - `ensemble_chat` - `v0.0.1+1`
 - `ensemble_location` - `v0.0.1+1`
 - `ensemble_file_manager` - `v0.0.1+1`
 - `ensemble_auth` - `v1.0.1`
 - `ensemble_camera` - `v0.0.1+1`
 - `ensemble_contacts` - `v0.0.1+1`
 - `ensemble_connect` - `v0.0.1+1`
 - `ensemble_network_info` - `v0.0.1+1`
 - `ensemble_deeplink` - `v0.0.1+1`

---

#### `ensemble` - `v1.0.7`

 - Bump "ensemble" to `1.0.7`.


## 2024-10-01

### Changes

---

Packages with breaking changes:

 - There are no breaking changes in this release.

Packages with other changes:

 - [`ensemble` - `v1.0.7`](#ensemble---v107)
 - [`ensemble_auth` - `v1.0.1`](#ensemble_auth---v101)
 - [`ensemble_connect` - `v0.0.1+1`](#ensemble_connect---v0011)
 - [`ensemble_contacts` - `v0.0.1+1`](#ensemble_contacts---v0011)
 - [`ensemble_chat` - `v0.0.1+1`](#ensemble_chat---v0011)
 - [`ensemble_camera` - `v0.0.1+1`](#ensemble_camera---v0011)
 - [`ensemble_file_manager` - `v0.0.1+1`](#ensemble_file_manager---v0011)
 - [`ensemble_deeplink` - `v0.0.1+1`](#ensemble_deeplink---v0011)
 - [`ensemble_network_info` - `v0.0.1+1`](#ensemble_network_info---v0011)
 - [`ensemble_location` - `v0.0.1+1`](#ensemble_location---v0011)

Packages with dependency updates only:

> Packages listed below depend on other packages in this workspace that have had changes. Their versions have been incremented to bump the minimum dependency versions of the packages they depend upon in this project.

 - `ensemble_auth` - `v1.0.1`
 - `ensemble_connect` - `v0.0.1+1`
 - `ensemble_contacts` - `v0.0.1+1`
 - `ensemble_chat` - `v0.0.1+1`
 - `ensemble_camera` - `v0.0.1+1`
 - `ensemble_file_manager` - `v0.0.1+1`
 - `ensemble_deeplink` - `v0.0.1+1`
 - `ensemble_network_info` - `v0.0.1+1`
 - `ensemble_location` - `v0.0.1+1`

---

#### `ensemble` - `v1.0.7`

 - moving to 1.0.7 to fix the version issue with firebase analytics


## 2024-09-28

### Changes

---

Packages with breaking changes:

 - There are no breaking changes in this release.

Packages with other changes:

 - [`ensemble` - `v1.0.6`](#ensemble---v106)
 - [`ensemble_location` - `v0.0.1+1`](#ensemble_location---v0011)
 - [`ensemble_chat` - `v0.0.1+1`](#ensemble_chat---v0011)
 - [`ensemble_camera` - `v0.0.1+1`](#ensemble_camera---v0011)
 - [`ensemble_contacts` - `v0.0.1+1`](#ensemble_contacts---v0011)
 - [`ensemble_file_manager` - `v0.0.1+1`](#ensemble_file_manager---v0011)
 - [`ensemble_connect` - `v0.0.1+1`](#ensemble_connect---v0011)
 - [`ensemble_auth` - `v1.0.1`](#ensemble_auth---v101)
 - [`ensemble_network_info` - `v0.0.1+1`](#ensemble_network_info---v0011)
 - [`ensemble_deeplink` - `v0.0.1+1`](#ensemble_deeplink---v0011)

Packages with dependency updates only:

> Packages listed below depend on other packages in this workspace that have had changes. Their versions have been incremented to bump the minimum dependency versions of the packages they depend upon in this project.

 - `ensemble_location` - `v0.0.1+1`
 - `ensemble_chat` - `v0.0.1+1`
 - `ensemble_camera` - `v0.0.1+1`
 - `ensemble_contacts` - `v0.0.1+1`
 - `ensemble_file_manager` - `v0.0.1+1`
 - `ensemble_connect` - `v0.0.1+1`
 - `ensemble_auth` - `v1.0.1`
 - `ensemble_network_info` - `v0.0.1+1`
 - `ensemble_deeplink` - `v0.0.1+1`

---

#### `ensemble` - `v1.0.6`


## 2024-09-13

### Changes

---

Packages with breaking changes:

 - There are no breaking changes in this release.

Packages with other changes:

 - [`ensemble` - `v1.0.5`](#ensemble---v105)
 - [`ensemble_contacts` - `v0.0.1+1`](#ensemble_contacts---v0011)
 - [`ensemble_deeplink` - `v0.0.1+1`](#ensemble_deeplink---v0011)
 - [`ensemble_location` - `v0.0.1+1`](#ensemble_location---v0011)
 - [`ensemble_chat` - `v0.0.1+1`](#ensemble_chat---v0011)
 - [`ensemble_camera` - `v0.0.1+1`](#ensemble_camera---v0011)
 - [`ensemble_connect` - `v0.0.1+1`](#ensemble_connect---v0011)
 - [`ensemble_auth` - `v1.0.1`](#ensemble_auth---v101)
 - [`ensemble_file_manager` - `v0.0.1+1`](#ensemble_file_manager---v0011)
 - [`ensemble_network_info` - `v0.0.1+1`](#ensemble_network_info---v0011)

Packages with dependency updates only:

> Packages listed below depend on other packages in this workspace that have had changes. Their versions have been incremented to bump the minimum dependency versions of the packages they depend upon in this project.

 - `ensemble_contacts` - `v0.0.1+1`
 - `ensemble_deeplink` - `v0.0.1+1`
 - `ensemble_location` - `v0.0.1+1`
 - `ensemble_chat` - `v0.0.1+1`
 - `ensemble_camera` - `v0.0.1+1`
 - `ensemble_connect` - `v0.0.1+1`
 - `ensemble_auth` - `v1.0.1`
 - `ensemble_file_manager` - `v0.0.1+1`
 - `ensemble_network_info` - `v0.0.1+1`

---

#### `ensemble` - `v1.0.5`

 - Bump "ensemble" to `1.0.5`.


## 2024-09-13

### Changes

---

Packages with breaking changes:

 - There are no breaking changes in this release.

Packages with other changes:

 - [`ensemble` - `v1.0.4`](#ensemble---v104)
 - [`ensemble_chat` - `v0.0.1+1`](#ensemble_chat---v0011)
 - [`ensemble_location` - `v0.0.1+1`](#ensemble_location---v0011)
 - [`ensemble_auth` - `v1.0.1`](#ensemble_auth---v101)
 - [`ensemble_contacts` - `v0.0.1+1`](#ensemble_contacts---v0011)
 - [`ensemble_camera` - `v0.0.1+1`](#ensemble_camera---v0011)
 - [`ensemble_file_manager` - `v0.0.1+1`](#ensemble_file_manager---v0011)
 - [`ensemble_connect` - `v0.0.1+1`](#ensemble_connect---v0011)
 - [`ensemble_deeplink` - `v0.0.1+1`](#ensemble_deeplink---v0011)
 - [`ensemble_network_info` - `v0.0.1+1`](#ensemble_network_info---v0011)

Packages with dependency updates only:

> Packages listed below depend on other packages in this workspace that have had changes. Their versions have been incremented to bump the minimum dependency versions of the packages they depend upon in this project.

 - `ensemble_chat` - `v0.0.1+1`
 - `ensemble_location` - `v0.0.1+1`
 - `ensemble_auth` - `v1.0.1`
 - `ensemble_contacts` - `v0.0.1+1`
 - `ensemble_camera` - `v0.0.1+1`
 - `ensemble_file_manager` - `v0.0.1+1`
 - `ensemble_connect` - `v0.0.1+1`
 - `ensemble_deeplink` - `v0.0.1+1`
 - `ensemble_network_info` - `v0.0.1+1`

---

#### `ensemble` - `v1.0.4`


## 2024-08-28

### Changes

---

Packages with breaking changes:

 - There are no breaking changes in this release.

Packages with other changes:

 - [`ensemble` - `v1.0.3`](#ensemble---v103)
 - [`ensemble_camera` - `v0.0.1+1`](#ensemble_camera---v0011)
 - [`ensemble_chat` - `v0.0.1+1`](#ensemble_chat---v0011)
 - [`ensemble_contacts` - `v0.0.1+1`](#ensemble_contacts---v0011)
 - [`ensemble_location` - `v0.0.1+1`](#ensemble_location---v0011)
 - [`ensemble_auth` - `v1.0.1`](#ensemble_auth---v101)
 - [`ensemble_connect` - `v0.0.1+1`](#ensemble_connect---v0011)
 - [`ensemble_file_manager` - `v0.0.1+1`](#ensemble_file_manager---v0011)
 - [`ensemble_deeplink` - `v0.0.1+1`](#ensemble_deeplink---v0011)
 - [`ensemble_network_info` - `v0.0.1+1`](#ensemble_network_info---v0011)

Packages with dependency updates only:

> Packages listed below depend on other packages in this workspace that have had changes. Their versions have been incremented to bump the minimum dependency versions of the packages they depend upon in this project.

 - `ensemble_camera` - `v0.0.1+1`
 - `ensemble_chat` - `v0.0.1+1`
 - `ensemble_contacts` - `v0.0.1+1`
 - `ensemble_location` - `v0.0.1+1`
 - `ensemble_auth` - `v1.0.1`
 - `ensemble_connect` - `v0.0.1+1`
 - `ensemble_file_manager` - `v0.0.1+1`
 - `ensemble_deeplink` - `v0.0.1+1`
 - `ensemble_network_info` - `v0.0.1+1`

---

#### `ensemble` - `v1.0.3`

 - Unified theme


## 2024-08-28

### Changes

---

Packages with breaking changes:

 - There are no breaking changes in this release.

Packages with other changes:

 - [`ensemble` - `v1.0.2`](#ensemble---v102)
 - [`ensemble_auth` - `v1.0.1`](#ensemble_auth---v101)
 - [`ensemble_chat` - `v0.0.1+1`](#ensemble_chat---v0011)
 - [`ensemble_location` - `v0.0.1+1`](#ensemble_location---v0011)
 - [`ensemble_contacts` - `v0.0.1+1`](#ensemble_contacts---v0011)
 - [`ensemble_file_manager` - `v0.0.1+1`](#ensemble_file_manager---v0011)
 - [`ensemble_connect` - `v0.0.1+1`](#ensemble_connect---v0011)
 - [`ensemble_camera` - `v0.0.1+1`](#ensemble_camera---v0011)
 - [`ensemble_deeplink` - `v0.0.1+1`](#ensemble_deeplink---v0011)
 - [`ensemble_network_info` - `v0.0.1+1`](#ensemble_network_info---v0011)

Packages with dependency updates only:

> Packages listed below depend on other packages in this workspace that have had changes. Their versions have been incremented to bump the minimum dependency versions of the packages they depend upon in this project.

 - `ensemble_auth` - `v1.0.1`
 - `ensemble_chat` - `v0.0.1+1`
 - `ensemble_location` - `v0.0.1+1`
 - `ensemble_contacts` - `v0.0.1+1`
 - `ensemble_file_manager` - `v0.0.1+1`
 - `ensemble_connect` - `v0.0.1+1`
 - `ensemble_camera` - `v0.0.1+1`
 - `ensemble_deeplink` - `v0.0.1+1`
 - `ensemble_network_info` - `v0.0.1+1`

---

#### `ensemble` - `v1.0.2`


## 2024-08-27

### Changes

---

Packages with breaking changes:

 - There are no breaking changes in this release.

Packages with other changes:

 - [`ensemble` - `v1.0.1`](#ensemble---v101)
 - [`ensemble_chat` - `v0.0.1+1`](#ensemble_chat---v0011)
 - [`ensemble_camera` - `v0.0.1+1`](#ensemble_camera---v0011)
 - [`ensemble_auth` - `v1.0.1`](#ensemble_auth---v101)
 - [`ensemble_location` - `v0.0.1+1`](#ensemble_location---v0011)
 - [`ensemble_file_manager` - `v0.0.1+1`](#ensemble_file_manager---v0011)
 - [`ensemble_deeplink` - `v0.0.1+1`](#ensemble_deeplink---v0011)
 - [`ensemble_contacts` - `v0.0.1+1`](#ensemble_contacts---v0011)
 - [`ensemble_network_info` - `v0.0.1+1`](#ensemble_network_info---v0011)
 - [`ensemble_connect` - `v0.0.1+1`](#ensemble_connect---v0011)

Packages with dependency updates only:

> Packages listed below depend on other packages in this workspace that have had changes. Their versions have been incremented to bump the minimum dependency versions of the packages they depend upon in this project.

 - `ensemble_chat` - `v0.0.1+1`
 - `ensemble_camera` - `v0.0.1+1`
 - `ensemble_auth` - `v1.0.1`
 - `ensemble_location` - `v0.0.1+1`
 - `ensemble_file_manager` - `v0.0.1+1`
 - `ensemble_deeplink` - `v0.0.1+1`
 - `ensemble_contacts` - `v0.0.1+1`
 - `ensemble_network_info` - `v0.0.1+1`
 - `ensemble_connect` - `v0.0.1+1`

---

#### `ensemble` - `v1.0.1`

