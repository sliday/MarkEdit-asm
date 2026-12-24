# Third-party parts

- **MarkEdit** (MIT, `LICENSE`): the behaviour that this program copies. `oracle/fmt-src` and `oracle/fuzzy.swift` use its code for tests.
- **@lezer/markdown** (MIT, `reference/LICENSE-lezer-markdown`): parser reference, and the test oracle.
- **CodeMirror and Lezer packages** (MIT): bundled in `oracle/fmt-bundle.mjs`, for tests only.
- **CommonMark spec examples** (CC BY-SA 4.0, John MacFarlane): `fixtures/spec-examples.json`, for tests only.

The app itself holds none of the test files.
