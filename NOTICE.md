# Third-party parts

- **MarkEdit** (MIT, `LICENSE`): the behaviour that this program copies. `oracle/fmt-src` and `oracle/fuzzy.swift` use its code for tests.
- **@lezer/markdown** (MIT, `reference/LICENSE-lezer-markdown`): parser reference, and the test oracle.
- **CodeMirror and Lezer packages** (MIT): bundled in `oracle/fmt-bundle.mjs`, for tests only. Full texts: `oracle/THIRD-PARTY-LICENSES.txt`.
- **CommonMark 0.31.2 spec examples** (John MacFarlane) and **GitHub Flavored Markdown spec examples** (GitHub), both under [CC BY-SA 4.0](https://creativecommons.org/licenses/by-sa/4.0/): `fixtures/spec-examples.json`, for tests only. Changed: taken out of the spec text and stored as JSON. This file stays under CC BY-SA 4.0, and so do the expected results for its examples in `fixtures/expected.jsonl`.
- **Documents from the MarkEdit repository** (MIT): `fixtures/md/doc-*.md`, for tests only.

The app itself holds none of the test files.
