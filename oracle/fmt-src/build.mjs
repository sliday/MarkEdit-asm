// Rebuild ../fmt-bundle.mjs:  node build.mjs CORE_EDITOR_WITH_NODE_MODULES
import { pathToFileURL, fileURLToPath } from 'node:url';
import { resolve } from 'node:path';
const core = resolve(process.argv[2]);
const { rolldown } = await import(pathToFileURL(core + '/node_modules/rolldown/dist/index.mjs'));
const here = p => fileURLToPath(new URL(p, import.meta.url));
const build = await rolldown({
  input: here('entry.ts'),
  resolve: { alias: { '@codemirror/lang-html': core + '/src/@vendor/lang-html', '@codemirror/lang-markdown': core + '/src/@vendor/lang-markdown' }, modules: [core + '/node_modules'] },
});
await build.write({ file: here('../fmt-bundle.mjs'), format: 'esm', codeSplitting: false, minify: false });
