// The toggle functions touch only window.editor.{state,dispatch}. Other MarkEdit modules in the bundle
// want a DOM at load time; this inert stand-in satisfies them.
const inert = new Proxy(function () {}, {
  get: (_, key) => key === Symbol.toPrimitive ? () => '' : key === Symbol.iterator ? [][Symbol.iterator] : inert,
  apply: () => inert, construct: () => inert, set: () => true, has: () => true,
});
globalThis.window = globalThis;
for (const name of ['document', 'webkit', 'nativeModules', 'MarkEdit', 'ResizeObserver', 'MutationObserver', 'HTMLElement', 'matchMedia', 'DragEvent', 'addEventListener', 'getComputedStyle', 'requestAnimationFrame'])
  if (globalThis[name] === undefined) globalThis[name] = inert;
