// \0rolldown/runtime.js
var __esmMin = (fn, res, err) => () => {
	if (err) throw err[0];
	try {
		return fn && (res = fn(fn = 0)), res;
	} catch (e) {
		throw err = [e], e;
	}
};

// stubs.js
const inert = new Proxy(function() {}, {
	get: (_, key) => key === Symbol.toPrimitive ? () => "" : key === Symbol.iterator ? [][Symbol.iterator] : inert,
	apply: () => inert,
	construct: () => inert,
	set: () => true,
	has: () => true
});
globalThis.window = globalThis;
for (const name of [
	"document",
	"webkit",
	"nativeModules",
	"MarkEdit",
	"ResizeObserver",
	"MutationObserver",
	"HTMLElement",
	"matchMedia",
	"DragEvent",
	"addEventListener",
	"getComputedStyle",
	"requestAnimationFrame"
]) if (globalThis[name] === void 0) globalThis[name] = inert;

// ../../../../../../..node_modules/@marijn/find-cluster-break/src/index.js
function isExtendingChar(code) {
	if (code < 768) return false;
	for (let from = 0, to = rangeFrom.length;;) {
		let mid = from + to >> 1;
		if (code < rangeFrom[mid]) to = mid;
		else if (code >= rangeTo[mid]) from = mid + 1;
		else return true;
		if (from == to) return false;
	}
}
function isRegionalIndicator(code) {
	return code >= 127462 && code <= 127487;
}
function findClusterBreak$1(str, pos, forward = true, includeExtending = true) {
	return (forward ? nextClusterBreak : prevClusterBreak)(str, pos, includeExtending);
}
function nextClusterBreak(str, pos, includeExtending) {
	if (pos == str.length) return pos;
	if (pos && surrogateLow$1(str.charCodeAt(pos)) && surrogateHigh$1(str.charCodeAt(pos - 1))) pos--;
	let prev = codePointAt$1(str, pos);
	pos += codePointSize$1(prev);
	while (pos < str.length) {
		let next = codePointAt$1(str, pos);
		if (prev == ZWJ || next == ZWJ || includeExtending && isExtendingChar(next)) {
			pos += codePointSize$1(next);
			prev = next;
		} else if (isRegionalIndicator(next)) {
			let countBefore = 0, i = pos - 2;
			while (i >= 0 && isRegionalIndicator(codePointAt$1(str, i))) {
				countBefore++;
				i -= 2;
			}
			if (countBefore % 2 == 0) break;
			else pos += 2;
		} else break;
	}
	return pos;
}
function prevClusterBreak(str, pos, includeExtending) {
	while (pos > 1) {
		let found = nextClusterBreak(str, pos - 2, includeExtending);
		if (found < pos) return found;
		pos--;
	}
	return 0;
}
function codePointAt$1(str, pos) {
	let code0 = str.charCodeAt(pos);
	if (!surrogateHigh$1(code0) || pos + 1 == str.length) return code0;
	let code1 = str.charCodeAt(pos + 1);
	if (!surrogateLow$1(code1)) return code0;
	return (code0 - 55296 << 10) + (code1 - 56320) + 65536;
}
function surrogateLow$1(ch) {
	return ch >= 56320 && ch < 57344;
}
function surrogateHigh$1(ch) {
	return ch >= 55296 && ch < 56320;
}
function codePointSize$1(code) {
	return code < 65536 ? 1 : 2;
}
var rangeFrom, rangeTo, ZWJ;
var init_src = __esmMin((() => {
	rangeFrom = [];
	rangeTo = [];
	(() => {
		let numbers = "lc,34,7n,7,7b,19,,,,2,,2,,,20,b,1c,l,g,,2t,7,2,6,2,2,,4,z,,u,r,2j,b,1m,9,9,,o,4,,9,,3,,5,17,3,1n,9,16,o,,x,1i,3,,i,,7,a,2,t,3,1k,,,7,2,2,2,3,9,,a,2,q,,2,3,1k,,,5,4,2,2,3,3,,u,2,3,,b,3,1k,,,8,,3,,3,k,2,m,6,,3,1k,,,7,2,2,2,3,7,3,a,2,u,,1n,5,3,3,,4,9,,14,5,1j,,,7,,3,,4,7,2,b,2,t,3,1k,,,7,,3,,4,7,2,b,2,f,,c,4,1j,2,,7,,3,,4,9,,a,2,t,3,1y,,4,6,,,,8,i,2,1p,,,8,c,8,2q,,,a,b,7,21,2,r,,,,,,4,2,1d,k,,2,5,b,,10,9,,2u,b,,6,n,4,4,3,g,4,d,,,3,6,,f,,jj,3,qa,4,s,3,t,2,u,2,1s,w,9,,19,3,,,39,2,y,,3a,c,4,c,63,5,1l,a,,,,,2,o,2,,1c,1a,2,c,k,5,1b,h,12,9,c,3,u,d,1k,e,1c,k,48,3,,l,4,,6,,2,3,5i,1s,ek,,5f,x,2da,3,3x,,2o,w,fe,6,2x,2,n9w,4,,a,w,2,28,2,7k,,3,,4,,n,5,4,,2b,2,1e,i,q,i,d,,12,8,p,d,18,4,1b,e,10,,1v,e,c,,8,2,1a,,1f,,,3,2,2,5,2,,,15,5,5,2,6k,8,,2,fn4,,kh,g,g,g,a6,2,gt,,6a,,45,5,1ae,3,,2,5,4,14,3,4,,4l,2,fx,4,1t,5,8t,2,25,6,1y,b,1d,4,3e,3,1h,f,15,,2,2,a,4,19,b,7,,1p,3,10,e,g,2,18,,c,3,1c,e,8,4,,2,2k,c,6,,2,,4d,c,l,4,1j,2,,7,2,2,2,3,9,,a,2,2,7,3,5,1v,9,,,2,,,4,,5,,,e,2,2a,i,n,,29,k,6j,7,2,9,r,2,2a,h,2y,d,2t,3,2,a,74,f,6t,6,,2,2,4,,,,2,3x,7,2,7,3,,s,a,14,7,,4,8,,9,b,1a,g,5i,8,5j,8,,8,2a,m,,e,3e,6,3,,,2,,7,,,1u,5,,2,,5,9n,4,9,2,,,1c,7,3,5,n,,44l,,6,f,8ug,i,1xc,5,1n,7,t4,,,1j,7,4,29,,b,2,f57,2,3mp,1a,2,n,f2,5,3,6,8,8,2,7,u,4,44,3,1iz,1j,4,1e,8,,e,,m,5,,f,11s,7,,h,2,7,,2,,5,2s,,4g,7,af,,1p,4,e4,4,72,2,6r,,2,,7,2,5,,d6,7,31,7,240,5".split(",").map((s) => s ? parseInt(s, 36) : 1);
		for (let i = 0, n = 0; i < numbers.length; i++) (i % 2 ? rangeTo : rangeFrom).push(n = n + numbers[i]);
	})();
	ZWJ = 8205;
}));

// ../../../../../../..node_modules/@codemirror/state/dist/index.js
function textLength(text) {
	let length = -1;
	for (let line of text) length += line.length + 1;
	return length;
}
function appendText(text, target, from = 0, to = 1e9) {
	for (let pos = 0, i = 0, first = true; i < text.length && pos <= to; i++) {
		let line = text[i], end = pos + line.length;
		if (end >= from) {
			if (end > to) line = line.slice(0, to - pos);
			if (pos < from) line = line.slice(from - pos);
			if (first) {
				target[target.length - 1] += line;
				first = false;
			} else target.push(line);
		}
		pos = end + 1;
	}
	return target;
}
function sliceText(text, from, to) {
	return appendText(text, [""], from, to);
}
function clip(text, from, to) {
	from = Math.max(0, Math.min(text.length, from));
	return [from, Math.max(from, Math.min(text.length, to))];
}
/**
Returns a next grapheme cluster break _after_ (not equal to)
`pos`, if `forward` is true, or before otherwise. Returns `pos`
itself if no further cluster break is available in the string.
Moves across surrogate pairs, extending characters (when
`includeExtending` is true), characters joined with zero-width
joiners, and flag emoji.
*/
function findClusterBreak(str, pos, forward = true, includeExtending = true) {
	return findClusterBreak$1(str, pos, forward, includeExtending);
}
function surrogateLow(ch) {
	return ch >= 56320 && ch < 57344;
}
function surrogateHigh(ch) {
	return ch >= 55296 && ch < 56320;
}
/**
Find the code point at the given position in a string (like the
[`codePointAt`](https://developer.mozilla.org/en-US/docs/Web/JavaScript/Reference/Global_Objects/String/codePointAt)
string method).
*/
function codePointAt(str, pos) {
	let code0 = str.charCodeAt(pos);
	if (!surrogateHigh(code0) || pos + 1 == str.length) return code0;
	let code1 = str.charCodeAt(pos + 1);
	if (!surrogateLow(code1)) return code0;
	return (code0 - 55296 << 10) + (code1 - 56320) + 65536;
}
/**
Given a Unicode codepoint, return the JavaScript string that
respresents it (like
[`String.fromCodePoint`](https://developer.mozilla.org/en-US/docs/Web/JavaScript/Reference/Global_Objects/String/fromCodePoint)).
*/
function fromCodePoint(code) {
	if (code <= 65535) return String.fromCharCode(code);
	code -= 65536;
	return String.fromCharCode((code >> 10) + 55296, (code & 1023) + 56320);
}
/**
The amount of positions a character takes up in a JavaScript string.
*/
function codePointSize(code) {
	return code < 65536 ? 1 : 2;
}
function addSection(sections, len, ins, forceJoin = false) {
	if (len == 0 && ins <= 0) return;
	let last = sections.length - 2;
	if (last >= 0 && ins <= 0 && ins == sections[last + 1]) sections[last] += len;
	else if (last >= 0 && len == 0 && sections[last] == 0) sections[last + 1] += ins;
	else if (forceJoin) {
		sections[last] += len;
		sections[last + 1] += ins;
	} else sections.push(len, ins);
}
function addInsert(values, sections, value) {
	if (value.length == 0) return;
	let index = sections.length - 2 >> 1;
	if (index < values.length) values[values.length - 1] = values[values.length - 1].append(value);
	else {
		while (values.length < index) values.push(Text.empty);
		values.push(value);
	}
}
function iterChanges(desc, f, individual) {
	let inserted = desc.inserted;
	for (let posA = 0, posB = 0, i = 0; i < desc.sections.length;) {
		let len = desc.sections[i++], ins = desc.sections[i++];
		if (ins < 0) {
			posA += len;
			posB += len;
		} else {
			let endA = posA, endB = posB, text = Text.empty;
			for (;;) {
				endA += len;
				endB += ins;
				if (ins && inserted) text = text.append(inserted[i - 2 >> 1]);
				if (individual || i == desc.sections.length || desc.sections[i + 1] < 0) break;
				len = desc.sections[i++];
				ins = desc.sections[i++];
			}
			f(posA, endA, posB, endB, text);
			posA = endA;
			posB = endB;
		}
	}
}
function mapSet(setA, setB, before, mkSet = false) {
	let sections = [], insert = mkSet ? [] : null;
	let a = new SectionIter(setA), b = new SectionIter(setB);
	for (let inserted = -1;;) if (a.done && b.len || b.done && a.len) throw new Error("Mismatched change set lengths");
	else if (a.ins == -1 && b.ins == -1) {
		let len = Math.min(a.len, b.len);
		addSection(sections, len, -1);
		a.forward(len);
		b.forward(len);
	} else if (b.ins >= 0 && (a.ins < 0 || inserted == a.i || a.off == 0 && (b.len < a.len || b.len == a.len && !before))) {
		let len = b.len;
		addSection(sections, b.ins, -1);
		while (len) {
			let piece = Math.min(a.len, len);
			if (a.ins >= 0 && inserted < a.i && a.len <= piece) {
				addSection(sections, 0, a.ins);
				if (insert) addInsert(insert, sections, a.text);
				inserted = a.i;
			}
			a.forward(piece);
			len -= piece;
		}
		b.next();
	} else if (a.ins >= 0) {
		let len = 0, left = a.len;
		while (left) if (b.ins == -1) {
			let piece = Math.min(left, b.len);
			len += piece;
			left -= piece;
			b.forward(piece);
		} else if (b.ins == 0 && b.len < left) {
			left -= b.len;
			b.next();
		} else break;
		addSection(sections, len, inserted < a.i ? a.ins : 0);
		if (insert && inserted < a.i) addInsert(insert, sections, a.text);
		inserted = a.i;
		a.forward(a.len - left);
	} else if (a.done && b.done) return insert ? ChangeSet.createSet(sections, insert) : ChangeDesc.create(sections);
	else throw new Error("Mismatched change set lengths");
}
function composeSets(setA, setB, mkSet = false) {
	let sections = [];
	let insert = mkSet ? [] : null;
	let a = new SectionIter(setA), b = new SectionIter(setB);
	for (let open = false;;) if (a.done && b.done) return insert ? ChangeSet.createSet(sections, insert) : ChangeDesc.create(sections);
	else if (a.ins == 0) {
		addSection(sections, a.len, 0, open);
		a.next();
	} else if (b.len == 0 && !b.done) {
		addSection(sections, 0, b.ins, open);
		if (insert) addInsert(insert, sections, b.text);
		b.next();
	} else if (a.done || b.done) throw new Error("Mismatched change set lengths");
	else {
		let len = Math.min(a.len2, b.len), sectionLen = sections.length;
		if (a.ins == -1) {
			let insB = b.ins == -1 ? -1 : b.off ? 0 : b.ins;
			addSection(sections, len, insB, open);
			if (insert && insB) addInsert(insert, sections, b.text);
		} else if (b.ins == -1) {
			addSection(sections, a.off ? 0 : a.len, len, open);
			if (insert) addInsert(insert, sections, a.textBit(len));
		} else {
			addSection(sections, a.off ? 0 : a.len, b.off ? 0 : b.ins, open);
			if (insert && !b.off) addInsert(insert, sections, b.text);
		}
		open = (a.ins > len || b.ins >= 0 && b.len > len) && (open || sections.length > sectionLen);
		a.forward2(len);
		b.forward(len);
	}
}
function checkSelection(selection, docLength) {
	for (let range of selection.ranges) if (range.to > docLength) throw new RangeError("Selection points outside of document");
}
function sameArray$1(a, b) {
	return a == b || a.length == b.length && a.every((e, i) => e === b[i]);
}
function compareArray(a, b, compare) {
	if (a.length != b.length) return false;
	for (let i = 0; i < a.length; i++) if (!compare(a[i], b[i])) return false;
	return true;
}
function ensureAll(state, addrs) {
	let changed = false;
	for (let addr of addrs) if (ensureAddr(state, addr) & 1) changed = true;
	return changed;
}
function dynamicFacetSlot(addresses, facet, providers) {
	let providerAddrs = providers.map((p) => addresses[p.id]);
	let providerTypes = providers.map((p) => p.type);
	let dynamic = providerAddrs.filter((p) => !(p & 1));
	let idx = addresses[facet.id] >> 1;
	function get(state) {
		let values = [];
		for (let i = 0; i < providerAddrs.length; i++) {
			let value = getAddr(state, providerAddrs[i]);
			if (providerTypes[i] == 2) for (let val of value) values.push(val);
			else values.push(value);
		}
		return facet.combine(values);
	}
	return {
		create(state) {
			for (let addr of providerAddrs) ensureAddr(state, addr);
			state.values[idx] = get(state);
			return 1;
		},
		update(state, tr) {
			if (!ensureAll(state, dynamic)) return 0;
			let value = get(state);
			if (facet.compare(value, state.values[idx])) return 0;
			state.values[idx] = value;
			return 1;
		},
		reconfigure(state, oldState) {
			let depChanged = ensureAll(state, providerAddrs);
			let oldProviders = oldState.config.facets[facet.id], oldValue = oldState.facet(facet);
			if (oldProviders && !depChanged && sameArray$1(providers, oldProviders)) {
				state.values[idx] = oldValue;
				return 0;
			}
			let value = get(state);
			if (facet.compare(value, oldValue)) {
				state.values[idx] = oldValue;
				return 0;
			}
			state.values[idx] = value;
			return 1;
		}
	};
}
function prec(value) {
	return (ext) => new PrecExtension(ext, value);
}
function flatten(extension, compartments, newCompartments) {
	let result = [
		[],
		[],
		[],
		[],
		[]
	];
	let seen = /* @__PURE__ */ new Map();
	function inner(ext, prec) {
		let known = seen.get(ext);
		if (known != null) {
			if (known <= prec) return;
			let found = result[known].indexOf(ext);
			if (found > -1) result[known].splice(found, 1);
			if (ext instanceof CompartmentInstance) newCompartments.delete(ext.compartment);
		}
		seen.set(ext, prec);
		if (Array.isArray(ext)) for (let e of ext) inner(e, prec);
		else if (ext instanceof CompartmentInstance) {
			if (newCompartments.has(ext.compartment)) throw new RangeError(`Duplicate use of compartment in extensions`);
			let content = compartments.get(ext.compartment) || ext.inner;
			newCompartments.set(ext.compartment, content);
			inner(content, prec);
		} else if (ext instanceof PrecExtension) inner(ext.inner, ext.prec);
		else if (ext instanceof StateField) {
			result[prec].push(ext);
			if (ext.provides) inner(ext.provides, prec);
		} else if (ext instanceof FacetProvider) {
			result[prec].push(ext);
			if (ext.facet.extensions) inner(ext.facet.extensions, Prec_.default);
		} else {
			let content = ext.extension;
			if (!content) throw new Error(`Unrecognized extension value in extension set (${ext}).`);
			if (content == ext) throw new Error(`Unrecognized extension value in extension set (${ext}). This sometimes happens because multiple instances of @codemirror/state are loaded, breaking instanceof checks.`);
			inner(content, prec);
		}
	}
	inner(extension, Prec_.default);
	return result.reduce((a, b) => a.concat(b));
}
function ensureAddr(state, addr) {
	if (addr & 1) return 2;
	let idx = addr >> 1;
	let status = state.status[idx];
	if (status == 4) throw new Error("Cyclic dependency between fields and/or facets");
	if (status & 2) return status;
	state.status[idx] = 4;
	let changed = state.computeSlot(state, state.config.dynamicSlots[idx]);
	return state.status[idx] = 2 | changed;
}
function getAddr(state, addr) {
	return addr & 1 ? state.config.staticValues[addr >> 1] : state.values[addr >> 1];
}
function joinRanges(a, b) {
	let result = [];
	for (let iA = 0, iB = 0;;) {
		let from, to;
		if (iA < a.length && (iB == b.length || b[iB] >= a[iA])) {
			from = a[iA++];
			to = a[iA++];
		} else if (iB < b.length) {
			from = b[iB++];
			to = b[iB++];
		} else return result;
		if (!result.length || result[result.length - 1] < from) result.push(from, to);
		else if (result[result.length - 1] < to) result[result.length - 1] = to;
	}
}
function mergeTransaction(a, b, sequential) {
	var _a;
	let mapForA, mapForB, changes;
	if (sequential) {
		mapForA = b.changes;
		mapForB = ChangeSet.empty(b.changes.length);
		changes = a.changes.compose(b.changes);
	} else {
		mapForA = b.changes.map(a.changes);
		mapForB = a.changes.mapDesc(b.changes, true);
		changes = a.changes.compose(mapForA);
	}
	return {
		changes,
		selection: b.selection ? b.selection.map(mapForB) : (_a = a.selection) === null || _a === void 0 ? void 0 : _a.map(mapForA),
		effects: StateEffect.mapEffects(a.effects, mapForA).concat(StateEffect.mapEffects(b.effects, mapForB)),
		annotations: a.annotations.length ? a.annotations.concat(b.annotations) : b.annotations,
		scrollIntoView: a.scrollIntoView || b.scrollIntoView
	};
}
function resolveTransactionInner(state, spec, docSize) {
	let sel = spec.selection, annotations = asArray$1(spec.annotations);
	if (spec.userEvent) annotations = annotations.concat(Transaction.userEvent.of(spec.userEvent));
	return {
		changes: spec.changes instanceof ChangeSet ? spec.changes : ChangeSet.of(spec.changes || [], docSize, state.facet(lineSeparator)),
		selection: sel && (sel instanceof EditorSelection ? sel : EditorSelection.single(sel.anchor, sel.head)),
		effects: asArray$1(spec.effects),
		annotations,
		scrollIntoView: !!spec.scrollIntoView
	};
}
function resolveTransaction(state, specs, filter) {
	let s = resolveTransactionInner(state, specs.length ? specs[0] : {}, state.doc.length);
	if (specs.length && specs[0].filter === false) filter = false;
	for (let i = 1; i < specs.length; i++) {
		if (specs[i].filter === false) filter = false;
		let seq = !!specs[i].sequential;
		s = mergeTransaction(s, resolveTransactionInner(state, specs[i], seq ? s.changes.newLength : state.doc.length), seq);
	}
	let tr = Transaction.create(state, s.changes, s.selection, s.effects, s.annotations, s.scrollIntoView);
	return extendTransaction(filter ? filterTransaction(tr) : tr);
}
function filterTransaction(tr) {
	let state = tr.startState;
	let result = true;
	for (let filter of state.facet(changeFilter)) {
		let value = filter(tr);
		if (value === false) {
			result = false;
			break;
		}
		if (Array.isArray(value)) result = result === true ? value : joinRanges(result, value);
	}
	if (result !== true) {
		let changes, back;
		if (result === false) {
			back = tr.changes.invertedDesc;
			changes = ChangeSet.empty(state.doc.length);
		} else {
			let filtered = tr.changes.filter(result);
			changes = filtered.changes;
			back = filtered.filtered.mapDesc(filtered.changes).invertedDesc;
		}
		tr = Transaction.create(state, changes, tr.selection && tr.selection.map(back), StateEffect.mapEffects(tr.effects, back), tr.annotations, tr.scrollIntoView);
	}
	let filters = state.facet(transactionFilter);
	for (let i = filters.length - 1; i >= 0; i--) {
		let filtered = filters[i](tr);
		if (filtered instanceof Transaction) tr = filtered;
		else if (Array.isArray(filtered) && filtered.length == 1 && filtered[0] instanceof Transaction) tr = filtered[0];
		else tr = resolveTransaction(state, asArray$1(filtered), false);
	}
	return tr;
}
function extendTransaction(tr) {
	let state = tr.startState, extenders = state.facet(transactionExtender), spec = tr;
	for (let i = extenders.length - 1; i >= 0; i--) {
		let extension = extenders[i](tr);
		if (extension && Object.keys(extension).length) spec = mergeTransaction(spec, resolveTransactionInner(state, extension, tr.changes.newLength), true);
	}
	return spec == tr ? tr : Transaction.create(state, tr.changes, tr.selection, spec.effects, spec.annotations, spec.scrollIntoView);
}
function asArray$1(value) {
	return value == null ? none$3 : Array.isArray(value) ? value : [value];
}
function hasWordChar(str) {
	if (wordChar) return wordChar.test(str);
	for (let i = 0; i < str.length; i++) {
		let ch = str[i];
		if (/\w/.test(ch) || ch > "" && (ch.toUpperCase() != ch.toLowerCase() || nonASCIISingleCaseWordChar.test(ch))) return true;
	}
	return false;
}
function makeCategorizer(wordChars) {
	return (char) => {
		if (!/\S/.test(char)) return CharCategory.Space;
		if (hasWordChar(char)) return CharCategory.Word;
		for (let i = 0; i < wordChars.length; i++) if (char.indexOf(wordChars[i]) > -1) return CharCategory.Word;
		return CharCategory.Other;
	};
}
/**
Utility function for combining behaviors to fill in a config
object from an array of provided configs. `defaults` should hold
default values for all optional fields in `Config`.

The function will, by default, error
when a field gets two values that aren't `===`-equal, but you can
provide combine functions per field to do something else.
*/
function combineConfig(configs, defaults, combine = {}) {
	let result = {};
	for (let config of configs) for (let key of Object.keys(config)) {
		let value = config[key], current = result[key];
		if (current === void 0) result[key] = value;
		else if (current === value || value === void 0);
		else if (Object.hasOwnProperty.call(combine, key)) result[key] = combine[key](current, value);
		else throw new Error("Config merge conflict for field " + key);
	}
	for (let key in defaults) if (result[key] === void 0) result[key] = defaults[key];
	return result;
}
function cmpVal(a, b) {
	return a == b || a.constructor == b.constructor && a.eq(b);
}
function cmpRange(a, b) {
	return a.from - b.from || a.value.startSide - b.value.startSide;
}
function last(arr) {
	return arr[arr.length - 1];
}
function lazySort(ranges) {
	if (ranges.length > 1) for (let prev = ranges[0], i = 1; i < ranges.length; i++) {
		let cur = ranges[i];
		if (cmpRange(prev, cur) > 0) return ranges.slice().sort(cmpRange);
		prev = cur;
	}
	return ranges;
}
function findSharedChunks(a, b, textDiff) {
	let inA = /* @__PURE__ */ new Map();
	for (let set of a) for (let i = 0; i < set.chunk.length; i++) if (set.chunk[i].maxPoint <= 0) inA.set(set.chunk[i], set.chunkPos[i]);
	let shared = /* @__PURE__ */ new Set();
	for (let set of b) for (let i = 0; i < set.chunk.length; i++) {
		let known = inA.get(set.chunk[i]);
		if (known != null && (textDiff ? textDiff.mapPos(known) : known) == set.chunkPos[i] && !(textDiff === null || textDiff === void 0 ? void 0 : textDiff.touchesRange(known, known + set.chunk[i].length))) shared.add(set.chunk[i]);
	}
	return shared;
}
function heapBubble(heap, index) {
	for (let cur = heap[index];;) {
		let childIndex = (index << 1) + 1;
		if (childIndex >= heap.length) break;
		let child = heap[childIndex];
		if (childIndex + 1 < heap.length && child.compare(heap[childIndex + 1]) >= 0) {
			child = heap[childIndex + 1];
			childIndex++;
		}
		if (cur.compare(child) < 0) break;
		heap[childIndex] = cur;
		heap[index] = child;
		index = childIndex;
	}
}
function compare(a, startA, b, startB, length, comparator) {
	a.goto(startA);
	b.goto(startB);
	let endB = startB + length;
	let pos = startB, dPos = startB - startA;
	let bounds = !!comparator.boundChange;
	for (let boundChange = false;;) {
		let dEnd = a.to + dPos - b.to, diff = dEnd || a.endSide - b.endSide;
		let end = diff < 0 ? a.to + dPos : b.to, clipEnd = Math.min(end, endB);
		if (a.point || b.point) {
			if (!(a.point && b.point && cmpVal(a.point, b.point) && sameValues(a.activeForPoint(a.to), b.activeForPoint(b.to)))) comparator.comparePoint(pos, clipEnd, a.point, b.point);
			boundChange = false;
		} else {
			if (boundChange) {
				comparator.boundChange(pos);
				boundChange = false;
			}
			if (clipEnd > pos && !sameValues(a.active, b.active)) comparator.compareRange(pos, clipEnd, a.active, b.active);
			if (bounds && clipEnd < endB && (dEnd || a.openEnd(end) != b.openEnd(end))) boundChange = true;
		}
		if (end > endB) break;
		pos = end;
		if (diff <= 0) a.next();
		if (diff >= 0) b.next();
	}
}
function sameValues(a, b) {
	if (a.length != b.length) return false;
	for (let i = 0; i < a.length; i++) if (a[i] != b[i] && !cmpVal(a[i], b[i])) return false;
	return true;
}
function remove(array, index) {
	for (let i = index, e = array.length - 1; i < e; i++) array[i] = array[i + 1];
	array.pop();
}
function insert(array, index, value) {
	for (let i = array.length - 1; i >= index; i--) array[i + 1] = array[i];
	array[index] = value;
}
function findMinIndex(value, array) {
	let found = -1, foundPos = 1e9;
	for (let i = 0; i < array.length; i++) if ((array[i] - foundPos || value[i].endSide - value[found].endSide) < 0) {
		found = i;
		foundPos = array[i];
	}
	return found;
}
/**
Count the column position at the given offset into the string,
taking extending characters and tab size into account.
*/
function countColumn(string, tabSize, to = string.length) {
	let n = 0;
	for (let i = 0; i < to && i < string.length;) if (string.charCodeAt(i) == 9) {
		n += tabSize - n % tabSize;
		i++;
	} else {
		n++;
		i = findClusterBreak(string, i);
	}
	return n;
}
/**
Find the offset that corresponds to the given column position in a
string, taking extending characters and tab size into account. By
default, the string length is returned when it is too short to
reach the column. Pass `strict` true to make it return -1 in that
situation.
*/
function findColumn$1(string, col, tabSize, strict) {
	for (let i = 0, n = 0;;) {
		if (n >= col) return i;
		if (i == string.length) break;
		n += string.charCodeAt(i) == 9 ? tabSize - n % tabSize : 1;
		i = findClusterBreak(string, i);
	}
	return strict === true ? -1 : string.length;
}
var Text, TextLeaf, TextNode, RawTextCursor, PartialTextCursor, LineCursor, Line$1, DefaultSplit, MapMode, ChangeDesc, ChangeSet, SectionIter, SelectionRange, EditorSelection, nextID, Facet, FacetProvider, initField, StateField, Prec_, Prec, PrecExtension, Compartment, CompartmentInstance, Configuration, languageData, allowMultipleSelections, lineSeparator, changeFilter, transactionFilter, transactionExtender, readOnly$1, Annotation, AnnotationType, StateEffectType, StateEffect, Transaction, none$3, CharCategory, nonASCIISingleCaseWordChar, wordChar, EditorState, RangeValue, Range$1, Chunk, RangeSet, RangeSetBuilder, LayerCursor, HeapCursor, SpanCursor;
var init_dist$9 = __esmMin((() => {
	init_src();
	Text = class Text {
		/**
		Get the line description around the given position.
		*/
		lineAt(pos) {
			if (pos < 0 || pos > this.length) throw new RangeError(`Invalid position ${pos} in document of length ${this.length}`);
			return this.lineInner(pos, false, 1, 0);
		}
		/**
		Get the description for the given (1-based) line number.
		*/
		line(n) {
			if (n < 1 || n > this.lines) throw new RangeError(`Invalid line number ${n} in ${this.lines}-line document`);
			return this.lineInner(n, true, 1, 0);
		}
		/**
		Replace a range of the text with the given content.
		*/
		replace(from, to, text) {
			[from, to] = clip(this, from, to);
			let parts = [];
			this.decompose(0, from, parts, 2);
			if (text.length) text.decompose(0, text.length, parts, 3);
			this.decompose(to, this.length, parts, 1);
			return TextNode.from(parts, this.length - (to - from) + text.length);
		}
		/**
		Append another document to this one.
		*/
		append(other) {
			return this.replace(this.length, this.length, other);
		}
		/**
		Retrieve the text between the given points.
		*/
		slice(from, to = this.length) {
			[from, to] = clip(this, from, to);
			let parts = [];
			this.decompose(from, to, parts, 0);
			return TextNode.from(parts, to - from);
		}
		/**
		Test whether this text is equal to another instance.
		*/
		eq(other) {
			if (other == this) return true;
			if (other.length != this.length || other.lines != this.lines) return false;
			let start = this.scanIdentical(other, 1), end = this.length - this.scanIdentical(other, -1);
			let a = new RawTextCursor(this), b = new RawTextCursor(other);
			for (let skip = start, pos = start;;) {
				a.next(skip);
				b.next(skip);
				skip = 0;
				if (a.lineBreak != b.lineBreak || a.done != b.done || a.value != b.value) return false;
				pos += a.value.length;
				if (a.done || pos >= end) return true;
			}
		}
		/**
		Iterate over the text. When `dir` is `-1`, iteration happens
		from end to start. This will return lines and the breaks between
		them as separate strings.
		*/
		iter(dir = 1) {
			return new RawTextCursor(this, dir);
		}
		/**
		Iterate over a range of the text. When `from` > `to`, the
		iterator will run in reverse.
		*/
		iterRange(from, to = this.length) {
			return new PartialTextCursor(this, from, to);
		}
		/**
		Return a cursor that iterates over the given range of lines,
		_without_ returning the line breaks between, and yielding empty
		strings for empty lines.
		
		When `from` and `to` are given, they should be 1-based line numbers.
		*/
		iterLines(from, to) {
			let inner;
			if (from == null) inner = this.iter();
			else {
				if (to == null) to = this.lines + 1;
				let start = this.line(from).from;
				inner = this.iterRange(start, Math.max(start, to == this.lines + 1 ? this.length : to <= 1 ? 0 : this.line(to - 1).to));
			}
			return new LineCursor(inner);
		}
		/**
		Return the document as a string, using newline characters to
		separate lines.
		*/
		toString() {
			return this.sliceString(0);
		}
		/**
		Convert the document to an array of lines (which can be
		deserialized again via [`Text.of`](https://codemirror.net/6/docs/ref/#state.Text^of)).
		*/
		toJSON() {
			let lines = [];
			this.flatten(lines);
			return lines;
		}
		/**
		@internal
		*/
		constructor() {}
		/**
		Create a `Text` instance for the given array of lines.
		*/
		static of(text) {
			if (text.length == 0) throw new RangeError("A document must have at least one line");
			if (text.length == 1 && !text[0]) return Text.empty;
			return text.length <= 32 ? new TextLeaf(text) : TextNode.from(TextLeaf.split(text, []));
		}
	};
	TextLeaf = class TextLeaf extends Text {
		constructor(text, length = textLength(text)) {
			super();
			this.text = text;
			this.length = length;
		}
		get lines() {
			return this.text.length;
		}
		get children() {
			return null;
		}
		lineInner(target, isLine, line, offset) {
			for (let i = 0;; i++) {
				let string = this.text[i], end = offset + string.length;
				if ((isLine ? line : end) >= target) return new Line$1(offset, end, line, string);
				offset = end + 1;
				line++;
			}
		}
		decompose(from, to, target, open) {
			let text = from <= 0 && to >= this.length ? this : new TextLeaf(sliceText(this.text, from, to), Math.min(to, this.length) - Math.max(0, from));
			if (open & 1) {
				let prev = target.pop();
				let joined = appendText(text.text, prev.text.slice(), 0, text.length);
				if (joined.length <= 32) target.push(new TextLeaf(joined, prev.length + text.length));
				else {
					let mid = joined.length >> 1;
					target.push(new TextLeaf(joined.slice(0, mid)), new TextLeaf(joined.slice(mid)));
				}
			} else target.push(text);
		}
		replace(from, to, text) {
			if (!(text instanceof TextLeaf)) return super.replace(from, to, text);
			[from, to] = clip(this, from, to);
			let lines = appendText(this.text, appendText(text.text, sliceText(this.text, 0, from)), to);
			let newLen = this.length + text.length - (to - from);
			if (lines.length <= 32) return new TextLeaf(lines, newLen);
			return TextNode.from(TextLeaf.split(lines, []), newLen);
		}
		sliceString(from, to = this.length, lineSep = "\n") {
			[from, to] = clip(this, from, to);
			let result = "";
			for (let pos = 0, i = 0; pos <= to && i < this.text.length; i++) {
				let line = this.text[i], end = pos + line.length;
				if (pos > from && i) result += lineSep;
				if (from < end && to > pos) result += line.slice(Math.max(0, from - pos), to - pos);
				pos = end + 1;
			}
			return result;
		}
		flatten(target) {
			for (let line of this.text) target.push(line);
		}
		scanIdentical() {
			return 0;
		}
		static split(text, target) {
			let part = [], len = -1;
			for (let line of text) {
				part.push(line);
				len += line.length + 1;
				if (part.length == 32) {
					target.push(new TextLeaf(part, len));
					part = [];
					len = -1;
				}
			}
			if (len > -1) target.push(new TextLeaf(part, len));
			return target;
		}
	};
	TextNode = class TextNode extends Text {
		constructor(children, length) {
			super();
			this.children = children;
			this.length = length;
			this.lines = 0;
			for (let child of children) this.lines += child.lines;
		}
		lineInner(target, isLine, line, offset) {
			for (let i = 0;; i++) {
				let child = this.children[i], end = offset + child.length, endLine = line + child.lines - 1;
				if ((isLine ? endLine : end) >= target) return child.lineInner(target, isLine, line, offset);
				offset = end + 1;
				line = endLine + 1;
			}
		}
		decompose(from, to, target, open) {
			for (let i = 0, pos = 0; pos <= to && i < this.children.length; i++) {
				let child = this.children[i], end = pos + child.length;
				if (from <= end && to >= pos) {
					let childOpen = open & ((pos <= from ? 1 : 0) | (end >= to ? 2 : 0));
					if (pos >= from && end <= to && !childOpen) target.push(child);
					else child.decompose(from - pos, to - pos, target, childOpen);
				}
				pos = end + 1;
			}
		}
		replace(from, to, text) {
			[from, to] = clip(this, from, to);
			if (text.lines < this.lines) for (let i = 0, pos = 0; i < this.children.length; i++) {
				let child = this.children[i], end = pos + child.length;
				if (from >= pos && to <= end) {
					let updated = child.replace(from - pos, to - pos, text);
					let totalLines = this.lines - child.lines + updated.lines;
					if (updated.lines < totalLines >> 4 && updated.lines > totalLines >> 6) {
						let copy = this.children.slice();
						copy[i] = updated;
						return new TextNode(copy, this.length - (to - from) + text.length);
					}
					return super.replace(pos, end, updated);
				}
				pos = end + 1;
			}
			return super.replace(from, to, text);
		}
		sliceString(from, to = this.length, lineSep = "\n") {
			[from, to] = clip(this, from, to);
			let result = "";
			for (let i = 0, pos = 0; i < this.children.length && pos <= to; i++) {
				let child = this.children[i], end = pos + child.length;
				if (pos > from && i) result += lineSep;
				if (from < end && to > pos) result += child.sliceString(from - pos, to - pos, lineSep);
				pos = end + 1;
			}
			return result;
		}
		flatten(target) {
			for (let child of this.children) child.flatten(target);
		}
		scanIdentical(other, dir) {
			if (!(other instanceof TextNode)) return 0;
			let length = 0;
			let [iA, iB, eA, eB] = dir > 0 ? [
				0,
				0,
				this.children.length,
				other.children.length
			] : [
				this.children.length - 1,
				other.children.length - 1,
				-1,
				-1
			];
			for (;; iA += dir, iB += dir) {
				if (iA == eA || iB == eB) return length;
				let chA = this.children[iA], chB = other.children[iB];
				if (chA != chB) return length + chA.scanIdentical(chB, dir);
				length += chA.length + 1;
			}
		}
		static from(children, length = children.reduce((l, ch) => l + ch.length + 1, -1)) {
			let lines = 0;
			for (let ch of children) lines += ch.lines;
			if (lines < 32) {
				let flat = [];
				for (let ch of children) ch.flatten(flat);
				return new TextLeaf(flat, length);
			}
			let chunk = Math.max(32, lines >> 5), maxChunk = chunk << 1, minChunk = chunk >> 1;
			let chunked = [], currentLines = 0, currentLen = -1, currentChunk = [];
			function add(child) {
				let last;
				if (child.lines > maxChunk && child instanceof TextNode) for (let node of child.children) add(node);
				else if (child.lines > minChunk && (currentLines > minChunk || !currentLines)) {
					flush();
					chunked.push(child);
				} else if (child instanceof TextLeaf && currentLines && (last = currentChunk[currentChunk.length - 1]) instanceof TextLeaf && child.lines + last.lines <= 32) {
					currentLines += child.lines;
					currentLen += child.length + 1;
					currentChunk[currentChunk.length - 1] = new TextLeaf(last.text.concat(child.text), last.length + 1 + child.length);
				} else {
					if (currentLines + child.lines > chunk) flush();
					currentLines += child.lines;
					currentLen += child.length + 1;
					currentChunk.push(child);
				}
			}
			function flush() {
				if (currentLines == 0) return;
				chunked.push(currentChunk.length == 1 ? currentChunk[0] : TextNode.from(currentChunk, currentLen));
				currentLen = -1;
				currentLines = currentChunk.length = 0;
			}
			for (let child of children) add(child);
			flush();
			return chunked.length == 1 ? chunked[0] : new TextNode(chunked, length);
		}
	};
	Text.empty = /*@__PURE__*/ new TextLeaf([""], 0);
	RawTextCursor = class {
		constructor(text, dir = 1) {
			this.dir = dir;
			this.done = false;
			this.lineBreak = false;
			this.value = "";
			this.nodes = [text];
			this.offsets = [dir > 0 ? 1 : (text instanceof TextLeaf ? text.text.length : text.children.length) << 1];
		}
		nextInner(skip, dir) {
			this.done = this.lineBreak = false;
			for (;;) {
				let last = this.nodes.length - 1;
				let top = this.nodes[last], offsetValue = this.offsets[last], offset = offsetValue >> 1;
				let size = top instanceof TextLeaf ? top.text.length : top.children.length;
				if (offset == (dir > 0 ? size : 0)) {
					if (last == 0) {
						this.done = true;
						this.value = "";
						return this;
					}
					if (dir > 0) this.offsets[last - 1]++;
					this.nodes.pop();
					this.offsets.pop();
				} else if ((offsetValue & 1) == (dir > 0 ? 0 : 1)) {
					this.offsets[last] += dir;
					if (skip == 0) {
						this.lineBreak = true;
						this.value = "\n";
						return this;
					}
					skip--;
				} else if (top instanceof TextLeaf) {
					let next = top.text[offset + (dir < 0 ? -1 : 0)];
					this.offsets[last] += dir;
					if (next.length > Math.max(0, skip)) {
						this.value = skip == 0 ? next : dir > 0 ? next.slice(skip) : next.slice(0, next.length - skip);
						return this;
					}
					skip -= next.length;
				} else {
					let next = top.children[offset + (dir < 0 ? -1 : 0)];
					if (skip > next.length) {
						skip -= next.length;
						this.offsets[last] += dir;
					} else {
						if (dir < 0) this.offsets[last]--;
						this.nodes.push(next);
						this.offsets.push(dir > 0 ? 1 : (next instanceof TextLeaf ? next.text.length : next.children.length) << 1);
					}
				}
			}
		}
		next(skip = 0) {
			if (skip < 0) {
				this.nextInner(-skip, -this.dir);
				skip = this.value.length;
			}
			return this.nextInner(skip, this.dir);
		}
	};
	PartialTextCursor = class {
		constructor(text, start, end) {
			this.value = "";
			this.done = false;
			this.cursor = new RawTextCursor(text, start > end ? -1 : 1);
			this.pos = start > end ? text.length : 0;
			this.from = Math.min(start, end);
			this.to = Math.max(start, end);
		}
		nextInner(skip, dir) {
			if (dir < 0 ? this.pos <= this.from : this.pos >= this.to) {
				this.value = "";
				this.done = true;
				return this;
			}
			skip += Math.max(0, dir < 0 ? this.pos - this.to : this.from - this.pos);
			let limit = dir < 0 ? this.pos - this.from : this.to - this.pos;
			if (skip > limit) skip = limit;
			limit -= skip;
			let { value } = this.cursor.next(skip);
			this.pos += (value.length + skip) * dir;
			this.value = value.length <= limit ? value : dir < 0 ? value.slice(value.length - limit) : value.slice(0, limit);
			this.done = !this.value;
			return this;
		}
		next(skip = 0) {
			if (skip < 0) skip = Math.max(skip, this.from - this.pos);
			else if (skip > 0) skip = Math.min(skip, this.to - this.pos);
			return this.nextInner(skip, this.cursor.dir);
		}
		get lineBreak() {
			return this.cursor.lineBreak && this.value != "";
		}
	};
	LineCursor = class {
		constructor(inner) {
			this.inner = inner;
			this.afterBreak = true;
			this.value = "";
			this.done = false;
		}
		next(skip = 0) {
			let { done, lineBreak, value } = this.inner.next(skip);
			if (done && this.afterBreak) {
				this.value = "";
				this.afterBreak = false;
			} else if (done) {
				this.done = true;
				this.value = "";
			} else if (lineBreak) {
				if (this.afterBreak) this.value = "";
				else {
					this.afterBreak = true;
					this.next();
				}
			} else {
				this.value = value;
				this.afterBreak = false;
			}
			return this;
		}
		get lineBreak() {
			return false;
		}
	};
	if (typeof Symbol != "undefined") {
		Text.prototype[Symbol.iterator] = function() {
			return this.iter();
		};
		RawTextCursor.prototype[Symbol.iterator] = PartialTextCursor.prototype[Symbol.iterator] = LineCursor.prototype[Symbol.iterator] = function() {
			return this;
		};
	}
	Line$1 = class {
		/**
		@internal
		*/
		constructor(from, to, number, text) {
			this.from = from;
			this.to = to;
			this.number = number;
			this.text = text;
		}
		/**
		The length of the line (not including any line break after it).
		*/
		get length() {
			return this.to - this.from;
		}
	};
	DefaultSplit = /\r\n?|\n/;
	MapMode = /*@__PURE__*/ (function(MapMode) {
		/**
		Map a position to a valid new position, even when its context
		was deleted.
		*/
		MapMode[MapMode["Simple"] = 0] = "Simple";
		/**
		Return null if deletion happens across the position.
		*/
		MapMode[MapMode["TrackDel"] = 1] = "TrackDel";
		/**
		Return null if the character _before_ the position is deleted.
		*/
		MapMode[MapMode["TrackBefore"] = 2] = "TrackBefore";
		/**
		Return null if the character _after_ the position is deleted.
		*/
		MapMode[MapMode["TrackAfter"] = 3] = "TrackAfter";
		return MapMode;
	})(MapMode || (MapMode = {}));
	ChangeDesc = class ChangeDesc {
		/**
		@internal
		*/
		constructor(sections) {
			this.sections = sections;
		}
		/**
		The length of the document before the change.
		*/
		get length() {
			let result = 0;
			for (let i = 0; i < this.sections.length; i += 2) result += this.sections[i];
			return result;
		}
		/**
		The length of the document after the change.
		*/
		get newLength() {
			let result = 0;
			for (let i = 0; i < this.sections.length; i += 2) {
				let ins = this.sections[i + 1];
				result += ins < 0 ? this.sections[i] : ins;
			}
			return result;
		}
		/**
		False when there are actual changes in this set.
		*/
		get empty() {
			return this.sections.length == 0 || this.sections.length == 2 && this.sections[1] < 0;
		}
		/**
		Iterate over the unchanged parts left by these changes. `posA`
		provides the position of the range in the old document, `posB`
		the new position in the changed document.
		*/
		iterGaps(f) {
			for (let i = 0, posA = 0, posB = 0; i < this.sections.length;) {
				let len = this.sections[i++], ins = this.sections[i++];
				if (ins < 0) {
					f(posA, posB, len);
					posB += len;
				} else posB += ins;
				posA += len;
			}
		}
		/**
		Iterate over the ranges changed by these changes. (See
		[`ChangeSet.iterChanges`](https://codemirror.net/6/docs/ref/#state.ChangeSet.iterChanges) for a
		variant that also provides you with the inserted text.)
		`fromA`/`toA` provides the extent of the change in the starting
		document, `fromB`/`toB` the extent of the replacement in the
		changed document.
		
		When `individual` is true, adjacent changes (which are kept
		separate for [position mapping](https://codemirror.net/6/docs/ref/#state.ChangeDesc.mapPos)) are
		reported separately.
		*/
		iterChangedRanges(f, individual = false) {
			iterChanges(this, f, individual);
		}
		/**
		Get a description of the inverted form of these changes.
		*/
		get invertedDesc() {
			let sections = [];
			for (let i = 0; i < this.sections.length;) {
				let len = this.sections[i++], ins = this.sections[i++];
				if (ins < 0) sections.push(len, ins);
				else sections.push(ins, len);
			}
			return new ChangeDesc(sections);
		}
		/**
		Compute the combined effect of applying another set of changes
		after this one. The length of the document after this set should
		match the length before `other`.
		*/
		composeDesc(other) {
			return this.empty ? other : other.empty ? this : composeSets(this, other);
		}
		/**
		Map this description, which should start with the same document
		as `other`, over another set of changes, so that it can be
		applied after it. When `before` is true, map as if the changes
		in `this` happened before the ones in `other`.
		*/
		mapDesc(other, before = false) {
			return other.empty ? this : mapSet(this, other, before);
		}
		mapPos(pos, assoc = -1, mode = MapMode.Simple) {
			let posA = 0, posB = 0;
			for (let i = 0; i < this.sections.length;) {
				let len = this.sections[i++], ins = this.sections[i++], endA = posA + len;
				if (ins < 0) {
					if (endA > pos) return posB + (pos - posA);
					posB += len;
				} else {
					if (mode != MapMode.Simple && endA >= pos && (mode == MapMode.TrackDel && posA < pos && endA > pos || mode == MapMode.TrackBefore && posA < pos || mode == MapMode.TrackAfter && endA > pos)) return null;
					if (endA > pos || endA == pos && assoc < 0 && !len) return pos == posA || assoc < 0 ? posB : posB + ins;
					posB += ins;
				}
				posA = endA;
			}
			if (pos > posA) throw new RangeError(`Position ${pos} is out of range for changeset of length ${posA}`);
			return posB;
		}
		/**
		Check whether these changes touch a given range. When one of the
		changes entirely covers the range, the string `"cover"` is
		returned.
		*/
		touchesRange(from, to = from) {
			for (let i = 0, pos = 0; i < this.sections.length && pos <= to;) {
				let len = this.sections[i++], ins = this.sections[i++], end = pos + len;
				if (ins >= 0 && pos <= to && end >= from) return pos < from && end > to ? "cover" : true;
				pos = end;
			}
			return false;
		}
		/**
		@internal
		*/
		toString() {
			let result = "";
			for (let i = 0; i < this.sections.length;) {
				let len = this.sections[i++], ins = this.sections[i++];
				result += (result ? " " : "") + len + (ins >= 0 ? ":" + ins : "");
			}
			return result;
		}
		/**
		Serialize this change desc to a JSON-representable value.
		*/
		toJSON() {
			return this.sections;
		}
		/**
		Create a change desc from its JSON representation (as produced
		by [`toJSON`](https://codemirror.net/6/docs/ref/#state.ChangeDesc.toJSON).
		*/
		static fromJSON(json) {
			if (!Array.isArray(json) || json.length % 2 || json.some((a) => typeof a != "number")) throw new RangeError("Invalid JSON representation of ChangeDesc");
			return new ChangeDesc(json);
		}
		/**
		@internal
		*/
		static create(sections) {
			return new ChangeDesc(sections);
		}
	};
	ChangeSet = class ChangeSet extends ChangeDesc {
		constructor(sections, inserted) {
			super(sections);
			this.inserted = inserted;
		}
		/**
		Apply the changes to a document, returning the modified
		document.
		*/
		apply(doc) {
			if (this.length != doc.length) throw new RangeError("Applying change set to a document with the wrong length");
			iterChanges(this, (fromA, toA, fromB, _toB, text) => doc = doc.replace(fromB, fromB + (toA - fromA), text), false);
			return doc;
		}
		mapDesc(other, before = false) {
			return mapSet(this, other, before, true);
		}
		/**
		Given the document as it existed _before_ the changes, return a
		change set that represents the inverse of this set, which could
		be used to go from the document created by the changes back to
		the document as it existed before the changes.
		*/
		invert(doc) {
			let sections = this.sections.slice(), inserted = [];
			for (let i = 0, pos = 0; i < sections.length; i += 2) {
				let len = sections[i], ins = sections[i + 1];
				if (ins >= 0) {
					sections[i] = ins;
					sections[i + 1] = len;
					let index = i >> 1;
					while (inserted.length < index) inserted.push(Text.empty);
					inserted.push(len ? doc.slice(pos, pos + len) : Text.empty);
				}
				pos += len;
			}
			return new ChangeSet(sections, inserted);
		}
		/**
		Combine two subsequent change sets into a single set. `other`
		must start in the document produced by `this`. If `this` goes
		`docA` → `docB` and `other` represents `docB` → `docC`, the
		returned value will represent the change `docA` → `docC`.
		*/
		compose(other) {
			return this.empty ? other : other.empty ? this : composeSets(this, other, true);
		}
		/**
		Given another change set starting in the same document, maps this
		change set over the other, producing a new change set that can be
		applied to the document produced by applying `other`. When
		`before` is `true`, order changes as if `this` comes before
		`other`, otherwise (the default) treat `other` as coming first.
		
		Given two changes `A` and `B`, `A.compose(B.map(A))` and
		`B.compose(A.map(B, true))` will produce the same document. This
		provides a basic form of [operational
		transformation](https://en.wikipedia.org/wiki/Operational_transformation),
		and can be used for collaborative editing.
		*/
		map(other, before = false) {
			return other.empty ? this : mapSet(this, other, before, true);
		}
		/**
		Iterate over the changed ranges in the document, calling `f` for
		each, with the range in the original document (`fromA`-`toA`)
		and the range that replaces it in the new document
		(`fromB`-`toB`).
		
		When `individual` is true, adjacent changes are reported
		separately.
		*/
		iterChanges(f, individual = false) {
			iterChanges(this, f, individual);
		}
		/**
		Get a [change description](https://codemirror.net/6/docs/ref/#state.ChangeDesc) for this change
		set.
		*/
		get desc() {
			return ChangeDesc.create(this.sections);
		}
		/**
		@internal
		*/
		filter(ranges) {
			let resultSections = [], resultInserted = [], filteredSections = [];
			let iter = new SectionIter(this);
			done: for (let i = 0, pos = 0;;) {
				let next = i == ranges.length ? 1e9 : ranges[i++];
				while (pos < next || pos == next && iter.len == 0) {
					if (iter.done) break done;
					let len = Math.min(iter.len, next - pos);
					addSection(filteredSections, len, -1);
					let ins = iter.ins == -1 ? -1 : iter.off == 0 ? iter.ins : 0;
					addSection(resultSections, len, ins);
					if (ins > 0) addInsert(resultInserted, resultSections, iter.text);
					iter.forward(len);
					pos += len;
				}
				let end = ranges[i++];
				while (pos < end) {
					if (iter.done) break done;
					let len = Math.min(iter.len, end - pos);
					addSection(resultSections, len, -1);
					addSection(filteredSections, len, iter.ins == -1 ? -1 : iter.off == 0 ? iter.ins : 0);
					iter.forward(len);
					pos += len;
				}
			}
			return {
				changes: new ChangeSet(resultSections, resultInserted),
				filtered: ChangeDesc.create(filteredSections)
			};
		}
		/**
		Serialize this change set to a JSON-representable value.
		*/
		toJSON() {
			let parts = [];
			for (let i = 0; i < this.sections.length; i += 2) {
				let len = this.sections[i], ins = this.sections[i + 1];
				if (ins < 0) parts.push(len);
				else if (ins == 0) parts.push([len]);
				else parts.push([len].concat(this.inserted[i >> 1].toJSON()));
			}
			return parts;
		}
		/**
		Create a change set for the given changes, for a document of the
		given length, using `lineSep` as line separator.
		*/
		static of(changes, length, lineSep) {
			let sections = [], inserted = [], pos = 0;
			let total = null;
			function flush(force = false) {
				if (!force && !sections.length) return;
				if (pos < length) addSection(sections, length - pos, -1);
				let set = new ChangeSet(sections, inserted);
				total = total ? total.compose(set.map(total)) : set;
				sections = [];
				inserted = [];
				pos = 0;
			}
			function process(spec) {
				if (Array.isArray(spec)) for (let sub of spec) process(sub);
				else if (spec instanceof ChangeSet) {
					if (spec.length != length) throw new RangeError(`Mismatched change set length (got ${spec.length}, expected ${length})`);
					flush();
					total = total ? total.compose(spec.map(total)) : spec;
				} else {
					let { from, to = from, insert } = spec;
					if (from > to || from < 0 || to > length) throw new RangeError(`Invalid change range ${from} to ${to} (in doc of length ${length})`);
					let insText = !insert ? Text.empty : typeof insert == "string" ? Text.of(insert.split(lineSep || DefaultSplit)) : insert;
					let insLen = insText.length;
					if (from == to && insLen == 0) return;
					if (from < pos) flush();
					if (from > pos) addSection(sections, from - pos, -1);
					addSection(sections, to - from, insLen);
					addInsert(inserted, sections, insText);
					pos = to;
				}
			}
			process(changes);
			flush(!total);
			return total;
		}
		/**
		Create an empty changeset of the given length.
		*/
		static empty(length) {
			return new ChangeSet(length ? [length, -1] : [], []);
		}
		/**
		Create a changeset from its JSON representation (as produced by
		[`toJSON`](https://codemirror.net/6/docs/ref/#state.ChangeSet.toJSON).
		*/
		static fromJSON(json) {
			if (!Array.isArray(json)) throw new RangeError("Invalid JSON representation of ChangeSet");
			let sections = [], inserted = [];
			for (let i = 0; i < json.length; i++) {
				let part = json[i];
				if (typeof part == "number") sections.push(part, -1);
				else if (!Array.isArray(part) || typeof part[0] != "number" || part.some((e, i) => i && typeof e != "string")) throw new RangeError("Invalid JSON representation of ChangeSet");
				else if (part.length == 1) sections.push(part[0], 0);
				else {
					while (inserted.length < i) inserted.push(Text.empty);
					inserted[i] = Text.of(part.slice(1));
					sections.push(part[0], inserted[i].length);
				}
			}
			return new ChangeSet(sections, inserted);
		}
		/**
		@internal
		*/
		static createSet(sections, inserted) {
			return new ChangeSet(sections, inserted);
		}
	};
	SectionIter = class {
		constructor(set) {
			this.set = set;
			this.i = 0;
			this.next();
		}
		next() {
			let { sections } = this.set;
			if (this.i < sections.length) {
				this.len = sections[this.i++];
				this.ins = sections[this.i++];
			} else {
				this.len = 0;
				this.ins = -2;
			}
			this.off = 0;
		}
		get done() {
			return this.ins == -2;
		}
		get len2() {
			return this.ins < 0 ? this.len : this.ins;
		}
		get text() {
			let { inserted } = this.set, index = this.i - 2 >> 1;
			return index >= inserted.length ? Text.empty : inserted[index];
		}
		textBit(len) {
			let { inserted } = this.set, index = this.i - 2 >> 1;
			return index >= inserted.length && !len ? Text.empty : inserted[index].slice(this.off, len == null ? void 0 : this.off + len);
		}
		forward(len) {
			if (len == this.len) this.next();
			else {
				this.len -= len;
				this.off += len;
			}
		}
		forward2(len) {
			if (this.ins == -1) this.forward(len);
			else if (len == this.ins) this.next();
			else {
				this.ins -= len;
				this.off += len;
			}
		}
	};
	SelectionRange = class SelectionRange {
		constructor(from, to, flags, goalColumn) {
			this.from = from;
			this.to = to;
			this.flags = flags;
			this.goalColumn = goalColumn;
		}
		/**
		The anchor of the range—the side that doesn't move when you
		extend it.
		*/
		get anchor() {
			return this.flags & 32 ? this.to : this.from;
		}
		/**
		The head of the range, which is moved when the range is
		[extended](https://codemirror.net/6/docs/ref/#state.SelectionRange.extend).
		*/
		get head() {
			return this.flags & 32 ? this.from : this.to;
		}
		/**
		True when `anchor` and `head` are at the same position.
		*/
		get empty() {
			return this.from == this.to;
		}
		/**
		If this is a cursor that is explicitly associated with the
		character on one of its sides, this returns the side. -1 means
		the character before its position, 1 the character after, and 0
		means no association.
		*/
		get assoc() {
			return this.flags & 8 ? -1 : this.flags & 16 ? 1 : 0;
		}
		/**
		A flag that, when set, makes some selection-extending commands
		treat the range's head and anchor as exchangeable, so that for
		example Shift-ArrowUp will make the lower side of the selection
		the anchor, even if that was the head before. Used to implement
		MacOS-style undirectional selections.
		*/
		get undirectional() {
			return (this.flags & 64) > 0;
		}
		/**
		The bidirectional text level associated with this cursor, if
		any.
		*/
		get bidiLevel() {
			let level = this.flags & 7;
			return level == 7 ? null : level;
		}
		/**
		Map this range through a change, producing a valid range in the
		updated document.
		*/
		map(change, assoc = -1) {
			let from, to;
			if (this.empty) from = to = change.mapPos(this.from, assoc);
			else {
				from = change.mapPos(this.from, 1);
				to = change.mapPos(this.to, -1);
			}
			return from == this.from && to == this.to ? this : new SelectionRange(from, to, this.flags, this.goalColumn);
		}
		/**
		Extend this range to cover at least `from` to `to`.
		*/
		extend(from, to = from, assoc = 0) {
			if (from <= this.anchor && to >= this.anchor) return EditorSelection.range(from, to, void 0, void 0, assoc);
			let head = Math.abs(from - this.anchor) > Math.abs(to - this.anchor) ? from : to;
			return EditorSelection.range(this.anchor, head, void 0, void 0, assoc);
		}
		/**
		Compare this range to another range.
		*/
		eq(other, includeAssoc = false) {
			return this.anchor == other.anchor && this.head == other.head && this.goalColumn == other.goalColumn && (!includeAssoc || !this.empty || this.assoc == other.assoc);
		}
		/**
		Return a JSON-serializable object representing the range.
		*/
		toJSON() {
			return {
				anchor: this.anchor,
				head: this.head
			};
		}
		/**
		Convert a JSON representation of a range to a `SelectionRange`
		instance.
		*/
		static fromJSON(json) {
			if (!json || typeof json.anchor != "number" || typeof json.head != "number") throw new RangeError("Invalid JSON representation for SelectionRange");
			return EditorSelection.range(json.anchor, json.head);
		}
		/**
		@internal
		*/
		static create(from, to, flags, goalColumn) {
			return new SelectionRange(from, to, flags, goalColumn);
		}
	};
	EditorSelection = class EditorSelection {
		constructor(ranges, mainIndex) {
			this.ranges = ranges;
			this.mainIndex = mainIndex;
		}
		/**
		Map a selection through a change. Used to adjust the selection
		position for changes.
		*/
		map(change, assoc = -1) {
			if (change.empty) return this;
			return EditorSelection.create(this.ranges.map((r) => r.map(change, assoc)), this.mainIndex);
		}
		/**
		Compare this selection to another selection. By default, ranges
		are compared only by position. When `includeAssoc` is true,
		cursor ranges must also have the same
		[`assoc`](https://codemirror.net/6/docs/ref/#state.SelectionRange.assoc) value.
		*/
		eq(other, includeAssoc = false) {
			if (this.ranges.length != other.ranges.length || this.mainIndex != other.mainIndex) return false;
			for (let i = 0; i < this.ranges.length; i++) if (!this.ranges[i].eq(other.ranges[i], includeAssoc)) return false;
			return true;
		}
		/**
		Get the primary selection range. Usually, you should make sure
		your code applies to _all_ ranges, by using methods like
		[`changeByRange`](https://codemirror.net/6/docs/ref/#state.EditorState.changeByRange).
		*/
		get main() {
			return this.ranges[this.mainIndex];
		}
		/**
		Make sure the selection only has one range. Returns a selection
		holding only the main range from this selection.
		*/
		asSingle() {
			return this.ranges.length == 1 ? this : new EditorSelection([this.main], 0);
		}
		/**
		Extend this selection with an extra range.
		*/
		addRange(range, main = true) {
			return EditorSelection.create([range].concat(this.ranges), main ? 0 : this.mainIndex + 1);
		}
		/**
		Replace a given range with another range, and then normalize the
		selection to merge and sort ranges if necessary.
		*/
		replaceRange(range, which = this.mainIndex) {
			let ranges = this.ranges.slice();
			ranges[which] = range;
			return EditorSelection.create(ranges, this.mainIndex);
		}
		/**
		Convert this selection to an object that can be serialized to
		JSON.
		*/
		toJSON() {
			return {
				ranges: this.ranges.map((r) => r.toJSON()),
				main: this.mainIndex
			};
		}
		/**
		Create a selection from a JSON representation.
		*/
		static fromJSON(json) {
			if (!json || !Array.isArray(json.ranges) || typeof json.main != "number" || json.main >= json.ranges.length) throw new RangeError("Invalid JSON representation for EditorSelection");
			return new EditorSelection(json.ranges.map((r) => SelectionRange.fromJSON(r)), json.main);
		}
		/**
		Create a selection holding a single range.
		*/
		static single(anchor, head = anchor) {
			return new EditorSelection([EditorSelection.range(anchor, head)], 0);
		}
		/**
		Sort and merge the given set of ranges, creating a valid
		selection.
		*/
		static create(ranges, mainIndex = 0) {
			if (ranges.length == 0) throw new RangeError("A selection needs at least one range");
			for (let pos = 0, i = 0; i < ranges.length; i++) {
				let range = ranges[i];
				if (range.empty ? range.from <= pos : range.from < pos) return EditorSelection.normalized(ranges.slice(), mainIndex);
				pos = range.to;
			}
			return new EditorSelection(ranges, mainIndex);
		}
		/**
		Create a cursor selection range at the given position. You can
		safely ignore the optional arguments in most situations.
		*/
		static cursor(pos, assoc = 0, bidiLevel, goalColumn) {
			return SelectionRange.create(pos, pos, (assoc == 0 ? 0 : assoc < 0 ? 8 : 16) | (bidiLevel == null ? 7 : Math.min(6, bidiLevel)), goalColumn);
		}
		/**
		Create a selection range.
		*/
		static range(anchor, head, goalColumn, bidiLevel, assoc) {
			let flags = bidiLevel == null ? 7 : Math.min(6, bidiLevel);
			if (!assoc && anchor != head) assoc = head < anchor ? 1 : -1;
			if (assoc) flags |= assoc < 0 ? 8 : 16;
			return head < anchor ? SelectionRange.create(head, anchor, flags | 32, goalColumn) : SelectionRange.create(anchor, head, flags, goalColumn);
		}
		/**
		Create an [undirectional](https://codemirror.net/6/docs/ref/#state.SelectionRange.undirectional)
		selection range.
		*/
		static undirectionalRange(from, to) {
			return SelectionRange.create(from, to, 64, void 0);
		}
		/**
		@internal
		*/
		static normalized(ranges, mainIndex = 0) {
			let main = ranges[mainIndex];
			ranges.sort((a, b) => a.from - b.from);
			mainIndex = ranges.indexOf(main);
			for (let i = 1; i < ranges.length; i++) {
				let range = ranges[i], prev = ranges[i - 1];
				if (range.empty ? range.from <= prev.to : range.from < prev.to) {
					let from = prev.from, to = Math.max(range.to, prev.to);
					if (i <= mainIndex) mainIndex--;
					ranges.splice(--i, 2, range.anchor > range.head ? EditorSelection.range(to, from) : EditorSelection.range(from, to));
				}
			}
			return new EditorSelection(ranges, mainIndex);
		}
	};
	nextID = 0;
	Facet = class Facet {
		constructor(combine, compareInput, compare, isStatic, enables) {
			this.combine = combine;
			this.compareInput = compareInput;
			this.compare = compare;
			this.isStatic = isStatic;
			/**
			@internal
			*/
			this.id = nextID++;
			this.default = combine([]);
			this.extensions = typeof enables == "function" ? enables(this) : enables;
		}
		/**
		Returns a facet reader for this facet, which can be used to
		[read](https://codemirror.net/6/docs/ref/#state.EditorState.facet) it but not to define values for it.
		*/
		get reader() {
			return this;
		}
		/**
		Define a new facet.
		*/
		static define(config = {}) {
			return new Facet(config.combine || ((a) => a), config.compareInput || ((a, b) => a === b), config.compare || (!config.combine ? sameArray$1 : (a, b) => a === b), !!config.static, config.enables);
		}
		/**
		Returns an extension that adds the given value to this facet.
		*/
		of(value) {
			return new FacetProvider([], this, 0, value);
		}
		/**
		Create an extension that computes a value for the facet from a
		state. You must take care to declare the parts of the state that
		this value depends on, since your function is only called again
		for a new state when one of those parts changed.
		
		In cases where your value depends only on a single field, you'll
		want to use the [`from`](https://codemirror.net/6/docs/ref/#state.Facet.from) method instead.
		*/
		compute(deps, get) {
			if (this.isStatic) throw new Error("Can't compute a static facet");
			return new FacetProvider(deps, this, 1, get);
		}
		/**
		Create an extension that computes zero or more values for this
		facet from a state.
		*/
		computeN(deps, get) {
			if (this.isStatic) throw new Error("Can't compute a static facet");
			return new FacetProvider(deps, this, 2, get);
		}
		from(field, get) {
			if (!get) get = (x) => x;
			return this.compute([field], (state) => get(state.field(field)));
		}
	};
	FacetProvider = class {
		constructor(dependencies, facet, type, value) {
			this.dependencies = dependencies;
			this.facet = facet;
			this.type = type;
			this.value = value;
			this.id = nextID++;
		}
		dynamicSlot(addresses) {
			var _a;
			let getter = this.value;
			let compare = this.facet.compareInput;
			let id = this.id, idx = addresses[id] >> 1, multi = this.type == 2;
			let depDoc = false, depSel = false, depAddrs = [];
			for (let dep of this.dependencies) if (dep == "doc") depDoc = true;
			else if (dep == "selection") depSel = true;
			else if ((((_a = addresses[dep.id]) !== null && _a !== void 0 ? _a : 1) & 1) == 0) depAddrs.push(addresses[dep.id]);
			return {
				create(state) {
					state.values[idx] = getter(state);
					return 1;
				},
				update(state, tr) {
					if (depDoc && tr.docChanged || depSel && (tr.docChanged || tr.selection) || ensureAll(state, depAddrs)) {
						let newVal = getter(state);
						if (multi ? !compareArray(newVal, state.values[idx], compare) : !compare(newVal, state.values[idx])) {
							state.values[idx] = newVal;
							return 1;
						}
					}
					return 0;
				},
				reconfigure: (state, oldState) => {
					let newVal, oldAddr = oldState.config.address[id];
					if (oldAddr != null) {
						let oldVal = getAddr(oldState, oldAddr);
						if (this.dependencies.every((dep) => {
							return dep instanceof Facet ? oldState.facet(dep) === state.facet(dep) : dep instanceof StateField ? oldState.field(dep, false) == state.field(dep, false) : true;
						}) || (multi ? compareArray(newVal = getter(state), oldVal, compare) : compare(newVal = getter(state), oldVal))) {
							state.values[idx] = oldVal;
							return 0;
						}
					} else newVal = getter(state);
					state.values[idx] = newVal;
					return 1;
				}
			};
		}
		get extension() {
			return this;
		}
	};
	initField = /*@__PURE__*/ Facet.define({ static: true });
	StateField = class StateField {
		constructor(id, createF, updateF, compareF, spec) {
			this.id = id;
			this.createF = createF;
			this.updateF = updateF;
			this.compareF = compareF;
			this.spec = spec;
			/**
			@internal
			*/
			this.provides = void 0;
		}
		/**
		Define a state field.
		*/
		static define(config) {
			let field = new StateField(nextID++, config.create, config.update, config.compare || ((a, b) => a === b), config);
			if (config.provide) field.provides = config.provide(field);
			return field;
		}
		create(state) {
			let init = state.facet(initField).find((i) => i.field == this);
			return ((init === null || init === void 0 ? void 0 : init.create) || this.createF)(state);
		}
		/**
		@internal
		*/
		slot(addresses) {
			let idx = addresses[this.id] >> 1;
			return {
				create: (state) => {
					state.values[idx] = this.create(state);
					return 1;
				},
				update: (state, tr) => {
					let oldVal = state.values[idx];
					let value = this.updateF(oldVal, tr);
					if (this.compareF(oldVal, value)) return 0;
					state.values[idx] = value;
					return 1;
				},
				reconfigure: (state, oldState) => {
					let init = state.facet(initField), oldInit = oldState.facet(initField), reInit;
					if ((reInit = init.find((i) => i.field == this)) && reInit != oldInit.find((i) => i.field == this)) {
						state.values[idx] = reInit.create(state);
						return 1;
					}
					if (oldState.config.address[this.id] != null) {
						state.values[idx] = oldState.field(this);
						return 0;
					}
					state.values[idx] = this.create(state);
					return 1;
				}
			};
		}
		/**
		Returns an extension that enables this field and overrides the
		way it is initialized. Can be useful when you need to provide a
		non-default starting value for the field.
		*/
		init(create) {
			return [this, initField.of({
				field: this,
				create
			})];
		}
		/**
		State field instances can be used as
		[`Extension`](https://codemirror.net/6/docs/ref/#state.Extension) values to enable the field in a
		given state.
		*/
		get extension() {
			return this;
		}
	};
	Prec_ = {
		lowest: 4,
		low: 3,
		default: 2,
		high: 1,
		highest: 0
	};
	Prec = {
		/**
		The highest precedence level, for extensions that should end up
		near the start of the precedence ordering.
		*/
		highest: /*@__PURE__*/ prec(Prec_.highest),
		/**
		A higher-than-default precedence, for extensions that should
		come before those with default precedence.
		*/
		high: /*@__PURE__*/ prec(Prec_.high),
		/**
		The default precedence, which is also used for extensions
		without an explicit precedence.
		*/
		default: /*@__PURE__*/ prec(Prec_.default),
		/**
		A lower-than-default precedence.
		*/
		low: /*@__PURE__*/ prec(Prec_.low),
		/**
		The lowest precedence level. Meant for things that should end up
		near the end of the extension order.
		*/
		lowest: /*@__PURE__*/ prec(Prec_.lowest)
	};
	PrecExtension = class {
		constructor(inner, prec) {
			this.inner = inner;
			this.prec = prec;
		}
		get extension() {
			return this;
		}
	};
	Compartment = class Compartment {
		/**
		Create an instance of this compartment to add to your [state
		configuration](https://codemirror.net/6/docs/ref/#state.EditorStateConfig.extensions).
		*/
		of(ext) {
			return new CompartmentInstance(this, ext);
		}
		/**
		Create an [effect](https://codemirror.net/6/docs/ref/#state.TransactionSpec.effects) that
		reconfigures this compartment.
		*/
		reconfigure(content) {
			return Compartment.reconfigure.of({
				compartment: this,
				extension: content
			});
		}
		/**
		Get the current content of the compartment in the state, or
		`undefined` if it isn't present.
		*/
		get(state) {
			return state.config.compartments.get(this);
		}
	};
	CompartmentInstance = class {
		constructor(compartment, inner) {
			this.compartment = compartment;
			this.inner = inner;
		}
		get extension() {
			return this;
		}
	};
	Configuration = class Configuration {
		constructor(base, compartments, dynamicSlots, address, staticValues, facets) {
			this.base = base;
			this.compartments = compartments;
			this.dynamicSlots = dynamicSlots;
			this.address = address;
			this.staticValues = staticValues;
			this.facets = facets;
			this.statusTemplate = [];
			while (this.statusTemplate.length < dynamicSlots.length) this.statusTemplate.push(0);
		}
		staticFacet(facet) {
			let addr = this.address[facet.id];
			return addr == null ? facet.default : this.staticValues[addr >> 1];
		}
		static resolve(base, compartments, oldState) {
			let fields = [];
			let facets = Object.create(null);
			let newCompartments = /* @__PURE__ */ new Map();
			for (let ext of flatten(base, compartments, newCompartments)) if (ext instanceof StateField) fields.push(ext);
			else (facets[ext.facet.id] || (facets[ext.facet.id] = [])).push(ext);
			let address = Object.create(null);
			let staticValues = [];
			let dynamicSlots = [];
			for (let field of fields) {
				address[field.id] = dynamicSlots.length << 1;
				dynamicSlots.push((a) => field.slot(a));
			}
			let oldFacets = oldState === null || oldState === void 0 ? void 0 : oldState.config.facets;
			for (let id in facets) {
				let providers = facets[id], facet = providers[0].facet;
				let oldProviders = oldFacets && oldFacets[id] || [];
				if (providers.every((p) => p.type == 0)) {
					address[facet.id] = staticValues.length << 1 | 1;
					if (sameArray$1(oldProviders, providers)) staticValues.push(oldState.facet(facet));
					else {
						let value = facet.combine(providers.map((p) => p.value));
						staticValues.push(oldState && facet.compare(value, oldState.facet(facet)) ? oldState.facet(facet) : value);
					}
				} else {
					for (let p of providers) if (p.type == 0) {
						address[p.id] = staticValues.length << 1 | 1;
						staticValues.push(p.value);
					} else {
						address[p.id] = dynamicSlots.length << 1;
						dynamicSlots.push((a) => p.dynamicSlot(a));
					}
					address[facet.id] = dynamicSlots.length << 1;
					dynamicSlots.push((a) => dynamicFacetSlot(a, facet, providers));
				}
			}
			let dynamic = dynamicSlots.map((f) => f(address));
			return new Configuration(base, newCompartments, dynamic, address, staticValues, facets);
		}
	};
	languageData = /*@__PURE__*/ Facet.define();
	allowMultipleSelections = /*@__PURE__*/ Facet.define({
		combine: (values) => values.some((v) => v),
		static: true
	});
	lineSeparator = /*@__PURE__*/ Facet.define({
		combine: (values) => values.length ? values[0] : void 0,
		static: true
	});
	changeFilter = /*@__PURE__*/ Facet.define();
	transactionFilter = /*@__PURE__*/ Facet.define();
	transactionExtender = /*@__PURE__*/ Facet.define();
	readOnly$1 = /*@__PURE__*/ Facet.define({ combine: (values) => values.length ? values[0] : false });
	Annotation = class {
		/**
		@internal
		*/
		constructor(type, value) {
			this.type = type;
			this.value = value;
		}
		/**
		Define a new type of annotation.
		*/
		static define() {
			return new AnnotationType();
		}
	};
	AnnotationType = class {
		/**
		Create an instance of this annotation.
		*/
		of(value) {
			return new Annotation(this, value);
		}
	};
	StateEffectType = class {
		/**
		@internal
		*/
		constructor(map) {
			this.map = map;
		}
		/**
		Create a [state effect](https://codemirror.net/6/docs/ref/#state.StateEffect) instance of this
		type.
		*/
		of(value) {
			return new StateEffect(this, value);
		}
	};
	StateEffect = class StateEffect {
		/**
		@internal
		*/
		constructor(type, value) {
			this.type = type;
			this.value = value;
		}
		/**
		Map this effect through a position mapping. Will return
		`undefined` when that ends up deleting the effect.
		*/
		map(mapping) {
			let mapped = this.type.map(this.value, mapping);
			return mapped === void 0 ? void 0 : mapped == this.value ? this : new StateEffect(this.type, mapped);
		}
		/**
		Tells you whether this effect object is of a given
		[type](https://codemirror.net/6/docs/ref/#state.StateEffectType).
		*/
		is(type) {
			return this.type == type;
		}
		/**
		Define a new effect type. The type parameter indicates the type
		of values that his effect holds. It should be a type that
		doesn't include `undefined`, since that is used in
		[mapping](https://codemirror.net/6/docs/ref/#state.StateEffect.map) to indicate that an effect is
		removed.
		*/
		static define(spec = {}) {
			return new StateEffectType(spec.map || ((v) => v));
		}
		/**
		Map an array of effects through a change set.
		*/
		static mapEffects(effects, mapping) {
			if (!effects.length) return effects;
			let result = [];
			for (let effect of effects) {
				let mapped = effect.map(mapping);
				if (mapped) result.push(mapped);
			}
			return result;
		}
	};
	/**
	This effect can be used to reconfigure the root extensions of
	the editor. Doing this will discard any extensions
	[appended](https://codemirror.net/6/docs/ref/#state.StateEffect^appendConfig), but does not reset
	the content of [reconfigured](https://codemirror.net/6/docs/ref/#state.Compartment.reconfigure)
	compartments.
	*/
	StateEffect.reconfigure = /*@__PURE__*/ StateEffect.define();
	/**
	Append extensions to the top-level configuration of the editor.
	*/
	StateEffect.appendConfig = /*@__PURE__*/ StateEffect.define();
	Transaction = class Transaction {
		constructor(startState, changes, selection, effects, annotations, scrollIntoView) {
			this.startState = startState;
			this.changes = changes;
			this.selection = selection;
			this.effects = effects;
			this.annotations = annotations;
			this.scrollIntoView = scrollIntoView;
			/**
			@internal
			*/
			this._doc = null;
			/**
			@internal
			*/
			this._state = null;
			if (selection) checkSelection(selection, changes.newLength);
			if (!annotations.some((a) => a.type == Transaction.time)) this.annotations = annotations.concat(Transaction.time.of(Date.now()));
		}
		/**
		@internal
		*/
		static create(startState, changes, selection, effects, annotations, scrollIntoView) {
			return new Transaction(startState, changes, selection, effects, annotations, scrollIntoView);
		}
		/**
		The new document produced by the transaction. Contrary to
		[`.state`](https://codemirror.net/6/docs/ref/#state.Transaction.state)`.doc`, accessing this won't
		force the entire new state to be computed right away, so it is
		recommended that [transaction
		filters](https://codemirror.net/6/docs/ref/#state.EditorState^transactionFilter) use this getter
		when they need to look at the new document.
		*/
		get newDoc() {
			return this._doc || (this._doc = this.changes.apply(this.startState.doc));
		}
		/**
		The new selection produced by the transaction. If
		[`this.selection`](https://codemirror.net/6/docs/ref/#state.Transaction.selection) is undefined,
		this will [map](https://codemirror.net/6/docs/ref/#state.EditorSelection.map) the start state's
		current selection through the changes made by the transaction.
		*/
		get newSelection() {
			return this.selection || this.startState.selection.map(this.changes);
		}
		/**
		The new state created by the transaction. Computed on demand
		(but retained for subsequent access), so it is recommended not to
		access it in [transaction
		filters](https://codemirror.net/6/docs/ref/#state.EditorState^transactionFilter) when possible.
		*/
		get state() {
			if (!this._state) this.startState.applyTransaction(this);
			return this._state;
		}
		/**
		Get the value of the given annotation type, if any.
		*/
		annotation(type) {
			for (let ann of this.annotations) if (ann.type == type) return ann.value;
		}
		/**
		Indicates whether the transaction changed the document.
		*/
		get docChanged() {
			return !this.changes.empty;
		}
		/**
		Indicates whether this transaction reconfigures the state
		(through a [configuration compartment](https://codemirror.net/6/docs/ref/#state.Compartment) or
		with a top-level configuration
		[effect](https://codemirror.net/6/docs/ref/#state.StateEffect^reconfigure).
		*/
		get reconfigured() {
			return this.startState.config != this.state.config;
		}
		/**
		Returns true if the transaction has a [user
		event](https://codemirror.net/6/docs/ref/#state.Transaction^userEvent) annotation that is equal to
		or more specific than `event`. For example, if the transaction
		has `"select.pointer"` as user event, `"select"` and
		`"select.pointer"` will match it.
		*/
		isUserEvent(event) {
			let e = this.annotation(Transaction.userEvent);
			return !!(e && (e == event || e.length > event.length && e.slice(0, event.length) == event && e[event.length] == "."));
		}
	};
	/**
	Annotation used to store transaction timestamps. Automatically
	added to every transaction, holding `Date.now()`.
	*/
	Transaction.time = /*@__PURE__*/ Annotation.define();
	/**
	Annotation used to associate a transaction with a user interface
	event. Holds a string identifying the event, using a
	dot-separated format to support attaching more specific
	information. The events used by the core libraries are:
	
	- `"input"` when content is entered
	- `"input.type"` for typed input
	- `"input.type.compose"` for composition
	- `"input.paste"` for pasted input
	- `"input.drop"` when adding content with drag-and-drop
	- `"input.complete"` when autocompleting
	- `"delete"` when the user deletes content
	- `"delete.selection"` when deleting the selection
	- `"delete.forward"` when deleting forward from the selection
	- `"delete.backward"` when deleting backward from the selection
	- `"delete.cut"` when cutting to the clipboard
	- `"move"` when content is moved
	- `"move.drop"` when content is moved within the editor through drag-and-drop
	- `"select"` when explicitly changing the selection
	- `"select.pointer"` when selecting with a mouse or other pointing device
	- `"undo"` and `"redo"` for history actions
	
	Use [`isUserEvent`](https://codemirror.net/6/docs/ref/#state.Transaction.isUserEvent) to check
	whether the annotation matches a given event.
	*/
	Transaction.userEvent = /*@__PURE__*/ Annotation.define();
	/**
	Annotation indicating whether a transaction should be added to
	the undo history or not.
	*/
	Transaction.addToHistory = /*@__PURE__*/ Annotation.define();
	/**
	Annotation indicating (when present and true) that a transaction
	represents a change made by some other actor, not the user. This
	is used, for example, to tag other people's changes in
	collaborative editing.
	*/
	Transaction.remote = /*@__PURE__*/ Annotation.define();
	none$3 = [];
	CharCategory = /*@__PURE__*/ (function(CharCategory) {
		/**
		Word characters.
		*/
		CharCategory[CharCategory["Word"] = 0] = "Word";
		/**
		Whitespace.
		*/
		CharCategory[CharCategory["Space"] = 1] = "Space";
		/**
		Anything else.
		*/
		CharCategory[CharCategory["Other"] = 2] = "Other";
		return CharCategory;
	})(CharCategory || (CharCategory = {}));
	nonASCIISingleCaseWordChar = /[\u00df\u0587\u0590-\u05f4\u0600-\u06ff\u3040-\u309f\u30a0-\u30ff\u3400-\u4db5\u4e00-\u9fcc\uac00-\ud7af]/;
	;
	try {
		wordChar = /*@__PURE__*/ new RegExp("[\\p{Alphabetic}\\p{Number}_]", "u");
	} catch (_) {}
	EditorState = class EditorState {
		constructor(config, doc, selection, values, computeSlot, tr) {
			this.config = config;
			this.doc = doc;
			this.selection = selection;
			this.values = values;
			this.status = config.statusTemplate.slice();
			this.computeSlot = computeSlot;
			if (tr) tr._state = this;
			for (let i = 0; i < this.config.dynamicSlots.length; i++) ensureAddr(this, i << 1);
			this.computeSlot = null;
		}
		field(field, require = true) {
			let addr = this.config.address[field.id];
			if (addr == null) {
				if (require) throw new RangeError("Field is not present in this state");
				return;
			}
			ensureAddr(this, addr);
			return getAddr(this, addr);
		}
		/**
		Create a [transaction](https://codemirror.net/6/docs/ref/#state.Transaction) that updates this
		state. Any number of [transaction specs](https://codemirror.net/6/docs/ref/#state.TransactionSpec)
		can be passed. Unless
		[`sequential`](https://codemirror.net/6/docs/ref/#state.TransactionSpec.sequential) is set, the
		[changes](https://codemirror.net/6/docs/ref/#state.TransactionSpec.changes) (if any) of each spec
		are assumed to start in the _current_ document (not the document
		produced by previous specs), and its
		[selection](https://codemirror.net/6/docs/ref/#state.TransactionSpec.selection) and
		[effects](https://codemirror.net/6/docs/ref/#state.TransactionSpec.effects) are assumed to refer
		to the document created by its _own_ changes. The resulting
		transaction contains the combined effect of all the different
		specs. For [selection](https://codemirror.net/6/docs/ref/#state.TransactionSpec.selection), later
		specs take precedence over earlier ones.
		*/
		update(...specs) {
			return resolveTransaction(this, specs, true);
		}
		/**
		@internal
		*/
		applyTransaction(tr) {
			let conf = this.config, { base, compartments } = conf;
			for (let effect of tr.effects) if (effect.is(Compartment.reconfigure)) {
				if (conf) {
					compartments = /* @__PURE__ */ new Map();
					conf.compartments.forEach((val, key) => compartments.set(key, val));
					conf = null;
				}
				compartments.set(effect.value.compartment, effect.value.extension);
			} else if (effect.is(StateEffect.reconfigure)) {
				conf = null;
				base = effect.value;
			} else if (effect.is(StateEffect.appendConfig)) {
				conf = null;
				base = asArray$1(base).concat(effect.value);
			}
			let startValues;
			if (!conf) {
				conf = Configuration.resolve(base, compartments, this);
				startValues = new EditorState(conf, this.doc, this.selection, conf.dynamicSlots.map(() => null), (state, slot) => slot.reconfigure(state, this), null).values;
			} else startValues = tr.startState.values.slice();
			let selection = tr.startState.facet(allowMultipleSelections) ? tr.newSelection : tr.newSelection.asSingle();
			new EditorState(conf, tr.newDoc, selection, startValues, (state, slot) => slot.update(state, tr), tr);
		}
		/**
		Create a [transaction spec](https://codemirror.net/6/docs/ref/#state.TransactionSpec) that
		replaces every selection range with the given content.
		*/
		replaceSelection(text) {
			if (typeof text == "string") text = this.toText(text);
			return this.changeByRange((range) => ({
				changes: {
					from: range.from,
					to: range.to,
					insert: text
				},
				range: EditorSelection.cursor(range.from + text.length, -1)
			}));
		}
		/**
		Create a set of changes and a new selection by running the given
		function for each range in the active selection. The function
		can return an optional set of changes (in the coordinate space
		of the start document), plus an updated range (in the coordinate
		space of the document produced by the call's own changes). This
		method will merge all the changes and ranges into a single
		changeset and selection, and return it as a [transaction
		spec](https://codemirror.net/6/docs/ref/#state.TransactionSpec), which can be passed to
		[`update`](https://codemirror.net/6/docs/ref/#state.EditorState.update).
		*/
		changeByRange(f) {
			let sel = this.selection;
			let result1 = f(sel.ranges[0]);
			let changes = this.changes(result1.changes), ranges = [result1.range];
			let effects = asArray$1(result1.effects);
			for (let i = 1; i < sel.ranges.length; i++) {
				let result = f(sel.ranges[i]);
				let newChanges = this.changes(result.changes), newMapped = newChanges.map(changes);
				for (let j = 0; j < i; j++) ranges[j] = ranges[j].map(newMapped);
				let mapBy = changes.mapDesc(newChanges, true);
				ranges.push(result.range.map(mapBy));
				changes = changes.compose(newMapped);
				effects = StateEffect.mapEffects(effects, newMapped).concat(StateEffect.mapEffects(asArray$1(result.effects), mapBy));
			}
			return {
				changes,
				selection: EditorSelection.create(ranges, sel.mainIndex),
				effects
			};
		}
		/**
		Create a [change set](https://codemirror.net/6/docs/ref/#state.ChangeSet) from the given change
		description, taking the state's document length and line
		separator into account.
		*/
		changes(spec = []) {
			if (spec instanceof ChangeSet) return spec;
			return ChangeSet.of(spec, this.doc.length, this.facet(EditorState.lineSeparator));
		}
		/**
		Using the state's [line
		separator](https://codemirror.net/6/docs/ref/#state.EditorState^lineSeparator), create a
		[`Text`](https://codemirror.net/6/docs/ref/#state.Text) instance from the given string.
		*/
		toText(string) {
			return Text.of(string.split(this.facet(EditorState.lineSeparator) || DefaultSplit));
		}
		/**
		Return the given range of the document as a string.
		*/
		sliceDoc(from = 0, to = this.doc.length) {
			return this.doc.sliceString(from, to, this.lineBreak);
		}
		/**
		Get the value of a state [facet](https://codemirror.net/6/docs/ref/#state.Facet).
		*/
		facet(facet) {
			let addr = this.config.address[facet.id];
			if (addr == null) return facet.default;
			ensureAddr(this, addr);
			return getAddr(this, addr);
		}
		/**
		Convert this state to a JSON-serializable object. When custom
		fields should be serialized, you can pass them in as an object
		mapping property names (in the resulting object, which should
		not use `doc` or `selection`) to fields.
		*/
		toJSON(fields) {
			let result = {
				doc: this.sliceDoc(),
				selection: this.selection.toJSON()
			};
			if (fields) for (let prop in fields) {
				let value = fields[prop];
				if (value instanceof StateField && this.config.address[value.id] != null) result[prop] = value.spec.toJSON(this.field(fields[prop]), this);
			}
			return result;
		}
		/**
		Deserialize a state from its JSON representation. When custom
		fields should be deserialized, pass the same object you passed
		to [`toJSON`](https://codemirror.net/6/docs/ref/#state.EditorState.toJSON) when serializing as
		third argument.
		*/
		static fromJSON(json, config = {}, fields) {
			if (!json || typeof json.doc != "string") throw new RangeError("Invalid JSON representation for EditorState");
			let fieldInit = [];
			if (fields) {
				for (let prop in fields) if (Object.prototype.hasOwnProperty.call(json, prop)) {
					let field = fields[prop], value = json[prop];
					fieldInit.push(field.init((state) => field.spec.fromJSON(value, state)));
				}
			}
			return EditorState.create({
				doc: json.doc,
				selection: EditorSelection.fromJSON(json.selection),
				extensions: config.extensions ? fieldInit.concat([config.extensions]) : fieldInit
			});
		}
		/**
		Create a new state. You'll usually only need this when
		initializing an editor—updated states are created by applying
		transactions.
		*/
		static create(config = {}) {
			let configuration = Configuration.resolve(config.extensions || [], /* @__PURE__ */ new Map());
			let doc = config.doc instanceof Text ? config.doc : Text.of((config.doc || "").split(configuration.staticFacet(EditorState.lineSeparator) || DefaultSplit));
			let selection = !config.selection ? EditorSelection.single(0) : config.selection instanceof EditorSelection ? config.selection : EditorSelection.single(config.selection.anchor, config.selection.head);
			checkSelection(selection, doc.length);
			if (!configuration.staticFacet(allowMultipleSelections)) selection = selection.asSingle();
			return new EditorState(configuration, doc, selection, configuration.dynamicSlots.map(() => null), (state, slot) => slot.create(state), null);
		}
		/**
		The size (in columns) of a tab in the document, determined by
		the [`tabSize`](https://codemirror.net/6/docs/ref/#state.EditorState^tabSize) facet.
		*/
		get tabSize() {
			return this.facet(EditorState.tabSize);
		}
		/**
		Get the proper [line-break](https://codemirror.net/6/docs/ref/#state.EditorState^lineSeparator)
		string for this state.
		*/
		get lineBreak() {
			return this.facet(EditorState.lineSeparator) || "\n";
		}
		/**
		Returns true when the editor is
		[configured](https://codemirror.net/6/docs/ref/#state.EditorState^readOnly) to be read-only.
		*/
		get readOnly() {
			return this.facet(readOnly$1);
		}
		/**
		Look up a translation for the given phrase (via the
		[`phrases`](https://codemirror.net/6/docs/ref/#state.EditorState^phrases) facet), or return the
		original string if no translation is found.
		
		If additional arguments are passed, they will be inserted in
		place of markers like `$1` (for the first value) and `$2`, etc.
		A single `$` is equivalent to `$1`, and `$$` will produce a
		literal dollar sign.
		*/
		phrase(phrase, ...insert) {
			for (let map of this.facet(EditorState.phrases)) if (Object.prototype.hasOwnProperty.call(map, phrase)) {
				phrase = map[phrase];
				break;
			}
			if (insert.length) phrase = phrase.replace(/\$(\$|\d*)/g, (m, i) => {
				if (i == "$") return "$";
				let n = +(i || 1);
				return !n || n > insert.length ? m : insert[n - 1];
			});
			return phrase;
		}
		/**
		Find the values for a given language data field, provided by the
		the [`languageData`](https://codemirror.net/6/docs/ref/#state.EditorState^languageData) facet.
		
		Examples of language data fields are...
		
		- [`"commentTokens"`](https://codemirror.net/6/docs/ref/#commands.CommentTokens) for specifying
		comment syntax.
		- [`"autocomplete"`](https://codemirror.net/6/docs/ref/#autocomplete.autocompletion^config.override)
		for providing language-specific completion sources.
		- [`"wordChars"`](https://codemirror.net/6/docs/ref/#state.EditorState.charCategorizer) for adding
		characters that should be considered part of words in this
		language.
		- [`"closeBrackets"`](https://codemirror.net/6/docs/ref/#autocomplete.CloseBracketConfig) controls
		bracket closing behavior.
		*/
		languageDataAt(name, pos, side = -1) {
			let values = [];
			for (let provider of this.facet(languageData)) for (let result of provider(this, pos, side)) if (Object.prototype.hasOwnProperty.call(result, name)) values.push(result[name]);
			return values;
		}
		/**
		Return a function that can categorize strings (expected to
		represent a single [grapheme cluster](https://codemirror.net/6/docs/ref/#state.findClusterBreak))
		into one of:
		
		- Word (contains an alphanumeric character or a character
		explicitly listed in the local language's `"wordChars"`
		language data, which should be a string)
		- Space (contains only whitespace)
		- Other (anything else)
		*/
		charCategorizer(at) {
			let chars = this.languageDataAt("wordChars", at);
			return makeCategorizer(chars.length ? chars[0] : "");
		}
		/**
		Find the word at the given position, meaning the range
		containing all [word](https://codemirror.net/6/docs/ref/#state.CharCategory.Word) characters
		around it. If no word characters are adjacent to the position,
		this returns null.
		*/
		wordAt(pos) {
			let { text, from, length } = this.doc.lineAt(pos);
			let cat = this.charCategorizer(pos);
			let start = pos - from, end = pos - from;
			while (start > 0) {
				let prev = findClusterBreak(text, start, false);
				if (cat(text.slice(prev, start)) != CharCategory.Word) break;
				start = prev;
			}
			while (end < length) {
				let next = findClusterBreak(text, end);
				if (cat(text.slice(end, next)) != CharCategory.Word) break;
				end = next;
			}
			return start == end ? null : EditorSelection.range(start + from, end + from);
		}
	};
	/**
	A facet that, when enabled, causes the editor to allow multiple
	ranges to be selected. Be careful though, because by default the
	editor relies on the native DOM selection, which cannot handle
	multiple selections. An extension like
	[`drawSelection`](https://codemirror.net/6/docs/ref/#view.drawSelection) can be used to make
	secondary selections visible to the user.
	*/
	EditorState.allowMultipleSelections = allowMultipleSelections;
	/**
	Configures the tab size to use in this state. The first
	(highest-precedence) value of the facet is used. If no value is
	given, this defaults to 4.
	*/
	EditorState.tabSize = /*@__PURE__*/ Facet.define({ combine: (values) => values.length ? values[0] : 4 });
	/**
	The line separator to use. By default, any of `"\n"`, `"\r\n"`
	and `"\r"` is treated as a separator when splitting lines, and
	lines are joined with `"\n"`.
	
	When you configure a value here, only that precise separator
	will be used, allowing you to round-trip documents through the
	editor without normalizing line separators.
	*/
	EditorState.lineSeparator = lineSeparator;
	/**
	This facet controls the value of the
	[`readOnly`](https://codemirror.net/6/docs/ref/#state.EditorState.readOnly) getter, which is
	consulted by commands and extensions that implement editing
	functionality to determine whether they should apply. It
	defaults to false, but when its highest-precedence value is
	`true`, such functionality disables itself.
	
	Not to be confused with
	[`EditorView.editable`](https://codemirror.net/6/docs/ref/#view.EditorView^editable), which
	controls whether the editor's DOM is set to be editable (and
	thus focusable).
	*/
	EditorState.readOnly = readOnly$1;
	/**
	Registers translation phrases. The
	[`phrase`](https://codemirror.net/6/docs/ref/#state.EditorState.phrase) method will look through
	all objects registered with this facet to find translations for
	its argument.
	*/
	EditorState.phrases = /*@__PURE__*/ Facet.define({ compare(a, b) {
		let kA = Object.keys(a), kB = Object.keys(b);
		return kA.length == kB.length && kA.every((k) => a[k] == b[k]);
	} });
	/**
	A facet used to register [language
	data](https://codemirror.net/6/docs/ref/#state.EditorState.languageDataAt) providers.
	*/
	EditorState.languageData = languageData;
	/**
	Facet used to register change filters, which are called for each
	transaction (unless explicitly
	[disabled](https://codemirror.net/6/docs/ref/#state.TransactionSpec.filter)), and can suppress
	part of the transaction's changes.
	
	Such a function can return `true` to indicate that it doesn't
	want to do anything, `false` to completely stop the changes in
	the transaction, or a set of ranges in which changes should be
	suppressed. Such ranges are represented as an array of numbers,
	with each pair of two numbers indicating the start and end of a
	range. So for example `[10, 20, 100, 110]` suppresses changes
	between 10 and 20, and between 100 and 110.
	*/
	EditorState.changeFilter = changeFilter;
	/**
	Facet used to register a hook that gets a chance to update or
	replace transaction specs before they are applied. This will
	only be applied for transactions that don't have
	[`filter`](https://codemirror.net/6/docs/ref/#state.TransactionSpec.filter) set to `false`. You
	can either return a single transaction spec (possibly the input
	transaction), or an array of specs (which will be combined in
	the same way as the arguments to
	[`EditorState.update`](https://codemirror.net/6/docs/ref/#state.EditorState.update)).
	
	When possible, it is recommended to avoid accessing
	[`Transaction.state`](https://codemirror.net/6/docs/ref/#state.Transaction.state) in a filter,
	since it will force creation of a state that will then be
	discarded again, if the transaction is actually filtered.
	
	(This functionality should be used with care. Indiscriminately
	modifying transaction is likely to break something or degrade
	the user experience.)
	*/
	EditorState.transactionFilter = transactionFilter;
	/**
	This is a more limited form of
	[`transactionFilter`](https://codemirror.net/6/docs/ref/#state.EditorState^transactionFilter),
	which can only add
	[annotations](https://codemirror.net/6/docs/ref/#state.TransactionSpec.annotations) and
	[effects](https://codemirror.net/6/docs/ref/#state.TransactionSpec.effects). _But_, this type
	of filter runs even if the transaction has disabled regular
	[filtering](https://codemirror.net/6/docs/ref/#state.TransactionSpec.filter), making it suitable
	for effects that don't need to touch the changes or selection,
	but do want to process every transaction.
	
	Extenders run _after_ filters, when both are present.
	*/
	EditorState.transactionExtender = transactionExtender;
	Compartment.reconfigure = /*@__PURE__*/ StateEffect.define();
	RangeValue = class {
		/**
		Compare this value with another value. Used when comparing
		rangesets. The default implementation compares by identity.
		Unless you are only creating a fixed number of unique instances
		of your value type, it is a good idea to implement this
		properly.
		*/
		eq(other) {
			return this == other;
		}
		/**
		Create a [range](https://codemirror.net/6/docs/ref/#state.Range) with this value.
		*/
		range(from, to = from) {
			return Range$1.create(from, to, this);
		}
	};
	RangeValue.prototype.startSide = RangeValue.prototype.endSide = 0;
	RangeValue.prototype.point = false;
	RangeValue.prototype.mapMode = MapMode.TrackDel;
	Range$1 = class Range$1 {
		constructor(from, to, value) {
			this.from = from;
			this.to = to;
			this.value = value;
		}
		/**
		@internal
		*/
		static create(from, to, value) {
			return new Range$1(from, to, value);
		}
	};
	Chunk = class Chunk {
		constructor(from, to, value, maxPoint) {
			this.from = from;
			this.to = to;
			this.value = value;
			this.maxPoint = maxPoint;
		}
		get length() {
			return last(this.to);
		}
		findIndex(pos, side, end, startAt = 0) {
			let arr = end ? this.to : this.from;
			for (let lo = startAt, hi = arr.length;;) {
				if (lo == hi) return lo;
				let mid = lo + hi >> 1;
				let diff = arr[mid] - pos || (end ? this.value[mid].endSide : this.value[mid].startSide) - side;
				if (mid == lo) return diff >= 0 ? lo : hi;
				if (diff >= 0) hi = mid;
				else lo = mid + 1;
			}
		}
		between(offset, from, to, f) {
			for (let i = this.findIndex(from, -1e9, true), e = this.findIndex(to, 1e9, false, i); i < e; i++) if (f(this.from[i] + offset, this.to[i] + offset, this.value[i]) === false) return false;
		}
		map(offset, changes, basePos, baseSide, spill) {
			let value = [], from = [], to = [], newPos = -1, maxPoint = -1;
			iter: for (let i = 0; i < this.value.length; i++) {
				let val = this.value[i], curFrom = this.from[i] + offset, curTo = this.to[i] + offset, newFrom, newTo;
				if (curFrom == curTo) {
					let mapped = changes.mapPos(curFrom, val.startSide, val.mapMode);
					if (mapped == null) continue;
					newFrom = newTo = mapped;
					if (val.startSide != val.endSide) {
						newTo = changes.mapPos(curFrom, val.endSide);
						if (newTo < newFrom) continue;
					}
				} else {
					newFrom = changes.mapPos(curFrom, val.startSide);
					newTo = changes.mapPos(curTo, val.endSide);
					if (newFrom > newTo || newFrom == newTo && val.startSide > 0 && val.endSide <= 0) continue;
				}
				if ((newTo - newFrom || val.endSide - val.startSide) < 0) continue;
				if (newPos < 0) newPos = newFrom;
				if (val.point) maxPoint = Math.max(maxPoint, newTo - newFrom);
				if ((newFrom - basePos || val.startSide - baseSide) >= 0) {
					value.push(val);
					from.push(newFrom - newPos);
					to.push(newTo - newPos);
					basePos = newTo;
					baseSide = val.endSide;
				} else {
					if (newFrom == newTo) for (let i = value.length; i > 0; i--) {
						if ((newFrom - (to[i - 1] + newPos) || val.startSide - value[i - 1].endSide) >= 0) {
							value.splice(i, 0, val);
							from.splice(i, 0, newFrom - newPos);
							to.splice(i, 0, newTo - newPos);
							continue iter;
						}
						if ((newFrom - (from[i - 1] + newPos) || val.endSide - value[i - 1].startSide) > 0) break;
					}
					spill(newFrom, newTo, val);
				}
			}
			return {
				mapped: value.length ? new Chunk(from, to, value, maxPoint) : null,
				pos: newPos
			};
		}
	};
	RangeSet = class RangeSet {
		constructor(chunkPos, chunk, nextLayer, maxPoint) {
			this.chunkPos = chunkPos;
			this.chunk = chunk;
			this.nextLayer = nextLayer;
			this.maxPoint = maxPoint;
		}
		/**
		@internal
		*/
		static create(chunkPos, chunk, nextLayer, maxPoint) {
			return new RangeSet(chunkPos, chunk, nextLayer, maxPoint);
		}
		/**
		@internal
		*/
		get length() {
			let last = this.chunk.length - 1;
			return last < 0 ? 0 : Math.max(this.chunkEnd(last), this.nextLayer.length);
		}
		/**
		The number of ranges in the set.
		*/
		get size() {
			if (this.isEmpty) return 0;
			let size = this.nextLayer.size;
			for (let chunk of this.chunk) size += chunk.value.length;
			return size;
		}
		/**
		@internal
		*/
		chunkEnd(index) {
			return this.chunkPos[index] + this.chunk[index].length;
		}
		/**
		Update the range set, optionally adding new ranges or filtering
		out existing ones.
		
		(Note: The type parameter is just there as a kludge to work
		around TypeScript variance issues that prevented `RangeSet<X>`
		from being a subtype of `RangeSet<Y>` when `X` is a subtype of
		`Y`.)
		*/
		update(updateSpec) {
			let { add = [], sort = false, filterFrom = 0, filterTo = this.length } = updateSpec;
			let filter = updateSpec.filter;
			if (add.length == 0 && !filter) return this;
			if (sort) add = add.slice().sort(cmpRange);
			if (this.isEmpty) return add.length ? RangeSet.of(add) : this;
			let cur = new LayerCursor(this, null, -1).goto(0), i = 0, spill = [];
			let builder = new RangeSetBuilder();
			while (cur.value || i < add.length) if (i < add.length && (cur.from - add[i].from || cur.startSide - add[i].value.startSide) >= 0) {
				let range = add[i++];
				if (!builder.addInner(range.from, range.to, range.value, false)) spill.push(range);
			} else if (cur.rangeIndex == 1 && cur.chunkIndex < this.chunk.length && (i == add.length || this.chunkEnd(cur.chunkIndex) < add[i].from) && (!filter || filterFrom > this.chunkEnd(cur.chunkIndex) || filterTo < this.chunkPos[cur.chunkIndex]) && builder.addChunk(this.chunkPos[cur.chunkIndex], this.chunk[cur.chunkIndex])) cur.nextChunk();
			else {
				if (!filter || filterFrom > cur.to || filterTo < cur.from || filter(cur.from, cur.to, cur.value)) {
					if (!builder.addInner(cur.from, cur.to, cur.value, false)) spill.push(Range$1.create(cur.from, cur.to, cur.value));
				}
				cur.next();
			}
			return builder.finishInner(this.nextLayer.isEmpty && !spill.length ? RangeSet.empty : this.nextLayer.update({
				add: spill,
				filter,
				filterFrom,
				filterTo
			}));
		}
		/**
		Map this range set through a set of changes, return the new set.
		*/
		map(changes) {
			if (changes.empty || this.isEmpty) return this;
			let chunks = [], chunkPos = [], maxPoint = -1;
			let spilled;
			let spill = (from, to, value) => {
				if (!spilled) spilled = new RangeSetBuilder();
				spilled.addRange(from, to, value, false);
			};
			for (let i = 0; i < this.chunk.length; i++) {
				let start = this.chunkPos[i], chunk = this.chunk[i];
				let touch = changes.touchesRange(start, start + chunk.length);
				if (touch === false) {
					maxPoint = Math.max(maxPoint, chunk.maxPoint);
					chunks.push(chunk);
					chunkPos.push(changes.mapPos(start));
				} else if (touch === true) {
					let [prevPos, prevSide] = !chunks.length ? [-1, -1] : [last(chunkPos) + last(chunks).length, last(last(chunks).value).endSide];
					let { mapped, pos } = chunk.map(start, changes, prevPos, prevSide, spill);
					if (mapped) {
						maxPoint = Math.max(maxPoint, mapped.maxPoint);
						chunks.push(mapped);
						chunkPos.push(pos);
					}
				}
			}
			let next = this.nextLayer.map(changes);
			if (spilled) next = spilled.finishInner(next);
			return chunks.length == 0 ? next : new RangeSet(chunkPos, chunks, next || RangeSet.empty, maxPoint);
		}
		/**
		Iterate over the ranges that touch the region `from` to `to`,
		calling `f` for each. There is no guarantee that the ranges will
		be reported in any specific order. When the callback returns
		`false`, iteration stops.
		*/
		between(from, to, f) {
			if (this.isEmpty) return;
			for (let i = 0; i < this.chunk.length; i++) {
				let start = this.chunkPos[i], chunk = this.chunk[i];
				if (to >= start && from <= start + chunk.length && chunk.between(start, from - start, to - start, f) === false) return;
			}
			this.nextLayer.between(from, to, f);
		}
		/**
		Iterate over the ranges in this set, in order, including all
		ranges that end at or after `from`.
		*/
		iter(from = 0) {
			return HeapCursor.from([this]).goto(from);
		}
		/**
		@internal
		*/
		get isEmpty() {
			return this.nextLayer == this;
		}
		/**
		Iterate over the ranges in a collection of sets, in order,
		starting from `from`.
		*/
		static iter(sets, from = 0) {
			return HeapCursor.from(sets).goto(from);
		}
		/**
		Iterate over two groups of sets, calling methods on `comparator`
		to notify it of possible differences.
		*/
		static compare(oldSets, newSets, textDiff, comparator, minPointSize = -1) {
			let a = oldSets.filter((set) => set.maxPoint > 0 || !set.isEmpty && set.maxPoint >= minPointSize);
			let b = newSets.filter((set) => set.maxPoint > 0 || !set.isEmpty && set.maxPoint >= minPointSize);
			let sharedChunks = findSharedChunks(a, b, textDiff);
			let sideA = new SpanCursor(a, sharedChunks, minPointSize);
			let sideB = new SpanCursor(b, sharedChunks, minPointSize);
			textDiff.iterGaps((fromA, fromB, length) => compare(sideA, fromA, sideB, fromB, length, comparator));
			if (textDiff.empty && textDiff.length == 0) compare(sideA, 0, sideB, 0, 0, comparator);
		}
		/**
		Compare the contents of two groups of range sets, returning true
		if they are equivalent in the given range.
		*/
		static eq(oldSets, newSets, from = 0, to) {
			if (to == null) to = 1e9 - 1;
			let a = oldSets.filter((set) => !set.isEmpty && newSets.indexOf(set) < 0);
			let b = newSets.filter((set) => !set.isEmpty && oldSets.indexOf(set) < 0);
			if (a.length != b.length) return false;
			if (!a.length) return true;
			let sharedChunks = findSharedChunks(a, b);
			let sideA = new SpanCursor(a, sharedChunks, 0).goto(from), sideB = new SpanCursor(b, sharedChunks, 0).goto(from);
			for (;;) {
				if (sideA.to != sideB.to || !sameValues(sideA.active, sideB.active) || sideA.point && (!sideB.point || !cmpVal(sideA.point, sideB.point))) return false;
				if (sideA.to > to) return true;
				sideA.next();
				sideB.next();
			}
		}
		/**
		Iterate over a group of range sets at the same time, notifying
		the iterator about the ranges covering every given piece of
		content. Returns the open count (see
		[`SpanIterator.span`](https://codemirror.net/6/docs/ref/#state.SpanIterator.span)) at the end
		of the iteration.
		*/
		static spans(sets, from, to, iterator, minPointSize = -1) {
			let cursor = new SpanCursor(sets, null, minPointSize).goto(from), pos = from;
			let openRanges = cursor.openStart;
			for (;;) {
				let curTo = Math.min(cursor.to, to);
				if (cursor.point) {
					let active = cursor.activeForPoint(cursor.to);
					let openCount = cursor.pointFrom < from ? active.length + 1 : cursor.point.startSide < 0 ? active.length : Math.min(active.length, openRanges);
					iterator.point(pos, curTo, cursor.point, active, openCount, cursor.pointRank);
					openRanges = Math.min(cursor.openEnd(curTo), active.length);
				} else if (curTo > pos) {
					iterator.span(pos, curTo, cursor.active, openRanges);
					openRanges = cursor.openEnd(curTo);
				}
				if (cursor.to > to) return openRanges + (cursor.point && cursor.to > to ? 1 : 0);
				pos = cursor.to;
				cursor.next();
			}
		}
		/**
		Create a range set for the given range or array of ranges. By
		default, this expects the ranges to be _sorted_ (by start
		position and, if two start at the same position,
		`value.startSide`). You can pass `true` as second argument to
		cause the method to sort them.
		*/
		static of(ranges, sort = false) {
			let build = new RangeSetBuilder();
			for (let range of ranges instanceof Range$1 ? [ranges] : sort ? lazySort(ranges) : ranges) build.add(range.from, range.to, range.value);
			return build.finish();
		}
		/**
		Join an array of range sets into a single set.
		*/
		static join(sets) {
			if (!sets.length) return RangeSet.empty;
			let result = last(sets);
			for (let i = sets.length - 2; i >= 0; i--) for (let layer = sets[i]; layer != RangeSet.empty; layer = layer.nextLayer) result = new RangeSet(layer.chunkPos, layer.chunk, result, Math.max(layer.maxPoint, result.maxPoint));
			return result;
		}
	};
	/**
	The empty set of ranges.
	*/
	RangeSet.empty = /*@__PURE__*/ new RangeSet([], [], null, -1);
	RangeSet.empty.nextLayer = RangeSet.empty;
	RangeSetBuilder = class RangeSetBuilder {
		finishChunk(newArrays) {
			this.chunks.push(new Chunk(this.from, this.to, this.value, this.maxPoint));
			this.chunkPos.push(this.chunkStart);
			this.chunkStart = -1;
			this.setMaxPoint = Math.max(this.setMaxPoint, this.maxPoint);
			this.maxPoint = -1;
			if (newArrays) {
				this.from = [];
				this.to = [];
				this.value = [];
			}
		}
		/**
		Create an empty builder.
		*/
		constructor() {
			this.chunks = [];
			this.chunkPos = [];
			this.chunkStart = -1;
			this.last = null;
			this.lastFrom = -1e9;
			this.lastTo = -1e9;
			this.from = [];
			this.to = [];
			this.value = [];
			this.maxPoint = -1;
			this.setMaxPoint = -1;
			this.nextLayer = null;
		}
		/**
		Add a range. Ranges should be added in sorted (by `from` and
		`value.startSide`) order.
		*/
		add(from, to, value) {
			this.addRange(from, to, value, true);
		}
		/**
		@internal
		*/
		addRange(from, to, value, strict) {
			if (!this.addInner(from, to, value, strict)) (this.nextLayer || (this.nextLayer = new RangeSetBuilder())).addRange(from, to, value, strict);
		}
		/**
		@internal
		*/
		addInner(from, to, value, strict) {
			let diff = from - this.lastTo || value.startSide - this.last.endSide;
			if (strict && diff <= 0 && (from - this.lastFrom || value.startSide - this.last.startSide) < 0) throw new Error("Ranges must be added sorted by `from` position and `startSide`");
			if (diff < 0) return false;
			if (this.from.length == 250) this.finishChunk(true);
			if (this.chunkStart < 0) this.chunkStart = from;
			this.from.push(from - this.chunkStart);
			this.to.push(to - this.chunkStart);
			this.last = value;
			this.lastFrom = from;
			this.lastTo = to;
			this.value.push(value);
			if (value.point) this.maxPoint = Math.max(this.maxPoint, to - from);
			return true;
		}
		/**
		@internal
		*/
		addChunk(from, chunk) {
			if ((from - this.lastTo || chunk.value[0].startSide - this.last.endSide) < 0) return false;
			if (this.from.length) this.finishChunk(true);
			this.setMaxPoint = Math.max(this.setMaxPoint, chunk.maxPoint);
			this.chunks.push(chunk);
			this.chunkPos.push(from);
			let last = chunk.value.length - 1;
			this.last = chunk.value[last];
			this.lastFrom = chunk.from[last] + from;
			this.lastTo = chunk.to[last] + from;
			return true;
		}
		/**
		Finish the range set. Returns the new set. The builder can't be
		used anymore after this has been called.
		*/
		finish() {
			return this.finishInner(RangeSet.empty);
		}
		/**
		@internal
		*/
		finishInner(next) {
			if (this.from.length) this.finishChunk(false);
			if (this.chunks.length == 0) return next;
			let result = RangeSet.create(this.chunkPos, this.chunks, this.nextLayer ? this.nextLayer.finishInner(next) : next, this.setMaxPoint);
			this.from = null;
			return result;
		}
	};
	LayerCursor = class {
		constructor(layer, skip, minPoint, rank = 0) {
			this.layer = layer;
			this.skip = skip;
			this.minPoint = minPoint;
			this.rank = rank;
		}
		get startSide() {
			return this.value ? this.value.startSide : 0;
		}
		get endSide() {
			return this.value ? this.value.endSide : 0;
		}
		goto(pos, side = -1e9) {
			this.chunkIndex = this.rangeIndex = 0;
			this.gotoInner(pos, side, false);
			return this;
		}
		gotoInner(pos, side, forward) {
			while (this.chunkIndex < this.layer.chunk.length) {
				let next = this.layer.chunk[this.chunkIndex];
				if (!(this.skip && this.skip.has(next) || this.layer.chunkEnd(this.chunkIndex) < pos || next.maxPoint < this.minPoint)) break;
				this.chunkIndex++;
				forward = false;
			}
			if (this.chunkIndex < this.layer.chunk.length) {
				let rangeIndex = this.layer.chunk[this.chunkIndex].findIndex(pos - this.layer.chunkPos[this.chunkIndex], side, true);
				if (!forward || this.rangeIndex < rangeIndex) this.setRangeIndex(rangeIndex);
			}
			this.next();
		}
		forward(pos, side) {
			if ((this.to - pos || this.endSide - side) < 0) this.gotoInner(pos, side, true);
		}
		next() {
			for (;;) if (this.chunkIndex == this.layer.chunk.length) {
				this.from = this.to = 1e9;
				this.value = null;
				break;
			} else {
				let chunkPos = this.layer.chunkPos[this.chunkIndex], chunk = this.layer.chunk[this.chunkIndex];
				let from = chunkPos + chunk.from[this.rangeIndex];
				this.from = from;
				this.to = chunkPos + chunk.to[this.rangeIndex];
				this.value = chunk.value[this.rangeIndex];
				this.setRangeIndex(this.rangeIndex + 1);
				if (this.minPoint < 0 || this.value.point && this.to - this.from >= this.minPoint) break;
			}
		}
		setRangeIndex(index) {
			if (index == this.layer.chunk[this.chunkIndex].value.length) {
				this.chunkIndex++;
				if (this.skip) while (this.chunkIndex < this.layer.chunk.length && this.skip.has(this.layer.chunk[this.chunkIndex])) this.chunkIndex++;
				this.rangeIndex = 0;
			} else this.rangeIndex = index;
		}
		nextChunk() {
			this.chunkIndex++;
			this.rangeIndex = 0;
			this.next();
		}
		compare(other) {
			return this.from - other.from || this.startSide - other.startSide || this.rank - other.rank || this.to - other.to || this.endSide - other.endSide;
		}
	};
	HeapCursor = class HeapCursor {
		constructor(heap) {
			this.heap = heap;
		}
		static from(sets, skip = null, minPoint = -1) {
			let heap = [];
			for (let i = 0; i < sets.length; i++) for (let cur = sets[i]; !cur.isEmpty; cur = cur.nextLayer) if (cur.maxPoint >= minPoint) heap.push(new LayerCursor(cur, skip, minPoint, i));
			return heap.length == 1 ? heap[0] : new HeapCursor(heap);
		}
		get startSide() {
			return this.value ? this.value.startSide : 0;
		}
		goto(pos, side = -1e9) {
			for (let cur of this.heap) cur.goto(pos, side);
			for (let i = this.heap.length >> 1; i >= 0; i--) heapBubble(this.heap, i);
			this.next();
			return this;
		}
		forward(pos, side) {
			for (let cur of this.heap) cur.forward(pos, side);
			for (let i = this.heap.length >> 1; i >= 0; i--) heapBubble(this.heap, i);
			if ((this.to - pos || this.value.endSide - side) < 0) this.next();
		}
		next() {
			if (this.heap.length == 0) {
				this.from = this.to = 1e9;
				this.value = null;
				this.rank = -1;
			} else {
				let top = this.heap[0];
				this.from = top.from;
				this.to = top.to;
				this.value = top.value;
				this.rank = top.rank;
				if (top.value) top.next();
				heapBubble(this.heap, 0);
			}
		}
	};
	SpanCursor = class {
		constructor(sets, skip, minPoint) {
			this.minPoint = minPoint;
			this.active = [];
			this.activeTo = [];
			this.activeRank = [];
			this.minActive = -1;
			this.point = null;
			this.pointFrom = 0;
			this.pointRank = 0;
			this.to = -1e9;
			this.endSide = 0;
			this.openStart = -1;
			this.cursor = HeapCursor.from(sets, skip, minPoint);
		}
		goto(pos, side = -1e9) {
			this.cursor.goto(pos, side);
			this.active.length = this.activeTo.length = this.activeRank.length = 0;
			this.minActive = -1;
			this.to = pos;
			this.endSide = side;
			this.openStart = -1;
			this.next();
			return this;
		}
		forward(pos, side) {
			while (this.minActive > -1 && (this.activeTo[this.minActive] - pos || this.active[this.minActive].endSide - side) < 0) this.removeActive(this.minActive);
			this.cursor.forward(pos, side);
		}
		removeActive(index) {
			remove(this.active, index);
			remove(this.activeTo, index);
			remove(this.activeRank, index);
			this.minActive = findMinIndex(this.active, this.activeTo);
		}
		addActive(trackOpen) {
			let i = 0, { value, to, rank } = this.cursor;
			while (i < this.activeRank.length && (rank - this.activeRank[i] || to - this.activeTo[i]) > 0) i++;
			insert(this.active, i, value);
			insert(this.activeTo, i, to);
			insert(this.activeRank, i, rank);
			if (trackOpen) insert(trackOpen, i, this.cursor.from);
			this.minActive = findMinIndex(this.active, this.activeTo);
		}
		next() {
			let from = this.to, wasPoint = this.point;
			this.point = null;
			let trackOpen = this.openStart < 0 ? [] : null;
			for (;;) {
				let a = this.minActive;
				if (a > -1 && (this.activeTo[a] - this.cursor.from || this.active[a].endSide - this.cursor.startSide) < 0) {
					if (this.activeTo[a] > from) {
						this.to = this.activeTo[a];
						this.endSide = this.active[a].endSide;
						break;
					}
					this.removeActive(a);
					if (trackOpen) remove(trackOpen, a);
				} else if (!this.cursor.value) {
					this.to = this.endSide = 1e9;
					break;
				} else if (this.cursor.from > from) {
					this.to = this.cursor.from;
					this.endSide = this.cursor.startSide;
					break;
				} else {
					let nextVal = this.cursor.value;
					if (!nextVal.point) {
						this.addActive(trackOpen);
						this.cursor.next();
					} else if (wasPoint && this.cursor.to == this.to && this.cursor.from < this.cursor.to) this.cursor.next();
					else {
						this.point = nextVal;
						this.pointFrom = this.cursor.from;
						this.pointRank = this.cursor.rank;
						this.to = this.cursor.to;
						this.endSide = nextVal.endSide;
						this.cursor.next();
						this.forward(this.to, this.endSide);
						break;
					}
				}
			}
			if (trackOpen) {
				this.openStart = 0;
				for (let i = trackOpen.length - 1; i >= 0 && trackOpen[i] < from; i--) this.openStart++;
			}
		}
		activeForPoint(to) {
			if (!this.active.length) return this.active;
			let active = [];
			for (let i = this.active.length - 1; i >= 0; i--) {
				if (this.activeRank[i] < this.pointRank) break;
				if (this.activeTo[i] > to || this.activeTo[i] == to && this.active[i].endSide >= this.point.endSide) active.push(this.active[i]);
			}
			return active.reverse();
		}
		openEnd(to) {
			let open = 0;
			for (let i = this.activeTo.length - 1; i >= 0 && this.activeTo[i] > to; i--) open++;
			return open;
		}
	};
}));

// ../../../../../../..node_modules/@lezer/common/dist/index.js
function checkSide(side, pos, from, to) {
	switch (side) {
		case -2: return from < pos;
		case -1: return to >= pos && from < pos;
		case 0: return from < pos && to > pos;
		case 1: return from <= pos && to > pos;
		case 2: return to > pos;
		case 4: return true;
	}
}
function resolveNode(node, pos, side, overlays) {
	var _a;
	while (node.from == node.to || (side < 1 ? node.from >= pos : node.from > pos) || (side > -1 ? node.to <= pos : node.to < pos)) {
		let parent = !overlays && node instanceof TreeNode && node.index < 0 ? null : node.parent;
		if (!parent) return node;
		node = parent;
	}
	let mode = overlays ? 0 : IterMode.IgnoreOverlays;
	if (overlays) {
		for (let scan = node, parent = scan.parent; parent; scan = parent, parent = scan.parent) if (scan instanceof TreeNode && scan.index < 0 && ((_a = parent.enter(pos, side, mode)) === null || _a === void 0 ? void 0 : _a.from) != scan.from) node = parent;
	}
	for (;;) {
		let inner = node.enter(pos, side, mode);
		if (!inner) return node;
		node = inner;
	}
}
function getChildren(node, type, before, after) {
	let cur = node.cursor(), result = [];
	if (!cur.firstChild()) return result;
	if (before != null) for (let found = false; !found;) {
		found = cur.type.is(before);
		if (!cur.nextSibling()) return result;
	}
	for (;;) {
		if (after != null && cur.type.is(after)) return result;
		if (cur.type.is(type)) result.push(cur.node);
		if (!cur.nextSibling()) return after == null ? result : [];
	}
}
function matchNodeContext(node, context, i = context.length - 1) {
	for (let p = node; i >= 0; p = p.parent) {
		if (!p) return false;
		if (!p.type.isAnonymous) {
			if (context[i] && context[i] != p.name) return false;
			i--;
		}
	}
	return true;
}
function iterStack(heads) {
	if (!heads.length) return null;
	let pick = 0, picked = heads[0];
	for (let i = 1; i < heads.length; i++) {
		let node = heads[i];
		if (node.from > picked.from || node.to < picked.to) {
			picked = node;
			pick = i;
		}
	}
	let next = picked instanceof TreeNode && picked.index < 0 ? null : picked.parent;
	let newHeads = heads.slice();
	if (next) newHeads[pick] = next;
	else newHeads.splice(pick, 1);
	return new StackIterator(newHeads, picked);
}
function stackIterator(tree, pos, side) {
	let inner = tree.resolveInner(pos, side), layers = null;
	for (let scan = inner instanceof TreeNode ? inner : inner.context.parent; scan; scan = scan.parent) if (scan.index < 0) {
		let parent = scan.parent;
		(layers || (layers = [inner])).push(parent.resolve(pos, side));
		scan = parent;
	} else {
		let mount = MountedTree.get(scan.tree);
		if (mount && mount.overlay && mount.overlay[0].from <= pos && mount.overlay[mount.overlay.length - 1].to >= pos) {
			let root = new TreeNode(mount.tree, mount.overlay[0].from + scan.from, -1, scan);
			(layers || (layers = [inner])).push(resolveNode(root, pos, side, false));
		}
	}
	return layers ? iterStack(layers) : inner;
}
function hasChild(tree) {
	return tree.children.some((ch) => ch instanceof TreeBuffer || !ch.type.isAnonymous || hasChild(ch));
}
function buildTree(data) {
	var _a;
	let { buffer, nodeSet, maxBufferLength = DefaultBufferLength, reused = [], minRepeatType = nodeSet.types.length } = data;
	let cursor = Array.isArray(buffer) ? new FlatBufferCursor(buffer, buffer.length) : buffer;
	let types = nodeSet.types;
	let contextHash = 0, lookAhead = 0;
	function takeNode(parentStart, minPos, children, positions, inRepeat, depth) {
		let { id, start, end, size } = cursor;
		if (size < 0) {
			cursor.next();
			if (size == -1) {
				let node = reused[id];
				children.push(node);
				positions.push(start - parentStart);
				return;
			} else if (size == -3) {
				contextHash = id;
				return;
			} else if (size == -4) {
				lookAhead = id;
				return;
			} else throw new RangeError(`Unrecognized record size: ${size}`);
		}
		let type = types[id], node, buffer;
		let startPos = start - parentStart;
		if (end - start <= maxBufferLength && (buffer = findBufferSize(cursor.pos - minPos, inRepeat))) {
			let data = new Uint16Array(buffer.size - buffer.skip);
			let endPos = cursor.pos - buffer.size, index = data.length;
			while (cursor.pos > endPos) index = copyToBuffer(buffer.start, data, index);
			node = new TreeBuffer(data, end - buffer.start, nodeSet);
			startPos = buffer.start - parentStart;
		} else {
			let lookAheadAtStart = lookAhead, contextAtStart = contextHash;
			let endPos = cursor.pos - size;
			cursor.next();
			let localChildren = [], localPositions = [];
			let localInRepeat = id >= minRepeatType ? id : -1;
			let lastGroup = 0, lastEnd = end, groupLookAhead = lookAheadAtStart;
			while (cursor.pos > endPos) if (localInRepeat >= 0 && cursor.id == localInRepeat && cursor.size >= 0) {
				if (cursor.end <= lastEnd - maxBufferLength) {
					makeRepeatLeaf(localChildren, localPositions, start, lastGroup, cursor.end, lastEnd, localInRepeat, groupLookAhead, contextHash);
					lastGroup = localChildren.length;
					lastEnd = cursor.end;
					groupLookAhead = lookAhead;
				}
				cursor.next();
			} else if (depth > 2500) takeFlatNode(start, endPos, localChildren, localPositions);
			else {
				if (localInRepeat >= 0 && cursor.size == -1 && reused[cursor.id].type == nodeSet.types[localInRepeat]) {
					if (lastGroup < localChildren.length) makeRepeatLeaf(localChildren, localPositions, start, lastGroup, cursor.end, lastEnd, localInRepeat, groupLookAhead, contextHash);
					lastGroup = localChildren.length + 1;
					lastEnd = cursor.start;
					groupLookAhead = lookAhead;
				}
				takeNode(start, endPos, localChildren, localPositions, localInRepeat, depth + 1);
			}
			if (localInRepeat >= 0 && lastGroup > 0 && lastGroup < localChildren.length) makeRepeatLeaf(localChildren, localPositions, start, lastGroup, start, lastEnd, localInRepeat, groupLookAhead, contextHash);
			localChildren.reverse();
			localPositions.reverse();
			if (localInRepeat > -1 && lastGroup > 0) {
				let make = makeBalanced(type);
				node = balanceRange(type, localChildren, localPositions, 0, localChildren.length, 0, end - start, make, make);
			} else node = makeTree(type, localChildren, localPositions, end - start, lookAheadAtStart - end, contextAtStart);
		}
		children.push(node);
		positions.push(startPos);
	}
	function takeFlatNode(parentStart, minPos, children, positions) {
		let nodes = [];
		let nodeCount = 0, stopAt = -1;
		while (cursor.pos > minPos) {
			let { id, start, end, size } = cursor;
			if (size > 4) cursor.next();
			else if (stopAt > -1 && start < stopAt) break;
			else {
				if (stopAt < 0) stopAt = end - maxBufferLength;
				nodes.push(id, start, end);
				nodeCount++;
				cursor.next();
			}
		}
		if (nodeCount) {
			let buffer = new Uint16Array(nodeCount * 4);
			let start = nodes[nodes.length - 2];
			for (let i = nodes.length - 3, j = 0; i >= 0; i -= 3) {
				buffer[j++] = nodes[i];
				buffer[j++] = nodes[i + 1] - start;
				buffer[j++] = nodes[i + 2] - start;
				buffer[j++] = j;
			}
			children.push(new TreeBuffer(buffer, nodes[2] - start, nodeSet));
			positions.push(start - parentStart);
		}
	}
	function makeBalanced(type) {
		return (children, positions, length) => {
			var _a;
			let lookAhead = 0, lastI = children.length - 1, last, lookAheadProp;
			if (lastI >= 0 && (last = children[lastI]) instanceof Tree) {
				if (!lastI && last.type == type && last.length == length) return last;
				if (lookAheadProp = last.prop(NodeProp.lookAhead)) lookAhead = positions[lastI] + last.length + lookAheadProp - length;
			}
			let contextHash = 0;
			for (let i = 0; i < children.length; i++) if (children[i] instanceof Tree) {
				contextHash = (_a = children[i].prop(NodeProp.contextHash)) !== null && _a !== void 0 ? _a : 0;
				break;
			}
			return makeTree(type, children, positions, length, lookAhead, contextHash);
		};
	}
	function makeRepeatLeaf(children, positions, base, i, from, to, type, lookAhead, contextHash) {
		let localChildren = [], localPositions = [];
		while (children.length > i) {
			localChildren.push(children.pop());
			localPositions.push(positions.pop() + base - from);
		}
		children.push(makeTree(nodeSet.types[type], localChildren, localPositions, to - from, lookAhead - to, contextHash));
		positions.push(from - base);
	}
	function makeTree(type, children, positions, length, lookAhead, contextHash, props) {
		if (contextHash) {
			let pair = [NodeProp.contextHash, contextHash];
			props = props ? [pair].concat(props) : [pair];
		}
		if (lookAhead > 25) {
			let pair = [NodeProp.lookAhead, lookAhead];
			props = props ? [pair].concat(props) : [pair];
		}
		return new Tree(type, children, positions, length, props);
	}
	function findBufferSize(maxSize, inRepeat) {
		let fork = cursor.fork();
		let size = 0, start = 0, skip = 0, minStart = fork.end - maxBufferLength;
		let result = {
			size: 0,
			start: 0,
			skip: 0
		};
		scan: for (let minPos = fork.pos - maxSize; fork.pos > minPos;) {
			let nodeSize = fork.size;
			if (fork.id == inRepeat && nodeSize >= 0) {
				result.size = size;
				result.start = start;
				result.skip = skip;
				skip += 4;
				size += 4;
				fork.next();
				continue;
			}
			let startPos = fork.pos - nodeSize;
			if (nodeSize < 0 || startPos < minPos || fork.start < minStart) break;
			let localSkipped = fork.id >= minRepeatType ? 4 : 0;
			let nodeStart = fork.start;
			fork.next();
			while (fork.pos > startPos) {
				if (fork.size < 0) {
					if (fork.size == -3 || fork.size == -4) localSkipped += 4;
					else break scan;
				} else if (fork.id >= minRepeatType) localSkipped += 4;
				fork.next();
			}
			start = nodeStart;
			size += nodeSize;
			skip += localSkipped;
		}
		if (inRepeat < 0 || size == maxSize) {
			result.size = size;
			result.start = start;
			result.skip = skip;
		}
		return result.size > 4 ? result : void 0;
	}
	function copyToBuffer(bufferStart, buffer, index) {
		let { id, start, end, size } = cursor;
		cursor.next();
		if (size >= 0 && id < minRepeatType) {
			let startIndex = index;
			if (size > 4) {
				let endPos = cursor.pos - (size - 4);
				while (cursor.pos > endPos) index = copyToBuffer(bufferStart, buffer, index);
			}
			buffer[--index] = startIndex;
			buffer[--index] = end - bufferStart;
			buffer[--index] = start - bufferStart;
			buffer[--index] = id;
		} else if (size == -3) contextHash = id;
		else if (size == -4) lookAhead = id;
		return index;
	}
	let children = [], positions = [];
	while (cursor.pos > 0) takeNode(data.start || 0, data.bufferStart || 0, children, positions, -1, 0);
	let length = (_a = data.length) !== null && _a !== void 0 ? _a : children.length ? positions[0] + children[0].length : 0;
	return new Tree(types[data.topID], children.reverse(), positions.reverse(), length);
}
function nodeSize(balanceType, node) {
	if (!balanceType.isAnonymous || node instanceof TreeBuffer || node.type != balanceType) return 1;
	let size = nodeSizeCache.get(node);
	if (size == null) {
		size = 1;
		for (let child of node.children) {
			if (child.type != balanceType || !(child instanceof Tree)) {
				size = 1;
				break;
			}
			size += nodeSize(balanceType, child);
		}
		nodeSizeCache.set(node, size);
	}
	return size;
}
function balanceRange(balanceType, children, positions, from, to, start, length, mkTop, mkTree) {
	let total = 0;
	for (let i = from; i < to; i++) total += nodeSize(balanceType, children[i]);
	let maxChild = Math.ceil(total * 1.5 / 8);
	let localChildren = [], localPositions = [];
	function divide(children, positions, from, to, offset) {
		for (let i = from; i < to;) {
			let groupFrom = i, groupStart = positions[i], groupSize = nodeSize(balanceType, children[i]);
			i++;
			for (; i < to; i++) {
				let nextSize = nodeSize(balanceType, children[i]);
				if (groupSize + nextSize >= maxChild) break;
				groupSize += nextSize;
			}
			if (i == groupFrom + 1) {
				if (groupSize > maxChild) {
					let only = children[groupFrom];
					divide(only.children, only.positions, 0, only.children.length, positions[groupFrom] + offset);
					continue;
				}
				localChildren.push(children[groupFrom]);
			} else {
				let length = positions[i - 1] + children[i - 1].length - groupStart;
				localChildren.push(balanceRange(balanceType, children, positions, groupFrom, i, groupStart, length, null, mkTree));
			}
			localPositions.push(groupStart + offset - start);
		}
	}
	divide(children, positions, from, to, 0);
	return (mkTop || mkTree)(localChildren, localPositions, length);
}
/**
Create a parse wrapper that, after the inner parse completes,
scans its tree for mixed language regions with the `nest`
function, runs the resulting [inner parses](#common.NestedParse),
and then [mounts](#common.NodeProp^mounted) their results onto the
tree.
*/
function parseMixed(nest) {
	return (parse, input, fragments, ranges) => new MixedParse(parse, nest, input, fragments, ranges);
}
function checkRanges(ranges) {
	if (!ranges.length || ranges.some((r) => r.from >= r.to)) throw new RangeError("Invalid inner parse ranges given: " + JSON.stringify(ranges));
}
function checkCover(covered, from, to) {
	for (let range of covered) {
		if (range.from >= to) break;
		if (range.to > from) return range.from <= from && range.to >= to ? 2 : 1;
	}
	return 0;
}
function sliceBuf(buf, startI, endI, nodes, positions, off) {
	if (startI < endI) {
		let from = buf.buffer[startI + 1];
		nodes.push(buf.slice(startI, endI, from));
		positions.push(from - off);
	}
}
function materialize(cursor) {
	let { node } = cursor, stack = [];
	let buffer = node.context.buffer;
	do {
		stack.push(cursor.index);
		cursor.parent();
	} while (!cursor.tree);
	let base = cursor.tree, i = base.children.indexOf(buffer);
	let buf = base.children[i], b = buf.buffer, newStack = [i];
	function split(startI, endI, type, innerOffset, length, stackPos) {
		let targetI = stack[stackPos];
		let children = [], positions = [];
		sliceBuf(buf, startI, targetI, children, positions, innerOffset);
		let from = b[targetI + 1], to = b[targetI + 2];
		newStack.push(children.length);
		let child = stackPos ? split(targetI + 4, b[targetI + 3], buf.set.types[b[targetI]], from, to - from, stackPos - 1) : node.toTree();
		children.push(child);
		positions.push(from - innerOffset);
		sliceBuf(buf, b[targetI + 3], endI, children, positions, innerOffset);
		return new Tree(type, children, positions, length);
	}
	base.children[i] = split(0, b.length, NodeType.none, 0, buf.length, stack.length - 1);
	for (let index of newStack) {
		let tree = cursor.tree.children[index], pos = cursor.tree.positions[index];
		cursor.yield(new TreeNode(tree, pos + cursor.from, index, cursor._tree));
	}
}
function fragEnd(frag) {
	let stopped = frag.tree.prop(stoppedInner);
	return stopped == null ? frag.to : Math.min(frag.to, stopped - frag.offset);
}
function punchRanges(outer, ranges) {
	let copy = null, current = ranges;
	for (let i = 1, j = 0; i < outer.length; i++) {
		let gapFrom = outer[i - 1].to, gapTo = outer[i].from;
		for (; j < current.length; j++) {
			let r = current[j];
			if (r.from >= gapTo) break;
			if (r.to <= gapFrom) continue;
			if (!copy) current = copy = ranges.slice();
			if (r.from < gapFrom) {
				copy[j] = new Range(r.from, gapFrom);
				if (r.to > gapTo) copy.splice(j + 1, 0, new Range(gapTo, r.to));
			} else if (r.to > gapTo) copy[j--] = new Range(gapTo, r.to);
			else copy.splice(j--, 1);
		}
	}
	return current;
}
function findCoverChanges(a, b, from, to) {
	let iA = 0, iB = 0, inA = false, inB = false, pos = -1e9;
	let result = [];
	for (;;) {
		let nextA = iA == a.length ? 1e9 : inA ? a[iA].to : a[iA].from;
		let nextB = iB == b.length ? 1e9 : inB ? b[iB].to : b[iB].from;
		if (inA != inB) {
			let start = Math.max(pos, from), end = Math.min(nextA, nextB, to);
			if (start < end) result.push(new Range(start, end));
		}
		pos = Math.min(nextA, nextB);
		if (pos == 1e9) break;
		if (nextA == pos) {
			if (!inA) inA = true;
			else {
				inA = false;
				iA++;
			}
		}
		if (nextB == pos) {
			if (!inB) inB = true;
			else {
				inB = false;
				iB++;
			}
		}
	}
	return result;
}
function enterFragments(mounts, ranges) {
	let result = [];
	for (let { pos, mount, frag } of mounts) {
		let startPos = pos + (mount.overlay ? mount.overlay[0].from : 0), endPos = startPos + mount.tree.length;
		let from = Math.max(frag.from, startPos), to = Math.min(frag.to, endPos);
		if (mount.overlay) {
			let changes = findCoverChanges(ranges, mount.overlay.map((r) => new Range(r.from + pos, r.to + pos)), from, to);
			for (let i = 0, pos = from;; i++) {
				let last = i == changes.length, end = last ? to : changes[i].from;
				if (end > pos) result.push(new TreeFragment(pos, end, mount.tree, -startPos, frag.from >= pos || frag.openStart, frag.to <= end || frag.openEnd));
				if (last) break;
				pos = changes[i].to;
			}
		} else result.push(new TreeFragment(from, to, mount.tree, -startPos, frag.from >= startPos || frag.openStart, frag.to <= endPos || frag.openEnd));
	}
	return result;
}
var DefaultBufferLength, nextPropID, Range, NodeProp, MountedTree, noProps, NodeType, NodeSet, CachedNode, CachedInnerNode, IterMode, Tree, FlatBufferCursor, TreeBuffer, BaseNode, TreeNode, BufferContext, BufferNode, StackIterator, TreeCursor, nodeSizeCache, TreeFragment, Parser, StringInput, InnerParse, ActiveOverlay, stoppedInner, InnerScan, MixedParse, StructureCursor, FragmentCursor$2;
var init_dist$8 = __esmMin((() => {
	DefaultBufferLength = 1024;
	nextPropID = 0;
	Range = class {
		constructor(from, to) {
			this.from = from;
			this.to = to;
		}
	};
	NodeProp = class {
		/**
		Create a new node prop type.
		*/
		constructor(config = {}) {
			this.id = nextPropID++;
			this.perNode = !!config.perNode;
			this.deserialize = config.deserialize || (() => {
				throw new Error("This node type doesn't define a deserialize function");
			});
			this.combine = config.combine || null;
		}
		/**
		This is meant to be used with
		[`NodeSet.extend`](#common.NodeSet.extend) or
		[`LRParser.configure`](#lr.ParserConfig.props) to compute
		prop values for each node type in the set. Takes a [match
		object](#common.NodeType^match) or function that returns undefined
		if the node type doesn't get this prop, and the prop's value if
		it does.
		*/
		add(match) {
			if (this.perNode) throw new RangeError("Can't add per-node props to node types");
			if (typeof match != "function") match = NodeType.match(match);
			return (type) => {
				let result = match(type);
				return result === void 0 ? null : [this, result];
			};
		}
	};
	/**
	Prop that is used to describe matching delimiters. For opening
	delimiters, this holds an array of node names (written as a
	space-separated string when declaring this prop in a grammar)
	for the node types of closing delimiters that match it.
	*/
	NodeProp.closedBy = new NodeProp({ deserialize: (str) => str.split(" ") });
	/**
	The inverse of [`closedBy`](#common.NodeProp^closedBy). This is
	attached to closing delimiters, holding an array of node names
	of types of matching opening delimiters.
	*/
	NodeProp.openedBy = new NodeProp({ deserialize: (str) => str.split(" ") });
	/**
	Used to assign node types to groups (for example, all node
	types that represent an expression could be tagged with an
	`"Expression"` group).
	*/
	NodeProp.group = new NodeProp({ deserialize: (str) => str.split(" ") });
	/**
	Attached to nodes to indicate these should be
	[displayed](https://codemirror.net/docs/ref/#language.syntaxTree)
	in a bidirectional text isolate, so that direction-neutral
	characters on their sides don't incorrectly get associated with
	surrounding text. You'll generally want to set this for nodes
	that contain arbitrary text, like strings and comments, and for
	nodes that appear _inside_ arbitrary text, like HTML tags. When
	not given a value, in a grammar declaration, defaults to
	`"auto"`.
	*/
	NodeProp.isolate = new NodeProp({ deserialize: (value) => {
		if (value && value != "rtl" && value != "ltr" && value != "auto") throw new RangeError("Invalid value for isolate: " + value);
		return value || "auto";
	} });
	/**
	The hash of the [context](#lr.ContextTracker.constructor)
	that the node was parsed in, if any. Used to limit reuse of
	contextual nodes.
	*/
	NodeProp.contextHash = new NodeProp({ perNode: true });
	/**
	The distance beyond the end of the node that the tokenizer
	looked ahead for any of the tokens inside the node. (The LR
	parser only stores this when it is larger than 25, for
	efficiency reasons.)
	*/
	NodeProp.lookAhead = new NodeProp({ perNode: true });
	/**
	This per-node prop is used to replace a given node, or part of a
	node, with another tree. This is useful to include trees from
	different languages in mixed-language parsers.
	*/
	NodeProp.mounted = new NodeProp({ perNode: true });
	MountedTree = class {
		constructor(tree, overlay, parser, bracketed = false) {
			this.tree = tree;
			this.overlay = overlay;
			this.parser = parser;
			this.bracketed = bracketed;
		}
		/**
		@internal
		*/
		static get(tree) {
			return tree && tree.props && tree.props[NodeProp.mounted.id];
		}
	};
	noProps = Object.create(null);
	NodeType = class NodeType {
		/**
		@internal
		*/
		constructor(name, props, id, flags = 0) {
			this.name = name;
			this.props = props;
			this.id = id;
			this.flags = flags;
		}
		/**
		Define a node type.
		*/
		static define(spec) {
			let props = spec.props && spec.props.length ? Object.create(null) : noProps;
			let flags = (spec.top ? 1 : 0) | (spec.skipped ? 2 : 0) | (spec.error ? 4 : 0) | (spec.name == null ? 8 : 0);
			let type = new NodeType(spec.name || "", props, spec.id, flags);
			if (spec.props) for (let src of spec.props) {
				if (!Array.isArray(src)) src = src(type);
				if (src) {
					if (src[0].perNode) throw new RangeError("Can't store a per-node prop on a node type");
					props[src[0].id] = src[1];
				}
			}
			return type;
		}
		/**
		Retrieves a node prop for this type. Will return `undefined` if
		the prop isn't present on this node.
		*/
		prop(prop) {
			return this.props[prop.id];
		}
		/**
		True when this is the top node of a grammar.
		*/
		get isTop() {
			return (this.flags & 1) > 0;
		}
		/**
		True when this node is produced by a skip rule.
		*/
		get isSkipped() {
			return (this.flags & 2) > 0;
		}
		/**
		Indicates whether this is an error node.
		*/
		get isError() {
			return (this.flags & 4) > 0;
		}
		/**
		When true, this node type doesn't correspond to a user-declared
		named node, for example because it is used to cache repetition.
		*/
		get isAnonymous() {
			return (this.flags & 8) > 0;
		}
		/**
		Returns true when this node's name or one of its
		[groups](#common.NodeProp^group) matches the given string.
		*/
		is(name) {
			if (typeof name == "string") {
				if (this.name == name) return true;
				let group = this.prop(NodeProp.group);
				return group ? group.indexOf(name) > -1 : false;
			}
			return this.id == name;
		}
		/**
		Create a function from node types to arbitrary values by
		specifying an object whose property names are node or
		[group](#common.NodeProp^group) names. Often useful with
		[`NodeProp.add`](#common.NodeProp.add). You can put multiple
		names, separated by spaces, in a single property name to map
		multiple node names to a single value.
		*/
		static match(map) {
			let direct = Object.create(null);
			for (let prop in map) for (let name of prop.split(" ")) direct[name] = map[prop];
			return (node) => {
				for (let groups = node.prop(NodeProp.group), i = -1; i < (groups ? groups.length : 0); i++) {
					let found = direct[i < 0 ? node.name : groups[i]];
					if (found) return found;
				}
			};
		}
	};
	/**
	An empty dummy node type to use when no actual type is available.
	*/
	NodeType.none = new NodeType("", Object.create(null), 0, 8);
	NodeSet = class NodeSet {
		/**
		Create a set with the given types. The `id` property of each
		type should correspond to its position within the array.
		*/
		constructor(types) {
			this.types = types;
			for (let i = 0; i < types.length; i++) if (types[i].id != i) throw new RangeError("Node type ids should correspond to array positions when creating a node set");
		}
		/**
		Create a copy of this set with some node properties added. The
		arguments to this method can be created with
		[`NodeProp.add`](#common.NodeProp.add).
		*/
		extend(...props) {
			let newTypes = [];
			for (let type of this.types) {
				let newProps = null;
				for (let source of props) {
					let add = source(type);
					if (add) {
						if (!newProps) newProps = Object.assign({}, type.props);
						let value = add[1], prop = add[0];
						if (prop.combine && prop.id in newProps) value = prop.combine(newProps[prop.id], value);
						newProps[prop.id] = value;
					}
				}
				newTypes.push(newProps ? new NodeType(type.name, newProps, type.id, type.flags) : type);
			}
			return new NodeSet(newTypes);
		}
	};
	CachedNode = /* @__PURE__ */ new WeakMap();
	CachedInnerNode = /* @__PURE__ */ new WeakMap();
	;
	(function(IterMode) {
		/**
		When enabled, iteration will only visit [`Tree`](#common.Tree)
		objects, not nodes packed into
		[`TreeBuffer`](#common.TreeBuffer)s.
		*/
		IterMode[IterMode["ExcludeBuffers"] = 1] = "ExcludeBuffers";
		/**
		Enable this to make iteration include anonymous nodes (such as
		the nodes that wrap repeated grammar constructs into a balanced
		tree).
		*/
		IterMode[IterMode["IncludeAnonymous"] = 2] = "IncludeAnonymous";
		/**
		By default, regular [mounted](#common.NodeProp^mounted) nodes
		replace their base node in iteration. Enable this to ignore them
		instead.
		*/
		IterMode[IterMode["IgnoreMounts"] = 4] = "IgnoreMounts";
		/**
		This option only applies in
		[`enter`](#common.SyntaxNode.enter)-style methods. It tells the
		library to not enter mounted overlays if one covers the given
		position.
		*/
		IterMode[IterMode["IgnoreOverlays"] = 8] = "IgnoreOverlays";
		/**
		When set, positions on the boundary of a mounted overlay tree
		that has its [`bracketed`](#common.NestedParse.bracketed) flag
		set will enter that tree regardless of side. Only supported in
		[`enter`](#common.SyntaxNode.enter), not in cursors.
		*/
		IterMode[IterMode["EnterBracketed"] = 16] = "EnterBracketed";
	})(IterMode || (IterMode = {}));
	Tree = class Tree {
		/**
		Construct a new tree. See also [`Tree.build`](#common.Tree^build).
		*/
		constructor(type, children, positions, length, props) {
			this.type = type;
			this.children = children;
			this.positions = positions;
			this.length = length;
			/**
			@internal
			*/
			this.props = null;
			if (props && props.length) {
				this.props = Object.create(null);
				for (let [prop, value] of props) this.props[typeof prop == "number" ? prop : prop.id] = value;
			}
		}
		/**
		@internal
		*/
		toString() {
			let mounted = MountedTree.get(this);
			if (mounted && !mounted.overlay) return mounted.tree.toString();
			let children = "";
			for (let ch of this.children) {
				let str = ch.toString();
				if (str) {
					if (children) children += ",";
					children += str;
				}
			}
			return !this.type.name ? children : (/\W/.test(this.type.name) && !this.type.isError ? JSON.stringify(this.type.name) : this.type.name) + (children.length ? "(" + children + ")" : "");
		}
		/**
		Get a [tree cursor](#common.TreeCursor) positioned at the top of
		the tree. Mode can be used to [control](#common.IterMode) which
		nodes the cursor visits.
		*/
		cursor(mode = 0) {
			return new TreeCursor(this.topNode, mode);
		}
		/**
		Get a [tree cursor](#common.TreeCursor) pointing into this tree
		at the given position and side (see
		[`moveTo`](#common.TreeCursor.moveTo).
		*/
		cursorAt(pos, side = 0, mode = 0) {
			let scope = CachedNode.get(this) || this.topNode;
			let cursor = new TreeCursor(scope);
			cursor.moveTo(pos, side);
			CachedNode.set(this, cursor._tree);
			return cursor;
		}
		/**
		Get a [syntax node](#common.SyntaxNode) object for the top of the
		tree.
		*/
		get topNode() {
			return new TreeNode(this, 0, 0, null);
		}
		/**
		Get the [syntax node](#common.SyntaxNode) at the given position.
		If `side` is -1, this will move into nodes that end at the
		position. If 1, it'll move into nodes that start at the
		position. With 0, it'll only enter nodes that cover the position
		from both sides.
		
		Note that this will not enter
		[overlays](#common.MountedTree.overlay), and you often want
		[`resolveInner`](#common.Tree.resolveInner) instead.
		*/
		resolve(pos, side = 0) {
			let node = resolveNode(CachedNode.get(this) || this.topNode, pos, side, false);
			CachedNode.set(this, node);
			return node;
		}
		/**
		Like [`resolve`](#common.Tree.resolve), but will enter
		[overlaid](#common.MountedTree.overlay) nodes, producing a syntax node
		pointing into the innermost overlaid tree at the given position
		(with parent links going through all parent structure, including
		the host trees).
		*/
		resolveInner(pos, side = 0) {
			let node = resolveNode(CachedInnerNode.get(this) || this.topNode, pos, side, true);
			CachedInnerNode.set(this, node);
			return node;
		}
		/**
		In some situations, it can be useful to iterate through all
		nodes around a position, including those in overlays that don't
		directly cover the position. This method gives you an iterator
		that will produce all nodes, from small to big, around the given
		position.
		*/
		resolveStack(pos, side = 0) {
			return stackIterator(this, pos, side);
		}
		/**
		Iterate over the tree and its children, calling `enter` for any
		node that touches the `from`/`to` region (if given) before
		running over such a node's children, and `leave` (if given) when
		leaving the node. When `enter` returns `false`, that node will
		not have its children iterated over (or `leave` called).
		*/
		iterate(spec) {
			let { enter, leave, from = 0, to = this.length } = spec;
			let mode = spec.mode || 0, anon = (mode & IterMode.IncludeAnonymous) > 0;
			for (let c = this.cursor(mode | IterMode.IncludeAnonymous);;) {
				let entered = false;
				if (c.from <= to && c.to >= from && (!anon && c.type.isAnonymous || enter(c) !== false)) {
					if (c.firstChild()) continue;
					entered = true;
				}
				for (;;) {
					if (entered && leave && (anon || !c.type.isAnonymous)) leave(c);
					if (c.nextSibling()) break;
					if (!c.parent()) return;
					entered = true;
				}
			}
		}
		/**
		Get the value of the given [node prop](#common.NodeProp) for this
		node. Works with both per-node and per-type props.
		*/
		prop(prop) {
			return !prop.perNode ? this.type.prop(prop) : this.props ? this.props[prop.id] : void 0;
		}
		/**
		Returns the node's [per-node props](#common.NodeProp.perNode) in a
		format that can be passed to the [`Tree`](#common.Tree)
		constructor.
		*/
		get propValues() {
			let result = [];
			if (this.props) for (let id in this.props) result.push([+id, this.props[id]]);
			return result;
		}
		/**
		Balance the direct children of this tree, producing a copy of
		which may have children grouped into subtrees with type
		[`NodeType.none`](#common.NodeType^none).
		*/
		balance(config = {}) {
			return this.children.length <= 8 ? this : balanceRange(NodeType.none, this.children, this.positions, 0, this.children.length, 0, this.length, (children, positions, length) => new Tree(this.type, children, positions, length, this.propValues), config.makeTree || ((children, positions, length) => new Tree(NodeType.none, children, positions, length)));
		}
		/**
		Build a tree from a postfix-ordered buffer of node information,
		or a cursor over such a buffer.
		*/
		static build(data) {
			return buildTree(data);
		}
	};
	/**
	The empty tree
	*/
	Tree.empty = new Tree(NodeType.none, [], [], 0);
	FlatBufferCursor = class FlatBufferCursor {
		constructor(buffer, index) {
			this.buffer = buffer;
			this.index = index;
		}
		get id() {
			return this.buffer[this.index - 4];
		}
		get start() {
			return this.buffer[this.index - 3];
		}
		get end() {
			return this.buffer[this.index - 2];
		}
		get size() {
			return this.buffer[this.index - 1];
		}
		get pos() {
			return this.index;
		}
		next() {
			this.index -= 4;
		}
		fork() {
			return new FlatBufferCursor(this.buffer, this.index);
		}
	};
	TreeBuffer = class TreeBuffer {
		/**
		Create a tree buffer.
		*/
		constructor(buffer, length, set) {
			this.buffer = buffer;
			this.length = length;
			this.set = set;
		}
		/**
		@internal
		*/
		get type() {
			return NodeType.none;
		}
		/**
		@internal
		*/
		toString() {
			let result = [];
			for (let index = 0; index < this.buffer.length;) {
				result.push(this.childString(index));
				index = this.buffer[index + 3];
			}
			return result.join(",");
		}
		/**
		@internal
		*/
		childString(index) {
			let id = this.buffer[index], endIndex = this.buffer[index + 3];
			let type = this.set.types[id], result = type.name;
			if (/\W/.test(result) && !type.isError) result = JSON.stringify(result);
			index += 4;
			if (endIndex == index) return result;
			let children = [];
			while (index < endIndex) {
				children.push(this.childString(index));
				index = this.buffer[index + 3];
			}
			return result + "(" + children.join(",") + ")";
		}
		/**
		@internal
		*/
		findChild(startIndex, endIndex, dir, pos, side) {
			let { buffer } = this, pick = -1;
			for (let i = startIndex; i != endIndex; i = buffer[i + 3]) if (checkSide(side, pos, buffer[i + 1], buffer[i + 2])) {
				pick = i;
				if (dir > 0) break;
			}
			return pick;
		}
		/**
		@internal
		*/
		slice(startI, endI, from) {
			let b = this.buffer;
			let copy = new Uint16Array(endI - startI), len = 0;
			for (let i = startI, j = 0; i < endI;) {
				copy[j++] = b[i++];
				copy[j++] = b[i++] - from;
				let to = copy[j++] = b[i++] - from;
				copy[j++] = b[i++] - startI;
				len = Math.max(len, to);
			}
			return new TreeBuffer(copy, len, this.set);
		}
	};
	BaseNode = class {
		cursor(mode = 0) {
			return new TreeCursor(this, mode);
		}
		getChild(type, before = null, after = null) {
			let r = getChildren(this, type, before, after);
			return r.length ? r[0] : null;
		}
		getChildren(type, before = null, after = null) {
			return getChildren(this, type, before, after);
		}
		resolve(pos, side = 0) {
			return resolveNode(this, pos, side, false);
		}
		resolveInner(pos, side = 0) {
			return resolveNode(this, pos, side, true);
		}
		matchContext(context) {
			return matchNodeContext(this.parent, context);
		}
		enterUnfinishedNodesBefore(pos) {
			let scan = this.childBefore(pos), node = this;
			while (scan) {
				let last = scan.lastChild;
				if (!last || last.to != scan.to) break;
				if (last.type.isError && last.from == last.to) {
					node = scan;
					scan = last.prevSibling;
				} else scan = last;
			}
			return node;
		}
		get node() {
			return this;
		}
		get next() {
			return this.parent;
		}
	};
	TreeNode = class TreeNode extends BaseNode {
		constructor(_tree, from, index, _parent) {
			super();
			this._tree = _tree;
			this.from = from;
			this.index = index;
			this._parent = _parent;
		}
		get type() {
			return this._tree.type;
		}
		get name() {
			return this._tree.type.name;
		}
		get to() {
			return this.from + this._tree.length;
		}
		nextChild(i, dir, pos, side, mode = 0) {
			for (let parent = this;;) {
				for (let { children, positions } = parent._tree, e = dir > 0 ? children.length : -1; i != e; i += dir) {
					let next = children[i], start = positions[i] + parent.from, mounted;
					if (!(mode & IterMode.EnterBracketed && next instanceof Tree && (mounted = MountedTree.get(next)) && !mounted.overlay && mounted.bracketed && pos >= start && pos <= start + next.length) && !checkSide(side, pos, start, start + next.length)) continue;
					if (next instanceof TreeBuffer) {
						if (mode & IterMode.ExcludeBuffers) continue;
						let index = next.findChild(0, next.buffer.length, dir, pos - start, side);
						if (index > -1) return new BufferNode(new BufferContext(parent, next, i, start), null, index);
					} else if (mode & IterMode.IncludeAnonymous || !next.type.isAnonymous || hasChild(next)) {
						let mounted;
						if (!(mode & IterMode.IgnoreMounts) && (mounted = MountedTree.get(next)) && !mounted.overlay) return new TreeNode(mounted.tree, start, i, parent);
						let inner = new TreeNode(next, start, i, parent);
						return mode & IterMode.IncludeAnonymous || !inner.type.isAnonymous ? inner : inner.nextChild(dir < 0 ? next.children.length - 1 : 0, dir, pos, side, mode);
					}
				}
				if (mode & IterMode.IncludeAnonymous || !parent.type.isAnonymous) return null;
				if (parent.index >= 0) i = parent.index + dir;
				else i = dir < 0 ? -1 : parent._parent._tree.children.length;
				parent = parent._parent;
				if (!parent) return null;
			}
		}
		get firstChild() {
			return this.nextChild(0, 1, 0, 4);
		}
		get lastChild() {
			return this.nextChild(this._tree.children.length - 1, -1, 0, 4);
		}
		childAfter(pos) {
			return this.nextChild(0, 1, pos, 2);
		}
		childBefore(pos) {
			return this.nextChild(this._tree.children.length - 1, -1, pos, -2);
		}
		prop(prop) {
			return this._tree.prop(prop);
		}
		enter(pos, side, mode = 0) {
			let mounted;
			if (!(mode & IterMode.IgnoreOverlays) && (mounted = MountedTree.get(this._tree)) && mounted.overlay) {
				let rPos = pos - this.from, enterBracketed = mode & IterMode.EnterBracketed && mounted.bracketed;
				for (let { from, to } of mounted.overlay) if ((side > 0 || enterBracketed ? from <= rPos : from < rPos) && (side < 0 || enterBracketed ? to >= rPos : to > rPos)) return new TreeNode(mounted.tree, mounted.overlay[0].from + this.from, -1, this);
			}
			return this.nextChild(0, 1, pos, side, mode);
		}
		nextSignificantParent() {
			let val = this;
			while (val.type.isAnonymous && val._parent) val = val._parent;
			return val;
		}
		get parent() {
			return this._parent ? this._parent.nextSignificantParent() : null;
		}
		get nextSibling() {
			return this._parent && this.index >= 0 ? this._parent.nextChild(this.index + 1, 1, 0, 4) : null;
		}
		get prevSibling() {
			return this._parent && this.index >= 0 ? this._parent.nextChild(this.index - 1, -1, 0, 4) : null;
		}
		get tree() {
			return this._tree;
		}
		toTree() {
			return this._tree;
		}
		/**
		@internal
		*/
		toString() {
			return this._tree.toString();
		}
	};
	BufferContext = class {
		constructor(parent, buffer, index, start) {
			this.parent = parent;
			this.buffer = buffer;
			this.index = index;
			this.start = start;
		}
	};
	BufferNode = class BufferNode extends BaseNode {
		get name() {
			return this.type.name;
		}
		get from() {
			return this.context.start + this.context.buffer.buffer[this.index + 1];
		}
		get to() {
			return this.context.start + this.context.buffer.buffer[this.index + 2];
		}
		constructor(context, _parent, index) {
			super();
			this.context = context;
			this._parent = _parent;
			this.index = index;
			this.type = context.buffer.set.types[context.buffer.buffer[index]];
		}
		child(dir, pos, side) {
			let { buffer } = this.context;
			let index = buffer.findChild(this.index + 4, buffer.buffer[this.index + 3], dir, pos - this.context.start, side);
			return index < 0 ? null : new BufferNode(this.context, this, index);
		}
		get firstChild() {
			return this.child(1, 0, 4);
		}
		get lastChild() {
			return this.child(-1, 0, 4);
		}
		childAfter(pos) {
			return this.child(1, pos, 2);
		}
		childBefore(pos) {
			return this.child(-1, pos, -2);
		}
		prop(prop) {
			return this.type.prop(prop);
		}
		enter(pos, side, mode = 0) {
			if (mode & IterMode.ExcludeBuffers) return null;
			let { buffer } = this.context;
			let index = buffer.findChild(this.index + 4, buffer.buffer[this.index + 3], side > 0 ? 1 : -1, pos - this.context.start, side);
			return index < 0 ? null : new BufferNode(this.context, this, index);
		}
		get parent() {
			return this._parent || this.context.parent.nextSignificantParent();
		}
		externalSibling(dir) {
			return this._parent ? null : this.context.parent.nextChild(this.context.index + dir, dir, 0, 4);
		}
		get nextSibling() {
			let { buffer } = this.context;
			let after = buffer.buffer[this.index + 3];
			if (after < (this._parent ? buffer.buffer[this._parent.index + 3] : buffer.buffer.length)) return new BufferNode(this.context, this._parent, after);
			return this.externalSibling(1);
		}
		get prevSibling() {
			let { buffer } = this.context;
			let parentStart = this._parent ? this._parent.index + 4 : 0;
			if (this.index == parentStart) return this.externalSibling(-1);
			return new BufferNode(this.context, this._parent, buffer.findChild(parentStart, this.index, -1, 0, 4));
		}
		get tree() {
			return null;
		}
		toTree() {
			let children = [], positions = [];
			let { buffer } = this.context;
			let startI = this.index + 4, endI = buffer.buffer[this.index + 3];
			if (endI > startI) {
				let from = buffer.buffer[this.index + 1];
				children.push(buffer.slice(startI, endI, from));
				positions.push(0);
			}
			return new Tree(this.type, children, positions, this.to - this.from);
		}
		/**
		@internal
		*/
		toString() {
			return this.context.buffer.childString(this.index);
		}
	};
	StackIterator = class {
		constructor(heads, node) {
			this.heads = heads;
			this.node = node;
		}
		get next() {
			return iterStack(this.heads);
		}
	};
	TreeCursor = class {
		/**
		Shorthand for `.type.name`.
		*/
		get name() {
			return this.type.name;
		}
		/**
		@internal
		*/
		constructor(node, mode = 0) {
			/**
			@internal
			*/
			this.buffer = null;
			this.stack = [];
			/**
			@internal
			*/
			this.index = 0;
			this.bufferNode = null;
			this.mode = mode & ~IterMode.EnterBracketed;
			if (node instanceof TreeNode) this.yieldNode(node);
			else {
				this._tree = node.context.parent;
				this.buffer = node.context;
				for (let n = node._parent; n; n = n._parent) this.stack.unshift(n.index);
				this.bufferNode = node;
				this.yieldBuf(node.index);
			}
		}
		yieldNode(node) {
			if (!node) return false;
			this._tree = node;
			this.type = node.type;
			this.from = node.from;
			this.to = node.to;
			return true;
		}
		yieldBuf(index, type) {
			this.index = index;
			let { start, buffer } = this.buffer;
			this.type = type || buffer.set.types[buffer.buffer[index]];
			this.from = start + buffer.buffer[index + 1];
			this.to = start + buffer.buffer[index + 2];
			return true;
		}
		/**
		@internal
		*/
		yield(node) {
			if (!node) return false;
			if (node instanceof TreeNode) {
				this.buffer = null;
				return this.yieldNode(node);
			}
			this.buffer = node.context;
			return this.yieldBuf(node.index, node.type);
		}
		/**
		@internal
		*/
		toString() {
			return this.buffer ? this.buffer.buffer.childString(this.index) : this._tree.toString();
		}
		/**
		@internal
		*/
		enterChild(dir, pos, side) {
			if (!this.buffer) return this.yield(this._tree.nextChild(dir < 0 ? this._tree._tree.children.length - 1 : 0, dir, pos, side, this.mode));
			let { buffer } = this.buffer;
			let index = buffer.findChild(this.index + 4, buffer.buffer[this.index + 3], dir, pos - this.buffer.start, side);
			if (index < 0) return false;
			this.stack.push(this.index);
			return this.yieldBuf(index);
		}
		/**
		Move the cursor to this node's first child. When this returns
		false, the node has no child, and the cursor has not been moved.
		*/
		firstChild() {
			return this.enterChild(1, 0, 4);
		}
		/**
		Move the cursor to this node's last child.
		*/
		lastChild() {
			return this.enterChild(-1, 0, 4);
		}
		/**
		Move the cursor to the first child that ends after `pos`.
		*/
		childAfter(pos) {
			return this.enterChild(1, pos, 2);
		}
		/**
		Move to the last child that starts before `pos`.
		*/
		childBefore(pos) {
			return this.enterChild(-1, pos, -2);
		}
		/**
		Move the cursor to the child around `pos`. If side is -1 the
		child may end at that position, when 1 it may start there. This
		will also enter [overlaid](#common.MountedTree.overlay)
		[mounted](#common.NodeProp^mounted) trees unless `overlays` is
		set to false.
		*/
		enter(pos, side, mode = this.mode) {
			if (!this.buffer) return this.yield(this._tree.enter(pos, side, mode));
			return mode & IterMode.ExcludeBuffers ? false : this.enterChild(1, pos, side);
		}
		/**
		Move to the node's parent node, if this isn't the top node.
		*/
		parent() {
			if (!this.buffer) return this.yieldNode(this.mode & IterMode.IncludeAnonymous ? this._tree._parent : this._tree.parent);
			if (this.stack.length) return this.yieldBuf(this.stack.pop());
			let parent = this.mode & IterMode.IncludeAnonymous ? this.buffer.parent : this.buffer.parent.nextSignificantParent();
			this.buffer = null;
			return this.yieldNode(parent);
		}
		/**
		@internal
		*/
		sibling(dir) {
			if (!this.buffer) return !this._tree._parent ? false : this.yield(this._tree.index < 0 ? null : this._tree._parent.nextChild(this._tree.index + dir, dir, 0, 4, this.mode));
			let { buffer } = this.buffer, d = this.stack.length - 1;
			if (dir < 0) {
				let parentStart = d < 0 ? 0 : this.stack[d] + 4;
				if (this.index != parentStart) return this.yieldBuf(buffer.findChild(parentStart, this.index, -1, 0, 4));
			} else {
				let after = buffer.buffer[this.index + 3];
				if (after < (d < 0 ? buffer.buffer.length : buffer.buffer[this.stack[d] + 3])) return this.yieldBuf(after);
			}
			return d < 0 ? this.yield(this.buffer.parent.nextChild(this.buffer.index + dir, dir, 0, 4, this.mode)) : false;
		}
		/**
		Move to this node's next sibling, if any.
		*/
		nextSibling() {
			return this.sibling(1);
		}
		/**
		Move to this node's previous sibling, if any.
		*/
		prevSibling() {
			return this.sibling(-1);
		}
		atLastNode(dir) {
			let index, parent, { buffer } = this;
			if (buffer) {
				if (dir > 0) {
					if (this.index < buffer.buffer.buffer.length) return false;
				} else for (let i = 0; i < this.index; i++) if (buffer.buffer.buffer[i + 3] < this.index) return false;
				({index, parent} = buffer);
			} else ({index, _parent: parent} = this._tree);
			for (; parent; {index, _parent: parent} = parent) if (index > -1) for (let i = index + dir, e = dir < 0 ? -1 : parent._tree.children.length; i != e; i += dir) {
				let child = parent._tree.children[i];
				if (this.mode & IterMode.IncludeAnonymous || child instanceof TreeBuffer || !child.type.isAnonymous || hasChild(child)) return false;
			}
			return true;
		}
		move(dir, enter) {
			if (enter && this.enterChild(dir, 0, 4)) return true;
			for (;;) {
				if (this.sibling(dir)) return true;
				if (this.atLastNode(dir) || !this.parent()) return false;
			}
		}
		/**
		Move to the next node in a
		[pre-order](https://en.wikipedia.org/wiki/Tree_traversal#Pre-order,_NLR)
		traversal, going from a node to its first child or, if the
		current node is empty or `enter` is false, its next sibling or
		the next sibling of the first parent node that has one.
		*/
		next(enter = true) {
			return this.move(1, enter);
		}
		/**
		Move to the next node in a last-to-first pre-order traversal. A
		node is followed by its last child or, if it has none, its
		previous sibling or the previous sibling of the first parent
		node that has one.
		*/
		prev(enter = true) {
			return this.move(-1, enter);
		}
		/**
		Move the cursor to the innermost node that covers `pos`. If
		`side` is -1, it will enter nodes that end at `pos`. If it is 1,
		it will enter nodes that start at `pos`.
		*/
		moveTo(pos, side = 0) {
			while (this.from == this.to || (side < 1 ? this.from >= pos : this.from > pos) || (side > -1 ? this.to <= pos : this.to < pos)) if (!this.parent()) break;
			while (this.enterChild(1, pos, side));
			return this;
		}
		/**
		Get a [syntax node](#common.SyntaxNode) at the cursor's current
		position.
		*/
		get node() {
			if (!this.buffer) return this._tree;
			let cache = this.bufferNode, result = null, depth = 0;
			if (cache && cache.context == this.buffer) scan: for (let index = this.index, d = this.stack.length; d >= 0;) {
				for (let c = cache; c; c = c._parent) if (c.index == index) {
					if (index == this.index) return c;
					result = c;
					depth = d + 1;
					break scan;
				}
				index = this.stack[--d];
			}
			for (let i = depth; i < this.stack.length; i++) result = new BufferNode(this.buffer, result, this.stack[i]);
			return this.bufferNode = new BufferNode(this.buffer, result, this.index);
		}
		/**
		Get the [tree](#common.Tree) that represents the current node, if
		any. Will return null when the node is in a [tree
		buffer](#common.TreeBuffer).
		*/
		get tree() {
			return this.buffer ? null : this._tree._tree;
		}
		/**
		Iterate over the current node and all its descendants, calling
		`enter` when entering a node and `leave`, if given, when leaving
		one. When `enter` returns `false`, any children of that node are
		skipped, and `leave` isn't called for it.
		*/
		iterate(enter, leave) {
			for (let depth = 0;;) {
				let mustLeave = false;
				if (this.type.isAnonymous || enter(this) !== false) {
					if (this.firstChild()) {
						depth++;
						continue;
					}
					if (!this.type.isAnonymous) mustLeave = true;
				}
				for (;;) {
					if (mustLeave && leave) leave(this);
					mustLeave = this.type.isAnonymous;
					if (!depth) return;
					if (this.nextSibling()) break;
					this.parent();
					depth--;
					mustLeave = true;
				}
			}
		}
		/**
		Test whether the current node matches a given context—a sequence
		of direct parent node names. Empty strings in the context array
		are treated as wildcards.
		*/
		matchContext(context) {
			if (!this.buffer) return matchNodeContext(this.node.parent, context);
			let { buffer } = this.buffer, { types } = buffer.set;
			for (let i = context.length - 1, d = this.stack.length - 1; i >= 0; d--) {
				if (d < 0) return matchNodeContext(this._tree, context, i);
				let type = types[buffer.buffer[this.stack[d]]];
				if (!type.isAnonymous) {
					if (context[i] && context[i] != type.name) return false;
					i--;
				}
			}
			return true;
		}
	};
	nodeSizeCache = /* @__PURE__ */ new WeakMap();
	TreeFragment = class TreeFragment {
		/**
		Construct a tree fragment. You'll usually want to use
		[`addTree`](#common.TreeFragment^addTree) and
		[`applyChanges`](#common.TreeFragment^applyChanges) instead of
		calling this directly.
		*/
		constructor(from, to, tree, offset, openStart = false, openEnd = false) {
			this.from = from;
			this.to = to;
			this.tree = tree;
			this.offset = offset;
			this.open = (openStart ? 1 : 0) | (openEnd ? 2 : 0);
		}
		/**
		Whether the start of the fragment represents the start of a
		parse, or the end of a change. (In the second case, it may not
		be safe to reuse some nodes at the start, depending on the
		parsing algorithm.)
		*/
		get openStart() {
			return (this.open & 1) > 0;
		}
		/**
		Whether the end of the fragment represents the end of a
		full-document parse, or the start of a change.
		*/
		get openEnd() {
			return (this.open & 2) > 0;
		}
		/**
		Create a set of fragments from a freshly parsed tree, or update
		an existing set of fragments by replacing the ones that overlap
		with a tree with content from the new tree. When `partial` is
		true, the parse is treated as incomplete, and the resulting
		fragment has [`openEnd`](#common.TreeFragment.openEnd) set to
		true.
		*/
		static addTree(tree, fragments = [], partial = false) {
			let result = [new TreeFragment(0, tree.length, tree, 0, false, partial)];
			for (let f of fragments) if (f.to > tree.length) result.push(f);
			return result;
		}
		/**
		Apply a set of edits to an array of fragments, removing or
		splitting fragments as necessary to remove edited ranges, and
		adjusting offsets for fragments that moved.
		*/
		static applyChanges(fragments, changes, minGap = 128) {
			if (!changes.length) return fragments;
			let result = [];
			let fI = 1, nextF = fragments.length ? fragments[0] : null;
			for (let cI = 0, pos = 0, off = 0;; cI++) {
				let nextC = cI < changes.length ? changes[cI] : null;
				let nextPos = nextC ? nextC.fromA : 1e9;
				if (nextPos - pos >= minGap) while (nextF && nextF.from < nextPos) {
					let cut = nextF;
					if (pos >= cut.from || nextPos <= cut.to || off) {
						let fFrom = Math.max(cut.from, pos) - off, fTo = Math.min(cut.to, nextPos) - off;
						cut = fFrom >= fTo ? null : new TreeFragment(fFrom, fTo, cut.tree, cut.offset + off, cut.openStart || cI > 0, cut.openEnd || !!nextC);
					}
					if (cut) result.push(cut);
					if (nextF.to > nextPos) break;
					nextF = fI < fragments.length ? fragments[fI++] : null;
				}
				if (!nextC) break;
				pos = nextC.toA;
				off = nextC.toA - nextC.toB;
			}
			return result;
		}
	};
	Parser = class {
		/**
		Start a parse, returning a [partial parse](#common.PartialParse)
		object. [`fragments`](#common.TreeFragment) can be passed in to
		make the parse incremental.
		
		By default, the entire input is parsed. You can pass `ranges`,
		which should be a sorted array of non-empty, non-overlapping
		ranges, to parse only those ranges. The tree returned in that
		case will start at `ranges[0].from`.
		*/
		startParse(input, fragments, ranges) {
			if (typeof input == "string") input = new StringInput(input);
			ranges = !ranges ? [new Range(0, input.length)] : ranges.length ? ranges.map((r) => new Range(r.from, r.to)) : [new Range(0, 0)];
			return this.createParse(input, fragments || [], ranges);
		}
		/**
		Run a full parse, returning the resulting tree.
		*/
		parse(input, fragments, ranges) {
			let parse = this.startParse(input, fragments, ranges);
			for (;;) {
				let done = parse.advance();
				if (done) return done;
			}
		}
	};
	StringInput = class {
		constructor(string) {
			this.string = string;
		}
		get length() {
			return this.string.length;
		}
		chunk(from) {
			return this.string.slice(from);
		}
		get lineChunks() {
			return false;
		}
		read(from, to) {
			return this.string.slice(from, to);
		}
	};
	InnerParse = class {
		constructor(parser, parse, overlay, bracketed, target, from) {
			this.parser = parser;
			this.parse = parse;
			this.overlay = overlay;
			this.bracketed = bracketed;
			this.target = target;
			this.from = from;
		}
	};
	ActiveOverlay = class {
		constructor(parser, predicate, mounts, index, start, bracketed, target, prev) {
			this.parser = parser;
			this.predicate = predicate;
			this.mounts = mounts;
			this.index = index;
			this.start = start;
			this.bracketed = bracketed;
			this.target = target;
			this.prev = prev;
			this.depth = 0;
			this.ranges = [];
		}
	};
	stoppedInner = new NodeProp({ perNode: true });
	InnerScan = class {
		constructor(fragments, cursor) {
			this.cursor = cursor;
			this.overlay = null;
			this.covered = null;
			this.fragmentCursor = new FragmentCursor$2(fragments);
		}
	};
	MixedParse = class {
		constructor(base, nest, input, fragments, ranges) {
			this.nest = nest;
			this.input = input;
			this.fragments = fragments;
			this.ranges = ranges;
			this.inner = [];
			this.innerDone = 0;
			this.baseTree = null;
			this.scan = null;
			this.stoppedAt = null;
			this.baseParse = base;
		}
		advance() {
			if (this.baseParse) {
				let done = this.baseParse.advance();
				if (!done) return null;
				this.baseParse = null;
				this.baseTree = done;
				this.scan = new InnerScan(this.fragments, new TreeCursor(new TreeNode(done, this.ranges[0].from, 0, null), IterMode.IncludeAnonymous | IterMode.IgnoreMounts));
			}
			if (this.scan) {
				if (!this.scanInner()) return null;
				this.scan = null;
				if (this.stoppedAt != null) for (let inner of this.inner) inner.parse.stopAt(this.stoppedAt);
			}
			if (this.innerDone == this.inner.length) {
				let result = this.baseTree;
				if (this.stoppedAt != null) result = new Tree(result.type, result.children, result.positions, result.length, result.propValues.concat([[stoppedInner, this.stoppedAt]]));
				return result;
			}
			let inner = this.inner[this.innerDone], done = inner.parse.advance();
			if (done) {
				this.innerDone++;
				let props = Object.assign(Object.create(null), inner.target.props);
				props[NodeProp.mounted.id] = new MountedTree(done, inner.overlay, inner.parser, inner.bracketed);
				inner.target.props = props;
			}
			return null;
		}
		get parsedPos() {
			if (this.baseParse) return 0;
			let pos = this.input.length;
			if (this.scan) {
				pos = this.scan.cursor.from;
				for (let o = this.scan.overlay; o; o = o.prev) pos = Math.min(pos, o.start);
			}
			for (let i = this.innerDone; i < this.inner.length; i++) if (this.inner[i].from < pos) pos = Math.min(pos, this.inner[i].parse.parsedPos);
			return pos;
		}
		stopAt(pos) {
			this.stoppedAt = pos;
			if (this.baseParse) this.baseParse.stopAt(pos);
			else for (let i = this.innerDone; i < this.inner.length; i++) this.inner[i].parse.stopAt(pos);
		}
		scanInner() {
			let scan = this.scan, { fragmentCursor, cursor } = scan;
			let { overlay, covered } = scan;
			let work = 0;
			walk: for (let nest, isCovered;;) {
				if (work >= 2e3) {
					scan.overlay = overlay;
					scan.covered = covered;
					return false;
				}
				work++;
				let enter = true, range;
				if (this.stoppedAt != null && cursor.from >= this.stoppedAt) enter = false;
				else if (fragmentCursor.hasNode(cursor)) {
					if (overlay) {
						let match = overlay.mounts.find((m) => m.frag.from <= cursor.from && m.frag.to >= cursor.to && m.mount.overlay);
						if (match) for (let r of match.mount.overlay) {
							let from = r.from + match.pos, to = r.to + match.pos;
							if (from >= cursor.from && to <= cursor.to && !overlay.ranges.some((r) => r.from < to && r.to > from)) overlay.ranges.push({
								from,
								to
							});
						}
					}
					enter = false;
				} else if (covered && (isCovered = checkCover(covered.ranges, cursor.from, cursor.to))) enter = isCovered != 2;
				else if (!cursor.type.isAnonymous && (nest = this.nest(cursor, this.input)) && (cursor.from < cursor.to || !nest.overlay)) {
					if (!cursor.tree) {
						materialize(cursor);
						if (overlay) overlay.depth++;
						if (covered) covered.depth++;
					}
					let oldMounts = fragmentCursor.findMounts(cursor.from, nest.parser);
					if (typeof nest.overlay == "function") overlay = new ActiveOverlay(nest.parser, nest.overlay, oldMounts, this.inner.length, cursor.from, !!nest.bracketed, cursor.tree, overlay);
					else {
						let ranges = punchRanges(this.ranges, nest.overlay || (cursor.from < cursor.to ? [new Range(cursor.from, cursor.to)] : []));
						if (ranges.length) {
							checkRanges(ranges);
							work += 20;
						}
						if (ranges.length || !nest.overlay) this.inner.push(new InnerParse(nest.parser, ranges.length ? nest.parser.startParse(this.input, enterFragments(oldMounts, ranges), ranges) : nest.parser.startParse(""), nest.overlay ? nest.overlay.map((r) => new Range(r.from - cursor.from, r.to - cursor.from)) : null, !!nest.bracketed, cursor.tree, ranges.length ? ranges[0].from : cursor.from));
						if (!nest.overlay) enter = false;
						else if (ranges.length) covered = {
							ranges,
							depth: 0,
							prev: covered
						};
					}
				} else if (overlay && (range = overlay.predicate(cursor))) {
					if (range === true) range = new Range(cursor.from, cursor.to);
					if (range.from < range.to) {
						let last = overlay.ranges.length - 1;
						if (last >= 0 && overlay.ranges[last].to == range.from) overlay.ranges[last] = {
							from: overlay.ranges[last].from,
							to: range.to
						};
						else overlay.ranges.push(range);
					}
				}
				if (enter && cursor.firstChild()) {
					if (overlay) overlay.depth++;
					if (covered) covered.depth++;
				} else for (;;) {
					if (cursor.nextSibling()) break;
					if (!cursor.parent()) break walk;
					if (overlay && !--overlay.depth) {
						let ranges = punchRanges(this.ranges, overlay.ranges);
						if (ranges.length) {
							checkRanges(ranges);
							work += 20;
							this.inner.splice(overlay.index, 0, new InnerParse(overlay.parser, overlay.parser.startParse(this.input, enterFragments(overlay.mounts, ranges), ranges), overlay.ranges.map((r) => new Range(r.from - overlay.start, r.to - overlay.start)), overlay.bracketed, overlay.target, ranges[0].from));
						}
						overlay = overlay.prev;
					}
					if (covered && !--covered.depth) covered = covered.prev;
				}
			}
			return true;
		}
	};
	StructureCursor = class {
		constructor(root, offset) {
			this.offset = offset;
			this.done = false;
			this.cursor = root.cursor(IterMode.IncludeAnonymous | IterMode.IgnoreMounts | IterMode.ExcludeBuffers);
		}
		moveTo(pos) {
			let { cursor } = this, p = pos - this.offset;
			while (!this.done && cursor.from < p) if (cursor.to >= p && cursor.enter(p, 1, IterMode.IncludeAnonymous | IterMode.IgnoreMounts | IterMode.IgnoreOverlays | IterMode.ExcludeBuffers));
			else if (cursor.to <= p) {
				if (!cursor.next(false)) this.done = true;
			} else break;
		}
		hasNode(cursor) {
			this.moveTo(cursor.from);
			if (!this.done && this.cursor.from + this.offset == cursor.from && this.cursor.tree) for (let tree = this.cursor.tree;;) {
				if (tree == cursor.tree) return true;
				if (tree.children.length && tree.positions[0] == 0 && tree.children[0] instanceof Tree) tree = tree.children[0];
				else break;
			}
			return false;
		}
	};
	FragmentCursor$2 = class {
		constructor(fragments) {
			this.fragments = fragments;
			this.curTo = 0;
			this.fragI = 0;
			if (fragments.length) {
				let first = this.curFrag = fragments[0];
				this.curTo = fragEnd(first);
				this.inner = new StructureCursor(first.tree, -first.offset);
			} else this.curFrag = this.inner = null;
		}
		hasNode(node) {
			while (this.curFrag && node.from >= this.curTo) this.nextFrag();
			return this.curFrag && this.curFrag.from <= node.from && this.curTo >= node.to && this.inner.hasNode(node);
		}
		nextFrag() {
			this.fragI++;
			if (this.fragI == this.fragments.length) this.curFrag = this.inner = null;
			else {
				let frag = this.curFrag = this.fragments[this.fragI];
				this.curTo = fragEnd(frag);
				this.inner = new StructureCursor(frag.tree, -frag.offset);
			}
		}
		findMounts(pos, parser) {
			var _a;
			let result = [];
			if (this.inner) {
				this.inner.cursor.moveTo(pos, 1);
				for (let pos = this.inner.cursor.node; pos; pos = pos.parent) {
					let mount = (_a = pos.tree) === null || _a === void 0 ? void 0 : _a.prop(NodeProp.mounted);
					if (mount && mount.parser == parser) for (let i = this.fragI; i < this.fragments.length; i++) {
						let frag = this.fragments[i];
						if (frag.from >= pos.to) break;
						if (frag.tree == this.curFrag.tree) result.push({
							frag,
							pos: pos.from - frag.offset,
							mount
						});
					}
				}
			}
			return result;
		}
	};
}));

// ../../../../../../..node_modules/style-mod/src/style-mod.js
function splitSelector(selector) {
	if (/^@/.test(selector)) return [selector];
	let result = [], depth = 0, inStr = null, lastNonSpace = 0, cut = 0;
	for (let i = 0; i < selector.length; i++) {
		let next = selector[i];
		if (next == "\\") i++;
		else if (next == "\"" || next == "'") {
			if (next == inStr) inStr = false;
			else if (!inStr) inStr = next;
		} else if ((next == "[" || next == "(") && !inStr) depth++;
		else if ((next == "]" || next == ")") && !inStr) depth--;
		else if (next == "," && !depth && !inStr) {
			result.push(selector.slice(cut, lastNonSpace));
			cut = i + 1;
		}
		if (/\S/.test(next)) lastNonSpace = i + 1;
		else if (i == cut) cut++;
	}
	result.push(selector.slice(cut, lastNonSpace));
	return result;
}
var C, COUNT, SET, top, StyleModule, adoptedSet, StyleSet;
var init_style_mod = __esmMin((() => {
	C = "ͼ";
	COUNT = typeof Symbol == "undefined" ? "__ͼ" : Symbol.for(C);
	SET = typeof Symbol == "undefined" ? "__styleSet" + Math.floor(Math.random() * 1e8) : Symbol("styleSet");
	top = typeof globalThis != "undefined" ? globalThis : typeof window != "undefined" ? window : {};
	StyleModule = class {
		constructor(spec, options) {
			this.rules = [];
			let { finish } = options || {};
			function render(selectors, spec, target, isKeyframes) {
				let local = [], isAt = /^@(\w+)\b/.exec(selectors[0]), keyframes = isAt && isAt[1] == "keyframes";
				if (isAt && spec == null) return target.push(selectors[0] + ";");
				for (let prop in spec) {
					let value = spec[prop];
					if (/&/.test(prop)) render(prop.split(/,\s*/).map((part) => selectors.map((sel) => part.replace(/&/, sel))).reduce((a, b) => a.concat(b)), value, target);
					else if (value && typeof value == "object") {
						if (!isAt) throw new RangeError("The value of a property (" + prop + ") should be a primitive value.");
						render(splitSelector(prop), value, local, keyframes);
					} else if (value != null) {
						if (!/^--/.test(prop)) prop = prop.replace(/_.*/, "").replace(/[A-Z]/g, (l) => "-" + l.toLowerCase());
						local.push(prop + ": " + value + ";");
					}
				}
				if (local.length || keyframes) target.push((finish && !isAt && !isKeyframes ? selectors.map(finish) : selectors).join(", ") + " {" + local.join(" ") + "}");
			}
			for (let prop in spec) render(splitSelector(prop), spec[prop], this.rules);
		}
		getRules() {
			return this.rules.join("\n");
		}
		static newName() {
			let id = top[COUNT] || 1;
			top[COUNT] = id + 1;
			return C + id.toString(36);
		}
		static mount(root, modules, options) {
			let set = root[SET], nonce = options && options.nonce;
			if (!set) set = new StyleSet(root, nonce);
			else if (nonce) set.setNonce(nonce);
			set.mount(Array.isArray(modules) ? modules : [modules], root);
		}
	};
	adoptedSet = /* @__PURE__ */ new Map();
	StyleSet = class {
		constructor(root, nonce) {
			let doc = root.ownerDocument || root, win = doc.defaultView;
			if (!root.head && root.adoptedStyleSheets && win.CSSStyleSheet) {
				let adopted = adoptedSet.get(doc);
				if (adopted) return root[SET] = adopted;
				this.sheet = new win.CSSStyleSheet();
				adoptedSet.set(doc, this);
			} else {
				this.styleTag = doc.createElement("style");
				if (nonce) this.styleTag.setAttribute("nonce", nonce);
			}
			this.modules = [];
			root[SET] = this;
		}
		mount(modules, root) {
			let sheet = this.sheet;
			let pos = 0, j = 0;
			let changed = false;
			for (let i = 0; i < modules.length; i++) {
				let mod = modules[i], index = this.modules.indexOf(mod);
				if (index < j && index > -1) {
					this.modules.splice(index, 1);
					changed = true;
					j--;
					index = -1;
				}
				if (index == -1) {
					this.modules.splice(j++, 0, mod);
					changed = true;
					if (sheet) for (let k = 0; k < mod.rules.length; k++) sheet.insertRule(mod.rules[k], pos++);
				} else {
					while (j < index) pos += this.modules[j++].rules.length;
					pos += mod.rules.length;
					j++;
				}
			}
			if (sheet) {
				if (root.adoptedStyleSheets.indexOf(this.sheet) < 0) root.adoptedStyleSheets = [this.sheet, ...root.adoptedStyleSheets];
			} else {
				if (changed) {
					let text = "";
					for (let i = 0; i < this.modules.length; i++) text += this.modules[i].getRules() + "\n";
					this.styleTag.textContent = text;
				}
				let target = root.head || root;
				if (this.styleTag.parentNode != target) target.insertBefore(this.styleTag, target.firstChild);
			}
		}
		setNonce(nonce) {
			if (this.styleTag && this.styleTag.getAttribute("nonce") != nonce) this.styleTag.setAttribute("nonce", nonce);
		}
	};
}));

// ../../../../../../..node_modules/w3c-keyname/index.js
function keyName(event) {
	var name = !(mac && event.metaKey && event.shiftKey && !event.ctrlKey && !event.altKey || ie$1 && event.shiftKey && event.key && event.key.length == 1 || event.key == "Unidentified") && event.key || (event.shiftKey ? shift : base)[event.keyCode] || event.key || "Unidentified";
	if (name == "Esc") name = "Escape";
	if (name == "Del") name = "Delete";
	if (name == "Left") name = "ArrowLeft";
	if (name == "Up") name = "ArrowUp";
	if (name == "Right") name = "ArrowRight";
	if (name == "Down") name = "ArrowDown";
	return name;
}
var base, shift, mac, ie$1, i, code;
var init_w3c_keyname = __esmMin((() => {
	base = {
		8: "Backspace",
		9: "Tab",
		10: "Enter",
		12: "NumLock",
		13: "Enter",
		16: "Shift",
		17: "Control",
		18: "Alt",
		20: "CapsLock",
		27: "Escape",
		32: " ",
		33: "PageUp",
		34: "PageDown",
		35: "End",
		36: "Home",
		37: "ArrowLeft",
		38: "ArrowUp",
		39: "ArrowRight",
		40: "ArrowDown",
		44: "PrintScreen",
		45: "Insert",
		46: "Delete",
		59: ";",
		61: "=",
		91: "Meta",
		92: "Meta",
		106: "*",
		107: "+",
		108: ",",
		109: "-",
		110: ".",
		111: "/",
		144: "NumLock",
		145: "ScrollLock",
		160: "Shift",
		161: "Shift",
		162: "Control",
		163: "Control",
		164: "Alt",
		165: "Alt",
		173: "-",
		186: ";",
		187: "=",
		188: ",",
		189: "-",
		190: ".",
		191: "/",
		192: "`",
		219: "[",
		220: "\\",
		221: "]",
		222: "'"
	};
	shift = {
		48: ")",
		49: "!",
		50: "@",
		51: "#",
		52: "$",
		53: "%",
		54: "^",
		55: "&",
		56: "*",
		57: "(",
		59: ":",
		61: "+",
		173: "_",
		186: ":",
		187: "+",
		188: "<",
		189: "_",
		190: ">",
		191: "?",
		192: "~",
		219: "{",
		220: "|",
		221: "}",
		222: "\""
	};
	mac = typeof navigator != "undefined" && /Mac/.test(navigator.platform);
	ie$1 = typeof navigator != "undefined" && /MSIE \d|Trident\/(?:[7-9]|\d{2,})\..*rv:(\d+)/.exec(navigator.userAgent);
	for (i = 0; i < 10; i++) base[48 + i] = base[96 + i] = String(i);
	for (i = 1; i <= 24; i++) base[i + 111] = "F" + i;
	for (i = 65; i <= 90; i++) {
		base[i] = String.fromCharCode(i + 32);
		shift[i] = String.fromCharCode(i);
	}
	for (code in base) if (!shift.hasOwnProperty(code)) shift[code] = base[code];
}));

// ../../../../../../..node_modules/@codemirror/view/dist/index.js
function combineAttrs(source, target) {
	for (let name in source) if (name == "class" && target.class) target.class += " " + source.class;
	else if (name == "style" && target.style) target.style += ";" + source.style;
	else target[name] = source[name];
	return target;
}
function attrsEq(a, b, ignore) {
	if (a == b) return true;
	if (!a) a = noAttrs$1;
	if (!b) b = noAttrs$1;
	let keysA = Object.keys(a), keysB = Object.keys(b);
	if (keysA.length - 0 != keysB.length - 0) return false;
	for (let key of keysA) if (key != ignore && (keysB.indexOf(key) == -1 || a[key] !== b[key])) return false;
	return true;
}
function setAttrs(dom, attrs) {
	for (let i = dom.attributes.length - 1; i >= 0; i--) {
		let name = dom.attributes[i].name;
		if (attrs[name] == null) dom.removeAttribute(name);
	}
	for (let name in attrs) {
		let value = attrs[name];
		if (name == "style") dom.style.cssText = value;
		else if (dom.getAttribute(name) != value) dom.setAttribute(name, value);
	}
}
function updateAttrs(dom, prev, attrs) {
	let changed = false;
	if (prev) {
		for (let name in prev) if (!(attrs && name in attrs)) {
			changed = true;
			if (name == "style") dom.style.cssText = "";
			else dom.removeAttribute(name);
		}
	}
	if (attrs) {
		for (let name in attrs) if (!(prev && prev[name] == attrs[name])) {
			changed = true;
			if (name == "style") dom.style.cssText = attrs[name];
			else dom.setAttribute(name, attrs[name]);
		}
	}
	return changed;
}
function getAttrs(dom) {
	let attrs = Object.create(null);
	for (let i = 0; i < dom.attributes.length; i++) {
		let attr = dom.attributes[i];
		attrs[attr.name] = attr.value;
	}
	return attrs;
}
function getInclusive(spec, block = false) {
	let { inclusiveStart: start, inclusiveEnd: end } = spec;
	if (start == null) start = spec.inclusive;
	if (end == null) end = spec.inclusive;
	return {
		start: start !== null && start !== void 0 ? start : block,
		end: end !== null && end !== void 0 ? end : block
	};
}
function widgetsEq(a, b) {
	return a == b || !!(a && b && a.compare(b));
}
function addRange(from, to, ranges, margin = 0) {
	let last = ranges.length - 1;
	if (last >= 0 && ranges[last] + margin >= from) ranges[last] = Math.max(ranges[last], to);
	else ranges.push(from, to);
}
function getSelection(root) {
	let target;
	if (root.nodeType == 11) target = root.getSelection ? root : root.ownerDocument;
	else target = root;
	return target.getSelection();
}
function contains(dom, node) {
	return node ? dom == node || dom.contains(node.nodeType != 1 ? node.parentNode : node) : false;
}
function hasSelection$1(dom, selection) {
	if (!selection.anchorNode) return false;
	try {
		return contains(dom, selection.anchorNode);
	} catch (_) {
		return false;
	}
}
function clientRectsFor(dom) {
	if (isText(dom)) return textRange(dom, 0, dom.nodeValue.length).getClientRects();
	else if (isElt(dom)) return dom.getClientRects();
	else return [];
}
function isEquivalentPosition(node, off, targetNode, targetOff) {
	return targetNode ? scanFor(node, off, targetNode, targetOff, -1) || scanFor(node, off, targetNode, targetOff, 1) : false;
}
function domIndex(node) {
	for (var index = 0;; index++) {
		node = node.previousSibling;
		if (!node) return index;
	}
}
function isBlockElement(node) {
	return isElt(node) && /^(DIV|P|LI|UL|OL|BLOCKQUOTE|DD|DT|H\d|SECTION|PRE)$/.test(node.nodeName);
}
function scanFor(node, off, targetNode, targetOff, dir) {
	for (;;) {
		if (node == targetNode && off == targetOff) return true;
		if (off == (dir < 0 ? 0 : maxOffset(node))) {
			if (node.nodeName == "DIV") return false;
			let parent = node.parentNode;
			if (!parent || !isElt(parent)) return false;
			off = domIndex(node) + (dir < 0 ? 0 : 1);
			node = parent;
		} else if (isElt(node)) {
			node = node.childNodes[off + (dir < 0 ? -1 : 0)];
			if (isElt(node) && (node.nodeName == "IMG" || node.nodeName == "BR" || node.contentEditable == "false")) return false;
			off = dir < 0 ? maxOffset(node) : 0;
		} else return false;
	}
}
function maxOffset(node) {
	return isText(node) ? node.nodeValue.length : node.childNodes.length;
}
function flattenRect(rect, toLeft) {
	let { left, right } = rect;
	if (left == right) return rect;
	let x = toLeft ? left : right;
	return {
		left: x,
		right: x,
		top: rect.top,
		bottom: rect.bottom
	};
}
function clipMargins(rect, margins) {
	let { left, right, top, bottom } = rect;
	for (let margin of margins) {
		if (margin.left != null) left = Math.max(left, margin.left);
		if (margin.right != null) right = Math.min(right, margin.right);
		if (margin.top != null) top = Math.max(top, margin.top);
		if (margin.bottom != null) bottom = Math.min(bottom, margin.bottom);
	}
	return {
		left,
		right,
		top,
		bottom
	};
}
function windowRect(win) {
	let vp = win.visualViewport;
	if (vp) return {
		left: 0,
		right: vp.width,
		top: 0,
		bottom: vp.height
	};
	return {
		left: 0,
		right: win.innerWidth,
		top: 0,
		bottom: win.innerHeight
	};
}
function getScale(elt, rect) {
	let scaleX = rect.width / elt.offsetWidth;
	let scaleY = rect.height / elt.offsetHeight;
	if (scaleX > .995 && scaleX < 1.005 || !isFinite(scaleX) || Math.abs(rect.width - elt.offsetWidth) < 1) scaleX = 1;
	if (scaleY > .995 && scaleY < 1.005 || !isFinite(scaleY) || Math.abs(rect.height - elt.offsetHeight) < 1) scaleY = 1;
	return {
		scaleX,
		scaleY
	};
}
function scrollRectIntoView(dom, rect, margins, side, x, y, xMargin, yMargin, ltr) {
	let doc = dom.ownerDocument, win = doc.defaultView || window;
	for (let cur = dom, stop = false; cur && !stop;) if (isElt(cur)) {
		let bounding, top = cur == doc.body;
		let scaleX = 1, scaleY = 1, xScroll = true, yScroll = true;
		if (top) bounding = windowRect(win);
		else {
			let style = getComputedStyle(cur);
			if (/^(fixed|sticky)$/.test(style.position)) stop = true;
			if (cur.scrollHeight <= cur.clientHeight || !/auto|scroll/.test(style.overflowY)) yScroll = false;
			if (cur.scrollWidth <= cur.clientWidth || !/auto|scroll/.test(style.overflowX)) xScroll = false;
			if (!xScroll && !yScroll) {
				cur = cur.assignedSlot || cur.parentNode;
				continue;
			}
			let eltRect = cur.getBoundingClientRect();
			({scaleX, scaleY} = getScale(cur, eltRect));
			bounding = {
				left: eltRect.left,
				right: eltRect.left + cur.clientWidth * scaleX,
				top: eltRect.top,
				bottom: eltRect.top + cur.clientHeight * scaleY
			};
		}
		let clip = clipMargins(bounding, margins);
		let moveX = 0, moveY = 0;
		if (!yScroll);
		else if (y == "nearest") {
			if (rect.top < clip.top + yMargin) {
				moveY = rect.top - (clip.top + yMargin);
				if (side > 0 && rect.bottom > clip.bottom + moveY) moveY = rect.bottom - clip.bottom + yMargin;
			} else if (rect.bottom > clip.bottom - yMargin) {
				moveY = rect.bottom - clip.bottom + yMargin;
				if (side < 0 && rect.top - moveY < clip.top) moveY = rect.top - (clip.top + yMargin);
			}
		} else {
			let rectHeight = rect.bottom - rect.top, boundingHeight = clip.bottom - clip.top;
			moveY = (y == "center" && rectHeight <= boundingHeight ? rect.top + rectHeight / 2 - boundingHeight / 2 : y == "start" || y == "center" && side < 0 ? rect.top - yMargin : rect.bottom - boundingHeight + yMargin) - clip.top;
		}
		if (!xScroll);
		else if (x == "nearest") {
			if (rect.left < clip.left + xMargin) {
				moveX = rect.left - (clip.left + xMargin);
				if (side > 0 && rect.right > clip.right + moveX) moveX = rect.right - clip.right + xMargin;
			} else if (rect.right > clip.right - xMargin) {
				moveX = rect.right - clip.right + xMargin;
				if (side < 0 && rect.left < clip.left + moveX) moveX = rect.left - (clip.left + xMargin);
			}
		} else moveX = (x == "center" ? rect.left + (rect.right - rect.left) / 2 - (clip.right - clip.left) / 2 : x == "start" == ltr ? rect.left - xMargin : rect.right - (clip.right - clip.left) + xMargin) - clip.left;
		if (moveX || moveY) {
			if (top) win.scrollBy(moveX, moveY);
			else {
				let movedX = 0, movedY = 0;
				if (moveY) {
					let start = cur.scrollTop;
					cur.scrollTop += moveY / scaleY;
					movedY = (cur.scrollTop - start) * scaleY;
				}
				if (moveX) {
					let start = cur.scrollLeft;
					cur.scrollLeft += moveX / scaleX;
					movedX = (cur.scrollLeft - start) * scaleX;
				}
				rect = {
					left: rect.left - movedX,
					top: rect.top - movedY,
					right: rect.right - movedX,
					bottom: rect.bottom - movedY
				};
				if (movedX && Math.abs(movedX - moveX) < 1) x = "nearest";
				if (movedY && Math.abs(movedY - moveY) < 1) y = "nearest";
			}
		}
		if (top) break;
		if (rect.top < bounding.top || rect.bottom > bounding.bottom || rect.left < bounding.left || rect.right > bounding.right) rect = {
			left: Math.max(rect.left, bounding.left),
			right: Math.min(rect.right, bounding.right),
			top: Math.max(rect.top, bounding.top),
			bottom: Math.min(rect.bottom, bounding.bottom)
		};
		margins = margins.filter((m) => !cur.contains(m.elt));
		cur = cur.assignedSlot || cur.parentNode;
	} else if (cur.nodeType == 11) cur = cur.host;
	else break;
}
function scrollableParents(dom, getX = true) {
	let doc = dom.ownerDocument, x = null, y = null;
	for (let cur = dom.parentNode; cur;) if (cur == doc.body || (!getX || x) && y) break;
	else if (isElt(cur)) {
		if (!y && cur.scrollHeight > cur.clientHeight && /scroll|auto/.test(getComputedStyle(cur).overflowY)) y = cur;
		if (getX && !x && cur.scrollWidth > cur.clientWidth && /scroll|auto/.test(getComputedStyle(cur).overflowX)) x = cur;
		cur = cur.assignedSlot || cur.parentNode;
	} else if (cur.nodeType == 11) cur = cur.host;
	else break;
	return {
		x,
		y
	};
}
function getScrollStack(target) {
	let stack = [];
	for (let cur = target; cur; cur = cur.nodeType == 11 ? cur.host : cur.parentNode) if (isElt(cur)) stack.push({
		node: cur,
		left: cur.scrollLeft,
		top: cur.scrollTop
	});
	return stack;
}
function restoreScrollStack(stack, vert = true) {
	for (let { node, left, top } of stack) {
		if (vert && node.scrollTop != top) node.scrollTop = top;
		if (node.scrollLeft != left) node.scrollLeft = left;
	}
}
function focusPreventScroll(dom) {
	if (dom.setActive) return dom.setActive();
	if (preventScrollSupported) return dom.focus(preventScrollSupported);
	let stack = getScrollStack(dom);
	dom.focus(preventScrollSupported == null ? { get preventScroll() {
		preventScrollSupported = { preventScroll: true };
		return true;
	} } : void 0);
	if (!preventScrollSupported) {
		preventScrollSupported = false;
		restoreScrollStack(stack);
	}
}
function textRange(node, from, to = from) {
	let range = scratchRange || (scratchRange = document.createRange());
	range.setEnd(node, to);
	range.setStart(node, from);
	return range;
}
function dispatchKey(elt, name, code, mods) {
	let options = {
		key: name,
		code: name,
		keyCode: code,
		which: code,
		cancelable: true
	};
	if (mods) ({altKey: options.altKey, ctrlKey: options.ctrlKey, shiftKey: options.shiftKey, metaKey: options.metaKey} = mods);
	let down = new KeyboardEvent("keydown", options);
	down.synthetic = true;
	elt.dispatchEvent(down);
	let up = new KeyboardEvent("keyup", options);
	up.synthetic = true;
	elt.dispatchEvent(up);
	return down.defaultPrevented || up.defaultPrevented;
}
function getRoot(node) {
	while (node) {
		if (node && (node.nodeType == 9 || node.nodeType == 11 && node.host)) return node;
		node = node.assignedSlot || node.parentNode;
	}
	return null;
}
function atElementStart(doc, selection) {
	let node = selection.focusNode, offset = selection.focusOffset;
	if (!node || selection.anchorNode != node || selection.anchorOffset != offset) return false;
	offset = Math.min(offset, maxOffset(node));
	for (;;) if (offset) {
		if (!isElt(node)) return false;
		let prev = node.childNodes[offset - 1];
		if (prev.contentEditable == "false") offset--;
		else {
			node = prev;
			offset = maxOffset(node);
		}
	} else if (node == doc) return true;
	else {
		offset = domIndex(node);
		node = node.parentNode;
	}
}
function isScrolledToBottom(elt) {
	if (elt instanceof Window) return elt.pageYOffset > Math.max(0, elt.document.documentElement.scrollHeight - elt.innerHeight - 4);
	return elt.scrollTop > Math.max(1, elt.scrollHeight - elt.clientHeight - 4);
}
function textNodeBefore(startNode, startOffset) {
	for (let node = startNode, offset = startOffset;;) if (isText(node) && offset > 0) return {
		node,
		offset
	};
	else if (isElt(node) && offset > 0) {
		if (node.contentEditable == "false") return null;
		node = node.childNodes[offset - 1];
		offset = maxOffset(node);
	} else if (node.parentNode && !isBlockElement(node)) {
		offset = domIndex(node);
		node = node.parentNode;
	} else return null;
}
function textNodeAfter(startNode, startOffset) {
	for (let node = startNode, offset = startOffset;;) if (isText(node) && offset < node.nodeValue.length) return {
		node,
		offset
	};
	else if (isElt(node) && offset < node.childNodes.length) {
		if (node.contentEditable == "false") return null;
		node = node.childNodes[offset];
		offset = 0;
	} else if (node.parentNode && !isBlockElement(node)) {
		offset = domIndex(node) + 1;
		node = node.parentNode;
	} else return null;
}
function dec(str) {
	let result = [];
	for (let i = 0; i < str.length; i++) result.push(1 << +str[i]);
	return result;
}
function charType(ch) {
	return ch <= 247 ? LowTypes[ch] : 1424 <= ch && ch <= 1524 ? 2 : 1536 <= ch && ch <= 1785 ? ArabicTypes[ch - 1536] : 1774 <= ch && ch <= 2220 ? 4 : 8192 <= ch && ch <= 8204 ? 256 : 64336 <= ch && ch <= 65023 ? 4 : 1;
}
function isolatesEq(a, b) {
	if (a.length != b.length) return false;
	for (let i = 0; i < a.length; i++) {
		let iA = a[i], iB = b[i];
		if (iA.from != iB.from || iA.to != iB.to || iA.direction != iB.direction || !isolatesEq(iA.inner, iB.inner)) return false;
	}
	return true;
}
function computeCharTypes(line, rFrom, rTo, isolates, outerType) {
	for (let iI = 0; iI <= isolates.length; iI++) {
		let from = iI ? isolates[iI - 1].to : rFrom, to = iI < isolates.length ? isolates[iI].from : rTo;
		let prevType = iI ? 256 : outerType;
		for (let i = from, prev = prevType, prevStrong = prevType; i < to; i++) {
			let type = charType(line.charCodeAt(i));
			if (type == 512) type = prev;
			else if (type == 8 && prevStrong == 4) type = 16;
			types[i] = type == 4 ? 2 : type;
			if (type & 7) prevStrong = type;
			prev = type;
		}
		for (let i = from, prev = prevType, prevStrong = prevType; i < to; i++) {
			let type = types[i];
			if (type == 128) {
				if (i < to - 1 && prev == types[i + 1] && prev & 24) type = types[i] = prev;
				else types[i] = 256;
			} else if (type == 64) {
				let end = i + 1;
				while (end < to && types[end] == 64) end++;
				let replace = i && prev == 8 || end < rTo && types[end] == 8 ? prevStrong == 1 ? 1 : 8 : 256;
				for (let j = i; j < end; j++) types[j] = replace;
				i = end - 1;
			} else if (type == 8 && prevStrong == 1) types[i] = 1;
			prev = type;
			if (type & 7) prevStrong = type;
		}
	}
}
function processBracketPairs(line, rFrom, rTo, isolates, outerType) {
	let oppositeType = outerType == 1 ? 2 : 1;
	for (let iI = 0, sI = 0, context = 0; iI <= isolates.length; iI++) {
		let from = iI ? isolates[iI - 1].to : rFrom, to = iI < isolates.length ? isolates[iI].from : rTo;
		for (let i = from, ch, br, type; i < to; i++) if (br = Brackets[ch = line.charCodeAt(i)]) {
			if (br < 0) {
				for (let sJ = sI - 3; sJ >= 0; sJ -= 3) if (BracketStack[sJ + 1] == -br) {
					let flags = BracketStack[sJ + 2];
					let type = flags & 2 ? outerType : !(flags & 4) ? 0 : flags & 1 ? oppositeType : outerType;
					if (type) types[i] = types[BracketStack[sJ]] = type;
					sI = sJ;
					break;
				}
			} else if (BracketStack.length == 189) break;
			else {
				BracketStack[sI++] = i;
				BracketStack[sI++] = ch;
				BracketStack[sI++] = context;
			}
		} else if ((type = types[i]) == 2 || type == 1) {
			let embed = type == outerType;
			context = embed ? 0 : 1;
			for (let sJ = sI - 3; sJ >= 0; sJ -= 3) {
				let cur = BracketStack[sJ + 2];
				if (cur & 2) break;
				if (embed) BracketStack[sJ + 2] |= 2;
				else {
					if (cur & 4) break;
					BracketStack[sJ + 2] |= 4;
				}
			}
		}
	}
}
function processNeutrals(rFrom, rTo, isolates, outerType) {
	for (let iI = 0, prev = outerType; iI <= isolates.length; iI++) {
		let from = iI ? isolates[iI - 1].to : rFrom, to = iI < isolates.length ? isolates[iI].from : rTo;
		for (let i = from; i < to;) {
			let type = types[i];
			if (type == 256) {
				let end = i + 1;
				for (;;) if (end == to) {
					if (iI == isolates.length) break;
					end = isolates[iI++].to;
					to = iI < isolates.length ? isolates[iI].from : rTo;
				} else if (types[end] == 256) end++;
				else break;
				let beforeL = prev == 1;
				let replace = beforeL == ((end < rTo ? types[end] : outerType) == 1) ? beforeL ? 1 : 2 : outerType;
				for (let j = end, jI = iI, fromJ = jI ? isolates[jI - 1].to : rFrom; j > i;) {
					if (j == fromJ) {
						j = isolates[--jI].from;
						fromJ = jI ? isolates[jI - 1].to : rFrom;
					}
					types[--j] = replace;
				}
				i = end;
			} else {
				prev = type;
				i++;
			}
		}
	}
}
function emitSpans(line, from, to, level, baseLevel, isolates, order) {
	let ourType = level % 2 ? 2 : 1;
	if (level % 2 == baseLevel % 2) for (let iCh = from, iI = 0; iCh < to;) {
		let sameDir = true, isNum = false;
		if (iI == isolates.length || iCh < isolates[iI].from) {
			let next = types[iCh];
			if (next != ourType) {
				sameDir = false;
				isNum = next == 16;
			}
		}
		let recurse = !sameDir && ourType == 1 ? [] : null;
		let localLevel = sameDir ? level : level + 1;
		let iScan = iCh;
		run: for (;;) if (iI < isolates.length && iScan == isolates[iI].from) {
			if (isNum) break run;
			let iso = isolates[iI];
			if (!sameDir) for (let upto = iso.to, jI = iI + 1;;) {
				if (upto == to) break run;
				if (jI < isolates.length && isolates[jI].from == upto) upto = isolates[jI++].to;
				else if (types[upto] == ourType) break run;
				else break;
			}
			iI++;
			if (recurse) recurse.push(iso);
			else {
				if (iso.from > iCh) order.push(new BidiSpan(iCh, iso.from, localLevel));
				computeSectionOrder(line, iso.direction == LTR != !(localLevel % 2) ? level + 1 : level, baseLevel, iso.inner, iso.from, iso.to, order);
				iCh = iso.to;
			}
			iScan = iso.to;
		} else if (iScan == to || (sameDir ? types[iScan] != ourType : types[iScan] == ourType)) break;
		else iScan++;
		if (recurse) emitSpans(line, iCh, iScan, level + 1, baseLevel, recurse, order);
		else if (iCh < iScan) order.push(new BidiSpan(iCh, iScan, localLevel));
		iCh = iScan;
	}
	else for (let iCh = to, iI = isolates.length; iCh > from;) {
		let sameDir = true, isNum = false;
		if (!iI || iCh > isolates[iI - 1].to) {
			let next = types[iCh - 1];
			if (next != ourType) {
				sameDir = false;
				isNum = next == 16;
			}
		}
		let recurse = !sameDir && ourType == 1 ? [] : null;
		let localLevel = sameDir ? level : level + 1;
		let iScan = iCh;
		run: for (;;) if (iI && iScan == isolates[iI - 1].to) {
			if (isNum) break run;
			let iso = isolates[--iI];
			if (!sameDir) for (let upto = iso.from, jI = iI;;) {
				if (upto == from) break run;
				if (jI && isolates[jI - 1].to == upto) upto = isolates[--jI].from;
				else if (types[upto - 1] == ourType) break run;
				else break;
			}
			if (recurse) recurse.push(iso);
			else {
				if (iso.to < iCh) order.push(new BidiSpan(iso.to, iCh, localLevel));
				computeSectionOrder(line, iso.direction == LTR != !(localLevel % 2) ? level + 1 : level, baseLevel, iso.inner, iso.from, iso.to, order);
				iCh = iso.from;
			}
			iScan = iso.from;
		} else if (iScan == from || (sameDir ? types[iScan - 1] != ourType : types[iScan - 1] == ourType)) break;
		else iScan--;
		if (recurse) emitSpans(line, iScan, iCh, level + 1, baseLevel, recurse, order);
		else if (iScan < iCh) order.push(new BidiSpan(iScan, iCh, localLevel));
		iCh = iScan;
	}
}
function computeSectionOrder(line, level, baseLevel, isolates, from, to, order) {
	let outerType = level % 2 ? 2 : 1;
	computeCharTypes(line, from, to, isolates, outerType);
	processBracketPairs(line, from, to, isolates, outerType);
	processNeutrals(from, to, isolates, outerType);
	emitSpans(line, from, to, level, baseLevel, isolates, order);
}
function computeOrder(line, direction, isolates) {
	if (!line) return [new BidiSpan(0, 0, direction == RTL ? 1 : 0)];
	if (direction == LTR && !isolates.length && !BidiRE.test(line)) return trivialOrder(line.length);
	if (isolates.length) while (line.length > types.length) types[types.length] = 256;
	let order = [], level = direction == LTR ? 0 : 1;
	computeSectionOrder(line, level, level, isolates, 0, line.length, order);
	return order;
}
function trivialOrder(length) {
	return [new BidiSpan(0, length, 0)];
}
function moveVisually(line, order, dir, start, forward) {
	var _a;
	if (!line.length) return null;
	let startIndex = start.head - line.from, spanI;
	if (start.head == line.from && start.assoc < 0) {
		if (!forward) return null;
		startIndex = order[spanI = 0].side(false, dir);
	} else if (start.head == line.to && start.assoc > 0) {
		if (forward) return null;
		startIndex = order[spanI = order.length - 1].side(true, dir);
	} else spanI = BidiSpan.find(order, startIndex, (_a = start.bidiLevel) !== null && _a !== void 0 ? _a : -1, start.assoc);
	let span = order[spanI], spanEnd = span.side(forward, dir);
	if (startIndex == spanEnd) {
		let nextI = spanI += forward ? 1 : -1;
		if (nextI < 0 || nextI >= order.length) return null;
		span = order[spanI = nextI];
		startIndex = span.side(!forward, dir);
		spanEnd = span.side(forward, dir);
	}
	let nextIndex = findClusterBreak(line.text, startIndex, span.forward(forward, dir));
	if (nextIndex < span.from || nextIndex > span.to) nextIndex = spanEnd;
	movedOver = line.text.slice(Math.min(startIndex, nextIndex), Math.max(startIndex, nextIndex));
	let nextSpan = spanI == (forward ? order.length - 1 : 0) ? null : order[spanI + (forward ? 1 : -1)];
	if (nextIndex == spanEnd) {
		if (!nextSpan) return forward ? EditorSelection.cursor(line.to, 1) : EditorSelection.cursor(line.from, -1);
		if (nextSpan.level + (forward ? 0 : 1) < span.level) return EditorSelection.cursor(nextSpan.side(!forward, dir) + line.from, nextSpan.forward(forward, dir) ? 1 : -1, nextSpan.level);
	}
	return EditorSelection.cursor(nextIndex + line.from, span.forward(forward, dir) ? -1 : 1, span.level);
}
function autoDirection(text, from, to) {
	for (let i = from; i < to; i++) {
		let type = charType(text.charCodeAt(i));
		if (type == 1) return LTR;
		if (type == 2 || type == 4) return RTL;
	}
}
/**
Log or report an unhandled exception in client code. Should
probably only be used by extension code that allows client code to
provide functions, and calls those functions in a context where an
exception can't be propagated to calling code in a reasonable way
(for example when in an event handler).

Either calls a handler registered with
[`EditorView.exceptionSink`](https://codemirror.net/6/docs/ref/#view.EditorView^exceptionSink),
`window.onerror`, if defined, or `console.error` (in which case
it'll pass `context`, when given, as first argument).
*/
function logException(state, exception, context) {
	let handler = state.facet(exceptionSink);
	if (handler.length) handler[0](exception);
	else if (window.onerror && window.onerror(String(exception), context, void 0, void 0, exception));
	else if (context) console.error(context + ":", exception);
	else console.error(exception);
}
function getIsolatedRanges(view, line) {
	let isolates = view.state.facet(bidiIsolatedRanges);
	if (!isolates.length) return isolates;
	let sets = isolates.map((i) => i instanceof Function ? i(view) : i);
	let result = [];
	RangeSet.spans(sets, line.from, line.to, {
		point() {},
		span(fromDoc, toDoc, active, open) {
			let from = fromDoc - line.from, to = toDoc - line.from;
			let level = result;
			for (let i = active.length - 1; i >= 0; i--, open--) {
				let direction = active[i].spec.bidiIsolate, update;
				if (open > 0 && level.length && (update = level[level.length - 1]).to == from && update.direction == direction) {
					update.to = to;
					level = update.inner;
				} else {
					let add = {
						from,
						to,
						direction,
						inner: []
					};
					level.push(add);
					level = add.inner;
				}
			}
		}
	});
	return resolveIsolates(line.text, result);
}
function resolveIsolates(text, isolates) {
	for (let i of isolates) {
		if (i.direction == null) {
			for (let pos = i.from, j = 0; pos < i.to; j++) {
				let nextInner = j < i.inner.length ? i.inner[j] : null;
				let dir = autoDirection(text, pos, nextInner ? nextInner.from : i.to);
				if (dir != null) {
					i.direction = dir;
					break;
				}
				if (!nextInner) break;
				pos = nextInner.to;
			}
			if (i.direction == null) i.direction = Direction.LTR;
		}
		resolveIsolates(text, i.inner);
	}
	return isolates;
}
function getCoveredMargins(view) {
	let margins = [];
	for (let f of view.state.facet(coveredMargins)) {
		let m = f(view);
		if (m) margins.push(m);
	}
	for (let f of view.state.facet(scrollMargins)) {
		let m = f(view);
		if (m) {
			let { win } = view;
			let left = 0, right = win.innerWidth, top = 0, bottom = win.innerHeight;
			if (view.viewState.scrollParent) {
				let rect = view.viewState.scrollParent.getBoundingClientRect();
				left = Math.max(rect.left, left);
				right = Math.min(rect.right, right);
				top = Math.max(rect.top, top);
				bottom = Math.min(rect.bottom, bottom);
			}
			let margin = { elt: view.dom };
			if (m.left != null) margin.left = left + m.left;
			if (m.right != null) margin.right = right - m.right;
			if (m.top != null) margin.top = top + m.top;
			if (m.bottom != null) margin.bottom = bottom - m.bottom;
			margins.push(margin);
		}
	}
	return margins;
}
function rm$1(dom) {
	let next = dom.nextSibling;
	dom.parentNode.removeChild(dom);
	return next;
}
function fallbackRect(tile) {
	let last = tile.dom.lastChild;
	if (!last) return tile.dom.getBoundingClientRect();
	let rects = clientRectsFor(last);
	return rects[rects.length - 1] || null;
}
function onSameLine(a, b) {
	let posA = a.coordsIn(0, 1), posB = b.coordsIn(0, 1);
	return posA && posB && posB.top < posA.bottom;
}
function hasContent(tile, requireText) {
	let scan = (tile) => {
		for (let ch of tile.children) if ((requireText ? ch.isText() : ch.length) || scan(ch)) return true;
		return false;
	};
	return scan(tile);
}
function widgetFlags(deco) {
	let flags = deco.isReplace ? (deco.startSide < 0 ? 64 : 0) | (deco.endSide > 0 ? 128 : 0) : deco.startSide > 0 ? 32 : 16;
	if (deco.block) flags |= 256;
	return flags;
}
function addLineDeco(value, deco) {
	let attrs = deco.spec.attributes, cls = deco.spec.class;
	if (!attrs && !cls) return value;
	if (!value) value = { class: "cm-line" };
	if (attrs) combineAttrs(attrs, value);
	if (cls) value.class += " " + cls;
	return value;
}
function getMarks(ptr) {
	let found = [];
	for (let i = ptr.parents.length; i > 1; i--) {
		let tile = i == ptr.parents.length ? ptr.tile : ptr.parents[i].tile;
		if (tile instanceof MarkTile) found.push(tile.mark);
	}
	return found;
}
function freeNode(node) {
	let tile = Tile.get(node);
	if (tile) tile.setDOM(node.cloneNode());
	return node;
}
function destroyDropped(tile, reused) {
	let r = reused === null || reused === void 0 ? void 0 : reused.get(tile);
	if (r != 1) {
		if (r == null) tile.destroy();
		for (let ch of tile.children) destroyDropped(ch, reused);
	}
}
function betweenUneditable(pos) {
	return isElt(pos.node) && pos.node.firstChild && (pos.offset == 0 || pos.node.childNodes[pos.offset - 1].contentEditable == "false") && (pos.offset == pos.node.childNodes.length || pos.node.childNodes[pos.offset].contentEditable == "false");
}
function findCompositionNode(view, headPos) {
	let sel = view.observer.selectionRange;
	if (!sel.focusNode) return null;
	let textBefore = textNodeBefore(sel.focusNode, sel.focusOffset);
	let textAfter = textNodeAfter(sel.focusNode, sel.focusOffset);
	let textNode = textBefore || textAfter;
	if (textAfter && textBefore && textAfter.node != textBefore.node) {
		let tileAfter = Tile.get(textAfter.node);
		if (!tileAfter || tileAfter.isText() && tileAfter.text != textAfter.node.nodeValue) textNode = textAfter;
		else if (view.docView.lastCompositionAfterCursor) {
			let tileBefore = Tile.get(textBefore.node);
			if (!(!tileBefore || tileBefore.isText() && tileBefore.text != textBefore.node.nodeValue)) textNode = textAfter;
		}
	}
	view.docView.lastCompositionAfterCursor = textNode != textBefore;
	if (!textNode) return null;
	let from = headPos - textNode.offset;
	return {
		from,
		to: from + textNode.node.nodeValue.length,
		node: textNode.node
	};
}
function findCompositionRange(view, changes, headPos) {
	let found = findCompositionNode(view, headPos);
	if (!found) return null;
	let { node: textNode, from, to } = found, text = textNode.nodeValue;
	if (/[\n\r]/.test(text)) return null;
	if (view.state.doc.sliceString(found.from, found.to) != text) return null;
	let inv = changes.invertedDesc;
	return {
		range: new ChangedRange(inv.mapPos(from), inv.mapPos(to), from, to),
		text: textNode
	};
}
function nextToUneditable(node, offset) {
	if (!isElt(node)) return 0;
	return (offset && node.childNodes[offset - 1].contentEditable == "false" ? 1 : 0) | (offset < node.childNodes.length && node.childNodes[offset].contentEditable == "false" ? 2 : 0);
}
function findChangedDeco(a, b, diff) {
	let comp = new DecorationComparator$1();
	RangeSet.compare(a, b, diff, comp);
	return comp.changes;
}
function findChangedWrappers(a, b, diff) {
	let comp = new WrapperComparator();
	RangeSet.compare(a, b, diff, comp);
	return comp.changes;
}
function inUneditable(node, inside) {
	for (let cur = node; cur && cur != inside; cur = cur.assignedSlot || cur.parentNode) if (isElt(cur) && cur.contentEditable == "false") return true;
	return false;
}
function touchesComposition(changes, composition) {
	let touched = false;
	if (composition) changes.iterChangedRanges((from, to) => {
		if (from < composition.to && to > composition.from) touched = true;
	});
	return touched;
}
function groupAt(state, pos, bias = 1) {
	let categorize = state.charCategorizer(pos);
	let line = state.doc.lineAt(pos), linePos = pos - line.from;
	if (line.length == 0) return EditorSelection.cursor(pos);
	if (linePos == 0) bias = 1;
	else if (linePos == line.length) bias = -1;
	let from = linePos, to = linePos;
	if (bias < 0) from = findClusterBreak(line.text, linePos, false);
	else to = findClusterBreak(line.text, linePos);
	let cat = categorize(line.text.slice(from, to));
	while (from > 0) {
		let prev = findClusterBreak(line.text, from, false);
		if (categorize(line.text.slice(prev, from)) != cat) break;
		from = prev;
	}
	while (to < line.length) {
		let next = findClusterBreak(line.text, to);
		if (categorize(line.text.slice(to, next)) != cat) break;
		to = next;
	}
	return EditorSelection.undirectionalRange(from + line.from, to + line.from);
}
function posAtCoordsImprecise(view, contentRect, block, x, y) {
	let into = Math.round((x - contentRect.left) * view.defaultCharacterWidth);
	if (view.lineWrapping && block.height > view.defaultLineHeight * 1.5) {
		let textHeight = view.viewState.heightOracle.textHeight;
		let line = Math.floor((y - block.top - (view.defaultLineHeight - textHeight) * .5) / textHeight);
		into += line * view.viewState.heightOracle.lineLength;
	}
	let content = view.state.sliceDoc(block.from, block.to);
	return block.from + findColumn$1(content, into, view.state.tabSize);
}
function blockAt(view, pos, side) {
	let line = view.lineBlockAt(pos);
	if (Array.isArray(line.type)) {
		let best;
		for (let l of line.type) {
			if (l.from > pos) break;
			if (l.to < pos) continue;
			if (l.from < pos && l.to > pos) return l;
			if (!best || l.type == BlockType.Text && (best.type != l.type || (side < 0 ? l.from < pos : l.to > pos))) best = l;
		}
		return best || line;
	}
	return line;
}
function moveToLineBoundary(view, start, forward, includeWrap) {
	let block = blockAt(view, start.head, start.assoc || -1);
	let coords = !includeWrap || block.type != BlockType.Text || !(view.lineWrapping || block.widgetLineBreaks) ? null : view.coordsAtPos(start.assoc < 0 && start.head > block.from ? start.head - 1 : start.head);
	if (coords) {
		let editorRect = view.dom.getBoundingClientRect();
		let direction = view.textDirectionAt(block.from);
		let pos = view.posAndSideAtCoords({
			x: forward == (direction == Direction.LTR) ? editorRect.right - 1 : editorRect.left + 1,
			y: (coords.top + coords.bottom) / 2
		});
		if (pos) return EditorSelection.cursor(pos.pos, pos.assoc);
	}
	return EditorSelection.cursor(forward ? block.to : block.from, forward ? 1 : -1);
}
function moveByChar(view, start, forward, by) {
	let line = view.state.doc.lineAt(start.head), spans = view.bidiSpans(line);
	let direction = view.textDirectionAt(line.from);
	for (let cur = start, check = null;;) {
		let next = moveVisually(line, spans, direction, cur, forward), char = movedOver;
		if (!next) {
			if (line.number == (forward ? view.state.doc.lines : 1)) return cur;
			char = "\n";
			line = view.state.doc.line(line.number + (forward ? 1 : -1));
			spans = view.bidiSpans(line);
			next = forward ? EditorSelection.cursor(line.from, -1) : EditorSelection.cursor(line.to, 1);
		}
		if (!check) {
			if (!by) return next;
			check = by(char);
		} else if (!check(char)) return cur;
		cur = next;
	}
}
function byGroup(view, pos, start) {
	let categorize = view.state.charCategorizer(pos);
	let cat = categorize(start);
	return (next) => {
		let nextCat = categorize(next);
		if (cat == CharCategory.Space) cat = nextCat;
		return cat == nextCat;
	};
}
function moveVertically(view, start, forward, distance) {
	let startPos = start.head, dir = forward ? 1 : -1;
	if (startPos == (forward ? view.state.doc.length : 0)) return EditorSelection.cursor(startPos, start.assoc);
	let goal = start.goalColumn, startY;
	let rect = view.contentDOM.getBoundingClientRect();
	let startCoords = view.coordsAtPos(startPos, start.assoc || ((start.empty ? forward : start.head == start.from) ? 1 : -1));
	let docTop = view.documentTop;
	if (startCoords) {
		if (goal == null) goal = startCoords.left - rect.left;
		startY = dir < 0 ? startCoords.top : startCoords.bottom;
	} else {
		let line = view.viewState.lineBlockAt(startPos);
		if (goal == null) goal = Math.min(rect.right - rect.left, view.defaultCharacterWidth * (startPos - line.from));
		startY = (dir < 0 ? line.top : line.bottom) + docTop;
	}
	let resolvedGoal = rect.left + goal;
	let halfText = view.viewState.heightOracle.textHeight >> 1, dist = distance !== null && distance !== void 0 ? distance : halfText;
	for (let scan = 0;; scan += halfText) {
		let y = startY + (dist + scan) * dir;
		let pos = posAtCoords(view, {
			x: resolvedGoal,
			y
		}, false, dir);
		if (forward ? y > rect.bottom : y < rect.top) return EditorSelection.cursor(pos.pos, pos.assoc);
		let posCoords = view.coordsAtPos(pos.pos, pos.assoc), mid = posCoords ? (posCoords.top + posCoords.bottom) / 2 : 0;
		if (!posCoords || (forward ? mid > startY : mid < startY)) return EditorSelection.cursor(pos.pos, pos.assoc, void 0, goal);
	}
}
function skipAtomicRanges(atoms, pos, bias) {
	for (;;) {
		let moved = 0;
		for (let set of atoms) set.between(pos - 1, pos + 1, (from, to, value) => {
			if (pos > from && pos < to) {
				let side = moved || bias || (pos - from < to - pos ? -1 : 1);
				pos = side < 0 ? from : to;
				moved = side;
			}
		});
		if (!moved) return pos;
	}
}
function skipAtomsForSelection(atoms, sel) {
	let ranges = null;
	for (let i = 0; i < sel.ranges.length; i++) {
		let range = sel.ranges[i], updated = null;
		if (range.empty) {
			let pos = skipAtomicRanges(atoms, range.from, 0);
			if (pos != range.from) updated = EditorSelection.cursor(pos, -1);
		} else {
			let from = skipAtomicRanges(atoms, range.from, -1);
			let to = skipAtomicRanges(atoms, range.to, 1);
			if (from != range.from || to != range.to) {
				if (range.undirectional) updated = EditorSelection.undirectionalRange(range.from, range.to);
				else updated = EditorSelection.range(range.from == range.anchor ? from : to, range.from == range.head ? from : to);
			}
		}
		if (updated) {
			if (!ranges) ranges = sel.ranges.slice();
			ranges[i] = updated;
		}
	}
	return ranges ? EditorSelection.create(ranges, sel.mainIndex) : sel;
}
function skipAtoms(view, oldPos, pos) {
	let newPos = skipAtomicRanges(view.state.facet(atomicRanges).map((f) => f(view)), pos.from, oldPos.head > pos.from ? -1 : 1);
	return newPos == pos.from ? pos : EditorSelection.cursor(newPos, newPos < pos.from ? 1 : -1);
}
function posAtCoords(view, coords, precise, scanY) {
	let content = view.contentDOM.getBoundingClientRect(), docTop = content.top + view.viewState.paddingTop;
	let { x, y } = coords, yOffset = y - docTop, block;
	for (;;) {
		if (yOffset < 0) return new PosAssoc(0, 1);
		if (yOffset > view.viewState.docHeight) return new PosAssoc(view.state.doc.length, -1);
		block = view.elementAtHeight(yOffset);
		if (scanY == null) break;
		if (block.type == BlockType.Text) {
			if (scanY < 0 ? block.to < view.viewport.from : block.from > view.viewport.to) break;
			let rect = view.docView.coordsAt(scanY < 0 ? block.from : block.to, scanY > 0 ? -1 : 1);
			if (rect && (scanY < 0 ? rect.top <= yOffset + docTop : rect.bottom >= yOffset + docTop)) break;
		}
		let halfLine = view.viewState.heightOracle.textHeight / 2;
		yOffset = scanY > 0 ? block.bottom + halfLine : block.top - halfLine;
	}
	if (view.viewport.from >= block.to || view.viewport.to <= block.from) {
		if (precise) return null;
		if (block.type == BlockType.Text) {
			let pos = posAtCoordsImprecise(view, content, block, x, y);
			return new PosAssoc(pos, pos == block.from ? 1 : -1);
		}
	}
	if (block.type != BlockType.Text) return yOffset < (block.top + block.bottom) / 2 ? new PosAssoc(block.from, 1) : new PosAssoc(block.to, -1);
	let line = view.docView.lineAt(block.from, 2);
	if (!line || line.length != block.length) line = view.docView.lineAt(block.from, -2);
	return new InlineCoordsScan(view, x, y, view.textDirectionAt(block.from)).scanTile(line, block.from);
}
function isAtEnd(parent, node, offset) {
	for (;;) {
		if (!node || offset < maxOffset(node)) return false;
		if (node == parent) return true;
		offset = domIndex(node) + 1;
		node = node.parentNode;
	}
}
function isEmptyToEnd(node, end) {
	let widgets;
	for (let cur = node.nextSibling; cur && node != end; cur = cur.nextSibling) {
		let tile = Tile.get(node);
		if (!(tile === null || tile === void 0 ? void 0 : tile.isWidget())) return false;
		if (tile) (widgets || (widgets = [])).push(tile);
	}
	if (widgets) for (let w of widgets) {
		let override = w.overrideDOMText;
		if (override === null || override === void 0 ? void 0 : override.length) return false;
	}
	return true;
}
function domBoundsFor(docTile, from, to) {
	let before = null, after = null;
	let scan = (tile, off) => {
		for (let i = 0; i < tile.children.length && !after; i++) {
			let next = tile.children[i], end = off + next.length;
			if (next.dom.parentNode == tile.dom) {
				if (end < from) before = next;
				else if (off > to) after = next;
				else if (off < from || end > to) scan(next, off);
			}
			off = end + next.breakAfter;
		}
	};
	scan(docTile, 0);
	return {
		from: before ? before.posAtEnd + before.breakAfter : 0,
		to: after ? after.posAtStart : docTile.length,
		startDOM: before ? before.dom : null,
		endDOM: after ? after.dom : null
	};
}
function applyDOMChange(view, domChange) {
	let change;
	let { newSel } = domChange, { state } = view, sel = state.selection.main;
	let lastKey = view.inputState.lastKeyTime > Date.now() - 100 ? view.inputState.lastKeyCode : -1;
	if (domChange.bounds) {
		let { from, to } = domChange.bounds;
		let preferredPos = sel.from, preferredSide = null;
		if (lastKey === 8 || browser.android && domChange.text.length < to - from) {
			preferredPos = sel.to;
			preferredSide = "end";
		}
		let cmp = state.doc.sliceString(from, to, LineBreakPlaceholder), selEnd, diff;
		if (!sel.empty && sel.from >= from && sel.to <= to && (domChange.typeOver || cmp != domChange.text) && cmp.slice(0, sel.from - from) == domChange.text.slice(0, sel.from - from) && cmp.slice(sel.to - from) == domChange.text.slice(selEnd = domChange.text.length - (cmp.length - (sel.to - from)))) change = {
			from: sel.from,
			to: sel.to,
			insert: Text.of(domChange.text.slice(sel.from - from, selEnd).split(LineBreakPlaceholder))
		};
		else if (diff = findDiff(cmp, domChange.text, preferredPos - from, preferredSide)) {
			if (browser.chrome && lastKey == 13 && diff.toB == diff.from + 2 && domChange.text.slice(diff.from, diff.toB) == "￿￿") diff.toB--;
			change = {
				from: from + diff.from,
				to: from + diff.toA,
				insert: Text.of(domChange.text.slice(diff.from, diff.toB).split(LineBreakPlaceholder))
			};
		}
	} else if (newSel && (!view.hasFocus && state.facet(editable) || sameSelPos(newSel, sel))) newSel = null;
	if (!change && !newSel) return false;
	if ((browser.mac || browser.android) && change && change.from == change.to && change.from == sel.head - 1 && /^\. ?$/.test(change.insert.toString()) && view.contentDOM.getAttribute("autocorrect") == "off") {
		if (newSel && change.insert.length == 2) newSel = EditorSelection.single(newSel.main.anchor - 1, newSel.main.head - 1);
		change = {
			from: change.from,
			to: change.to,
			insert: Text.of([change.insert.toString().replace(".", " ")])
		};
	} else if (state.doc.lineAt(sel.from).to < sel.to && view.docView.lineHasWidget(sel.to) && view.inputState.insertingTextAt > Date.now() - 50) change = {
		from: sel.from,
		to: sel.to,
		insert: state.toText(view.inputState.insertingText)
	};
	else if (browser.chrome && change && change.from == change.to && change.from == sel.head && change.insert.toString() == "\n " && view.lineWrapping) {
		if (newSel) newSel = EditorSelection.single(newSel.main.anchor - 1, newSel.main.head - 1);
		change = {
			from: sel.from,
			to: sel.to,
			insert: Text.of([" "])
		};
	}
	if (change) return applyDOMChangeInner(view, change, newSel, lastKey);
	else if (newSel && !sameSelPos(newSel, sel)) {
		let scrollIntoView = false, userEvent = "select";
		if (view.inputState.lastSelectionTime > Date.now() - 50) {
			if (view.inputState.lastSelectionOrigin == "select") scrollIntoView = true;
			userEvent = view.inputState.lastSelectionOrigin;
			if (userEvent == "select.pointer") newSel = skipAtomsForSelection(state.facet(atomicRanges).map((f) => f(view)), newSel);
		}
		view.dispatch({
			selection: newSel,
			scrollIntoView,
			userEvent
		});
		return true;
	} else return false;
}
function applyDOMChangeInner(view, change, newSel, lastKey = -1) {
	if (browser.ios && view.inputState.flushIOSKey(change)) return true;
	let sel = view.state.selection.main;
	if (browser.android && (change.to == sel.to && (change.from == sel.from || change.from == sel.from - 1 && view.state.sliceDoc(change.from, sel.from) == " ") && change.insert.length == 1 && change.insert.lines == 2 && dispatchKey(view.contentDOM, "Enter", 13) || (change.from == sel.from - 1 && change.to == sel.to && change.insert.length == 0 || lastKey == 8 && change.insert.length < change.to - change.from && change.to > sel.head) && dispatchKey(view.contentDOM, "Backspace", 8) || change.from == sel.from && change.to == sel.to + 1 && change.insert.length == 0 && dispatchKey(view.contentDOM, "Delete", 46))) return true;
	let text = change.insert.toString();
	if (view.inputState.composing >= 0) view.inputState.composing++;
	let defaultTr;
	let defaultInsert = () => defaultTr || (defaultTr = applyDefaultInsert(view, change, newSel));
	if (!view.state.facet(inputHandler).some((h) => h(view, change.from, change.to, text, defaultInsert))) view.dispatch(defaultInsert());
	return true;
}
function applyDefaultInsert(view, change, newSel) {
	let tr, startState = view.state, sel = startState.selection.main, inAtomic = -1;
	if (change.from == change.to && change.from < sel.from || change.from > sel.to) {
		let side = change.from < sel.from ? -1 : 1, pos = side < 0 ? sel.from : sel.to;
		let moved = skipAtomicRanges(startState.facet(atomicRanges).map((f) => f(view)), pos, side);
		if (change.from == moved) inAtomic = moved;
	}
	if (inAtomic > -1) tr = {
		changes: change,
		selection: EditorSelection.cursor(change.from + change.insert.length, -1)
	};
	else if (change.from >= sel.from && change.to <= sel.to && change.to - change.from >= (sel.to - sel.from) / 3 && (!newSel || newSel.main.empty && newSel.main.from == change.from + change.insert.length) && view.inputState.composing < 0) {
		let before = sel.from < change.from ? startState.sliceDoc(sel.from, change.from) : "";
		let after = sel.to > change.to ? startState.sliceDoc(change.to, sel.to) : "";
		tr = startState.replaceSelection(view.state.toText(before + change.insert.sliceString(0, void 0, view.state.lineBreak) + after));
	} else {
		let changes = startState.changes(change);
		let mainSel = newSel && newSel.main.to <= changes.newLength ? newSel.main : void 0;
		if (startState.selection.ranges.length > 1 && (view.inputState.composing >= 0 || view.inputState.compositionPendingChange) && change.to <= sel.to + 10 && change.to >= sel.to - 10) {
			let replaced = view.state.sliceDoc(change.from, change.to);
			let compositionRange, composition = newSel && findCompositionNode(view, newSel.main.head);
			if (composition) {
				let dLen = change.insert.length - (change.to - change.from);
				compositionRange = {
					from: composition.from,
					to: composition.to - dLen
				};
			} else compositionRange = view.state.doc.lineAt(sel.head);
			let offset = sel.to - change.to;
			tr = startState.changeByRange((range) => {
				if (range.from == sel.from && range.to == sel.to) return {
					changes,
					range: mainSel || range.map(changes)
				};
				let to = range.to - offset, from = to - replaced.length;
				if (view.state.sliceDoc(from, to) != replaced || to >= compositionRange.from && from <= compositionRange.to) return { range };
				let rangeChanges = startState.changes({
					from,
					to,
					insert: change.insert
				}), selOff = range.to - sel.to;
				return {
					changes: rangeChanges,
					range: !mainSel ? range.map(rangeChanges) : EditorSelection.range(Math.max(0, mainSel.anchor + selOff), Math.max(0, mainSel.head + selOff))
				};
			});
		} else tr = {
			changes,
			selection: mainSel && startState.selection.replaceRange(mainSel)
		};
	}
	let userEvent = "input.type";
	if (view.composing || view.inputState.compositionPendingChange && view.inputState.compositionEndedAt > Date.now() - 50) {
		view.inputState.compositionPendingChange = false;
		userEvent += ".compose";
		if (view.inputState.compositionFirstChange) {
			userEvent += ".start";
			view.inputState.compositionFirstChange = false;
		}
	}
	return startState.update(tr, {
		userEvent,
		scrollIntoView: true
	});
}
function findDiff(a, b, preferredPos, preferredSide) {
	let minLen = Math.min(a.length, b.length);
	let from = 0;
	while (from < minLen && a.charCodeAt(from) == b.charCodeAt(from)) from++;
	if (from == minLen && a.length == b.length) return null;
	let toA = a.length, toB = b.length;
	while (toA > 0 && toB > 0 && a.charCodeAt(toA - 1) == b.charCodeAt(toB - 1)) {
		toA--;
		toB--;
	}
	if (preferredSide == "end") {
		let adjust = Math.max(0, from - Math.min(toA, toB));
		preferredPos -= toA + adjust - from;
	}
	if (toA < from && a.length < b.length) {
		let move = preferredPos <= from && preferredPos >= toA ? from - preferredPos : 0;
		from -= move;
		toB = from + (toB - toA);
		toA = from;
	} else if (toB < from) {
		let move = preferredPos <= from && preferredPos >= toB ? from - preferredPos : 0;
		from -= move;
		toA = from + (toA - toB);
		toB = from;
	}
	return {
		from,
		toA,
		toB
	};
}
function selectionPoints(view) {
	let result = [];
	if (view.root.activeElement != view.contentDOM) return result;
	let { anchorNode, anchorOffset, focusNode, focusOffset } = view.observer.selectionRange;
	if (anchorNode) {
		result.push(new DOMPoint(anchorNode, anchorOffset));
		if (focusNode != anchorNode || focusOffset != anchorOffset) result.push(new DOMPoint(focusNode, focusOffset));
	}
	return result;
}
function selectionFromPoints(points, base) {
	if (points.length == 0) return null;
	let anchor = points[0].pos, head = points.length == 2 ? points[1].pos : anchor;
	return anchor < 0 || head < 0 ? null : anchor == head ? EditorSelection.create([EditorSelection.cursor(head + base, -1)]) : EditorSelection.single(anchor + base, head + base);
}
function sameSelPos(selection, range) {
	return range.head == selection.main.head && range.anchor == selection.main.anchor;
}
function iosVirtualKeyboardOpen(win) {
	if (!win.visualViewport) return false;
	return win.visualViewport.height * win.visualViewport.scale / win.document.documentElement.clientHeight < .85;
}
function bindHandler(plugin, handler) {
	return (view, event) => {
		try {
			return handler.call(plugin, event, view);
		} catch (e) {
			logException(view.state, e);
		}
	};
}
function computeHandlers(plugins) {
	let result = Object.create(null);
	function record(type) {
		return result[type] || (result[type] = {
			observers: [],
			handlers: []
		});
	}
	for (let plugin of plugins) {
		let spec = plugin.spec, handlers = spec && spec.plugin.domEventHandlers, observers = spec && spec.plugin.domEventObservers;
		if (handlers) for (let type in handlers) {
			let f = handlers[type];
			if (f) record(type).handlers.push(bindHandler(plugin.value, f));
		}
		if (observers) for (let type in observers) {
			let f = observers[type];
			if (f) record(type).observers.push(bindHandler(plugin.value, f));
		}
	}
	for (let type in handlers) record(type).handlers.push(handlers[type]);
	for (let type in observers) record(type).observers.push(observers[type]);
	return result;
}
function dragScrollSpeed(dist) {
	return Math.max(0, dist) * .7 + 8;
}
function dist(a, b) {
	return Math.max(Math.abs(a.clientX - b.clientX), Math.abs(a.clientY - b.clientY));
}
function addsSelectionRange(view, event) {
	let facet = view.state.facet(clickAddsSelectionRange);
	return facet.length ? facet[0](event) : browser.mac ? event.metaKey : event.ctrlKey;
}
function dragMovesSelection(view, event) {
	let facet = view.state.facet(dragMovesSelection$1);
	return facet.length ? facet[0](event) : browser.mac ? !event.altKey : !event.ctrlKey;
}
function isInPrimarySelection(view, event) {
	let { main } = view.state.selection;
	if (main.empty) return false;
	let sel = getSelection(view.root);
	if (!sel || sel.rangeCount == 0) return true;
	let rects = sel.getRangeAt(0).getClientRects();
	for (let i = 0; i < rects.length; i++) {
		let rect = rects[i];
		if (rect.left <= event.clientX && rect.right >= event.clientX && rect.top <= event.clientY && rect.bottom >= event.clientY) return true;
	}
	return false;
}
function eventBelongsToEditor(view, event) {
	if (!event.bubbles) return true;
	if (event.defaultPrevented) return false;
	for (let node = event.target, tile; node != view.contentDOM; node = node.parentNode) if (!node || node.nodeType == 11 || (tile = Tile.get(node)) && tile.isWidget() && !tile.isHidden && tile.widget.ignoreEvent(event)) return false;
	return true;
}
function capturePaste(view) {
	let parent = view.dom.parentNode;
	if (!parent) return;
	let target = parent.appendChild(document.createElement("textarea"));
	target.style.cssText = "position: fixed; left: -10000px; top: 10px";
	target.focus();
	setTimeout(() => {
		view.focus();
		target.remove();
		doPaste(view, target.value);
	}, 50);
}
function textFilter(state, facet, text) {
	for (let filter of state.facet(facet)) text = filter(text, state);
	return text;
}
function doPaste(view, input) {
	input = textFilter(view.state, clipboardInputFilter, input);
	let { state } = view, changes, i = 1, text = state.toText(input);
	let byLine = text.lines == state.selection.ranges.length;
	if (lastLinewiseCopy != null && state.selection.ranges.every((r) => r.empty) && lastLinewiseCopy == text.toString()) {
		let lastLine = -1;
		changes = state.changeByRange((range) => {
			let line = state.doc.lineAt(range.from);
			if (line.from == lastLine) return { range };
			lastLine = line.from;
			let insert = state.toText((byLine ? text.line(i++).text : input) + state.lineBreak);
			return {
				changes: {
					from: line.from,
					insert
				},
				range: EditorSelection.cursor(range.from + insert.length, -1)
			};
		});
	} else if (byLine) changes = state.changeByRange((range) => {
		let line = text.line(i++);
		return {
			changes: {
				from: range.from,
				to: range.to,
				insert: line.text
			},
			range: EditorSelection.cursor(range.from + line.length, -1)
		};
	});
	else changes = state.replaceSelection(text);
	view.dispatch(changes, {
		userEvent: "input.paste",
		scrollIntoView: true
	});
}
function rangeForClick(view, pos, bias, type) {
	if (type == 1) return EditorSelection.cursor(pos, bias);
	else if (type == 2) return groupAt(view.state, pos, bias);
	else {
		let visual = view.docView.lineAt(pos, bias), line = view.state.doc.lineAt(visual ? visual.posAtEnd : pos);
		let from = visual ? visual.posAtStart : line.from, to = visual ? visual.posAtEnd : line.to;
		if (to < view.state.doc.length && to == line.to) to++;
		return EditorSelection.undirectionalRange(from, to);
	}
}
function getClickType(event) {
	if (!BadMouseDetail) return event.detail;
	let last = lastMouseDown, lastTime = lastMouseDownTime;
	lastMouseDown = event;
	lastMouseDownTime = Date.now();
	return lastMouseDownCount = !last || lastTime > Date.now() - 400 && Math.abs(last.clientX - event.clientX) < 2 && Math.abs(last.clientY - event.clientY) < 2 ? (lastMouseDownCount + 1) % 3 : 1;
}
function basicMouseSelection(view, event) {
	let start = view.posAndSideAtCoords({
		x: event.clientX,
		y: event.clientY
	}, false), type = getClickType(event);
	let startSel = view.state.selection;
	return {
		update(update) {
			if (update.docChanged) {
				start.pos = update.changes.mapPos(start.pos);
				startSel = startSel.map(update.changes);
			}
		},
		get(event, extend, multiple) {
			let cur = view.posAndSideAtCoords({
				x: event.clientX,
				y: event.clientY
			}, false), removed;
			let range = rangeForClick(view, cur.pos, cur.assoc, type);
			if (start.pos != cur.pos && !extend) {
				let startRange = rangeForClick(view, start.pos, start.assoc, type);
				let from = Math.min(startRange.from, range.from), to = Math.max(startRange.to, range.to);
				range = from < range.from ? EditorSelection.range(from, to, range.assoc) : EditorSelection.range(to, from, range.assoc);
			}
			if (extend) return startSel.replaceRange(startSel.main.extend(range.from, range.to, range.assoc));
			else if (multiple && type == 1 && startSel.ranges.length > 1 && (removed = removeRangeAround(startSel, cur.pos))) return removed;
			else if (multiple) return startSel.addRange(range);
			else return EditorSelection.create([range]);
		}
	};
}
function removeRangeAround(sel, pos) {
	for (let i = 0; i < sel.ranges.length; i++) {
		let { from, to } = sel.ranges[i];
		if (from <= pos && to >= pos) return EditorSelection.create(sel.ranges.slice(0, i).concat(sel.ranges.slice(i + 1)), sel.mainIndex == i ? 0 : sel.mainIndex - (sel.mainIndex > i ? 1 : 0));
	}
	return null;
}
function dropText(view, event, text, direct) {
	text = textFilter(view.state, clipboardInputFilter, text);
	if (!text) return;
	let dropPos = view.posAtCoords({
		x: event.clientX,
		y: event.clientY
	}, false);
	let { draggedContent } = view.inputState;
	let del = direct && draggedContent && dragMovesSelection(view, event) ? {
		from: draggedContent.from,
		to: draggedContent.to
	} : null;
	let ins = {
		from: dropPos,
		insert: text
	};
	let changes = view.state.changes(del ? [del, ins] : ins);
	view.focus();
	view.dispatch({
		changes,
		selection: {
			anchor: changes.mapPos(dropPos, -1),
			head: changes.mapPos(dropPos, 1)
		},
		userEvent: del ? "move.drop" : "input.drop"
	});
	view.inputState.draggedContent = null;
}
function captureCopy(view, text) {
	let parent = view.dom.parentNode;
	if (!parent) return;
	let target = parent.appendChild(document.createElement("textarea"));
	target.style.cssText = "position: fixed; left: -10000px; top: 10px";
	target.value = text;
	target.focus();
	target.selectionEnd = text.length;
	target.selectionStart = 0;
	setTimeout(() => {
		target.remove();
		view.focus();
	}, 50);
}
function copiedRange(state) {
	let content = [], ranges = [], linewise = false;
	for (let range of state.selection.ranges) if (!range.empty) {
		content.push(state.sliceDoc(range.from, range.to));
		ranges.push(range);
	}
	if (!content.length) {
		let upto = -1;
		for (let { from } of state.selection.ranges) {
			let line = state.doc.lineAt(from);
			if (line.number > upto) {
				content.push(line.text);
				ranges.push({
					from: line.from,
					to: Math.min(state.doc.length, line.to + 1)
				});
			}
			upto = line.number;
		}
		linewise = true;
	}
	return {
		text: textFilter(state, clipboardOutputFilter, content.join(state.lineBreak)),
		ranges,
		linewise
	};
}
function focusChangeTransaction(state, focus) {
	let effects = [];
	for (let getEffect of state.facet(focusChangeEffect)) {
		let effect = getEffect(state, focus);
		if (effect) effects.push(effect);
	}
	return effects.length ? state.update({
		effects,
		annotations: isFocusChange.of(true)
	}) : null;
}
function updateForFocusChange(view) {
	setTimeout(() => {
		let focus = view.hasFocus;
		if (focus != view.inputState.notifiedFocused) {
			let tr = focusChangeTransaction(view.state, focus);
			if (tr) view.dispatch(tr);
			else view.update([]);
		}
	}, 10);
}
function firefoxCopyCutHack(doc) {
	if (!appliedFirefoxHack.has(doc)) {
		appliedFirefoxHack.add(doc);
		doc.addEventListener("copy", () => {});
		doc.addEventListener("cut", () => {});
	}
}
function clearHeightChangeFlag() {
	heightChangeFlag = false;
}
function replace(old, val) {
	if (old == val) return old;
	if (old.constructor != val.constructor) heightChangeFlag = true;
	return val;
}
function mergeGaps(nodes, around) {
	let before, after;
	if (nodes[around] == null && (before = nodes[around - 1]) instanceof HeightMapGap && (after = nodes[around + 1]) instanceof HeightMapGap) nodes.splice(around - 1, 3, new HeightMapGap(before.length + 1 + after.length));
}
function heightRelevantDecoChanges(a, b, diff) {
	let comp = new DecorationComparator();
	RangeSet.compare(a, b, diff, comp, 0);
	return comp.changes;
}
function visiblePixelRange(dom, paddingTop) {
	let rect = dom.getBoundingClientRect();
	let doc = dom.ownerDocument, win = doc.defaultView || window;
	let left = Math.max(0, rect.left), right = Math.min(win.innerWidth, rect.right);
	let top = Math.max(0, rect.top), bottom = Math.min(win.innerHeight, rect.bottom);
	for (let parent = dom.parentNode; parent && parent != doc.body;) if (isElt(parent)) {
		let style = window.getComputedStyle(parent);
		if ((parent.scrollHeight > parent.clientHeight || parent.scrollWidth > parent.clientWidth) && style.overflow != "visible") {
			let parentRect = parent.getBoundingClientRect();
			left = Math.max(left, parentRect.left);
			right = Math.min(right, parentRect.right);
			top = Math.max(top, parentRect.top);
			bottom = Math.min(parent == dom.parentNode ? win.innerHeight : bottom, parentRect.bottom);
		}
		parent = style.position == "absolute" || style.position == "fixed" ? parent.offsetParent : parent.parentNode;
	} else if (parent.nodeType == 11) parent = parent.host;
	else break;
	return {
		left: left - rect.left,
		right: Math.max(left, right) - rect.left,
		top: top - (rect.top + paddingTop),
		bottom: Math.max(top, bottom) - (rect.top + paddingTop)
	};
}
function inWindow(elt) {
	let rect = elt.getBoundingClientRect(), win = elt.ownerDocument.defaultView || window;
	return rect.left < win.innerWidth && rect.right > 0 && rect.top < win.innerHeight && rect.bottom > 0;
}
function fullPixelRange(dom, paddingTop) {
	let rect = dom.getBoundingClientRect();
	return {
		left: 0,
		right: rect.right - rect.left,
		top: paddingTop,
		bottom: rect.bottom - (rect.top + paddingTop)
	};
}
function lineStructure(from, to, stateDeco) {
	let ranges = [], pos = from, total = 0;
	RangeSet.spans(stateDeco, from, to, {
		span() {},
		point(from, to) {
			if (from > pos) {
				ranges.push({
					from: pos,
					to: from
				});
				total += from - pos;
			}
			pos = to;
		}
	}, 20);
	if (pos < to) {
		ranges.push({
			from: pos,
			to
		});
		total += to - pos;
	}
	return {
		total,
		ranges
	};
}
function findPosition({ total, ranges }, ratio) {
	if (ratio <= 0) return ranges[0].from;
	if (ratio >= 1) return ranges[ranges.length - 1].to;
	let dist = Math.floor(total * ratio);
	for (let i = 0;; i++) {
		let { from, to } = ranges[i], size = to - from;
		if (dist <= size) return from + dist;
		dist -= size;
	}
}
function findFraction(structure, pos) {
	let counted = 0;
	for (let { from, to } of structure.ranges) {
		if (pos <= to) {
			counted += pos - from;
			break;
		}
		counted += to - from;
	}
	return counted / structure.total;
}
function find(array, f) {
	for (let val of array) if (f(val)) return val;
}
function staticDeco(state) {
	let deco = state.facet(decorations).filter((d) => typeof d != "function");
	let outer = state.facet(outerDecorations).filter((d) => typeof d != "function");
	if (outer.length) deco.push(RangeSet.join(outer));
	return deco;
}
function scaleBlock(block, scaler) {
	if (scaler.scale == 1) return block;
	let bTop = scaler.toDOM(block.top), bBottom = scaler.toDOM(block.bottom);
	return new BlockInfo(block.from, block.length, bTop, bBottom - bTop, Array.isArray(block._content) ? block._content.map((b) => scaleBlock(b, scaler)) : block._content);
}
function buildTheme(main, spec, scopes) {
	return new StyleModule(spec, { finish(sel) {
		return /&/.test(sel) ? sel.replace(/&\w*/, (m) => {
			if (m == "&") return main;
			if (!scopes || !scopes[m]) throw new RangeError(`Unsupported selector: ${m}`);
			return scopes[m];
		}) : main + " " + sel;
	} });
}
function findChild(tile, dom, dir) {
	while (dom) {
		let curTile = Tile.get(dom);
		if (curTile && curTile.parent == tile) return curTile;
		let parent = dom.parentNode;
		dom = parent != tile.dom ? parent : dir > 0 ? dom.nextSibling : dom.previousSibling;
	}
	return null;
}
function buildSelectionRangeFromRange(view, range) {
	let anchorNode = range.startContainer, anchorOffset = range.startOffset;
	let focusNode = range.endContainer, focusOffset = range.endOffset;
	let curAnchor = view.docView.domAtPos(view.state.selection.main.anchor, 1);
	if (isEquivalentPosition(curAnchor.node, curAnchor.offset, focusNode, focusOffset)) [anchorNode, anchorOffset, focusNode, focusOffset] = [
		focusNode,
		focusOffset,
		anchorNode,
		anchorOffset
	];
	return {
		anchorNode,
		anchorOffset,
		focusNode,
		focusOffset
	};
}
function safariSelectionRangeHack(view, selection) {
	if (selection.getComposedRanges) {
		let range = selection.getComposedRanges(view.root)[0];
		if (range) return buildSelectionRangeFromRange(view, range);
	}
	let found = null;
	function read(event) {
		event.preventDefault();
		event.stopImmediatePropagation();
		found = event.getTargetRanges()[0];
	}
	view.contentDOM.addEventListener("beforeinput", read, true);
	view.dom.ownerDocument.execCommand("indent");
	view.contentDOM.removeEventListener("beforeinput", read, true);
	return found ? buildSelectionRangeFromRange(view, found) : null;
}
function attrsFromFacet(view, facet, base) {
	for (let sources = view.state.facet(facet), i = sources.length - 1; i >= 0; i--) {
		let source = sources[i], value = typeof source == "function" ? source(view) : source;
		if (value) combineAttrs(value, base);
	}
	return base;
}
function normalizeKeyName(name, platform) {
	const parts = name.split(/-(?!$)/);
	let result = parts[parts.length - 1];
	if (result == "Space") result = " ";
	let alt, ctrl, shift, meta;
	for (let i = 0; i < parts.length - 1; ++i) {
		const mod = parts[i];
		if (/^(cmd|meta|m)$/i.test(mod)) meta = true;
		else if (/^a(lt)?$/i.test(mod)) alt = true;
		else if (/^(c|ctrl|control)$/i.test(mod)) ctrl = true;
		else if (/^s(hift)?$/i.test(mod)) shift = true;
		else if (/^mod$/i.test(mod)) {
			if (platform == "mac") meta = true;
			else ctrl = true;
		} else throw new Error("Unrecognized modifier name: " + mod);
	}
	if (alt) result = "Alt-" + result;
	if (ctrl) result = "Ctrl-" + result;
	if (meta) result = "Meta-" + result;
	if (shift) result = "Shift-" + result;
	return result;
}
function modifiers(name, event, shift) {
	if (event.altKey) name = "Alt-" + name;
	if (event.ctrlKey) name = "Ctrl-" + name;
	if (event.metaKey) name = "Meta-" + name;
	if (shift !== false && event.shiftKey) name = "Shift-" + name;
	return name;
}
function getKeymap(state) {
	let bindings = state.facet(keymap);
	let map = Keymaps.get(bindings);
	if (!map) Keymaps.set(bindings, map = buildKeymap(bindings.reduce((a, b) => a.concat(b), [])));
	return map;
}
function buildKeymap(bindings, platform = currentPlatform) {
	let bound = Object.create(null);
	let isPrefix = Object.create(null);
	let checkPrefix = (name, is) => {
		let current = isPrefix[name];
		if (current == null) isPrefix[name] = is;
		else if (current != is) throw new Error("Key binding " + name + " is used both as a regular binding and as a multi-stroke prefix");
	};
	let add = (scope, key, command, preventDefault, stopPropagation) => {
		var _a, _b;
		let scopeObj = bound[scope] || (bound[scope] = Object.create(null));
		let parts = key.split(/ (?!$)/).map((k) => normalizeKeyName(k, platform));
		for (let i = 1; i < parts.length; i++) {
			let prefix = parts.slice(0, i).join(" ");
			checkPrefix(prefix, true);
			if (!scopeObj[prefix]) scopeObj[prefix] = {
				preventDefault: true,
				stopPropagation: false,
				run: [(view) => {
					let ourObj = storedPrefix = {
						view,
						prefix,
						scope
					};
					setTimeout(() => {
						if (storedPrefix == ourObj) storedPrefix = null;
					}, PrefixTimeout);
					return true;
				}]
			};
		}
		let full = parts.join(" ");
		checkPrefix(full, false);
		let binding = scopeObj[full] || (scopeObj[full] = {
			preventDefault: false,
			stopPropagation: false,
			run: ((_b = (_a = scopeObj._any) === null || _a === void 0 ? void 0 : _a.run) === null || _b === void 0 ? void 0 : _b.slice()) || []
		});
		if (command) binding.run.push(command);
		if (preventDefault) binding.preventDefault = true;
		if (stopPropagation) binding.stopPropagation = true;
	};
	for (let b of bindings) {
		let scopes = b.scope ? b.scope.split(" ") : ["editor"];
		if (b.any) for (let scope of scopes) {
			let scopeObj = bound[scope] || (bound[scope] = Object.create(null));
			if (!scopeObj._any) scopeObj._any = {
				preventDefault: false,
				stopPropagation: false,
				run: []
			};
			let { any } = b;
			for (let key in scopeObj) scopeObj[key].run.push((view) => any(view, currentKeyEvent));
		}
		let name = b[platform] || b.key;
		if (!name) continue;
		for (let scope of scopes) {
			add(scope, name, b.run, b.preventDefault, b.stopPropagation);
			if (b.shift) add(scope, "Shift-" + name, b.shift, b.preventDefault, b.stopPropagation);
		}
	}
	return bound;
}
function runHandlers(map, event, view, scope) {
	currentKeyEvent = event;
	let name = keyName(event);
	let charCode = codePointAt(name, 0), isChar = codePointSize(charCode) == name.length && name != " ";
	let prefix = "", handled = false, prevented = false, stopPropagation = false;
	if (storedPrefix && storedPrefix.view == view && storedPrefix.scope == scope) {
		prefix = storedPrefix.prefix + " ";
		if (modifierCodes.indexOf(event.keyCode) < 0) {
			prevented = true;
			storedPrefix = null;
		}
	}
	let ran = /* @__PURE__ */ new Set();
	let runFor = (binding) => {
		if (binding) {
			for (let cmd of binding.run) if (!ran.has(cmd)) {
				ran.add(cmd);
				if (cmd(view)) {
					if (binding.stopPropagation) stopPropagation = true;
					return true;
				}
			}
			if (binding.preventDefault) {
				if (binding.stopPropagation) stopPropagation = true;
				prevented = true;
			}
		}
		return false;
	};
	let scopeObj = map[scope], baseName, shiftName;
	if (scopeObj) {
		if (runFor(scopeObj[prefix + modifiers(name, event, !isChar)])) handled = true;
		else if (isChar && (event.altKey || event.metaKey || event.ctrlKey) && !(browser.windows && event.ctrlKey && event.altKey) && !(browser.mac && event.altKey && !(event.ctrlKey || event.metaKey)) && (baseName = base[event.keyCode]) && baseName != name) {
			if (runFor(scopeObj[prefix + modifiers(baseName, event, true)])) handled = true;
			else if (event.shiftKey && (shiftName = shift[event.keyCode]) != name && shiftName != baseName && runFor(scopeObj[prefix + modifiers(shiftName, event, false)])) handled = true;
		} else if (isChar && event.shiftKey && runFor(scopeObj[prefix + modifiers(name, event, true)])) handled = true;
		if (!handled && runFor(scopeObj._any)) handled = true;
	}
	if (prevented) handled = true;
	if (handled && stopPropagation) event.stopPropagation();
	currentKeyEvent = null;
	return handled;
}
function getBase(view) {
	let rect = view.scrollDOM.getBoundingClientRect();
	return {
		left: (view.textDirection == Direction.LTR ? rect.left : rect.right - view.scrollDOM.clientWidth * view.scaleX) - view.scrollDOM.scrollLeft * view.scaleX,
		top: rect.top - view.scrollDOM.scrollTop * view.scaleY
	};
}
function wrappedLine(view, pos, side, inside) {
	let coords = view.coordsAtPos(pos, side * 2);
	if (!coords) return inside;
	let editorRect = view.dom.getBoundingClientRect();
	let y = (coords.top + coords.bottom) / 2;
	let left = view.posAtCoords({
		x: editorRect.left + 1,
		y
	});
	let right = view.posAtCoords({
		x: editorRect.right - 1,
		y
	});
	if (left == null || right == null) return inside;
	return {
		from: Math.max(inside.from, Math.min(left, right)),
		to: Math.min(inside.to, Math.max(left, right))
	};
}
function rectanglesForRange(view, className, range) {
	if (range.to <= view.viewport.from || range.from >= view.viewport.to) return [];
	let from = Math.max(range.from, view.viewport.from), to = Math.min(range.to, view.viewport.to);
	let ltr = view.textDirection == Direction.LTR;
	let content = view.contentDOM, contentRect = content.getBoundingClientRect(), base = getBase(view);
	let lineElt = content.querySelector(".cm-line"), lineStyle = lineElt && window.getComputedStyle(lineElt);
	let leftSide = contentRect.left + (lineStyle ? parseInt(lineStyle.paddingLeft) + Math.min(0, parseInt(lineStyle.textIndent)) : 0);
	let rightSide = contentRect.right - (lineStyle ? parseInt(lineStyle.paddingRight) : 0);
	let startBlock = blockAt(view, from, 1), endBlock = blockAt(view, to, -1);
	let visualStart = startBlock.type == BlockType.Text ? startBlock : null;
	let visualEnd = endBlock.type == BlockType.Text ? endBlock : null;
	if (visualStart && (view.lineWrapping || startBlock.widgetLineBreaks)) visualStart = wrappedLine(view, from, 1, visualStart);
	if (visualEnd && (view.lineWrapping || endBlock.widgetLineBreaks)) visualEnd = wrappedLine(view, to, -1, visualEnd);
	if (visualStart && visualEnd && visualStart.from == visualEnd.from && visualStart.to == visualEnd.to) return pieces(drawForLine(range.from, range.to, visualStart));
	else {
		let top = visualStart ? drawForLine(range.from, null, visualStart) : drawForWidget(startBlock, false);
		let bottom = visualEnd ? drawForLine(null, range.to, visualEnd) : drawForWidget(endBlock, true);
		let between = [];
		if ((visualStart || startBlock).to < (visualEnd || endBlock).from - (visualStart && visualEnd ? 1 : 0) || startBlock.widgetLineBreaks > 1 && top.bottom + view.defaultLineHeight / 2 < bottom.top) between.push(piece(leftSide, top.bottom, rightSide, bottom.top));
		else if (top.bottom < bottom.top && view.elementAtHeight((top.bottom + bottom.top) / 2).type == BlockType.Text) top.bottom = bottom.top = (top.bottom + bottom.top) / 2;
		return pieces(top).concat(between).concat(pieces(bottom));
	}
	function piece(left, top, right, bottom) {
		return new RectangleMarker(className, left - base.left, top - base.top, Math.max(0, right - left), bottom - top);
	}
	function pieces({ top, bottom, horizontal }) {
		let pieces = [];
		for (let i = 0; i < horizontal.length; i += 2) pieces.push(piece(horizontal[i], top, horizontal[i + 1], bottom));
		return pieces;
	}
	function drawForLine(from, to, line) {
		let top = 1e9, bottom = -1e9, horizontal = [];
		function addSpan(from, fromOpen, to, toOpen, dir) {
			let fromCoords = view.coordsAtPos(from, from == line.to ? -2 : 2);
			let toCoords = view.coordsAtPos(to, to == line.from ? 2 : -2);
			if (!fromCoords || !toCoords) return;
			top = Math.min(fromCoords.top, toCoords.top, top);
			bottom = Math.max(fromCoords.bottom, toCoords.bottom, bottom);
			if (dir == Direction.LTR) horizontal.push(ltr && fromOpen ? leftSide : fromCoords.left, ltr && toOpen ? rightSide : toCoords.right);
			else horizontal.push(!ltr && toOpen ? leftSide : toCoords.left, !ltr && fromOpen ? rightSide : fromCoords.right);
		}
		let start = from !== null && from !== void 0 ? from : line.from, end = to !== null && to !== void 0 ? to : line.to;
		for (let r of view.visibleRanges) if (r.to > start && r.from < end) for (let pos = Math.max(r.from, start), endPos = Math.min(r.to, end);;) {
			let docLine = view.state.doc.lineAt(pos);
			for (let span of view.bidiSpans(docLine)) {
				let spanFrom = span.from + docLine.from, spanTo = span.to + docLine.from;
				if (spanFrom >= endPos) break;
				if (spanTo > pos) addSpan(Math.max(spanFrom, pos), from == null && spanFrom <= start, Math.min(spanTo, endPos), to == null && spanTo >= end, span.dir);
			}
			pos = docLine.to + 1;
			if (pos >= endPos) break;
		}
		if (horizontal.length == 0) addSpan(start, from == null, end, to == null, view.textDirection);
		return {
			top,
			bottom,
			horizontal
		};
	}
	function drawForWidget(block, top) {
		let y = contentRect.top + (top ? block.top : block.bottom);
		return {
			top: y,
			bottom: y,
			horizontal: []
		};
	}
}
function sameMarker(a, b) {
	return a.constructor == b.constructor && a.eq(b);
}
/**
Define a layer.
*/
function layer(config) {
	return [ViewPlugin.define((v) => new LayerView(v, config)), layerOrder.of(config)];
}
function iterMatches(doc, re, from, to, f) {
	re.lastIndex = 0;
	for (let cursor = doc.iterRange(from, to), pos = from, m; !cursor.next().done; pos += cursor.value.length) if (!cursor.lineBreak) while (m = re.exec(cursor.value)) f(pos + m.index, m);
}
function matchRanges(view, maxLength) {
	let visible = view.visibleRanges;
	if (visible.length == 1 && visible[0].from == view.viewport.from && visible[0].to == view.viewport.to) return visible;
	let result = [];
	for (let { from, to } of visible) {
		from = Math.max(view.state.doc.lineAt(from).from, from - maxLength);
		to = Math.min(view.state.doc.lineAt(to).to, to + maxLength);
		if (result.length && result[result.length - 1].to >= from) result[result.length - 1].to = to;
		else result.push({
			from,
			to
		});
	}
	return result;
}
function fixedRange(view) {
	let docElt = view.dom.ownerDocument.documentElement, width = docElt.clientWidth;
	let style = getComputedStyle(docElt);
	if (!/stable/.test(style.scrollbarGutter || "")) return {
		left: 0,
		right: width
	};
	let rect = docElt.getBoundingClientRect(), scrollX = view.win.scrollX;
	return {
		left: Math.max(0, rect.left + scrollX - parseFloat(style.marginLeft)),
		right: Math.min(width, rect.right + scrollX + parseFloat(style.marginRight))
	};
}
function windowSpace(view) {
	let { left, right } = fixedRange(view);
	return {
		top: 0,
		left,
		right,
		bottom: view.dom.ownerDocument.documentElement.clientHeight
	};
}
function setLeftStyle(elt, value) {
	let current = parseInt(elt.style.left, 10);
	if (isNaN(current) || Math.abs(value - current) > 1) elt.style.left = value + "px";
}
/**
Get the active tooltip view for a given tooltip, if available.
*/
function getTooltip(view, tooltip) {
	let plugin = view.plugin(tooltipPlugin);
	if (!plugin) return null;
	let found = plugin.manager.tooltips.indexOf(tooltip);
	return found < 0 ? null : plugin.manager.tooltipViews[found];
}
/**
Define an editor gutter. The order in which the gutters appear is
determined by their extension priority.
*/
function gutter(config) {
	return [gutters$1(), activeGutters.of({
		...defaults$1,
		...config
	})];
}
/**
The gutter-drawing plugin is automatically enabled when you add a
gutter, but you can use this function to explicitly configure it.

Unless `fixed` is explicitly set to `false`, the gutters are
fixed, meaning they don't scroll along with the content
horizontally (except on Internet Explorer, which doesn't support
CSS [`position:
sticky`](https://developer.mozilla.org/en-US/docs/Web/CSS/position#sticky)).
*/
function gutters$1(config) {
	let result = [gutterView];
	if (config && config.fixed === false) result.push(unfixGutters.of(true));
	return result;
}
function asArray(val) {
	return Array.isArray(val) ? val : [val];
}
function advanceCursor(cursor, collect, pos) {
	while (cursor.value && cursor.from <= pos) {
		if (cursor.from == pos) collect.push(cursor.value);
		cursor.next();
	}
}
function sameMarkers(a, b) {
	if (a.length != b.length) return false;
	for (let i = 0; i < a.length; i++) if (!a[i].compare(b[i])) return false;
	return true;
}
function formatNumber(view, number) {
	return view.state.facet(lineNumberConfig).formatNumber(number, view.state);
}
/**
Create a line number gutter extension.
*/
function lineNumbers(config = {}) {
	return [
		lineNumberConfig.of(config),
		gutters$1(),
		lineNumberGutter
	];
}
function maxLineNumber(lines) {
	let last = 9;
	while (last < lines) last = last * 10 + 9;
	return last;
}
var nav, doc, ie_edge, ie_upto10, ie_11up, ie, gecko, chrome, webkit, safari, ios, browser, noAttrs$1, WidgetType, BlockType, Decoration, MarkDecoration, LineDecoration, PointDecoration, BlockWrapper, isElt, isText, DOMSelectionState, preventScrollSupported, scratchRange, DOMPos, Direction, LTR, RTL, LowTypes, ArabicTypes, Brackets, BracketStack, BidiRE, BidiSpan, types, movedOver, clickAddsSelectionRange, dragMovesSelection$1, mouseSelectionStyle, exceptionSink, updateListener, inputHandler, focusChangeEffect, clipboardInputFilter, clipboardOutputFilter, perLineTextDirection, nativeSelectionHidden, scrollHandler, ScrollTarget, scrollIntoView$1, setEditContextFormatting, editable, nextPluginID, viewPlugin, ViewPlugin, PluginInstance, editorAttributes, contentAttributes, decorations, blockWrappers, outerDecorations, atomicRanges, bidiIsolatedRanges, scrollMargins, coveredMargins, styleModule, ChangedRange, ViewUpdate, noChildren, Tile, CompositeTile, DocTile, BlockWrapperTile, LineTile, MarkTile, TextTile, WidgetTile, WidgetBufferTile, TilePointer, OpenWrapper, TileBuilder, TextStream, buckets, TileCache, TileUpdate, lineBaseAttrs, NullWidget, BreakWidget, DocView, DecorationComparator$1, WrapperComparator, BlockGapWidget, PosAssoc, InlineCoordsScan, LineBreakPlaceholder, DOMReader, DOMPoint, DOMChange, InputState, PendingKeys, EmacsyPendingKeys, modifierCodes, dragScrollMargin, MouseSelection, handlers, observers, brokenClipboardAPI, BadMouseDetail, lastMouseDown, lastMouseDownCount, lastMouseDownTime, lastLinewiseCopy, isFocusChange, compositionEnd, appliedFirefoxHack, wrappingWhiteSpace, heightChangeFlag, HeightOracle, MeasuredHeights, BlockInfo, QueryType, Epsilon, HeightMap, SpaceDeco, HeightMapBlock, HeightMapText, HeightMapGap, HeightMapBranch, relevantWidgetHeight, NodeBuilder, DecorationComparator, LineGap, LineGapWidget, ViewState, Viewport, IdScaler, BigScaler, theme$1, darkTheme, baseThemeID, baseLightID, baseDarkID, lightDarkIDs, baseTheme$1$1, observeOptions, useCharData, DOMObserver, EditContextManager, EditorView, MaxBidiLine, BadMeasure, CachedOrder, currentPlatform, handleKeyEvents, keymap, Keymaps, storedPrefix, PrefixTimeout, currentKeyEvent, RectangleMarker, LayerView, layerOrder, drawMainRange, selectionBg, hideNativeSelection, MatchDecorator, UnicodeRegexpSupport, Outside, TooltipViewManager, tooltipConfig, knownHeight, tooltipPlugin, baseTheme$2, noOffset, showTooltip, GutterMarker, gutterLineClass, gutterWidgetClass, defaults$1, activeGutters, unfixGutters, gutterView, UpdateContext, SingleGutterView, GutterElement, lineNumberMarkers, lineNumberWidgetMarker, lineNumberConfig, NumberMarker, lineNumberGutter;
var init_dist$7 = __esmMin((() => {
	init_dist$9();
	init_style_mod();
	init_w3c_keyname();
	nav = typeof navigator != "undefined" ? navigator : {
		userAgent: "",
		vendor: "",
		platform: ""
	};
	doc = typeof document != "undefined" ? document : { documentElement: { style: {} } };
	ie_edge = /*@__PURE__*/ /Edge\/(\d+)/.exec(nav.userAgent);
	ie_upto10 = /*@__PURE__*/ /MSIE \d/.test(nav.userAgent);
	ie_11up = /*@__PURE__*/ /Trident\/(?:[7-9]|\d{2,})\..*rv:(\d+)/.exec(nav.userAgent);
	ie = !!(ie_upto10 || ie_11up || ie_edge);
	gecko = !ie && /*@__PURE__*/ /gecko\/(\d+)/i.test(nav.userAgent);
	chrome = !ie && /*@__PURE__*/ /Chrome\/(\d+)/.exec(nav.userAgent);
	webkit = "webkitFontSmoothing" in doc.documentElement.style;
	safari = !ie && /*@__PURE__*/ /Apple Computer/.test(nav.vendor);
	ios = safari && (/*@__PURE__*/ /Mobile\/\w+/.test(nav.userAgent) || nav.maxTouchPoints > 2);
	browser = {
		mac: ios || /*@__PURE__*/ /Mac/.test(nav.platform),
		windows: /*@__PURE__*/ /Win/.test(nav.platform),
		linux: /*@__PURE__*/ /Linux|X11/.test(nav.platform),
		ie,
		ie_version: ie_upto10 ? doc.documentMode || 6 : ie_11up ? +ie_11up[1] : ie_edge ? +ie_edge[1] : 0,
		gecko,
		gecko_version: gecko ? +(/*@__PURE__*/ /Firefox\/(\d+)/.exec(nav.userAgent) || [0, 0])[1] : 0,
		chrome: !!chrome,
		chrome_version: chrome ? +chrome[1] : 0,
		ios,
		android: /*@__PURE__*/ /Android\b/.test(nav.userAgent),
		webkit,
		webkit_version: webkit ? +(/*@__PURE__*/ /\bAppleWebKit\/(\d+)/.exec(nav.userAgent) || [0, 0])[1] : 0,
		safari,
		safari_version: safari ? +(/*@__PURE__*/ /\bVersion\/(\d+(\.\d+)?)/.exec(nav.userAgent) || [0, 0])[1] : 0,
		tabSize: doc.documentElement.style.tabSize != null ? "tab-size" : "-moz-tab-size"
	};
	noAttrs$1 = /*@__PURE__*/ Object.create(null);
	WidgetType = class {
		/**
		Compare this instance to another instance of the same type.
		(TypeScript can't express this, but only instances of the same
		specific class will be passed to this method.) This is used to
		avoid redrawing widgets when they are replaced by a new
		decoration of the same type. The default implementation just
		returns `false`, which will cause new instances of the widget to
		always be redrawn.
		*/
		eq(widget) {
			return false;
		}
		/**
		Update a DOM element created by a widget of the same type (but
		different, non-`eq` content) to reflect this widget. May return
		true to indicate that it could update, false to indicate it
		couldn't (in which case the widget will be redrawn). The default
		implementation just returns false.
		*/
		updateDOM(dom, view, from) {
			return false;
		}
		/**
		@internal
		*/
		compare(other) {
			return this == other || this.constructor == other.constructor && this.eq(other);
		}
		/**
		The estimated height this widget will have, to be used when
		estimating the height of content that hasn't been drawn. May
		return -1 to indicate you don't know. The default implementation
		returns -1.
		*/
		get estimatedHeight() {
			return -1;
		}
		/**
		For inline widgets that are displayed inline (as opposed to
		`inline-block`) and introduce line breaks (through `<br>` tags
		or textual newlines), this must indicate the amount of line
		breaks they introduce. Defaults to 0.
		*/
		get lineBreaks() {
			return 0;
		}
		/**
		Can be used to configure which kinds of events inside the widget
		should be ignored by the editor. The default is to ignore all
		events.
		*/
		ignoreEvent(event) {
			return true;
		}
		/**
		Override the way screen coordinates for positions at/in the
		widget are found. `pos` will be the offset into the widget, and
		`side` the side of the position that is being queried—less than
		zero for before, greater than zero for after, and zero for
		directly at that position.
		*/
		coordsAt(dom, pos, side) {
			return null;
		}
		/**
		@internal
		*/
		get isHidden() {
			return false;
		}
		/**
		@internal
		*/
		get editable() {
			return false;
		}
		/**
		This is called when the an instance of the widget is removed
		from the editor view.
		*/
		destroy(dom) {}
	};
	BlockType = /*@__PURE__*/ (function(BlockType) {
		/**
		A line of text.
		*/
		BlockType[BlockType["Text"] = 0] = "Text";
		/**
		A block widget associated with the position after it.
		*/
		BlockType[BlockType["WidgetBefore"] = 1] = "WidgetBefore";
		/**
		A block widget associated with the position before it.
		*/
		BlockType[BlockType["WidgetAfter"] = 2] = "WidgetAfter";
		/**
		A block widget [replacing](https://codemirror.net/6/docs/ref/#view.Decoration^replace) a range of content.
		*/
		BlockType[BlockType["WidgetRange"] = 3] = "WidgetRange";
		return BlockType;
	})(BlockType || (BlockType = {}));
	Decoration = class extends RangeValue {
		constructor(startSide, endSide, widget, spec) {
			super();
			this.startSide = startSide;
			this.endSide = endSide;
			this.widget = widget;
			this.spec = spec;
		}
		/**
		@internal
		*/
		get heightRelevant() {
			return false;
		}
		/**
		Create a mark decoration, which influences the styling of the
		content in its range. Nested mark decorations will cause nested
		DOM elements to be created. Nesting order is determined by
		precedence of the [facet](https://codemirror.net/6/docs/ref/#view.EditorView^decorations), with
		the higher-precedence decorations creating the inner DOM nodes.
		Such elements are split on line boundaries and on the boundaries
		of lower-precedence decorations.
		*/
		static mark(spec) {
			return new MarkDecoration(spec);
		}
		/**
		Create a widget decoration, which displays a DOM element at the
		given position.
		*/
		static widget(spec) {
			let side = Math.max(-1e4, Math.min(1e4, spec.side || 0)), block = !!spec.block;
			side += block && !spec.inlineOrder ? side > 0 ? 3e8 : -4e8 : side > 0 ? 1e8 : -1e8;
			return new PointDecoration(spec, side, side, block, spec.widget || null, false);
		}
		/**
		Create a replace decoration which replaces the given range with
		a widget, or simply hides it.
		*/
		static replace(spec) {
			let block = !!spec.block, startSide, endSide;
			if (spec.isBlockGap) {
				startSide = -5e8;
				endSide = 4e8;
			} else {
				let { start, end } = getInclusive(spec, block);
				startSide = (start ? block ? -3e8 : -1 : 5e8) - 1;
				endSide = (end ? block ? 2e8 : 1 : -6e8) + 1;
			}
			return new PointDecoration(spec, startSide, endSide, block, spec.widget || null, true);
		}
		/**
		Create a line decoration, which can add DOM attributes to the
		line starting at the given position.
		*/
		static line(spec) {
			return new LineDecoration(spec);
		}
		/**
		Build a [`DecorationSet`](https://codemirror.net/6/docs/ref/#view.DecorationSet) from the given
		decorated range or ranges. If the ranges aren't already sorted,
		pass `true` for `sort` to make the library sort them for you.
		*/
		static set(of, sort = false) {
			return RangeSet.of(of, sort);
		}
		/**
		@internal
		*/
		hasHeight() {
			return this.widget ? this.widget.estimatedHeight > -1 : false;
		}
	};
	/**
	The empty set of decorations.
	*/
	Decoration.none = RangeSet.empty;
	MarkDecoration = class MarkDecoration extends Decoration {
		constructor(spec) {
			let { start, end } = getInclusive(spec);
			super(start ? -1 : 5e8, end ? 1 : -6e8, null, spec);
			this.tagName = spec.tagName || "span";
			this.attrs = spec.class && spec.attributes ? combineAttrs(spec.attributes, { class: spec.class }) : spec.class ? { class: spec.class } : spec.attributes || noAttrs$1;
		}
		eq(other) {
			return this == other || other instanceof MarkDecoration && this.tagName == other.tagName && attrsEq(this.attrs, other.attrs);
		}
		range(from, to = from) {
			if (from >= to) throw new RangeError("Mark decorations may not be empty");
			return super.range(from, to);
		}
	};
	MarkDecoration.prototype.point = false;
	LineDecoration = class LineDecoration extends Decoration {
		constructor(spec) {
			super(-2e8, -2e8, null, spec);
		}
		eq(other) {
			return other instanceof LineDecoration && this.spec.class == other.spec.class && attrsEq(this.spec.attributes, other.spec.attributes);
		}
		range(from, to = from) {
			if (to != from) throw new RangeError("Line decoration ranges must be zero-length");
			return super.range(from, to);
		}
	};
	LineDecoration.prototype.mapMode = MapMode.TrackBefore;
	LineDecoration.prototype.point = true;
	PointDecoration = class PointDecoration extends Decoration {
		constructor(spec, startSide, endSide, block, widget, isReplace) {
			super(startSide, endSide, widget, spec);
			this.block = block;
			this.isReplace = isReplace;
			this.mapMode = !block ? MapMode.TrackDel : startSide <= 0 ? MapMode.TrackBefore : MapMode.TrackAfter;
		}
		get type() {
			return this.startSide != this.endSide ? BlockType.WidgetRange : this.startSide <= 0 ? BlockType.WidgetBefore : BlockType.WidgetAfter;
		}
		get heightRelevant() {
			return this.block || !!this.widget && (this.widget.estimatedHeight >= 5 || this.widget.lineBreaks > 0);
		}
		eq(other) {
			return other instanceof PointDecoration && widgetsEq(this.widget, other.widget) && this.block == other.block && this.startSide == other.startSide && this.endSide == other.endSide;
		}
		range(from, to = from) {
			if (this.isReplace && (from > to || from == to && this.startSide > 0 && this.endSide <= 0)) throw new RangeError("Invalid range for replacement decoration");
			if (!this.isReplace && to != from) throw new RangeError("Widget decorations can only have zero-length ranges");
			return super.range(from, to);
		}
	};
	PointDecoration.prototype.point = true;
	BlockWrapper = class BlockWrapper extends RangeValue {
		constructor(tagName, attributes, rank) {
			super();
			this.tagName = tagName;
			this.attributes = attributes;
			this.rank = rank;
		}
		eq(other) {
			return other == this || other instanceof BlockWrapper && this.tagName == other.tagName && attrsEq(this.attributes, other.attributes);
		}
		/**
		Create a block wrapper object with the given tag name and
		attributes.
		*/
		static create(spec) {
			return new BlockWrapper(spec.tagName, spec.attributes || noAttrs$1, spec.rank == null ? 50 : Math.max(0, Math.min(spec.rank, 100)));
		}
		/**
		Create a range set from the given block wrapper ranges.
		*/
		static set(of, sort = false) {
			return RangeSet.of(of, sort);
		}
	};
	BlockWrapper.prototype.startSide = BlockWrapper.prototype.endSide = -1;
	isElt = (node) => node.nodeType == 1;
	isText = (node) => node.nodeType == 3;
	DOMSelectionState = class {
		constructor() {
			this.anchorNode = null;
			this.anchorOffset = 0;
			this.focusNode = null;
			this.focusOffset = 0;
		}
		eq(domSel) {
			return this.anchorNode == domSel.anchorNode && this.anchorOffset == domSel.anchorOffset && this.focusNode == domSel.focusNode && this.focusOffset == domSel.focusOffset;
		}
		setRange(range) {
			let { anchorNode, focusNode } = range;
			this.set(anchorNode, Math.min(range.anchorOffset, anchorNode ? maxOffset(anchorNode) : 0), focusNode, Math.min(range.focusOffset, focusNode ? maxOffset(focusNode) : 0));
		}
		set(anchorNode, anchorOffset, focusNode, focusOffset) {
			this.anchorNode = anchorNode;
			this.anchorOffset = anchorOffset;
			this.focusNode = focusNode;
			this.focusOffset = focusOffset;
		}
	};
	preventScrollSupported = null;
	if (browser.safari && browser.safari_version >= 26) preventScrollSupported = false;
	;
	DOMPos = class DOMPos {
		constructor(node, offset, precise = true) {
			this.node = node;
			this.offset = offset;
			this.precise = precise;
		}
		static before(dom, precise) {
			return new DOMPos(dom.parentNode, domIndex(dom), precise);
		}
		static after(dom, precise) {
			return new DOMPos(dom.parentNode, domIndex(dom) + 1, precise);
		}
	};
	Direction = /*@__PURE__*/ (function(Direction) {
		/**
		Left-to-right.
		*/
		Direction[Direction["LTR"] = 0] = "LTR";
		/**
		Right-to-left.
		*/
		Direction[Direction["RTL"] = 1] = "RTL";
		return Direction;
	})(Direction || (Direction = {}));
	LTR = Direction.LTR;
	RTL = Direction.RTL;
	LowTypes = /*@__PURE__*/ dec("88888888888888888888888888888888888666888888787833333333337888888000000000000000000000000008888880000000000000000000000000088888888888888888888888888888888888887866668888088888663380888308888800000000000000000000000800000000000000000000000000000008");
	ArabicTypes = /*@__PURE__*/ dec("4444448826627288999999999992222222222222222222222222222222222222222222222229999999999999999999994444444444644222822222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222999999949999999229989999223333333333");
	Brackets = /*@__PURE__*/ Object.create(null);
	BracketStack = [];
	for (let p of [
		"()",
		"[]",
		"{}"
	]) {
		let l = /*@__PURE__*/ p.charCodeAt(0), r = /*@__PURE__*/ p.charCodeAt(1);
		Brackets[l] = r;
		Brackets[r] = -l;
	}
	BidiRE = /[\u0590-\u05f4\u0600-\u06ff\u0700-\u08ac\ufb50-\ufdff]/;
	BidiSpan = class {
		/**
		The direction of this span.
		*/
		get dir() {
			return this.level % 2 ? RTL : LTR;
		}
		/**
		@internal
		*/
		constructor(from, to, level) {
			this.from = from;
			this.to = to;
			this.level = level;
		}
		/**
		@internal
		*/
		side(end, dir) {
			return this.dir == dir == end ? this.to : this.from;
		}
		/**
		@internal
		*/
		forward(forward, dir) {
			return forward == (this.dir == dir);
		}
		/**
		@internal
		*/
		static find(order, index, level, assoc) {
			let maybe = -1;
			for (let i = 0; i < order.length; i++) {
				let span = order[i];
				if (span.from <= index && span.to >= index) {
					if (span.level == level) return i;
					if (maybe < 0 || (assoc != 0 ? assoc < 0 ? span.from < index : span.to > index : order[maybe].level > span.level)) maybe = i;
				}
			}
			if (maybe < 0) throw new RangeError("Index out of range");
			return maybe;
		}
	};
	types = [];
	movedOver = "";
	clickAddsSelectionRange = /*@__PURE__*/ Facet.define();
	dragMovesSelection$1 = /*@__PURE__*/ Facet.define();
	mouseSelectionStyle = /*@__PURE__*/ Facet.define();
	exceptionSink = /*@__PURE__*/ Facet.define();
	updateListener = /*@__PURE__*/ Facet.define();
	inputHandler = /*@__PURE__*/ Facet.define();
	focusChangeEffect = /*@__PURE__*/ Facet.define();
	clipboardInputFilter = /*@__PURE__*/ Facet.define();
	clipboardOutputFilter = /*@__PURE__*/ Facet.define();
	perLineTextDirection = /*@__PURE__*/ Facet.define({ combine: (values) => values.some((x) => x) });
	nativeSelectionHidden = /*@__PURE__*/ Facet.define({ combine: (values) => values.some((x) => x) });
	scrollHandler = /*@__PURE__*/ Facet.define();
	ScrollTarget = class ScrollTarget {
		constructor(range, y, x, yMargin, xMargin, isSnapshot = false) {
			this.range = range;
			this.y = y;
			this.x = x;
			this.yMargin = yMargin;
			this.xMargin = xMargin;
			this.isSnapshot = isSnapshot;
		}
		map(changes) {
			return changes.empty ? this : new ScrollTarget(this.range.map(changes), this.y, this.x, this.yMargin, this.xMargin, this.isSnapshot);
		}
		clip(state) {
			return this.range.to <= state.doc.length ? this : new ScrollTarget(EditorSelection.cursor(state.doc.length), this.y, this.x, this.yMargin, this.xMargin, this.isSnapshot);
		}
	};
	scrollIntoView$1 = /*@__PURE__*/ StateEffect.define({ map: (t, ch) => t.map(ch) });
	setEditContextFormatting = /*@__PURE__*/ StateEffect.define();
	editable = /*@__PURE__*/ Facet.define({ combine: (values) => values.length ? values[0] : true });
	nextPluginID = 0;
	viewPlugin = /*@__PURE__*/ Facet.define({ combine(plugins) {
		return plugins.filter((p, i) => {
			for (let j = 0; j < i; j++) if (plugins[j].plugin == p.plugin) return false;
			return true;
		});
	} });
	ViewPlugin = class ViewPlugin {
		constructor(id, create, domEventHandlers, domEventObservers, buildExtensions) {
			this.id = id;
			this.create = create;
			this.domEventHandlers = domEventHandlers;
			this.domEventObservers = domEventObservers;
			this.baseExtensions = buildExtensions(this);
			this.extension = this.baseExtensions.concat(viewPlugin.of({
				plugin: this,
				arg: void 0
			}));
		}
		/**
		Create an extension for this plugin with the given argument.
		*/
		of(arg) {
			return this.baseExtensions.concat(viewPlugin.of({
				plugin: this,
				arg
			}));
		}
		/**
		Define a plugin from a constructor function that creates the
		plugin's value, given an editor view.
		*/
		static define(create, spec) {
			const { eventHandlers, eventObservers, provide, decorations: deco } = spec || {};
			return new ViewPlugin(nextPluginID++, create, eventHandlers, eventObservers, (plugin) => {
				let ext = [];
				if (deco) ext.push(decorations.of((view) => {
					let pluginInst = view.plugin(plugin);
					return pluginInst ? deco(pluginInst) : Decoration.none;
				}));
				if (provide) ext.push(provide(plugin));
				return ext;
			});
		}
		/**
		Create a plugin for a class whose constructor takes a single
		editor view as argument.
		*/
		static fromClass(cls, spec) {
			return ViewPlugin.define((view, arg) => new cls(view, arg), spec);
		}
	};
	PluginInstance = class {
		constructor(spec) {
			this.spec = spec;
			this.mustUpdate = null;
			this.value = null;
		}
		get plugin() {
			return this.spec && this.spec.plugin;
		}
		update(view) {
			if (!this.value) {
				if (this.spec) try {
					this.value = this.spec.plugin.create(view, this.spec.arg);
				} catch (e) {
					logException(view.state, e, "CodeMirror plugin crashed");
					this.deactivate();
				}
			} else if (this.mustUpdate) {
				let update = this.mustUpdate;
				this.mustUpdate = null;
				if (this.value.update) try {
					this.value.update(update);
				} catch (e) {
					logException(update.state, e, "CodeMirror plugin crashed");
					if (this.value.destroy) try {
						this.value.destroy();
					} catch (_) {}
					this.deactivate();
				}
			}
			return this;
		}
		destroy(view) {
			var _a;
			if ((_a = this.value) === null || _a === void 0 ? void 0 : _a.destroy) try {
				this.value.destroy();
			} catch (e) {
				logException(view.state, e, "CodeMirror plugin crashed");
			}
		}
		deactivate() {
			this.spec = this.value = null;
		}
	};
	editorAttributes = /*@__PURE__*/ Facet.define();
	contentAttributes = /*@__PURE__*/ Facet.define();
	decorations = /*@__PURE__*/ Facet.define();
	blockWrappers = /*@__PURE__*/ Facet.define();
	outerDecorations = /*@__PURE__*/ Facet.define();
	atomicRanges = /*@__PURE__*/ Facet.define();
	bidiIsolatedRanges = /*@__PURE__*/ Facet.define();
	scrollMargins = /*@__PURE__*/ Facet.define();
	coveredMargins = /*@__PURE__*/ Facet.define();
	styleModule = /*@__PURE__*/ Facet.define();
	ChangedRange = class ChangedRange {
		constructor(fromA, toA, fromB, toB) {
			this.fromA = fromA;
			this.toA = toA;
			this.fromB = fromB;
			this.toB = toB;
		}
		join(other) {
			return new ChangedRange(Math.min(this.fromA, other.fromA), Math.max(this.toA, other.toA), Math.min(this.fromB, other.fromB), Math.max(this.toB, other.toB));
		}
		addToSet(set) {
			let i = set.length, me = this;
			for (; i > 0; i--) {
				let range = set[i - 1];
				if (range.fromA > me.toA) continue;
				if (range.toA < me.fromA) break;
				me = me.join(range);
				set.splice(i - 1, 1);
			}
			set.splice(i, 0, me);
			return set;
		}
		static extendWithRanges(diff, ranges) {
			if (ranges.length == 0) return diff;
			let result = [];
			for (let dI = 0, rI = 0, off = 0;;) {
				let nextD = dI < diff.length ? diff[dI].fromB : 1e9;
				let nextR = rI < ranges.length ? ranges[rI] : 1e9;
				let fromB = Math.min(nextD, nextR);
				if (fromB == 1e9) break;
				let fromA = fromB + off, toB = fromB, toA = fromA;
				for (;;) if (rI < ranges.length && ranges[rI] <= toB) {
					let end = ranges[rI + 1];
					rI += 2;
					toB = Math.max(toB, end);
					for (let i = dI; i < diff.length && diff[i].fromB <= toB; i++) off = diff[i].toA - diff[i].toB;
					toA = Math.max(toA, end + off);
				} else if (dI < diff.length && diff[dI].fromB <= toB) {
					let next = diff[dI++];
					toB = Math.max(toB, next.toB);
					toA = Math.max(toA, next.toA);
					off = next.toA - next.toB;
				} else break;
				result.push(new ChangedRange(fromA, toA, fromB, toB));
			}
			return result;
		}
	};
	ViewUpdate = class ViewUpdate {
		constructor(view, state, transactions) {
			this.view = view;
			this.state = state;
			this.transactions = transactions;
			/**
			@internal
			*/
			this.flags = 0;
			this.startState = view.state;
			this.changes = ChangeSet.empty(this.startState.doc.length);
			for (let tr of transactions) this.changes = this.changes.compose(tr.changes);
			let changedRanges = [];
			this.changes.iterChangedRanges((fromA, toA, fromB, toB) => changedRanges.push(new ChangedRange(fromA, toA, fromB, toB)));
			this.changedRanges = changedRanges;
		}
		/**
		@internal
		*/
		static create(view, state, transactions) {
			return new ViewUpdate(view, state, transactions);
		}
		/**
		Tells you whether the [viewport](https://codemirror.net/6/docs/ref/#view.EditorView.viewport) or
		[visible ranges](https://codemirror.net/6/docs/ref/#view.EditorView.visibleRanges) changed in this
		update.
		*/
		get viewportChanged() {
			return (this.flags & 4) > 0;
		}
		/**
		Returns true when
		[`viewportChanged`](https://codemirror.net/6/docs/ref/#view.ViewUpdate.viewportChanged) is true
		and the viewport change is not just the result of mapping it in
		response to document changes.
		*/
		get viewportMoved() {
			return (this.flags & 8) > 0;
		}
		/**
		Indicates whether the height of a block element in the editor
		changed in this update.
		*/
		get heightChanged() {
			return (this.flags & 2) > 0;
		}
		/**
		Returns true when the document was modified or the size of the
		editor, or elements within the editor, changed.
		*/
		get geometryChanged() {
			return this.docChanged || (this.flags & 18) > 0;
		}
		/**
		True when this update indicates a focus change.
		*/
		get focusChanged() {
			return (this.flags & 1) > 0;
		}
		/**
		Whether the document changed in this update.
		*/
		get docChanged() {
			return !this.changes.empty;
		}
		/**
		Whether the selection was explicitly set in this update.
		*/
		get selectionSet() {
			return this.transactions.some((tr) => tr.selection);
		}
		/**
		@internal
		*/
		get empty() {
			return this.flags == 0 && this.transactions.length == 0;
		}
	};
	noChildren = [];
	Tile = class {
		constructor(dom, length, flags = 0) {
			this.dom = dom;
			this.length = length;
			this.flags = flags;
			this.parent = null;
			dom.cmTile = this;
		}
		get breakAfter() {
			return this.flags & 1;
		}
		get children() {
			return noChildren;
		}
		isWidget() {
			return false;
		}
		get isHidden() {
			return false;
		}
		isComposite() {
			return false;
		}
		isLine() {
			return false;
		}
		isText() {
			return false;
		}
		isBlock() {
			return false;
		}
		get domAttrs() {
			return null;
		}
		sync(track) {
			this.flags |= 2;
			if (this.flags & 4) {
				this.flags &= -5;
				let attrs = this.domAttrs;
				if (attrs) setAttrs(this.dom, attrs);
			}
		}
		toString() {
			return this.constructor.name + (this.children.length ? `(${this.children})` : "") + (this.breakAfter ? "#" : "");
		}
		destroy() {
			this.parent = null;
		}
		setDOM(dom) {
			this.dom = dom;
			dom.cmTile = this;
		}
		get posAtStart() {
			return this.parent ? this.parent.posBefore(this) : 0;
		}
		get posAtEnd() {
			return this.posAtStart + this.length;
		}
		posBefore(tile, start = this.posAtStart) {
			let pos = start;
			for (let child of this.children) {
				if (child == tile) return pos;
				pos += child.length + child.breakAfter;
			}
			throw new RangeError("Invalid child in posBefore");
		}
		posAfter(tile) {
			return this.posBefore(tile) + tile.length;
		}
		covers(side) {
			return true;
		}
		coordsIn(pos, side, rtl) {
			return null;
		}
		domPosFor(off, side) {
			let index = domIndex(this.dom);
			let after = this.length ? off > 0 : side > 0;
			return new DOMPos(this.parent.dom, index + (after ? 1 : 0), off == 0 || off == this.length);
		}
		markDirty(attrs) {
			this.flags &= -3;
			if (attrs) this.flags |= 4;
			if (this.parent && this.parent.flags & 2) this.parent.markDirty(false);
		}
		get overrideDOMText() {
			return null;
		}
		get root() {
			for (let t = this; t; t = t.parent) if (t instanceof DocTile) return t;
			return null;
		}
		static get(dom) {
			return dom.cmTile;
		}
	};
	CompositeTile = class extends Tile {
		constructor(dom) {
			super(dom, 0);
			this._children = [];
		}
		isComposite() {
			return true;
		}
		get children() {
			return this._children;
		}
		get lastChild() {
			return this.children.length ? this.children[this.children.length - 1] : null;
		}
		append(child) {
			this.children.push(child);
			child.parent = this;
		}
		sync(track) {
			if (this.flags & 2) return;
			super.sync(track);
			let parent = this.dom, prev = null, next;
			let tracking = (track === null || track === void 0 ? void 0 : track.node) == parent ? track : null;
			let length = 0;
			for (let child of this.children) {
				child.sync(track);
				length += child.length + child.breakAfter;
				next = prev ? prev.nextSibling : parent.firstChild;
				if (tracking && next != child.dom) tracking.written = true;
				if (child.dom.parentNode == parent) while (next && next != child.dom) next = rm$1(next);
				else parent.insertBefore(child.dom, next);
				prev = child.dom;
			}
			next = prev ? prev.nextSibling : parent.firstChild;
			if (tracking && next) tracking.written = true;
			while (next) next = rm$1(next);
			this.length = length;
		}
	};
	DocTile = class extends CompositeTile {
		constructor(view, dom) {
			super(dom);
			this.view = view;
		}
		owns(tile) {
			for (; tile; tile = tile.parent) if (tile == this) return true;
			return false;
		}
		isBlock() {
			return true;
		}
		nearest(dom) {
			for (;;) {
				if (!dom) return null;
				let tile = Tile.get(dom);
				if (tile && this.owns(tile)) return tile;
				dom = dom.parentNode;
			}
		}
		blockTiles(f) {
			for (let stack = [], cur = this, i = 0, pos = 0;;) if (i == cur.children.length) {
				if (!stack.length) return;
				cur = cur.parent;
				if (cur.breakAfter) pos++;
				i = stack.pop();
			} else {
				let next = cur.children[i++];
				if (next instanceof BlockWrapperTile) {
					stack.push(i);
					cur = next;
					i = 0;
				} else {
					let end = pos + next.length;
					let result = f(next, pos);
					if (result !== void 0) return result;
					pos = end + next.breakAfter;
				}
			}
		}
		resolveBlock(pos, side) {
			let before, beforeOff = -1, after, afterOff = -1;
			this.blockTiles((tile, off) => {
				let end = off + tile.length;
				if (pos >= off && pos <= end) {
					if (tile.isWidget() && side >= -1 && side <= 1) {
						if (tile.flags & 32) return true;
						if (tile.flags & 16) before = void 0;
					}
					if ((off < pos || pos == end && (side < -1 ? tile.length : tile.covers(1))) && (!before || !tile.isWidget() && before.isWidget())) {
						before = tile;
						beforeOff = pos - off;
					}
					if ((end > pos || pos == off && (side > 1 ? tile.length : tile.covers(-1))) && (!after || !tile.isWidget() && after.isWidget())) {
						after = tile;
						afterOff = pos - off;
					}
				}
			});
			if (!before && !after) throw new Error("No tile at position " + pos);
			return before && side < 0 || !after ? {
				tile: before,
				offset: beforeOff
			} : {
				tile: after,
				offset: afterOff
			};
		}
	};
	BlockWrapperTile = class BlockWrapperTile extends CompositeTile {
		constructor(dom, wrapper) {
			super(dom);
			this.wrapper = wrapper;
		}
		isBlock() {
			return true;
		}
		covers(side) {
			if (!this.children.length) return false;
			return side < 0 ? this.children[0].covers(-1) : this.lastChild.covers(1);
		}
		get domAttrs() {
			return this.wrapper.attributes;
		}
		static of(wrapper, dom) {
			let tile = new BlockWrapperTile(dom || document.createElement(wrapper.tagName), wrapper);
			if (!dom) tile.flags |= 4;
			return tile;
		}
	};
	LineTile = class LineTile extends CompositeTile {
		constructor(dom, attrs) {
			super(dom);
			this.attrs = attrs;
		}
		isLine() {
			return true;
		}
		static start(attrs, dom, keepAttrs) {
			let line = new LineTile(dom || document.createElement("div"), attrs);
			if (!dom || !keepAttrs) line.flags |= 4;
			return line;
		}
		get domAttrs() {
			return this.attrs;
		}
		resolveInline(pos, side, forCoords = false) {
			let before = null, beforeOff = -1, after = null, afterOff = -1;
			function scan(tile, pos) {
				for (let i = 0, off = 0; i < tile.children.length && off <= pos; i++) {
					let child = tile.children[i], end = off + child.length;
					if (end >= pos) {
						if (child.isComposite()) scan(child, pos - off);
						else if ((!after || forCoords && after.isHidden && (side > 0 && !(after.flags & 32) || forCoords && onSameLine(after, child))) && (end > pos || child.flags & 32 && side <= 1)) {
							after = child;
							afterOff = pos - off;
						} else if (off < pos || child.flags & 16 && !(forCoords && child.isHidden) && side >= -1) {
							before = child;
							beforeOff = pos - off;
						}
					}
					off = end;
				}
			}
			scan(this, pos);
			let target = (side < 0 ? before : after) || before || after;
			return target ? {
				tile: target,
				offset: target == before ? beforeOff : afterOff
			} : null;
		}
		coordsIn(pos, side, rtl) {
			let found = this.resolveInline(pos, side, true);
			if (!found) return fallbackRect(this);
			return found.tile.coordsIn(Math.max(0, found.offset), side, rtl);
		}
		domIn(pos, side) {
			let found = this.resolveInline(pos, side);
			if (found) {
				let { tile, offset } = found;
				if (this.dom.contains(tile.dom)) {
					if (tile.isText()) return new DOMPos(tile.dom, Math.min(tile.dom.nodeValue.length, offset));
					return tile.domPosFor(offset, tile.flags & 16 ? 1 : tile.flags & 32 ? -1 : side);
				}
				let parent = found.tile.parent, saw = false;
				for (let ch of parent.children) {
					if (saw) return new DOMPos(ch.dom, 0);
					if (ch == found.tile) saw = true;
				}
			}
			return new DOMPos(this.dom, 0);
		}
	};
	MarkTile = class MarkTile extends CompositeTile {
		constructor(dom, mark) {
			super(dom);
			this.mark = mark;
		}
		get domAttrs() {
			return this.mark.attrs;
		}
		static of(mark, dom) {
			let tile = new MarkTile(dom || document.createElement(mark.tagName), mark);
			if (!dom) tile.flags |= 4;
			return tile;
		}
	};
	TextTile = class TextTile extends Tile {
		constructor(dom, text) {
			super(dom, text.length);
			this.text = text;
		}
		sync(track) {
			if (this.flags & 2) return;
			super.sync(track);
			if (this.dom.nodeValue != this.text) {
				if (track && track.node == this.dom) track.written = true;
				this.dom.nodeValue = this.text;
			}
		}
		isText() {
			return true;
		}
		toString() {
			return JSON.stringify(this.text);
		}
		coordsIn(pos, side, rtl) {
			let length = this.dom.nodeValue.length;
			if (pos > length) pos = length;
			let from = pos, to = pos, flatten = 0;
			if (pos == 0 && side < 0 || pos == length && side >= 0) {
				if (!(browser.chrome || browser.gecko)) {
					if (pos) {
						from--;
						flatten = 1;
					} else if (to < length) {
						to++;
						flatten = -1;
					}
				}
			} else if (side < 0) from--;
			else if (to < length) to++;
			let rects = textRange(this.dom, from, to).getClientRects();
			if (!rects.length) return null;
			let rect = rects[(flatten ? flatten < 0 : side >= 0) ? 0 : rects.length - 1];
			if (browser.safari && !flatten && rect.width == 0) rect = Array.prototype.find.call(rects, (r) => r.width) || rect;
			return rtl == null ? rect : flattenRect(rect, (flatten ? flatten > 0 : side < 0) == rtl);
		}
		static of(text, dom) {
			let tile = new TextTile(dom || document.createTextNode(text), text);
			if (!dom) tile.flags |= 2;
			return tile;
		}
	};
	WidgetTile = class WidgetTile extends Tile {
		constructor(dom, length, widget, flags) {
			super(dom, length, flags);
			this.widget = widget;
		}
		isWidget() {
			return true;
		}
		get isHidden() {
			return this.widget.isHidden;
		}
		covers(side) {
			if (this.flags & 48) return false;
			return (this.flags & (side < 0 ? 64 : 128)) > 0;
		}
		coordsIn(pos, side) {
			return this.coordsInWidget(pos, side, false);
		}
		coordsInWidget(pos, side, block) {
			let custom = this.widget.coordsAt(this.dom, pos, side);
			if (custom) return custom;
			if (block) return flattenRect(this.dom.getBoundingClientRect(), this.length ? pos == 0 : side <= 0);
			else {
				let rects = this.dom.getClientRects(), rect = null;
				if (!rects.length) return null;
				let fromBack = this.flags & 16 ? true : this.flags & 32 ? false : pos > 0;
				for (let i = fromBack ? rects.length - 1 : 0;; i += fromBack ? -1 : 1) {
					rect = rects[i];
					if (pos > 0 ? i == 0 : i == rects.length - 1 || rect.top < rect.bottom) break;
				}
				return flattenRect(rect, !fromBack);
			}
		}
		get overrideDOMText() {
			if (!this.length) return Text.empty;
			let { root } = this;
			if (!root) return Text.empty;
			let start = this.posAtStart;
			return root.view.state.doc.slice(start, start + this.length);
		}
		destroy() {
			super.destroy();
			this.widget.destroy(this.dom);
		}
		static of(widget, view, length, flags, dom) {
			if (!dom) {
				dom = widget.toDOM(view);
				if (!widget.editable) dom.contentEditable = "false";
			}
			return new WidgetTile(dom, length, widget, flags);
		}
	};
	WidgetBufferTile = class extends Tile {
		constructor(flags) {
			let img = document.createElement("img");
			img.className = "cm-widgetBuffer";
			img.setAttribute("aria-hidden", "true");
			super(img, 0, flags);
		}
		get isHidden() {
			return true;
		}
		get overrideDOMText() {
			return Text.empty;
		}
		coordsIn(pos, side, rtl) {
			let rect = this.dom.getBoundingClientRect();
			return rtl == null ? rect : flattenRect(rect, side > 0 == rtl);
		}
	};
	TilePointer = class {
		constructor(top) {
			this.index = 0;
			this.beforeBreak = false;
			this.parents = [];
			this.tile = top;
		}
		advance(dist, side, walker) {
			let { tile, index, beforeBreak, parents } = this;
			while (dist || side > 0) if (!tile.isComposite()) {
				let len = tile.length;
				if (index < len && dist) {
					let take = Math.min(dist, len - index);
					if (walker) walker.skip(tile, index, index + take);
					dist -= take;
					index += take;
				}
				if (index == len) {
					beforeBreak = !!tile.breakAfter;
					({tile, index} = parents.pop());
					index++;
				} else if (!dist) break;
			} else if (beforeBreak) {
				if (!dist) break;
				if (walker) walker.break();
				dist--;
				beforeBreak = false;
			} else if (index == tile.children.length) {
				if (!dist && !parents.length) break;
				if (walker) walker.leave(tile);
				beforeBreak = !!tile.breakAfter;
				({tile, index} = parents.pop());
				index++;
			} else {
				let next = tile.children[index], brk = next.breakAfter;
				if ((side > 0 ? next.length <= dist : next.length < dist) && (!walker || walker.skip(next, 0, next.length) !== false || !next.isComposite)) {
					beforeBreak = !!brk;
					index++;
					dist -= next.length;
				} else {
					parents.push({
						tile,
						index
					});
					tile = next;
					index = 0;
					if (walker && next.isComposite()) walker.enter(next);
				}
			}
			this.tile = tile;
			this.index = index;
			this.beforeBreak = beforeBreak;
			return this;
		}
		get root() {
			return this.parents.length ? this.parents[0].tile : this.tile;
		}
	};
	OpenWrapper = class {
		constructor(from, to, wrapper, rank) {
			this.from = from;
			this.to = to;
			this.wrapper = wrapper;
			this.rank = rank;
		}
	};
	TileBuilder = class {
		constructor(cache, root, blockWrappers) {
			this.cache = cache;
			this.root = root;
			this.blockWrappers = blockWrappers;
			this.curLine = null;
			this.lastBlock = null;
			this.afterWidget = null;
			this.pos = 0;
			this.wrappers = [];
			this.wrapperPos = 0;
		}
		addText(text, marks, openStart, tile) {
			var _a;
			this.flushBuffer();
			let parent = this.ensureMarks(marks, openStart);
			let prev = parent.lastChild;
			if (prev && prev.isText() && !(prev.flags & 8) && prev.length + text.length < 512) {
				this.cache.reused.set(prev, 2);
				let tile = parent.children[parent.children.length - 1] = new TextTile(prev.dom, prev.text + text);
				tile.parent = parent;
			} else parent.append(tile || TextTile.of(text, (_a = this.cache.find(TextTile)) === null || _a === void 0 ? void 0 : _a.dom));
			this.pos += text.length;
			this.afterWidget = null;
		}
		addComposition(composition, context) {
			let line = this.curLine;
			if (line.dom != context.line.dom) {
				line.setDOM(this.cache.reused.has(context.line) ? freeNode(context.line.dom) : context.line.dom);
				this.cache.reused.set(context.line, 2);
			}
			let head = line;
			for (let i = context.marks.length - 1; i >= 0; i--) {
				let mark = context.marks[i];
				let last = head.lastChild;
				if (last instanceof MarkTile && last.mark.eq(mark.mark)) {
					if (last.dom != mark.dom) last.setDOM(freeNode(mark.dom));
					head = last;
				} else {
					let { dom } = mark;
					if (this.cache.reused.get(mark)) {
						if (Tile.get(mark.dom)) dom = freeNode(mark.dom);
					}
					let nw = MarkTile.of(mark.mark, dom);
					head.append(nw);
					head = nw;
				}
				this.cache.reused.set(mark, 2);
			}
			let oldTile = Tile.get(composition.text);
			if (oldTile) this.cache.reused.set(oldTile, 2);
			let text = new TextTile(composition.text, composition.text.nodeValue);
			text.flags |= 8;
			this.pos = composition.range.toB;
			head.append(text);
		}
		addInlineWidget(widget, marks, openStart) {
			let noSpace = this.afterWidget && widget.flags & 48 && (this.afterWidget.flags & 48) == (widget.flags & 48);
			if (!noSpace) this.flushBuffer();
			let parent = this.ensureMarks(marks, openStart);
			if (!noSpace && !(widget.flags & 16)) parent.append(this.getBuffer(1));
			parent.append(widget);
			this.pos += widget.length;
			this.afterWidget = widget;
		}
		addMark(tile, marks, openStart) {
			this.flushBuffer();
			this.ensureMarks(marks, openStart).append(tile);
			this.pos += tile.length;
			this.afterWidget = null;
		}
		addBlockWidget(widget) {
			this.getBlockPos().append(widget);
			this.pos += widget.length;
			this.lastBlock = widget;
			this.endLine();
		}
		continueWidget(length) {
			let widget = this.afterWidget || this.lastBlock;
			widget.length += length;
			this.pos += length;
		}
		addLineStart(attrs, dom) {
			var _a;
			if (!attrs) attrs = lineBaseAttrs;
			let tile = LineTile.start(attrs, dom || ((_a = this.cache.find(LineTile)) === null || _a === void 0 ? void 0 : _a.dom), !!dom);
			this.getBlockPos().append(this.lastBlock = this.curLine = tile);
		}
		addLine(tile) {
			this.getBlockPos().append(tile);
			this.pos += tile.length;
			this.lastBlock = tile;
			this.endLine();
		}
		addBreak() {
			this.lastBlock.flags |= 1;
			this.endLine();
			this.pos++;
		}
		addLineStartIfNotCovered(attrs) {
			if (!this.blockPosCovered()) this.addLineStart(attrs);
		}
		ensureLine(attrs) {
			if (!this.curLine) this.addLineStart(attrs);
		}
		ensureMarks(marks, openStart) {
			var _a;
			let parent = this.curLine;
			for (let i = marks.length - 1; i >= 0; i--) {
				let mark = marks[i], last;
				if (openStart > 0 && (last = parent.lastChild) && last instanceof MarkTile && last.mark.eq(mark)) {
					parent = last;
					openStart--;
				} else {
					let tile = MarkTile.of(mark, (_a = this.cache.find(MarkTile, (m) => m.mark.eq(mark))) === null || _a === void 0 ? void 0 : _a.dom);
					parent.append(tile);
					parent = tile;
					openStart = 0;
				}
			}
			return parent;
		}
		endLine() {
			if (this.curLine) {
				this.flushBuffer();
				let last = this.curLine.lastChild;
				if (!last || !hasContent(this.curLine, false) || last.dom.nodeName != "BR" && last.isWidget() && !(browser.ios && hasContent(this.curLine, true))) this.curLine.append(this.cache.findWidget(BreakWidget, 0, 32) || new WidgetTile(BreakWidget.toDOM(), 0, BreakWidget, 32));
				this.curLine = this.afterWidget = null;
			}
		}
		updateBlockWrappers() {
			if (this.wrapperPos > this.pos + 1e4) {
				this.blockWrappers.goto(this.pos);
				this.wrappers.length = 0;
			}
			for (let i = this.wrappers.length - 1; i >= 0; i--) if (this.wrappers[i].to < this.pos) this.wrappers.splice(i, 1);
			for (let cur = this.blockWrappers; cur.value && cur.from <= this.pos; cur.next()) if (cur.to >= this.pos) {
				let rank = cur.rank * 102 + cur.value.rank;
				let wrap = new OpenWrapper(cur.from, cur.to, cur.value, rank), i = this.wrappers.length;
				while (i > 0 && (this.wrappers[i - 1].rank - wrap.rank || this.wrappers[i - 1].to - wrap.to) < 0) i--;
				this.wrappers.splice(i, 0, wrap);
			}
			this.wrapperPos = this.pos;
		}
		getBlockPos() {
			var _a;
			this.updateBlockWrappers();
			let parent = this.root;
			for (let wrap of this.wrappers) {
				let last = parent.lastChild;
				if (wrap.from < this.pos && last instanceof BlockWrapperTile && last.wrapper.eq(wrap.wrapper)) parent = last;
				else {
					let tile = BlockWrapperTile.of(wrap.wrapper, (_a = this.cache.find(BlockWrapperTile, (t) => t.wrapper.eq(wrap.wrapper))) === null || _a === void 0 ? void 0 : _a.dom);
					parent.append(tile);
					parent = tile;
				}
			}
			return parent;
		}
		blockPosCovered() {
			let last = this.lastBlock;
			return last != null && !last.breakAfter && (!last.isWidget() || (last.flags & 160) > 0);
		}
		getBuffer(side) {
			let flags = 2 | (side < 0 ? 16 : 32);
			let found = this.cache.find(WidgetBufferTile, void 0, 1);
			if (found) found.flags = flags;
			return found || new WidgetBufferTile(flags);
		}
		flushBuffer() {
			if (this.afterWidget && !(this.afterWidget.flags & 32)) {
				this.afterWidget.parent.append(this.getBuffer(-1));
				this.afterWidget = null;
			}
		}
	};
	TextStream = class {
		constructor(doc) {
			this.skipCount = 0;
			this.text = "";
			this.textOff = 0;
			this.cursor = doc.iter();
		}
		skip(len) {
			if (this.textOff + len <= this.text.length) this.textOff += len;
			else {
				this.skipCount += len - (this.text.length - this.textOff);
				this.text = "";
				this.textOff = 0;
			}
		}
		next(maxLen) {
			if (this.textOff == this.text.length) {
				let { value, lineBreak, done } = this.cursor.next(this.skipCount);
				this.skipCount = 0;
				if (done) throw new Error("Ran out of text content when drawing inline views");
				this.text = value;
				let len = this.textOff = Math.min(maxLen, value.length);
				return lineBreak ? null : value.slice(0, len);
			}
			let end = Math.min(this.text.length, this.textOff + maxLen);
			let chars = this.text.slice(this.textOff, end);
			this.textOff = end;
			return chars;
		}
	};
	buckets = [
		WidgetTile,
		LineTile,
		TextTile,
		MarkTile,
		WidgetBufferTile,
		BlockWrapperTile,
		DocTile
	];
	for (let i = 0; i < buckets.length; i++) buckets[i].bucket = i;
	TileCache = class {
		constructor(view) {
			this.view = view;
			this.buckets = buckets.map(() => []);
			this.index = buckets.map(() => 0);
			this.reused = /* @__PURE__ */ new Map();
			this.dir = 1;
		}
		add(tile) {
			let i = tile.constructor.bucket, bucket = this.buckets[i];
			if (bucket.length < 6) bucket.push(tile);
			else bucket[this.index[i] = (this.index[i] + 1) % 6] = tile;
		}
		find(cls, test, type = 2) {
			let i = cls.bucket;
			let bucket = this.buckets[i], off = this.index[i];
			let [start, end, step] = this.dir > 0 ? [
				0,
				bucket.length,
				1
			] : [
				bucket.length - 1,
				-1,
				-1
			];
			for (let j = start; j != end; j += step) {
				let index = (j + off) % bucket.length, tile = bucket[index];
				if ((!test || test(tile)) && !this.reused.has(tile)) {
					bucket.splice(index, 1);
					if (index < off) this.index[i]--;
					this.reused.set(tile, type);
					return tile;
				}
			}
			return null;
		}
		findWidget(widget, length, flags) {
			let widgets = this.buckets[0];
			if (widgets.length) for (let i = 0, pass = 0;; i++) {
				if (i == widgets.length) {
					if (pass) return null;
					pass = 1;
					i = 0;
				}
				let tile = widgets[i];
				if (!this.reused.has(tile) && (pass == 0 ? tile.widget.compare(widget) : tile.widget.constructor == widget.constructor && widget.updateDOM(tile.dom, this.view, tile.widget))) {
					widgets.splice(i, 1);
					if (i < this.index[0]) this.index[0]--;
					if (tile.widget == widget && tile.length == length && (tile.flags & 497) == flags) {
						this.reused.set(tile, 1);
						return tile;
					} else {
						this.reused.set(tile, 2);
						return new WidgetTile(tile.dom, length, widget, tile.flags & -498 | flags);
					}
				}
			}
		}
		reuse(tile) {
			this.reused.set(tile, 1);
			return tile;
		}
		maybeReuse(tile, type = 2) {
			if (this.reused.has(tile)) return void 0;
			this.reused.set(tile, type);
			return tile.dom;
		}
		clear() {
			for (let i = 0; i < this.buckets.length; i++) this.buckets[i].length = this.index[i] = 0;
		}
	};
	TileUpdate = class {
		constructor(view, old, blockWrappers, decorations, disallowBlockEffectsFor) {
			this.view = view;
			this.decorations = decorations;
			this.disallowBlockEffectsFor = disallowBlockEffectsFor;
			this.openWidget = false;
			this.openMarks = 0;
			this.cache = new TileCache(view);
			this.text = new TextStream(view.state.doc);
			this.builder = new TileBuilder(this.cache, new DocTile(view, view.contentDOM), RangeSet.iter(blockWrappers));
			this.cache.reused.set(old, 2);
			this.old = new TilePointer(old);
			this.reuseWalker = {
				skip: (tile, from, to) => {
					this.cache.add(tile);
					if (tile.isComposite()) return false;
				},
				enter: (tile) => this.cache.add(tile),
				leave: () => {},
				break: () => {}
			};
		}
		run(changes, composition) {
			let compositionContext = composition && this.getCompositionContext(composition.text);
			for (let posA = 0, posB = 0, i = 0;;) {
				let next = i < changes.length ? changes[i++] : null;
				let skipA = next ? next.fromA : this.old.root.length;
				if (skipA > posA) {
					let len = skipA - posA;
					this.cache.dir = -1;
					this.preserve(len, !i, !next);
					this.cache.dir = 1;
					posA = skipA;
					posB += len;
				}
				if (!next) break;
				if (composition && next.fromA <= composition.range.fromA && next.toA >= composition.range.toA) {
					this.forward(next.fromA, composition.range.fromA, composition.range.fromA < composition.range.toA ? 1 : -1);
					this.emit(posB, composition.range.fromB);
					this.builder.flushBuffer();
					this.cache.clear();
					this.builder.addComposition(composition, compositionContext);
					this.text.skip(composition.range.toB - composition.range.fromB);
					this.forward(composition.range.fromA, next.toA);
					this.emit(composition.range.toB, next.toB);
				} else {
					this.forward(next.fromA, next.toA);
					this.emit(posB, next.toB);
				}
				posB = next.toB;
				posA = next.toA;
			}
			if (this.builder.curLine) this.builder.endLine();
			return this.builder.root;
		}
		preserve(length, incStart, incEnd) {
			let activeMarks = getMarks(this.old), openMarks = this.openMarks;
			this.old.advance(length, incEnd ? 1 : -1, {
				skip: (tile, from, to) => {
					if (tile.isWidget()) {
						if (this.openWidget) this.builder.continueWidget(to - from);
						else {
							let widget = to > 0 || from < tile.length ? WidgetTile.of(tile.widget, this.view, to - from, tile.flags & 496, this.cache.maybeReuse(tile)) : this.cache.reuse(tile);
							if (widget.flags & 256) {
								widget.flags &= -2;
								this.builder.addBlockWidget(widget);
							} else {
								this.builder.ensureLine(null);
								this.builder.addInlineWidget(widget, activeMarks, openMarks);
								openMarks = activeMarks.length;
							}
						}
					} else if (tile.isText()) {
						this.builder.ensureLine(null);
						if (!from && to == tile.length && !this.cache.reused.has(tile)) this.builder.addText(tile.text, activeMarks, openMarks, this.cache.reuse(tile));
						else {
							this.cache.add(tile);
							this.builder.addText(tile.text.slice(from, to), activeMarks, openMarks);
						}
						openMarks = activeMarks.length;
					} else if (tile.isLine()) {
						tile.flags &= -2;
						this.cache.reused.set(tile, 1);
						this.builder.addLine(tile);
					} else if (tile instanceof WidgetBufferTile) this.cache.add(tile);
					else if (tile instanceof MarkTile) {
						this.builder.ensureLine(null);
						this.builder.addMark(tile, activeMarks, openMarks);
						this.cache.reused.set(tile, 1);
						openMarks = activeMarks.length;
					} else return false;
					this.openWidget = false;
				},
				enter: (tile) => {
					if (tile.isLine()) this.builder.addLineStart(tile.attrs, this.cache.maybeReuse(tile));
					else {
						this.cache.add(tile);
						if (tile instanceof MarkTile) activeMarks.unshift(tile.mark);
					}
					this.openWidget = false;
				},
				leave: (tile) => {
					if (tile.isLine()) {
						if (activeMarks.length) activeMarks.length = openMarks = 0;
					} else if (tile instanceof MarkTile) {
						activeMarks.shift();
						openMarks = Math.min(openMarks, activeMarks.length);
					}
				},
				break: () => {
					this.builder.addBreak();
					this.openWidget = false;
				}
			});
			this.text.skip(length);
		}
		emit(from, to) {
			let pendingLineAttrs = null;
			let b = this.builder, markCount = -1;
			let openEnd = RangeSet.spans(this.decorations, from, to, {
				point: (from, to, deco, active, openStart, index) => {
					if (deco instanceof PointDecoration) {
						if (this.disallowBlockEffectsFor[index]) {
							if (deco.block) throw new RangeError("Block decorations may not be specified via plugins");
							if (to > this.view.state.doc.lineAt(from).to) throw new RangeError("Decorations that replace line breaks may not be specified via plugins");
						}
						markCount = active.length;
						if (openStart > active.length) b.continueWidget(to - from);
						else {
							let widget = deco.widget || (deco.block ? NullWidget.block : NullWidget.inline);
							let flags = widgetFlags(deco);
							let tile = this.cache.findWidget(widget, to - from, flags) || WidgetTile.of(widget, this.view, to - from, flags);
							if (deco.block) {
								if (deco.startSide > 0) b.addLineStartIfNotCovered(pendingLineAttrs);
								b.addBlockWidget(tile);
							} else {
								b.ensureLine(pendingLineAttrs);
								b.addInlineWidget(tile, active, openStart);
							}
						}
						pendingLineAttrs = null;
					} else pendingLineAttrs = addLineDeco(pendingLineAttrs, deco);
					if (to > from) this.text.skip(to - from);
				},
				span: (from, to, active, openStart) => {
					for (let pos = from; pos < to;) {
						let chars = this.text.next(Math.min(512, to - pos));
						if (chars == null) {
							b.addLineStartIfNotCovered(pendingLineAttrs);
							b.addBreak();
							pos++;
						} else {
							b.ensureLine(pendingLineAttrs);
							b.addText(chars, active, pos == from ? openStart : active.length);
							pos += chars.length;
						}
						pendingLineAttrs = null;
					}
					markCount = active.length;
				}
			});
			if (markCount > -1) this.openWidget = openEnd > markCount;
			if (!this.openWidget) b.addLineStartIfNotCovered(pendingLineAttrs);
			this.openMarks = openEnd;
		}
		forward(from, to, side = 1) {
			if (to - from <= 10) this.old.advance(to - from, side, this.reuseWalker);
			else {
				this.old.advance(5, -1, this.reuseWalker);
				this.old.advance(to - from - 10, -1);
				this.old.advance(5, side, this.reuseWalker);
			}
		}
		getCompositionContext(text) {
			let marks = [], line = null;
			for (let parent = text.parentNode;; parent = parent.parentNode) {
				let tile = Tile.get(parent);
				if (parent == this.view.contentDOM) break;
				if (tile instanceof MarkTile) marks.push(tile);
				else if (tile === null || tile === void 0 ? void 0 : tile.isLine()) line = tile;
				else if (tile instanceof BlockWrapperTile);
				else if (parent.nodeName == "DIV" && !line) line = new LineTile(parent, lineBaseAttrs);
				else if (!line) marks.push(MarkTile.of(new MarkDecoration({
					tagName: parent.nodeName.toLowerCase(),
					attributes: getAttrs(parent)
				}), parent));
			}
			if (!line) return null;
			return {
				line,
				marks
			};
		}
	};
	lineBaseAttrs = { class: "cm-line" };
	NullWidget = class extends WidgetType {
		constructor(tag) {
			super();
			this.tag = tag;
		}
		eq(other) {
			return other.tag == this.tag;
		}
		toDOM() {
			return document.createElement(this.tag);
		}
		updateDOM(elt) {
			return elt.nodeName.toLowerCase() == this.tag;
		}
		get isHidden() {
			return true;
		}
	};
	NullWidget.inline = /*@__PURE__*/ new NullWidget("span");
	NullWidget.block = /*@__PURE__*/ new NullWidget("div");
	BreakWidget = /*@__PURE__*/ new class extends WidgetType {
		toDOM() {
			return document.createElement("br");
		}
		get isHidden() {
			return true;
		}
		get editable() {
			return true;
		}
	}();
	DocView = class {
		constructor(view) {
			this.view = view;
			this.decorations = [];
			this.blockWrappers = [];
			this.dynamicDecorationMap = [false];
			this.domChanged = null;
			this.hasComposition = null;
			this.editContextFormatting = Decoration.none;
			this.lastCompositionAfterCursor = false;
			this.minWidth = 0;
			this.minWidthFrom = 0;
			this.minWidthTo = 0;
			this.impreciseAnchor = null;
			this.impreciseHead = null;
			this.forceSelection = false;
			this.lastUpdate = Date.now();
			this.updateDeco();
			this.tile = new DocTile(view, view.contentDOM);
			this.updateInner([new ChangedRange(0, 0, 0, view.state.doc.length)], null);
		}
		update(update) {
			var _a;
			let changedRanges = update.changedRanges;
			if (this.minWidth > 0 && changedRanges.length) {
				if (!changedRanges.every(({ fromA, toA }) => toA < this.minWidthFrom || fromA > this.minWidthTo)) this.minWidth = this.minWidthFrom = this.minWidthTo = 0;
				else {
					this.minWidthFrom = update.changes.mapPos(this.minWidthFrom, 1);
					this.minWidthTo = update.changes.mapPos(this.minWidthTo, 1);
				}
			}
			this.updateEditContextFormatting(update);
			let readCompositionAt = -1;
			if (this.view.inputState.composing >= 0 && !this.view.observer.editContext) {
				if ((_a = this.domChanged) === null || _a === void 0 ? void 0 : _a.newSel) readCompositionAt = this.domChanged.newSel.head;
				else if (!touchesComposition(update.changes, this.hasComposition) && !update.selectionSet) readCompositionAt = update.state.selection.main.head;
			}
			let composition = readCompositionAt > -1 ? findCompositionRange(this.view, update.changes, readCompositionAt) : null;
			this.domChanged = null;
			if (this.hasComposition) {
				let { from, to } = this.hasComposition;
				changedRanges = new ChangedRange(from, to, update.changes.mapPos(from, -1), update.changes.mapPos(to, 1)).addToSet(changedRanges.slice());
			}
			this.hasComposition = composition ? {
				from: composition.range.fromB,
				to: composition.range.toB
			} : null;
			if ((browser.ie || browser.chrome) && !composition && update && update.state.doc.lines != update.startState.doc.lines) this.forceSelection = true;
			let prevDeco = this.decorations, prevWrappers = this.blockWrappers;
			this.updateDeco();
			let decoDiff = findChangedDeco(prevDeco, this.decorations, update.changes);
			if (decoDiff.length) changedRanges = ChangedRange.extendWithRanges(changedRanges, decoDiff);
			let blockDiff = findChangedWrappers(prevWrappers, this.blockWrappers, update.changes);
			if (blockDiff.length) changedRanges = ChangedRange.extendWithRanges(changedRanges, blockDiff);
			if (composition && !changedRanges.some((r) => r.fromA <= composition.range.fromA && r.toA >= composition.range.toA)) changedRanges = composition.range.addToSet(changedRanges.slice());
			if (this.tile.flags & 2 && changedRanges.length == 0) return false;
			else {
				this.updateInner(changedRanges, composition);
				if (update.transactions.length) this.lastUpdate = Date.now();
				return true;
			}
		}
		updateInner(changes, composition) {
			this.view.viewState.setMustMeasure();
			let { observer } = this.view;
			observer.ignore(() => {
				if (composition || changes.length) {
					let oldTile = this.tile;
					let builder = new TileUpdate(this.view, oldTile, this.blockWrappers, this.decorations, this.dynamicDecorationMap);
					if (composition && Tile.get(composition.text)) builder.cache.reused.set(Tile.get(composition.text), 2);
					this.tile = builder.run(changes, composition);
					destroyDropped(oldTile, builder.cache.reused);
				}
				this.tile.dom.style.height = this.view.viewState.contentHeight / this.view.scaleY + "px";
				this.tile.dom.style.flexBasis = this.minWidth ? this.minWidth + "px" : "";
				let track = browser.chrome || browser.ios ? {
					node: observer.selectionRange.focusNode,
					written: false
				} : void 0;
				this.tile.sync(track);
				if (track && (track.written || observer.selectionRange.focusNode != track.node || !this.tile.dom.contains(track.node))) this.forceSelection = true;
				this.tile.dom.style.height = "";
			});
			let gaps = [];
			if (this.view.viewport.from || this.view.viewport.to < this.view.state.doc.length) {
				for (let child of this.tile.children) if (child.isWidget() && child.widget instanceof BlockGapWidget) gaps.push(child.dom);
			}
			observer.updateGaps(gaps);
		}
		updateEditContextFormatting(update) {
			this.editContextFormatting = this.editContextFormatting.map(update.changes);
			for (let tr of update.transactions) for (let effect of tr.effects) if (effect.is(setEditContextFormatting)) this.editContextFormatting = effect.value;
		}
		updateSelection(mustRead = false, fromPointer = false) {
			let { view } = this;
			if (mustRead || !view.observer.selectionRange.focusNode) view.observer.readSelectionRange();
			let { dom } = this.tile;
			let activeElt = view.root.activeElement, focused = activeElt == dom;
			let selectionNotFocus = !focused && !(view.state.facet(editable) || dom.tabIndex > -1) && hasSelection$1(dom, view.observer.selectionRange) && !(activeElt && dom.contains(activeElt));
			if (!(focused || fromPointer || selectionNotFocus)) return;
			if (view.inputState.androidSelection > -1) {
				view.inputState.androidSelectionNeedsFlush = true;
				return;
			}
			let force = this.forceSelection;
			this.forceSelection = false;
			let main = view.state.selection.main, anchor, head;
			if (main.empty) head = anchor = this.inlineDOMNearPos(main.anchor, main.assoc || 1);
			else {
				head = this.inlineDOMNearPos(main.head, main.head == main.from ? 1 : -1);
				anchor = this.inlineDOMNearPos(main.anchor, main.anchor == main.from ? 1 : -1);
			}
			if (browser.gecko && main.empty && !this.hasComposition && betweenUneditable(anchor)) {
				let dummy = document.createTextNode("");
				view.observer.ignore(() => anchor.node.insertBefore(dummy, anchor.node.childNodes[anchor.offset] || null));
				anchor = head = new DOMPos(dummy, 0);
				force = true;
			}
			let domSel = view.observer.selectionRange;
			if (force || !domSel.focusNode || (!isEquivalentPosition(anchor.node, anchor.offset, domSel.anchorNode, domSel.anchorOffset) || !isEquivalentPosition(head.node, head.offset, domSel.focusNode, domSel.focusOffset)) && !this.suppressWidgetCursorChange(domSel, main)) {
				view.observer.ignore(() => {
					if (browser.android && browser.chrome && dom.contains(domSel.focusNode) && inUneditable(domSel.focusNode, dom)) {
						dom.blur();
						dom.focus({ preventScroll: true });
					}
					let rawSel = getSelection(view.root);
					if (!rawSel);
					else if (main.empty) {
						if (browser.gecko) {
							let nextTo = nextToUneditable(anchor.node, anchor.offset);
							if (nextTo && nextTo != 3) {
								let text = (nextTo == 1 ? textNodeBefore : textNodeAfter)(anchor.node, anchor.offset);
								if (text) anchor = new DOMPos(text.node, text.offset);
							}
						}
						rawSel.collapse(anchor.node, anchor.offset);
						if (main.bidiLevel != null && rawSel.caretBidiLevel !== void 0) rawSel.caretBidiLevel = main.bidiLevel;
					} else if (rawSel.extend) {
						rawSel.collapse(anchor.node, anchor.offset);
						try {
							rawSel.extend(head.node, head.offset);
						} catch (_) {}
					} else {
						let range = document.createRange();
						if (main.anchor > main.head) [anchor, head] = [head, anchor];
						range.setEnd(head.node, head.offset);
						range.setStart(anchor.node, anchor.offset);
						rawSel.removeAllRanges();
						rawSel.addRange(range);
					}
					if (selectionNotFocus && view.root.activeElement == dom) {
						dom.blur();
						if (activeElt) activeElt.focus();
					}
				});
				view.observer.setSelectionRange(anchor, head);
			}
			this.impreciseAnchor = anchor.precise ? null : new DOMPos(domSel.anchorNode, domSel.anchorOffset);
			this.impreciseHead = head.precise ? null : new DOMPos(domSel.focusNode, domSel.focusOffset);
		}
		suppressWidgetCursorChange(sel, cursor) {
			return this.hasComposition && cursor.empty && isEquivalentPosition(sel.focusNode, sel.focusOffset, sel.anchorNode, sel.anchorOffset) && this.posFromDOM(sel.focusNode, sel.focusOffset) == cursor.head;
		}
		enforceCursorAssoc() {
			if (this.hasComposition) return;
			let { view } = this, cursor = view.state.selection.main;
			let sel = getSelection(view.root);
			let { anchorNode, anchorOffset } = view.observer.selectionRange;
			if (!sel || !cursor.empty || !cursor.assoc || !sel.modify) return;
			let line = this.lineAt(cursor.head, cursor.assoc);
			if (!line) return;
			let lineStart = line.posAtStart;
			if (cursor.head == lineStart || cursor.head == lineStart + line.length) return;
			let before = this.coordsAt(cursor.head, -1), after = this.coordsAt(cursor.head, 1);
			if (!before || !after || before.bottom > after.top) return;
			let dom = this.domAtPos(cursor.head + cursor.assoc, cursor.assoc);
			sel.collapse(dom.node, dom.offset);
			sel.modify("move", cursor.assoc < 0 ? "forward" : "backward", "lineboundary");
			view.observer.readSelectionRange();
			let newRange = view.observer.selectionRange;
			if (view.docView.posFromDOM(newRange.anchorNode, newRange.anchorOffset) != cursor.from) sel.collapse(anchorNode, anchorOffset);
		}
		posFromDOM(node, offset) {
			let tile = this.tile.nearest(node);
			if (!tile) return this.tile.dom.compareDocumentPosition(node) & 2 ? 0 : this.view.state.doc.length;
			let start = tile.posAtStart;
			if (tile.isComposite()) {
				let after;
				if (node == tile.dom) after = tile.dom.childNodes[offset];
				else {
					let bias = maxOffset(node) == 0 ? 0 : offset == 0 ? -1 : 1;
					for (;;) {
						let parent = node.parentNode;
						if (parent == tile.dom) break;
						if (bias == 0 && parent.firstChild != parent.lastChild) {
							if (node == parent.firstChild) bias = -1;
							else bias = 1;
						}
						node = parent;
					}
					if (bias < 0) after = node;
					else after = node.nextSibling;
				}
				if (after == tile.dom.firstChild) return start;
				while (after && !Tile.get(after)) after = after.nextSibling;
				if (!after) return start + tile.length;
				for (let i = 0, pos = start;; i++) {
					let child = tile.children[i];
					if (child.dom == after) return pos;
					pos += child.length + child.breakAfter;
				}
			} else if (tile.isText()) return node == tile.dom ? start + offset : start + (offset ? tile.length : 0);
			else return start;
		}
		domAtPos(pos, side) {
			let { tile, offset } = this.tile.resolveBlock(pos, side);
			if (tile.isWidget()) return tile.domPosFor(offset, side);
			return tile.domIn(offset, side);
		}
		inlineDOMNearPos(pos, side) {
			let before, beforeOff = -1, beforeBad = false;
			let after, afterOff = -1, afterBad = false;
			this.tile.blockTiles((tile, off) => {
				if (tile.isWidget()) {
					if (tile.flags & 32 && off >= pos) return true;
					if (tile.flags & 16) beforeBad = true;
				} else {
					let end = off + tile.length;
					if (off <= pos) {
						before = tile;
						beforeOff = pos - off;
						beforeBad = end < pos;
					}
					if (end >= pos && !after) {
						after = tile;
						afterOff = pos - off;
						afterBad = off > pos;
					}
					if (off > pos && after) return true;
				}
			});
			if (!before && !after) return this.domAtPos(pos, side);
			if (beforeBad && after) before = null;
			else if (afterBad && before) after = null;
			return before && side < 0 || !after ? before.domIn(beforeOff, side) : after.domIn(afterOff, side);
		}
		coordsAt(pos, side, rtl) {
			let { tile, offset } = this.tile.resolveBlock(pos, side);
			if (tile.isWidget()) {
				if (tile.widget instanceof BlockGapWidget) return null;
				return tile.coordsInWidget(offset, side, true);
			}
			return tile.coordsIn(offset, side, rtl);
		}
		lineAt(pos, side) {
			let { tile } = this.tile.resolveBlock(pos, side);
			return tile.isLine() ? tile : null;
		}
		coordsForChar(pos) {
			let { tile, offset } = this.tile.resolveBlock(pos, 1);
			if (!tile.isLine()) return null;
			function scan(tile, offset) {
				if (tile.isComposite()) for (let ch of tile.children) {
					if (ch.length >= offset) {
						let found = scan(ch, offset);
						if (found) return found;
					}
					offset -= ch.length;
					if (offset < 0) break;
				}
				else if (tile.isText() && offset < tile.length) {
					let end = findClusterBreak(tile.text, offset);
					if (end == offset) return null;
					let rects = textRange(tile.dom, offset, end).getClientRects();
					for (let i = 0; i < rects.length; i++) {
						let rect = rects[i];
						if (i == rects.length - 1 || rect.top < rect.bottom && rect.left < rect.right) return rect;
					}
				}
				return null;
			}
			return scan(tile, offset);
		}
		measureVisibleLineHeights(viewport) {
			let result = [], { from, to } = viewport;
			let contentWidth = this.view.contentDOM.clientWidth;
			let isWider = contentWidth > Math.max(this.view.scrollDOM.clientWidth, this.minWidth) + 1;
			let widest = -1, ltr = this.view.textDirection == Direction.LTR;
			let spaceAbove = 0;
			let scan = (tile, pos, measureBounds) => {
				for (let i = 0; i < tile.children.length; i++) {
					if (pos > to) break;
					let child = tile.children[i], end = pos + child.length;
					let childRect = child.dom.getBoundingClientRect(), { height } = childRect;
					if (measureBounds && !i) spaceAbove += childRect.top - measureBounds.top;
					if (child instanceof BlockWrapperTile) {
						if (end > from) scan(child, pos, childRect);
					} else if (pos >= from) {
						if (spaceAbove > 0) result.push(-spaceAbove);
						result.push(height + spaceAbove);
						spaceAbove = 0;
						if (isWider) {
							let last = child.dom.lastChild;
							let rects = last ? clientRectsFor(last) : [];
							if (rects.length) {
								let rect = rects[rects.length - 1];
								let width = ltr ? rect.right - childRect.left : childRect.right - rect.left;
								if (width > widest) {
									widest = width;
									this.minWidth = contentWidth;
									this.minWidthFrom = pos;
									this.minWidthTo = end;
								}
							}
						}
					}
					if (measureBounds && i == tile.children.length - 1) spaceAbove += measureBounds.bottom - childRect.bottom;
					pos = end + child.breakAfter;
				}
			};
			scan(this.tile, 0, null);
			return result;
		}
		textDirectionAt(pos) {
			let { tile } = this.tile.resolveBlock(pos, 1);
			return getComputedStyle(tile.dom).direction == "rtl" ? Direction.RTL : Direction.LTR;
		}
		measureTextSize() {
			let lineMeasure = this.tile.blockTiles((tile) => {
				if (tile.isLine() && tile.children.length && tile.length <= 20) {
					let totalWidth = 0, textHeight;
					for (let child of tile.children) {
						if (!child.isText() || /[^ -~]/.test(child.text)) return void 0;
						let rects = clientRectsFor(child.dom);
						if (rects.length != 1) return void 0;
						totalWidth += rects[0].width;
						textHeight = rects[0].height;
					}
					if (totalWidth) return {
						lineHeight: tile.dom.getBoundingClientRect().height,
						charWidth: totalWidth / tile.length,
						textHeight
					};
				}
			});
			if (lineMeasure) return lineMeasure;
			let dummy = document.createElement("div"), lineHeight, charWidth, textHeight;
			dummy.className = "cm-line";
			dummy.style.width = "99999px";
			dummy.style.position = "absolute";
			dummy.textContent = "abc def ghi jkl mno pqr stu";
			this.view.observer.ignore(() => {
				this.tile.dom.appendChild(dummy);
				let rect = clientRectsFor(dummy.firstChild)[0];
				lineHeight = dummy.getBoundingClientRect().height;
				charWidth = rect && rect.width ? rect.width / 27 : 7;
				textHeight = rect && rect.height ? rect.height : lineHeight;
				dummy.remove();
			});
			return {
				lineHeight,
				charWidth,
				textHeight
			};
		}
		computeBlockGapDeco() {
			let deco = [], vs = this.view.viewState;
			for (let pos = 0, i = 0;; i++) {
				let next = i == vs.viewports.length ? null : vs.viewports[i];
				let end = next ? next.from - 1 : this.view.state.doc.length;
				if (end > pos) {
					let height = (vs.lineBlockAt(end).bottom - vs.lineBlockAt(pos).top) / this.view.scaleY;
					deco.push(Decoration.replace({
						widget: new BlockGapWidget(height),
						block: true,
						inclusive: true,
						isBlockGap: true
					}).range(pos, end));
				}
				if (!next) break;
				pos = next.to + 1;
			}
			return Decoration.set(deco);
		}
		updateDeco() {
			let i = 1;
			let allDeco = this.view.state.facet(decorations).map((d) => {
				return (this.dynamicDecorationMap[i++] = typeof d == "function") ? d(this.view) : d;
			});
			let dynamicOuter = false, outerDeco = this.view.state.facet(outerDecorations).map((d, i) => {
				let dynamic = typeof d == "function";
				if (dynamic) dynamicOuter = true;
				return dynamic ? d(this.view) : d;
			});
			if (outerDeco.length) {
				this.dynamicDecorationMap[i++] = dynamicOuter;
				allDeco.push(RangeSet.join(outerDeco));
			}
			this.decorations = [
				this.editContextFormatting,
				...allDeco,
				this.computeBlockGapDeco(),
				this.view.viewState.lineGapDeco
			];
			while (i < this.decorations.length) this.dynamicDecorationMap[i++] = false;
			this.blockWrappers = this.view.state.facet(blockWrappers).map((v) => typeof v == "function" ? v(this.view) : v);
		}
		scrollIntoView(target) {
			if (target.isSnapshot) {
				let ref = this.view.viewState.lineBlockAt(target.range.head);
				this.view.scrollDOM.scrollTop = ref.top - target.yMargin;
				this.view.scrollDOM.scrollLeft = target.xMargin;
				return;
			}
			for (let handler of this.view.state.facet(scrollHandler)) try {
				if (handler(this.view, target.range, target)) return true;
			} catch (e) {
				logException(this.view.state, e, "scroll handler");
			}
			let { range } = target;
			let rect = this.coordsAt(range.head, range.assoc || (range.head > range.anchor ? -1 : 1)), other;
			if (!rect) return;
			if (!range.empty && (other = this.coordsAt(range.anchor, range.anchor > range.head ? -1 : 1))) rect = {
				left: Math.min(rect.left, other.left),
				top: Math.min(rect.top, other.top),
				right: Math.max(rect.right, other.right),
				bottom: Math.max(rect.bottom, other.bottom)
			};
			let { offsetWidth, offsetHeight } = this.view.scrollDOM;
			scrollRectIntoView(this.view.scrollDOM, rect, getCoveredMargins(this.view), range.head < range.anchor ? -1 : 1, target.x, target.y, Math.max(Math.min(target.xMargin, offsetWidth), -offsetWidth), Math.max(Math.min(target.yMargin, offsetHeight), -offsetHeight), this.view.textDirection == Direction.LTR);
			if (window.visualViewport && window.innerHeight - window.visualViewport.height > 1 && (rect.top > window.visualViewport.offsetTop + window.visualViewport.height || rect.bottom < window.visualViewport.offsetTop)) {
				let line = this.view.docView.lineAt(range.head, 1);
				if (line) {
					let stack = getScrollStack(line.dom);
					line.dom.scrollIntoView({ block: "nearest" });
					restoreScrollStack(stack, false);
				}
			}
		}
		lineHasWidget(pos) {
			let scan = (child) => child.isWidget() || child.children.some(scan);
			return scan(this.tile.resolveBlock(pos, 1).tile);
		}
		destroy() {
			destroyDropped(this.tile);
		}
	};
	DecorationComparator$1 = class DecorationComparator {
		constructor() {
			this.changes = [];
		}
		compareRange(from, to) {
			addRange(from, to, this.changes);
		}
		comparePoint(from, to) {
			addRange(from, to, this.changes);
		}
		boundChange(pos) {
			addRange(pos, pos, this.changes);
		}
	};
	WrapperComparator = class {
		constructor() {
			this.changes = [];
		}
		compareRange(from, to) {
			addRange(from, to, this.changes);
		}
		comparePoint() {}
		boundChange(pos) {
			addRange(pos, pos, this.changes);
		}
	};
	BlockGapWidget = class extends WidgetType {
		constructor(height) {
			super();
			this.height = height;
		}
		toDOM() {
			let elt = document.createElement("div");
			elt.className = "cm-gap";
			this.updateDOM(elt);
			return elt;
		}
		eq(other) {
			return other.height == this.height;
		}
		updateDOM(elt) {
			elt.style.height = this.height + "px";
			return true;
		}
		get editable() {
			return true;
		}
		get estimatedHeight() {
			return this.height;
		}
		ignoreEvent() {
			return false;
		}
	};
	PosAssoc = class {
		constructor(pos, assoc) {
			this.pos = pos;
			this.assoc = assoc;
		}
	};
	InlineCoordsScan = class {
		constructor(view, x, y, baseDir) {
			this.view = view;
			this.x = x;
			this.y = y;
			this.baseDir = baseDir;
			this.line = null;
			this.spans = null;
		}
		bidiSpansAt(pos) {
			if (!this.line || this.line.from > pos || this.line.to < pos) {
				this.line = this.view.state.doc.lineAt(pos);
				this.spans = this.view.bidiSpans(this.line);
			}
			return this;
		}
		baseDirAt(pos, side) {
			let { line, spans } = this.bidiSpansAt(pos);
			return spans[BidiSpan.find(spans, pos - line.from, -1, side)].level == this.baseDir;
		}
		dirAt(pos, side) {
			let { line, spans } = this.bidiSpansAt(pos);
			return spans[BidiSpan.find(spans, pos - line.from, -1, side)].dir;
		}
		bidiIn(from, to) {
			let { spans, line } = this.bidiSpansAt(from);
			return spans.length > 1 || spans.length && (spans[0].level != this.baseDir || spans[0].to + line.from < to);
		}
		scan(positions, getRects, recursed = false) {
			let lo = 0, hi = positions.length - 1, seen = /* @__PURE__ */ new Set();
			let bidi = this.bidiIn(positions[0], positions[hi]);
			let above, below;
			let closestI = -1, closestDx = 1e9, closestRect;
			search: while (lo < hi) {
				let dist = hi - lo, mid = lo + hi >> 1;
				adjust: if (seen.has(mid)) {
					for (let i = 1; i < dist; i++) {
						let scan = mid + i;
						if (scan >= hi) scan -= dist;
						if (!seen.has(scan)) {
							mid = scan;
							break adjust;
						}
					}
					break search;
				}
				seen.add(mid);
				let rects = getRects(mid), side = 0;
				if (rects) for (let i = 0; i < rects.length; i++) {
					let rect = rects[i];
					if (rect.width == 0 && rects.length > 1) continue;
					if (rect.bottom < this.y) {
						if (!above || above.bottom < rect.bottom) above = rect;
						side = 1;
					} else if (rect.top > this.y) {
						if (!below || below.top > rect.top) below = rect;
						side = -1;
					} else {
						let off = rect.left > this.x ? this.x - rect.left : rect.right < this.x ? this.x - rect.right : 0;
						let dx = Math.abs(off);
						if (dx < closestDx) {
							closestI = mid;
							closestDx = dx;
							closestRect = rect;
						}
						if (off) side = off < 0 == (this.baseDir == Direction.LTR) ? -1 : 1;
					}
				}
				if (side == -1 && (!bidi || this.baseDirAt(positions[mid], 1))) hi = mid;
				else if (side == 1 && (!bidi || this.baseDirAt(positions[mid + 1], -1))) lo = mid + 1;
			}
			if (!closestRect) {
				if (!below && !above) return {
					i: 0,
					after: false
				};
				let side = above && (!below || this.y - above.bottom < below.top - this.y) ? above : below;
				this.y = (side.top + side.bottom) / 2;
				return this.scan(positions, getRects, true);
			}
			if (closestDx && !recursed) {
				let { top, bottom } = closestRect;
				if (above && above.bottom > (top + top + bottom) / 3) {
					this.y = above.bottom - 1;
					return this.scan(positions, getRects, true);
				}
				if (below && below.top < (top + bottom + bottom) / 3) {
					this.y = below.top + 1;
					return this.scan(positions, getRects, true);
				}
			}
			let ltr = (bidi ? this.dirAt(positions[closestI], 1) : this.baseDir) == Direction.LTR;
			return {
				i: closestI,
				after: this.x > (closestRect.left + closestRect.right) / 2 == ltr
			};
		}
		scanText(tile, offset) {
			let positions = [];
			for (let i = 0; i < tile.length; i = findClusterBreak(tile.text, i)) positions.push(offset + i);
			positions.push(offset + tile.length);
			let scan = this.scan(positions, (i) => {
				let off = positions[i] - offset, end = positions[i + 1] - offset;
				return textRange(tile.dom, off, end).getClientRects();
			});
			return scan.after ? new PosAssoc(positions[scan.i + 1], -1) : new PosAssoc(positions[scan.i], 1);
		}
		scanTile(tile, offset) {
			if (!tile.length) return new PosAssoc(offset, 1);
			if (tile.children.length == 1) {
				let child = tile.children[0];
				if (child.isText()) return this.scanText(child, offset);
				else if (child.isComposite()) return this.scanTile(child, offset);
			}
			let positions = [offset];
			for (let i = 0, pos = offset; i < tile.children.length; i++) positions.push(pos += tile.children[i].length);
			let scan = this.scan(positions, (i) => {
				let child = tile.children[i];
				if (child.flags & 48) return null;
				return (isElt(child.dom) ? child.dom : textRange(child.dom, 0, child.length)).getClientRects();
			});
			let child = tile.children[scan.i], pos = positions[scan.i];
			if (child.isText()) return this.scanText(child, pos);
			if (child.isComposite()) return this.scanTile(child, pos);
			return scan.after ? new PosAssoc(positions[scan.i + 1], -1) : new PosAssoc(pos, 1);
		}
	};
	LineBreakPlaceholder = "￿";
	DOMReader = class {
		constructor(points, view) {
			this.points = points;
			this.text = "";
			this.afterBreak = true;
			this.lineSeparator = view.state.facet(EditorState.lineSeparator);
		}
		append(text) {
			this.text += text;
			if (text.length) this.afterBreak = false;
		}
		lineBreak() {
			this.text += LineBreakPlaceholder;
			this.afterBreak = true;
		}
		readRange(start, after, end) {
			for (let cur = start; cur;) if (after) {
				let next = cur.nextSibling;
				if (!next) {
					cur = cur.parentNode;
					let tile = Tile.get(cur);
					if (tile && !tile.parent) break;
					this.findPointAtEnd(cur);
					if (tile ? tile.breakAfter : isBlockElement(cur) && !isEmptyToEnd(cur, end)) this.lineBreak();
				} else if (next == end) break;
				else {
					cur = next;
					after = false;
				}
			} else {
				this.findPointBefore(cur);
				let tile = Tile.get(cur), fromTile = tile && tile.overrideDOMText;
				if (fromTile != null) {
					this.findPointInside(cur, fromTile.length);
					for (let i = fromTile.iter(); !i.next().done;) if (i.lineBreak) this.lineBreak();
					else this.append(i.value);
				} else if (isText(cur)) this.readTextNode(cur);
				else if (cur.nodeName == "BR") {
					if (cur.nextSibling) this.lineBreak();
				} else if (isElt(cur)) {
					if ((tile ? tile.isBlock() : isBlockElement(cur)) && !this.afterBreak) this.lineBreak();
					let child = cur.firstChild;
					if (child) {
						if (child == end) break;
						cur = child;
						continue;
					} else if (tile ? tile.breakAfter : isBlockElement(cur) && !isEmptyToEnd(cur, end)) this.lineBreak();
				}
				after = true;
			}
			return this;
		}
		readTextNode(node) {
			let text = node.nodeValue;
			for (let point of this.points) if (point.node == node) point.pos = this.text.length + Math.min(point.offset, text.length);
			for (let off = 0, re = this.lineSeparator ? null : /\r\n?|\n/g;;) {
				let nextBreak = -1, breakSize = 1, m;
				if (this.lineSeparator) {
					nextBreak = text.indexOf(this.lineSeparator, off);
					breakSize = this.lineSeparator.length;
				} else if (m = re.exec(text)) {
					nextBreak = m.index;
					breakSize = m[0].length;
				}
				this.append(text.slice(off, nextBreak < 0 ? text.length : nextBreak));
				if (nextBreak < 0) break;
				this.lineBreak();
				if (breakSize > 1) {
					for (let point of this.points) if (point.node == node && point.pos > this.text.length) point.pos -= breakSize - 1;
				}
				off = nextBreak + breakSize;
			}
		}
		findPointBefore(node) {
			let parent = node.parentNode;
			for (let point of this.points) if (point.node == parent && parent.childNodes[point.offset] == node) point.pos = this.text.length;
		}
		findPointAtEnd(node) {
			for (let point of this.points) if (point.node == node && point.offset == node.childNodes.length) point.pos = this.text.length;
		}
		findPointInside(node, length) {
			for (let point of this.points) if (isText(node) ? point.node == node : node.contains(point.node)) point.pos = this.text.length + (isAtEnd(node, point.node, point.offset) ? length : 0);
		}
	};
	DOMPoint = class {
		constructor(node, offset) {
			this.node = node;
			this.offset = offset;
			this.pos = -1;
		}
	};
	DOMChange = class {
		constructor(view, start, end, typeOver) {
			this.typeOver = typeOver;
			this.bounds = null;
			this.text = "";
			this.domChanged = start > -1;
			let { impreciseHead: iHead, impreciseAnchor: iAnchor } = view.docView, curSel = view.state.selection;
			if (view.state.readOnly && start > -1) this.newSel = null;
			else if (start > -1 && (this.bounds = domBoundsFor(view.docView.tile, start, end))) {
				let selPoints = iHead || iAnchor ? [] : selectionPoints(view);
				let reader = new DOMReader(selPoints, view);
				if (this.bounds.startDOM) reader.readRange(this.bounds.startDOM, true, this.bounds.endDOM);
				else if (view.contentDOM.firstChild) reader.readRange(view.contentDOM.firstChild, false, this.bounds.endDOM);
				this.text = reader.text;
				this.newSel = selectionFromPoints(selPoints, this.bounds.from);
			} else {
				let domSel = view.observer.selectionRange;
				let head = iHead && iHead.node == domSel.focusNode && iHead.offset == domSel.focusOffset || !contains(view.contentDOM, domSel.focusNode) ? curSel.main.head : view.docView.posFromDOM(domSel.focusNode, domSel.focusOffset);
				let anchor = iAnchor && iAnchor.node == domSel.anchorNode && iAnchor.offset == domSel.anchorOffset || !contains(view.contentDOM, domSel.anchorNode) ? curSel.main.anchor : view.docView.posFromDOM(domSel.anchorNode, domSel.anchorOffset);
				let vp = view.viewport;
				if ((browser.ios || browser.chrome) && head != anchor && Math.min(head, anchor) <= curSel.main.from && Math.max(head, anchor) >= curSel.main.to && (vp.from > 0 || vp.to < view.state.doc.length)) {
					let from = Math.min(head, anchor), to = Math.max(head, anchor);
					let offFrom = vp.from - from, offTo = vp.to - to;
					if ((offFrom == 0 || offFrom == 1 || from == 0) && (offTo == 0 || offTo == -1 || to == view.state.doc.length)) {
						head = 0;
						anchor = view.state.doc.length;
					}
				}
				if (view.inputState.composing > -1 && curSel.ranges.length > 1) this.newSel = curSel.replaceRange(EditorSelection.range(anchor, head));
				else if (view.lineWrapping && anchor == head && !(curSel.main.empty && curSel.main.head == head) && view.inputState.lastTouchTime > Date.now() - 100) {
					let before = view.coordsAtPos(head, -1), assoc = 0;
					if (before) assoc = view.inputState.lastTouchY <= before.bottom ? -1 : 1;
					this.newSel = EditorSelection.create([EditorSelection.cursor(head, assoc)]);
				} else this.newSel = EditorSelection.single(anchor, head);
			}
		}
	};
	InputState = class {
		setSelectionOrigin(origin) {
			this.lastSelectionOrigin = origin;
			this.lastSelectionTime = Date.now();
		}
		constructor(view) {
			this.view = view;
			this.lastKeyCode = 0;
			this.lastKeyTime = 0;
			this.touchActive = false;
			this.lastTouchTime = 0;
			this.lastTouchX = 0;
			this.lastTouchY = 0;
			this.lastFocusTime = 0;
			this.lastScrollTop = 0;
			this.lastScrollLeft = 0;
			this.lastWheelEvent = 0;
			this.pendingIOSKey = void 0;
			this.lastIOSMomentumScroll = 0;
			this.tabFocusMode = -1;
			this.lastSelectionOrigin = null;
			this.lastSelectionTime = 0;
			this.lastContextMenu = 0;
			this.scrollHandlers = [];
			this.handlers = Object.create(null);
			this.composing = -1;
			this.compositionFirstChange = null;
			this.compositionEndedAt = 0;
			this.compositionPendingKey = false;
			this.compositionPendingChange = false;
			this.insertingText = "";
			this.insertingTextAt = 0;
			this.mouseSelection = null;
			this.draggedContent = null;
			this.androidSelection = -1;
			this.androidSelectionNeedsFlush = false;
			this.handleEvent = this.handleEvent.bind(this);
			this.notifiedFocused = view.hasFocus;
			if (browser.safari) view.contentDOM.addEventListener("input", () => null);
			if (browser.gecko) firefoxCopyCutHack(view.contentDOM.ownerDocument);
		}
		handleEvent(event) {
			if (!eventBelongsToEditor(this.view, event) || this.ignoreDuringComposition(event)) return;
			if (event.type == "keydown" && this.keydown(event)) return;
			if (this.view.updateState != 0) Promise.resolve().then(() => this.runHandlers(event.type, event));
			else this.runHandlers(event.type, event);
		}
		runHandlers(type, event) {
			let handlers = this.handlers[type];
			if (handlers) {
				for (let observer of handlers.observers) observer(this.view, event);
				for (let handler of handlers.handlers) {
					if (event.defaultPrevented) break;
					if (handler(this.view, event)) {
						event.preventDefault();
						break;
					}
				}
			}
		}
		ensureHandlers(plugins) {
			let handlers = computeHandlers(plugins), prev = this.handlers, dom = this.view.contentDOM;
			for (let type in handlers) if (type != "scroll") {
				let passive = !handlers[type].handlers.length;
				let exists = prev[type];
				if (exists && passive != !exists.handlers.length) {
					dom.removeEventListener(type, this.handleEvent);
					exists = null;
				}
				if (!exists) dom.addEventListener(type, this.handleEvent, { passive });
			}
			for (let type in prev) if (type != "scroll" && !handlers[type]) dom.removeEventListener(type, this.handleEvent);
			this.handlers = handlers;
		}
		keydown(event) {
			this.lastKeyCode = event.keyCode;
			this.lastKeyTime = Date.now();
			if (this.composing >= 0 && event.isComposing === false) compositionEnd(this.view);
			if (event.keyCode == 9 && this.tabFocusMode > -1 && (!this.tabFocusMode || Date.now() <= this.tabFocusMode)) return true;
			if (this.tabFocusMode > 0 && event.keyCode != 27 && modifierCodes.indexOf(event.keyCode) < 0) this.tabFocusMode = -1;
			if (browser.android && browser.chrome && !event.synthetic && (event.keyCode == 13 || event.keyCode == 8)) {
				this.view.observer.delayAndroidKey(event.key, event.keyCode);
				return true;
			}
			if (browser.ios && !event.synthetic && !event.altKey && !event.metaKey && (PendingKeys.some((key) => key.keyCode == event.keyCode) && !event.ctrlKey || EmacsyPendingKeys.indexOf(event.key) > -1 && event.ctrlKey)) {
				let mods = {
					ctrlKey: event.ctrlKey,
					altKey: event.altKey,
					metaKey: event.metaKey,
					shiftKey: event.shiftKey
				};
				if (mods.shiftKey && browser.ios && !/^(off|none)$/.test(this.view.contentDOM.autocapitalize) && iosVirtualKeyboardOpen(this.view.win)) mods.shiftKey = false;
				let pending = this.pendingIOSKey = {
					key: event.key,
					keyCode: event.keyCode,
					mods
				};
				setTimeout(() => {
					if (this.pendingIOSKey == pending) this.flushIOSKey();
				}, 50);
				return true;
			}
			if (event.keyCode != 229) this.view.observer.forceFlush();
			return false;
		}
		flushIOSKey(change) {
			let key = this.pendingIOSKey;
			if (!key || this.view.observer.pendingRecords().length) return false;
			if (key.key == "Enter" && change && change.from < change.to && /^\S+$/.test(change.insert.toString())) return false;
			this.pendingIOSKey = void 0;
			return dispatchKey(this.view.contentDOM, key.key, key.keyCode, key.mods);
		}
		ignoreDuringComposition(event) {
			if (!/^key/.test(event.type) || event.synthetic) return false;
			if (this.composing > 0) return true;
			if (browser.safari && !browser.ios && this.compositionPendingKey && Date.now() - this.compositionEndedAt < 100) {
				this.compositionPendingKey = false;
				return true;
			}
			return false;
		}
		startMouseSelection(mouseSelection) {
			if (this.mouseSelection) this.mouseSelection.destroy();
			this.mouseSelection = mouseSelection;
		}
		update(update) {
			this.view.observer.update(update);
			if (this.mouseSelection) this.mouseSelection.update(update);
			if (this.draggedContent && update.docChanged) this.draggedContent = this.draggedContent.map(update.changes);
			if (update.transactions.length) this.lastKeyCode = this.lastSelectionTime = 0;
		}
		destroy() {
			if (this.mouseSelection) this.mouseSelection.destroy();
		}
		selectionchange() {
			if (this.androidSelection > -1) this.scheduleAndroidSelectionEnd();
		}
		startAndroidSelection() {
			this.scheduleAndroidSelectionEnd();
		}
		scheduleAndroidSelectionEnd() {
			this.view.win.clearTimeout(this.androidSelection);
			this.androidSelection = this.view.win.setTimeout(() => this.endAndroidSelection(), 1e3);
		}
		endAndroidSelection() {
			if (this.androidSelection > -1) {
				this.view.win.clearTimeout(this.androidSelection);
				this.androidSelection = -1;
				if (this.androidSelectionNeedsFlush) {
					this.androidSelectionNeedsFlush = false;
					this.view.docView.updateSelection(true);
				}
			}
		}
	};
	PendingKeys = [
		{
			key: "Backspace",
			keyCode: 8,
			inputType: "deleteContentBackward"
		},
		{
			key: "Enter",
			keyCode: 13,
			inputType: "insertParagraph"
		},
		{
			key: "Enter",
			keyCode: 13,
			inputType: "insertLineBreak"
		},
		{
			key: "Delete",
			keyCode: 46,
			inputType: "deleteContentForward"
		}
	];
	EmacsyPendingKeys = "dthko";
	modifierCodes = [
		16,
		17,
		18,
		20,
		91,
		92,
		224,
		225
	];
	dragScrollMargin = 6;
	MouseSelection = class {
		constructor(view, startEvent, style, mustSelect) {
			this.view = view;
			this.startEvent = startEvent;
			this.style = style;
			this.mustSelect = mustSelect;
			this.scrollSpeed = {
				x: 0,
				y: 0
			};
			this.scrolling = -1;
			this.lastEvent = startEvent;
			this.scrollParents = scrollableParents(view.contentDOM);
			this.atoms = view.state.facet(atomicRanges).map((f) => f(view));
			let doc = view.contentDOM.ownerDocument;
			doc.addEventListener("mousemove", this.move = this.move.bind(this));
			doc.addEventListener("mouseup", this.up = this.up.bind(this));
			this.extend = startEvent.shiftKey;
			this.multiple = view.state.facet(EditorState.allowMultipleSelections) && addsSelectionRange(view, startEvent);
			this.dragging = isInPrimarySelection(view, startEvent) && getClickType(startEvent) == 1 ? null : false;
		}
		start(event) {
			if (this.dragging === false) this.select(event);
		}
		move(event) {
			if (event.buttons == 0) return this.destroy();
			if (this.dragging || this.dragging == null && dist(this.startEvent, event) < 10) return;
			this.select(this.lastEvent = event);
			let sx = 0, sy = 0;
			let left = 0, top = 0, right = this.view.win.innerWidth, bottom = this.view.win.innerHeight;
			if (this.scrollParents.x) ({left, right} = this.scrollParents.x.getBoundingClientRect());
			if (this.scrollParents.y) ({top, bottom} = this.scrollParents.y.getBoundingClientRect());
			let scrollRect = clipMargins({
				left,
				right,
				top,
				bottom
			}, getCoveredMargins(this.view));
			if (event.clientX <= scrollRect.left + dragScrollMargin) sx = -dragScrollSpeed(scrollRect.left - event.clientX);
			else if (event.clientX >= scrollRect.right - dragScrollMargin) sx = dragScrollSpeed(event.clientX - scrollRect.right);
			if (event.clientY <= scrollRect.top + dragScrollMargin) sy = -dragScrollSpeed(scrollRect.top - event.clientY);
			else if (event.clientY >= scrollRect.bottom - dragScrollMargin) sy = dragScrollSpeed(event.clientY - scrollRect.bottom);
			this.setScrollSpeed(sx, sy);
		}
		up(event) {
			if (this.dragging == null) this.select(this.lastEvent);
			if (!this.dragging) event.preventDefault();
			this.destroy();
		}
		destroy() {
			this.setScrollSpeed(0, 0);
			let doc = this.view.contentDOM.ownerDocument;
			doc.removeEventListener("mousemove", this.move);
			doc.removeEventListener("mouseup", this.up);
			this.view.inputState.mouseSelection = this.view.inputState.draggedContent = null;
		}
		setScrollSpeed(sx, sy) {
			this.scrollSpeed = {
				x: sx,
				y: sy
			};
			if (sx || sy) {
				if (this.scrolling < 0) this.scrolling = setInterval(() => this.scroll(), 50);
			} else if (this.scrolling > -1) {
				clearInterval(this.scrolling);
				this.scrolling = -1;
			}
		}
		scroll() {
			let { x, y } = this.scrollSpeed;
			if (x && this.scrollParents.x) {
				this.scrollParents.x.scrollLeft += x;
				x = 0;
			}
			if (y && this.scrollParents.y) {
				this.scrollParents.y.scrollTop += y;
				y = 0;
			}
			if (x || y) this.view.win.scrollBy(x, y);
			if (this.dragging === false) this.select(this.lastEvent);
		}
		select(event) {
			let { view } = this, selection = skipAtomsForSelection(this.atoms, this.style.get(event, this.extend, this.multiple));
			if (this.mustSelect || !selection.eq(view.state.selection, this.dragging === false)) this.view.dispatch({
				selection,
				userEvent: "select.pointer"
			});
			this.mustSelect = false;
		}
		update(update) {
			if (update.transactions.some((tr) => tr.isUserEvent("input.type"))) this.destroy();
			else if (this.style.update(update)) setTimeout(() => this.select(this.lastEvent), 20);
		}
	};
	handlers = /*@__PURE__*/ Object.create(null);
	observers = /*@__PURE__*/ Object.create(null);
	brokenClipboardAPI = browser.ie && browser.ie_version < 15 || browser.ios && browser.webkit_version < 604;
	observers.scroll = (view) => {
		let iState = view.inputState;
		iState.lastScrollTop = view.scrollDOM.scrollTop;
		iState.lastScrollLeft = view.scrollDOM.scrollLeft;
		if (browser.ios && !iState.touchActive) iState.lastIOSMomentumScroll = Date.now();
	};
	observers.wheel = observers.mousewheel = (view) => {
		view.inputState.lastWheelEvent = Date.now();
	};
	handlers.keydown = (view, event) => {
		view.inputState.setSelectionOrigin("select");
		if (event.keyCode == 27 && view.inputState.tabFocusMode != 0) view.inputState.tabFocusMode = Date.now() + 2e3;
		return false;
	};
	observers.touchstart = (view, e) => {
		let iState = view.inputState, touch = e.targetTouches[0];
		iState.touchActive = true;
		iState.lastTouchTime = Date.now();
		if (touch) {
			iState.lastTouchX = touch.clientX;
			iState.lastTouchY = touch.clientY;
		}
		iState.setSelectionOrigin("select.pointer");
	};
	observers.touchmove = (view) => {
		view.inputState.setSelectionOrigin("select.pointer");
	};
	observers.touchend = observers.touchcancel = (view, e) => {
		view.inputState.touchActive = false;
		if (browser.chrome && browser.android && e.type == "touchcancel") view.inputState.startAndroidSelection();
	};
	handlers.mousedown = (view, event) => {
		view.observer.flush();
		if (view.inputState.lastTouchTime > Date.now() - 2e3) return false;
		let style = null;
		for (let makeStyle of view.state.facet(mouseSelectionStyle)) {
			style = makeStyle(view, event);
			if (style) break;
		}
		if (!style && event.button == 0) style = basicMouseSelection(view, event);
		if (style) {
			let mustFocus = !view.hasFocus;
			view.inputState.startMouseSelection(new MouseSelection(view, event, style, mustFocus));
			if (mustFocus) view.observer.ignore(() => {
				focusPreventScroll(view.contentDOM);
				let active = view.root.activeElement;
				if (active && !active.contains(view.contentDOM)) active.blur();
			});
			let mouseSel = view.inputState.mouseSelection;
			if (mouseSel) {
				mouseSel.start(event);
				return mouseSel.dragging === false;
			}
		} else view.inputState.setSelectionOrigin("select.pointer");
		return false;
	};
	BadMouseDetail = browser.ie && browser.ie_version <= 11;
	lastMouseDown = null;
	lastMouseDownCount = 0;
	lastMouseDownTime = 0;
	handlers.dragstart = (view, event) => {
		let { selection: { main: range } } = view.state;
		if (event.target.draggable) {
			let tile = view.docView.tile.nearest(event.target);
			if (tile && tile.isWidget()) {
				let from = tile.posAtStart, to = from + tile.length;
				if (from >= range.to || to <= range.from) range = EditorSelection.undirectionalRange(from, to);
			}
		}
		let { inputState } = view;
		if (inputState.mouseSelection) inputState.mouseSelection.dragging = true;
		inputState.draggedContent = range;
		if (event.dataTransfer) {
			event.dataTransfer.setData("Text", textFilter(view.state, clipboardOutputFilter, view.state.sliceDoc(range.from, range.to)));
			event.dataTransfer.effectAllowed = "copyMove";
		}
		return false;
	};
	handlers.dragend = (view) => {
		view.inputState.draggedContent = null;
		return false;
	};
	handlers.drop = (view, event) => {
		if (!event.dataTransfer) return false;
		if (view.state.readOnly) return true;
		let files = event.dataTransfer.files;
		if (files && files.length) {
			let text = Array(files.length), read = 0;
			let finishFile = () => {
				if (++read == files.length) dropText(view, event, text.filter((s) => s != null).join(view.state.lineBreak), false);
			};
			for (let i = 0; i < files.length; i++) {
				let reader = new FileReader();
				reader.onerror = finishFile;
				reader.onload = () => {
					if (!/[\x00-\x08\x0e-\x1f]{2}/.test(reader.result)) text[i] = reader.result;
					finishFile();
				};
				reader.readAsText(files[i]);
			}
			return true;
		} else {
			let text = event.dataTransfer.getData("Text");
			if (text) {
				dropText(view, event, text, true);
				return true;
			}
		}
		return false;
	};
	handlers.paste = (view, event) => {
		if (view.state.readOnly) return true;
		view.observer.flush();
		let data = brokenClipboardAPI ? null : event.clipboardData;
		if (data) {
			doPaste(view, data.getData("text/plain") || data.getData("text/uri-list"));
			return true;
		} else {
			capturePaste(view);
			return false;
		}
	};
	lastLinewiseCopy = null;
	handlers.copy = handlers.cut = (view, event) => {
		if (!hasSelection$1(view.contentDOM, view.observer.selectionRange)) return false;
		let { text, ranges, linewise } = copiedRange(view.state);
		if (!text && !linewise) return false;
		lastLinewiseCopy = linewise ? text : null;
		if (event.type == "cut" && !view.state.readOnly) view.dispatch({
			changes: ranges,
			scrollIntoView: true,
			userEvent: "delete.cut"
		});
		let data = brokenClipboardAPI ? null : event.clipboardData;
		if (data) {
			data.clearData();
			data.setData("text/plain", text);
			return true;
		} else {
			captureCopy(view, text);
			return false;
		}
	};
	isFocusChange = /*@__PURE__*/ Annotation.define();
	observers.focus = (view) => {
		view.inputState.lastFocusTime = Date.now();
		if (!view.scrollDOM.scrollTop && (view.inputState.lastScrollTop || view.inputState.lastScrollLeft)) {
			view.scrollDOM.scrollTop = view.inputState.lastScrollTop;
			view.scrollDOM.scrollLeft = view.inputState.lastScrollLeft;
		}
		updateForFocusChange(view);
	};
	observers.blur = (view) => {
		view.observer.clearSelectionRange();
		updateForFocusChange(view);
	};
	observers.compositionstart = observers.compositionupdate = (view, event) => {
		if (view.observer.editContext) return;
		if (view.inputState.compositionFirstChange == null) view.inputState.compositionFirstChange = true;
		if (view.inputState.composing < 0) {
			let { main } = view.state.selection;
			if (!main.empty && view.lineBlockAt(main.from).from != view.lineBlockAt(main.to).from && !view.state.readOnly) view.dispatch({
				changes: view.state.selection.ranges.filter((r) => !r.empty).map((r) => ({
					from: r.from,
					to: r.to
				})),
				userEvent: "input"
			});
			view.inputState.composing = 0;
		}
	};
	compositionEnd = observers.compositionend = (view) => {
		if (view.observer.editContext) return;
		view.inputState.composing = -1;
		view.inputState.compositionEndedAt = Date.now();
		view.inputState.compositionPendingKey = true;
		view.inputState.compositionPendingChange = view.observer.pendingRecords().length > 0;
		view.inputState.compositionFirstChange = null;
		if (browser.chrome && browser.android) view.observer.flushSoon();
		else if (view.inputState.compositionPendingChange) Promise.resolve().then(() => view.observer.flush());
		else setTimeout(() => {
			if (view.inputState.composing < 0 && view.docView.hasComposition) view.update([]);
		}, 50);
	};
	observers.contextmenu = (view) => {
		view.inputState.endAndroidSelection();
		view.inputState.lastContextMenu = Date.now();
	};
	handlers.beforeinput = (view, event) => {
		var _a, _b;
		if (view.inputState.composing >= 0 && event.isComposing === false) compositionEnd(view);
		if (event.inputType == "insertText" || event.inputType == "insertCompositionText") {
			view.inputState.insertingText = event.data;
			view.inputState.insertingTextAt = Date.now();
		}
		if (event.inputType == "insertReplacementText" && view.observer.editContext) {
			let text = (_a = event.dataTransfer) === null || _a === void 0 ? void 0 : _a.getData("text/plain"), ranges = event.getTargetRanges();
			if (text && ranges.length) {
				let r = ranges[0];
				applyDOMChangeInner(view, {
					from: view.posAtDOM(r.startContainer, r.startOffset),
					to: view.posAtDOM(r.endContainer, r.endOffset),
					insert: view.state.toText(text)
				}, null);
				return true;
			}
		}
		let pending;
		if (browser.chrome && browser.android && (pending = PendingKeys.find((key) => key.inputType == event.inputType))) {
			view.observer.delayAndroidKey(pending.key, pending.keyCode);
			if (pending.key == "Backspace" || pending.key == "Delete") {
				let startViewHeight = ((_b = window.visualViewport) === null || _b === void 0 ? void 0 : _b.height) || 0;
				setTimeout(() => {
					var _a;
					if ((((_a = window.visualViewport) === null || _a === void 0 ? void 0 : _a.height) || 0) > startViewHeight + 10 && view.hasFocus) {
						view.contentDOM.blur();
						view.focus();
					}
				}, 100);
			}
		}
		if (browser.ios && event.inputType == "deleteContentForward") view.observer.flushSoon();
		if (browser.safari && event.inputType == "insertText" && view.inputState.composing >= 0) setTimeout(() => observers.compositionend(view, event), 20);
		return false;
	};
	appliedFirefoxHack = /*@__PURE__*/ new Set();
	wrappingWhiteSpace = [
		"pre-wrap",
		"normal",
		"pre-line",
		"break-spaces"
	];
	heightChangeFlag = false;
	HeightOracle = class {
		constructor(lineWrapping) {
			this.lineWrapping = lineWrapping;
			this.doc = Text.empty;
			this.heightSamples = {};
			this.lineHeight = 14;
			this.charWidth = 7;
			this.textHeight = 14;
			this.lineLength = 30;
		}
		heightForGap(from, to) {
			let lines = this.doc.lineAt(to).number - this.doc.lineAt(from).number + 1;
			if (this.lineWrapping) lines += Math.max(0, Math.ceil((to - from - lines * this.lineLength * .5) / this.lineLength));
			return this.lineHeight * lines;
		}
		heightForLine(length) {
			if (!this.lineWrapping) return this.lineHeight;
			return (1 + Math.max(0, Math.ceil((length - this.lineLength) / Math.max(1, this.lineLength - 5)))) * this.lineHeight;
		}
		setDoc(doc) {
			this.doc = doc;
			return this;
		}
		mustRefreshForWrapping(whiteSpace) {
			return wrappingWhiteSpace.indexOf(whiteSpace) > -1 != this.lineWrapping;
		}
		mustRefreshForHeights(lineHeights) {
			let newHeight = false;
			for (let i = 0; i < lineHeights.length; i++) {
				let h = lineHeights[i];
				if (h < 0) i++;
				else if (!this.heightSamples[Math.floor(h * 10)]) {
					newHeight = true;
					this.heightSamples[Math.floor(h * 10)] = true;
				}
			}
			return newHeight;
		}
		refresh(whiteSpace, lineHeight, charWidth, textHeight, lineLength, knownHeights) {
			let lineWrapping = wrappingWhiteSpace.indexOf(whiteSpace) > -1;
			let changed = Math.abs(lineHeight - this.lineHeight) > .3 || this.lineWrapping != lineWrapping;
			this.lineWrapping = lineWrapping;
			this.lineHeight = lineHeight;
			this.charWidth = charWidth;
			this.textHeight = textHeight;
			this.lineLength = lineLength;
			if (changed) {
				this.heightSamples = {};
				for (let i = 0; i < knownHeights.length; i++) {
					let h = knownHeights[i];
					if (h < 0) i++;
					else this.heightSamples[Math.floor(h * 10)] = true;
				}
			}
			return changed;
		}
	};
	MeasuredHeights = class {
		constructor(from, heights, gaps) {
			this.from = from;
			this.heights = heights;
			this.gaps = gaps;
			this.index = 0;
		}
		get more() {
			return this.index < this.heights.length;
		}
		hasGap(from, to) {
			if (this.gaps) {
				for (let g of this.gaps) if (g.from < to && g.to > from) return true;
			}
			return false;
		}
	};
	BlockInfo = class BlockInfo {
		/**
		@internal
		*/
		constructor(from, length, top, height, _content) {
			this.from = from;
			this.length = length;
			this.top = top;
			this.height = height;
			this._content = _content;
		}
		/**
		The type of element this is. When querying lines, this may be
		an array of all the blocks that make up the line.
		*/
		get type() {
			return typeof this._content == "number" ? BlockType.Text : Array.isArray(this._content) ? this._content : this._content.type;
		}
		/**
		The end of the element as a document position.
		*/
		get to() {
			return this.from + this.length;
		}
		/**
		The bottom position of the element.
		*/
		get bottom() {
			return this.top + this.height;
		}
		/**
		If this is a widget block, this will return the widget
		associated with it.
		*/
		get widget() {
			return this._content instanceof PointDecoration ? this._content.widget : null;
		}
		/**
		If this is a textblock, this holds the number of line breaks
		that appear in widgets inside the block.
		*/
		get widgetLineBreaks() {
			return typeof this._content == "number" ? this._content : 0;
		}
		/**
		@internal
		*/
		join(other) {
			let content = (Array.isArray(this._content) ? this._content : [this]).concat(Array.isArray(other._content) ? other._content : [other]);
			return new BlockInfo(this.from, this.length + other.length, this.top, this.height + other.height, content);
		}
	};
	QueryType = /*@__PURE__*/ (function(QueryType) {
		QueryType[QueryType["ByPos"] = 0] = "ByPos";
		QueryType[QueryType["ByHeight"] = 1] = "ByHeight";
		QueryType[QueryType["ByPosNoHeight"] = 2] = "ByPosNoHeight";
		return QueryType;
	})(QueryType || (QueryType = {}));
	Epsilon = .001;
	HeightMap = class HeightMap {
		constructor(length, height, flags = 2) {
			this.length = length;
			this.height = height;
			this.flags = flags;
		}
		get outdated() {
			return (this.flags & 2) > 0;
		}
		set outdated(value) {
			this.flags = (value ? 2 : 0) | this.flags & -3;
		}
		setHeight(height) {
			if (this.height != height) {
				if (Math.abs(this.height - height) > Epsilon) heightChangeFlag = true;
				this.height = height;
			}
		}
		replace(_from, _to, nodes) {
			return HeightMap.of(nodes);
		}
		decomposeLeft(_to, result) {
			result.push(this);
		}
		decomposeRight(_from, result) {
			result.push(this);
		}
		applyChanges(decorations, oldDoc, oracle, changes) {
			let me = this, doc = oracle.doc;
			for (let i = changes.length - 1; i >= 0; i--) {
				let { fromA, toA, fromB, toB } = changes[i];
				let start = me.lineAt(fromA, QueryType.ByPosNoHeight, oracle.setDoc(oldDoc), 0, 0);
				let end = start.to >= toA ? start : me.lineAt(toA, QueryType.ByPosNoHeight, oracle, 0, 0);
				toB += end.to - toA;
				toA = end.to;
				while (i > 0 && start.from <= changes[i - 1].toA) {
					fromA = changes[i - 1].fromA;
					fromB = changes[i - 1].fromB;
					i--;
					if (fromA < start.from) start = me.lineAt(fromA, QueryType.ByPosNoHeight, oracle, 0, 0);
				}
				fromB += start.from - fromA;
				fromA = start.from;
				let nodes = NodeBuilder.build(oracle.setDoc(doc), decorations, fromB, toB);
				me = replace(me, me.replace(fromA, toA, nodes));
			}
			return me.updateHeight(oracle, 0);
		}
		static empty() {
			return new HeightMapText(0, 0, 0);
		}
		static of(nodes) {
			if (nodes.length == 1) return nodes[0];
			let i = 0, j = nodes.length, before = 0, after = 0;
			for (;;) if (i == j) {
				if (before > after * 2) {
					let split = nodes[i - 1];
					if (split.break) nodes.splice(--i, 1, split.left, null, split.right);
					else nodes.splice(--i, 1, split.left, split.right);
					j += 1 + split.break;
					before -= split.size;
				} else if (after > before * 2) {
					let split = nodes[j];
					if (split.break) nodes.splice(j, 1, split.left, null, split.right);
					else nodes.splice(j, 1, split.left, split.right);
					j += 2 + split.break;
					after -= split.size;
				} else break;
			} else if (before < after) {
				let next = nodes[i++];
				if (next) before += next.size;
			} else {
				let next = nodes[--j];
				if (next) after += next.size;
			}
			let brk = false;
			if (nodes[i - 1] == null) {
				brk = true;
				i--;
			} else if (nodes[i] == null) {
				brk = true;
				j++;
			}
			return new HeightMapBranch(HeightMap.of(nodes.slice(0, i)), brk, HeightMap.of(nodes.slice(j)));
		}
	};
	HeightMap.prototype.size = 1;
	SpaceDeco = /*@__PURE__*/ Decoration.replace({});
	HeightMapBlock = class extends HeightMap {
		constructor(length, height, deco) {
			super(length, height);
			this.deco = deco;
			this.spaceAbove = 0;
		}
		mainBlock(top, offset) {
			return new BlockInfo(offset, this.length, top + this.spaceAbove, this.height - this.spaceAbove, this.deco || 0);
		}
		blockAt(height, _oracle, top, offset) {
			return this.spaceAbove && height < top + this.spaceAbove ? new BlockInfo(offset, 0, top, this.spaceAbove, SpaceDeco) : this.mainBlock(top, offset);
		}
		lineAt(_value, _type, oracle, top, offset) {
			let main = this.mainBlock(top, offset);
			return this.spaceAbove ? this.blockAt(0, oracle, top, offset).join(main) : main;
		}
		forEachLine(from, to, oracle, top, offset, f) {
			if (from <= offset + this.length && to >= offset) f(this.lineAt(0, QueryType.ByPos, oracle, top, offset));
		}
		setMeasuredHeight(measured) {
			let next = measured.heights[measured.index++];
			if (next < 0) {
				this.spaceAbove = -next;
				next = measured.heights[measured.index++];
			} else this.spaceAbove = 0;
			this.setHeight(next);
		}
		updateHeight(oracle, offset = 0, _force = false, measured) {
			if (measured && measured.from <= offset && measured.more) this.setMeasuredHeight(measured);
			this.outdated = false;
			return this;
		}
		toString() {
			return `block(${this.length})`;
		}
	};
	HeightMapText = class HeightMapText extends HeightMapBlock {
		constructor(length, height, above) {
			super(length, height, null);
			this.collapsed = 0;
			this.widgetHeight = 0;
			this.breaks = 0;
			this.spaceAbove = above;
		}
		mainBlock(top, offset) {
			return new BlockInfo(offset, this.length, top + this.spaceAbove, this.height - this.spaceAbove, this.breaks);
		}
		replace(_from, _to, nodes) {
			let node = nodes[0];
			if (nodes.length == 1 && (node instanceof HeightMapText || node instanceof HeightMapGap && node.flags & 4) && Math.abs(this.length - node.length) < 10) {
				if (node instanceof HeightMapGap) node = new HeightMapText(node.length, this.height, this.spaceAbove);
				else node.height = this.height;
				if (!this.outdated) node.outdated = false;
				return node;
			} else return HeightMap.of(nodes);
		}
		updateHeight(oracle, offset = 0, force = false, measured) {
			let estimate = force || this.outdated;
			if (measured && measured.from <= offset && measured.more) {
				this.setMeasuredHeight(measured);
				if (measured.hasGap(offset, offset + this.length)) estimate = true;
			}
			if (estimate) {
				this.spaceAbove = 0;
				this.setHeight(Math.max(this.widgetHeight, oracle.heightForLine(this.length - this.collapsed)) + this.breaks * oracle.lineHeight);
			}
			this.outdated = false;
			return this;
		}
		toString() {
			return `line(${this.length}${this.collapsed ? -this.collapsed : ""}${this.widgetHeight ? ":" + this.widgetHeight : ""})`;
		}
	};
	HeightMapGap = class HeightMapGap extends HeightMap {
		constructor(length) {
			super(length, 0);
		}
		heightMetrics(oracle, offset) {
			let firstLine = oracle.doc.lineAt(offset).number, lastLine = oracle.doc.lineAt(offset + this.length).number;
			let lines = lastLine - firstLine + 1;
			let perLine, perChar = 0;
			if (oracle.lineWrapping) {
				let totalPerLine = Math.min(this.height, oracle.lineHeight * lines);
				perLine = totalPerLine / lines;
				if (this.length > lines + 1) perChar = (this.height - totalPerLine) / (this.length - lines - 1);
			} else perLine = this.height / lines;
			return {
				firstLine,
				lastLine,
				perLine,
				perChar
			};
		}
		blockAt(height, oracle, top, offset) {
			let { firstLine, lastLine, perLine, perChar } = this.heightMetrics(oracle, offset);
			if (oracle.lineWrapping) {
				let guess = offset + (height < oracle.lineHeight ? 0 : Math.round(Math.max(0, Math.min(1, (height - top) / this.height)) * this.length));
				let line = oracle.doc.lineAt(guess), lineHeight = perLine + line.length * perChar;
				let lineTop = Math.max(top, height - lineHeight / 2);
				return new BlockInfo(line.from, line.length, lineTop, lineHeight, 0);
			} else {
				let line = Math.max(0, Math.min(lastLine - firstLine, Math.floor((height - top) / perLine)));
				let { from, length } = oracle.doc.line(firstLine + line);
				return new BlockInfo(from, length, top + perLine * line, perLine, 0);
			}
		}
		lineAt(value, type, oracle, top, offset) {
			if (type == QueryType.ByHeight) return this.blockAt(value, oracle, top, offset);
			if (type == QueryType.ByPosNoHeight) {
				let { from, to } = oracle.doc.lineAt(value);
				return new BlockInfo(from, to - from, 0, 0, 0);
			}
			let { firstLine, perLine, perChar } = this.heightMetrics(oracle, offset);
			let line = oracle.doc.lineAt(value), lineHeight = perLine + line.length * perChar;
			let linesAbove = line.number - firstLine;
			let lineTop = top + perLine * linesAbove + perChar * (line.from - offset - linesAbove);
			return new BlockInfo(line.from, line.length, Math.max(top, Math.min(lineTop, top + this.height - lineHeight)), lineHeight, 0);
		}
		forEachLine(from, to, oracle, top, offset, f) {
			from = Math.max(from, offset);
			to = Math.min(to, offset + this.length);
			let { firstLine, perLine, perChar } = this.heightMetrics(oracle, offset);
			for (let pos = from, lineTop = top; pos <= to;) {
				let line = oracle.doc.lineAt(pos);
				if (pos == from) {
					let linesAbove = line.number - firstLine;
					lineTop += perLine * linesAbove + perChar * (from - offset - linesAbove);
				}
				let lineHeight = perLine + perChar * line.length;
				f(new BlockInfo(line.from, line.length, lineTop, lineHeight, 0));
				lineTop += lineHeight;
				pos = line.to + 1;
			}
		}
		replace(from, to, nodes) {
			let after = this.length - to;
			if (after > 0) {
				let last = nodes[nodes.length - 1];
				if (last instanceof HeightMapGap) nodes[nodes.length - 1] = new HeightMapGap(last.length + after);
				else nodes.push(null, new HeightMapGap(after - 1));
			}
			if (from > 0) {
				let first = nodes[0];
				if (first instanceof HeightMapGap) nodes[0] = new HeightMapGap(from + first.length);
				else nodes.unshift(new HeightMapGap(from - 1), null);
			}
			return HeightMap.of(nodes);
		}
		decomposeLeft(to, result) {
			result.push(new HeightMapGap(to - 1), null);
		}
		decomposeRight(from, result) {
			result.push(null, new HeightMapGap(this.length - from - 1));
		}
		updateHeight(oracle, offset = 0, force = false, measured) {
			let end = offset + this.length;
			if (measured && measured.from <= offset + this.length && measured.more) {
				let nodes = [], pos = Math.max(offset, measured.from), singleHeight = -1;
				if (measured.from > offset) nodes.push(new HeightMapGap(measured.from - offset - 1).updateHeight(oracle, offset));
				while (pos <= end && measured.more) {
					let len = oracle.doc.lineAt(pos).length;
					if (nodes.length) nodes.push(null);
					let height = measured.heights[measured.index++], above = 0;
					if (height < 0) {
						above = -height;
						height = measured.heights[measured.index++];
					}
					if (singleHeight == -1) singleHeight = height;
					else if (Math.abs(height - singleHeight) >= Epsilon) singleHeight = -2;
					let line = new HeightMapText(len, height, above);
					line.outdated = false;
					nodes.push(line);
					pos += len + 1;
				}
				if (pos <= end) nodes.push(null, new HeightMapGap(end - pos).updateHeight(oracle, pos));
				let result = HeightMap.of(nodes);
				if (singleHeight < 0 || Math.abs(result.height - this.height) >= Epsilon || Math.abs(singleHeight - this.heightMetrics(oracle, offset).perLine) >= Epsilon) heightChangeFlag = true;
				return replace(this, result);
			} else if (force || this.outdated) {
				this.setHeight(oracle.heightForGap(offset, offset + this.length));
				this.outdated = false;
			}
			return this;
		}
		toString() {
			return `gap(${this.length})`;
		}
	};
	HeightMapBranch = class extends HeightMap {
		constructor(left, brk, right) {
			super(left.length + (brk ? 1 : 0) + right.length, left.height + right.height, (brk ? 1 : 0) | (left.outdated || right.outdated ? 2 : 0));
			this.left = left;
			this.right = right;
			this.size = left.size + right.size;
		}
		get break() {
			return this.flags & 1;
		}
		blockAt(height, oracle, top, offset) {
			let mid = top + this.left.height;
			return height < mid ? this.left.blockAt(height, oracle, top, offset) : this.right.blockAt(height, oracle, mid, offset + this.left.length + this.break);
		}
		lineAt(value, type, oracle, top, offset) {
			let rightTop = top + this.left.height, rightOffset = offset + this.left.length + this.break;
			let left = type == QueryType.ByHeight ? value < rightTop : value < rightOffset;
			let base = left ? this.left.lineAt(value, type, oracle, top, offset) : this.right.lineAt(value, type, oracle, rightTop, rightOffset);
			if (this.break || (left ? base.to < rightOffset : base.from > rightOffset)) return base;
			let subQuery = type == QueryType.ByPosNoHeight ? QueryType.ByPosNoHeight : QueryType.ByPos;
			if (left) return base.join(this.right.lineAt(rightOffset, subQuery, oracle, rightTop, rightOffset));
			else return this.left.lineAt(rightOffset, subQuery, oracle, top, offset).join(base);
		}
		forEachLine(from, to, oracle, top, offset, f) {
			let rightTop = top + this.left.height, rightOffset = offset + this.left.length + this.break;
			if (this.break) {
				if (from < rightOffset) this.left.forEachLine(from, to, oracle, top, offset, f);
				if (to >= rightOffset) this.right.forEachLine(from, to, oracle, rightTop, rightOffset, f);
			} else {
				let mid = this.lineAt(rightOffset, QueryType.ByPos, oracle, top, offset);
				if (from < mid.from) this.left.forEachLine(from, Math.min(to, mid.from - 1), oracle, top, offset, f);
				if (mid.to >= from && mid.from <= to) f(mid);
				if (to > mid.to) this.right.forEachLine(Math.max(from, mid.to + 1), to, oracle, rightTop, rightOffset, f);
			}
		}
		replace(from, to, nodes) {
			let rightStart = this.left.length + this.break;
			if (to < rightStart) return this.balanced(this.left.replace(from, to, nodes), this.right);
			if (from > this.left.length) return this.balanced(this.left, this.right.replace(from - rightStart, to - rightStart, nodes));
			let result = [];
			if (from > 0) this.decomposeLeft(from, result);
			let left = result.length;
			for (let node of nodes) result.push(node);
			if (from > 0) mergeGaps(result, left - 1);
			if (to < this.length) {
				let right = result.length;
				this.decomposeRight(to, result);
				mergeGaps(result, right);
			}
			return HeightMap.of(result);
		}
		decomposeLeft(to, result) {
			let left = this.left.length;
			if (to <= left) return this.left.decomposeLeft(to, result);
			result.push(this.left);
			if (this.break) {
				left++;
				if (to >= left) result.push(null);
			}
			if (to > left) this.right.decomposeLeft(to - left, result);
		}
		decomposeRight(from, result) {
			let left = this.left.length, right = left + this.break;
			if (from >= right) return this.right.decomposeRight(from - right, result);
			if (from < left) this.left.decomposeRight(from, result);
			if (this.break && from < right) result.push(null);
			result.push(this.right);
		}
		balanced(left, right) {
			if (left.size > 2 * right.size || right.size > 2 * left.size) return HeightMap.of(this.break ? [
				left,
				null,
				right
			] : [left, right]);
			this.left = replace(this.left, left);
			this.right = replace(this.right, right);
			this.setHeight(left.height + right.height);
			this.outdated = left.outdated || right.outdated;
			this.size = left.size + right.size;
			this.length = left.length + this.break + right.length;
			return this;
		}
		updateHeight(oracle, offset = 0, force = false, measured) {
			let { left, right } = this, rightStart = offset + left.length + this.break, rebalance = null;
			if (measured && measured.from <= offset + left.length && measured.more) rebalance = left = left.updateHeight(oracle, offset, force, measured);
			else left.updateHeight(oracle, offset, force);
			if (measured && measured.from <= rightStart + right.length && measured.more) rebalance = right = right.updateHeight(oracle, rightStart, force, measured);
			else right.updateHeight(oracle, rightStart, force);
			if (rebalance) return this.balanced(left, right);
			this.height = this.left.height + this.right.height;
			this.outdated = false;
			return this;
		}
		toString() {
			return this.left + (this.break ? " " : "-") + this.right;
		}
	};
	relevantWidgetHeight = 5;
	NodeBuilder = class NodeBuilder {
		constructor(pos, oracle) {
			this.pos = pos;
			this.oracle = oracle;
			this.nodes = [];
			this.lineStart = -1;
			this.lineEnd = -1;
			this.covering = null;
			this.writtenTo = pos;
		}
		get isCovered() {
			return this.covering && this.nodes[this.nodes.length - 1] == this.covering;
		}
		span(_from, to) {
			if (this.lineStart > -1) {
				let end = Math.min(to, this.lineEnd), last = this.nodes[this.nodes.length - 1];
				if (last instanceof HeightMapText) last.length += end - this.pos;
				else if (end > this.pos || !this.isCovered) this.nodes.push(new HeightMapText(end - this.pos, -1, 0));
				this.writtenTo = end;
				if (to > end) {
					this.nodes.push(null);
					this.writtenTo++;
					this.lineStart = -1;
				}
			}
			this.pos = to;
		}
		point(from, to, deco) {
			if (from < to || deco.heightRelevant) {
				let height = deco.widget ? deco.widget.estimatedHeight : 0;
				let breaks = deco.widget ? deco.widget.lineBreaks : 0;
				if (height < 0) height = this.oracle.lineHeight;
				let len = to - from;
				if (deco.block) this.addBlock(new HeightMapBlock(len, height, deco));
				else if (len || breaks || height >= relevantWidgetHeight) this.addLineDeco(height, breaks, len);
			} else if (to > from) this.span(from, to);
			if (this.lineEnd > -1 && this.lineEnd < this.pos) this.lineEnd = this.oracle.doc.lineAt(this.pos).to;
		}
		enterLine() {
			if (this.lineStart > -1) return;
			let { from, to } = this.oracle.doc.lineAt(this.pos);
			this.lineStart = from;
			this.lineEnd = to;
			if (this.writtenTo < from) {
				if (this.writtenTo < from - 1 || this.nodes[this.nodes.length - 1] == null) this.nodes.push(this.blankContent(this.writtenTo, from - 1));
				this.nodes.push(null);
			}
			if (this.pos > from) this.nodes.push(new HeightMapText(this.pos - from, -1, 0));
			this.writtenTo = this.pos;
		}
		blankContent(from, to) {
			let gap = new HeightMapGap(to - from);
			if (this.oracle.doc.lineAt(from).to == to) gap.flags |= 4;
			return gap;
		}
		ensureLine() {
			this.enterLine();
			let last = this.nodes.length ? this.nodes[this.nodes.length - 1] : null;
			if (last instanceof HeightMapText) return last;
			let line = new HeightMapText(0, -1, 0);
			this.nodes.push(line);
			return line;
		}
		addBlock(block) {
			this.enterLine();
			let deco = block.deco;
			if (deco && deco.startSide > 0 && !this.isCovered) this.ensureLine();
			this.nodes.push(block);
			this.writtenTo = this.pos = this.pos + block.length;
			if (deco && deco.endSide > 0) this.covering = block;
		}
		addLineDeco(height, breaks, length) {
			let line = this.ensureLine();
			line.length += length;
			line.collapsed += length;
			line.widgetHeight = Math.max(line.widgetHeight, height);
			line.breaks += breaks;
			this.writtenTo = this.pos = this.pos + length;
		}
		finish(from) {
			let last = this.nodes.length == 0 ? null : this.nodes[this.nodes.length - 1];
			if (this.lineStart > -1 && !(last instanceof HeightMapText) && !this.isCovered) this.nodes.push(new HeightMapText(0, -1, 0));
			else if (this.writtenTo < this.pos || last == null) this.nodes.push(this.blankContent(this.writtenTo, this.pos));
			let pos = from;
			for (let node of this.nodes) {
				if (node instanceof HeightMapText) node.updateHeight(this.oracle, pos);
				pos += node ? node.length : 1;
			}
			return this.nodes;
		}
		static build(oracle, decorations, from, to) {
			let builder = new NodeBuilder(from, oracle);
			RangeSet.spans(decorations, from, to, builder, 0);
			return builder.finish(from);
		}
	};
	DecorationComparator = class {
		constructor() {
			this.changes = [];
		}
		compareRange() {}
		comparePoint(from, to, a, b) {
			if (from < to || a && a.heightRelevant || b && b.heightRelevant) addRange(from, to, this.changes, 5);
		}
	};
	LineGap = class {
		constructor(from, to, size, displaySize) {
			this.from = from;
			this.to = to;
			this.size = size;
			this.displaySize = displaySize;
		}
		static same(a, b) {
			if (a.length != b.length) return false;
			for (let i = 0; i < a.length; i++) {
				let gA = a[i], gB = b[i];
				if (gA.from != gB.from || gA.to != gB.to || gA.size != gB.size) return false;
			}
			return true;
		}
		draw(viewState, wrapping) {
			return Decoration.replace({ widget: new LineGapWidget(this.displaySize * (wrapping ? viewState.scaleY : viewState.scaleX), wrapping) }).range(this.from, this.to);
		}
	};
	LineGapWidget = class extends WidgetType {
		constructor(size, vertical) {
			super();
			this.size = size;
			this.vertical = vertical;
		}
		eq(other) {
			return other.size == this.size && other.vertical == this.vertical;
		}
		toDOM() {
			let elt = document.createElement("div");
			if (this.vertical) elt.style.height = this.size + "px";
			else {
				elt.style.width = this.size + "px";
				elt.style.height = "2px";
				elt.style.display = "inline-block";
			}
			return elt;
		}
		get estimatedHeight() {
			return this.vertical ? this.size : -1;
		}
	};
	ViewState = class {
		constructor(view, state) {
			this.view = view;
			this.state = state;
			this.pixelViewport = {
				left: 0,
				right: window.innerWidth,
				top: 0,
				bottom: 0
			};
			this.inView = true;
			this.paddingTop = 0;
			this.paddingBottom = 0;
			this.contentDOMWidth = 0;
			this.contentDOMHeight = 0;
			this.editorHeight = 0;
			this.editorWidth = 0;
			this.scaleX = 1;
			this.scaleY = 1;
			this.scrollOffset = 0;
			this.scrolledToBottom = false;
			this.scrollAnchorPos = 0;
			this.scrollAnchorHeight = -1;
			this.scaler = IdScaler;
			this.scrollTarget = null;
			this.printing = false;
			this.mustMeasureContent = true;
			this.defaultTextDirection = Direction.LTR;
			this.visibleRanges = [];
			this.mustEnforceCursorAssoc = false;
			let guessWrapping = state.facet(contentAttributes).some((v) => typeof v != "function" && v.class == "cm-lineWrapping");
			this.heightOracle = new HeightOracle(guessWrapping);
			this.stateDeco = staticDeco(state);
			this.heightMap = HeightMap.empty().applyChanges(this.stateDeco, Text.empty, this.heightOracle.setDoc(state.doc), [new ChangedRange(0, 0, 0, state.doc.length)]);
			for (let i = 0; i < 2; i++) {
				this.viewport = this.getViewport(0, null);
				if (!this.updateForViewport()) break;
			}
			this.updateViewportLines();
			this.lineGaps = this.ensureLineGaps([]);
			this.lineGapDeco = Decoration.set(this.lineGaps.map((gap) => gap.draw(this, guessWrapping)));
			this.scrollParent = view.scrollDOM;
			this.computeVisibleRanges();
		}
		updateForViewport() {
			let viewports = [this.viewport], { main } = this.state.selection;
			for (let i = 0; i <= 1; i++) {
				let pos = i ? main.head : main.anchor;
				if (!viewports.some(({ from, to }) => pos >= from && pos <= to)) {
					let { from, to } = this.lineBlockAt(pos);
					viewports.push(new Viewport(from, to));
				}
			}
			this.viewports = viewports.sort((a, b) => a.from - b.from);
			return this.updateScaler();
		}
		updateScaler() {
			let scaler = this.scaler;
			this.scaler = this.heightMap.height <= 7e6 ? IdScaler : BigScaler.get(this.heightOracle, this.heightMap, this.viewports);
			return scaler.eq(this.scaler) ? 0 : 2;
		}
		updateViewportLines() {
			this.viewportLines = [];
			this.heightMap.forEachLine(this.viewport.from, this.viewport.to, this.heightOracle.setDoc(this.state.doc), 0, 0, (block) => {
				this.viewportLines.push(scaleBlock(block, this.scaler));
			});
		}
		update(update, scrollTarget = null) {
			this.state = update.state;
			let prevDeco = this.stateDeco;
			this.stateDeco = staticDeco(this.state);
			let contentChanges = update.changedRanges;
			let heightChanges = ChangedRange.extendWithRanges(contentChanges, heightRelevantDecoChanges(prevDeco, this.stateDeco, update ? update.changes : ChangeSet.empty(this.state.doc.length)));
			let prevHeight = this.heightMap.height;
			let scrollAnchor = this.scrolledToBottom ? null : this.scrollAnchorAt(this.scrollOffset);
			clearHeightChangeFlag();
			this.heightMap = this.heightMap.applyChanges(this.stateDeco, update.startState.doc, this.heightOracle.setDoc(this.state.doc), heightChanges);
			if (this.heightMap.height != prevHeight || heightChangeFlag) update.flags |= 2;
			if (scrollAnchor) {
				this.scrollAnchorPos = update.changes.mapPos(scrollAnchor.from, -1);
				this.scrollAnchorHeight = scrollAnchor.top;
			} else {
				this.scrollAnchorPos = -1;
				this.scrollAnchorHeight = prevHeight;
			}
			let viewport = heightChanges.length ? this.mapViewport(this.viewport, update.changes) : this.viewport;
			if (scrollTarget && (scrollTarget.range.head < viewport.from || scrollTarget.range.head > viewport.to) || !this.viewportIsAppropriate(viewport)) viewport = this.getViewport(0, scrollTarget);
			let viewportChange = viewport.from != this.viewport.from || viewport.to != this.viewport.to;
			this.viewport = viewport;
			update.flags |= this.updateForViewport();
			if (viewportChange || !update.changes.empty || update.flags & 2) this.updateViewportLines();
			if (this.lineGaps.length || this.viewport.to - this.viewport.from > 4e3) this.updateLineGaps(this.ensureLineGaps(this.mapLineGaps(this.lineGaps, update.changes)));
			update.flags |= this.computeVisibleRanges(update.changes);
			if (scrollTarget) this.scrollTarget = scrollTarget;
			if (!this.mustEnforceCursorAssoc && (update.selectionSet || update.focusChanged) && update.view.lineWrapping && update.state.selection.main.empty && update.state.selection.main.assoc && !update.state.facet(nativeSelectionHidden)) this.mustEnforceCursorAssoc = true;
		}
		measure() {
			let { view } = this, dom = view.contentDOM, style = window.getComputedStyle(dom);
			let oracle = this.heightOracle;
			let whiteSpace = style.whiteSpace;
			this.defaultTextDirection = style.direction == "rtl" ? Direction.RTL : Direction.LTR;
			let refresh = this.heightOracle.mustRefreshForWrapping(whiteSpace) || this.mustMeasureContent === "refresh";
			let domRect = dom.getBoundingClientRect();
			let measureContent = refresh || this.mustMeasureContent || this.contentDOMHeight != domRect.height;
			this.contentDOMHeight = domRect.height;
			this.mustMeasureContent = false;
			let result = 0, bias = 0;
			if (domRect.width && domRect.height) {
				let { scaleX, scaleY } = getScale(dom, domRect);
				if (scaleX > .005 && Math.abs(this.scaleX - scaleX) > .005 || scaleY > .005 && Math.abs(this.scaleY - scaleY) > .005) {
					this.scaleX = scaleX;
					this.scaleY = scaleY;
					result |= 16;
					refresh = measureContent = true;
				}
			}
			let paddingTop = (parseInt(style.paddingTop) || 0) * this.scaleY;
			let paddingBottom = (parseInt(style.paddingBottom) || 0) * this.scaleY;
			if (this.paddingTop != paddingTop || this.paddingBottom != paddingBottom) {
				this.paddingTop = paddingTop;
				this.paddingBottom = paddingBottom;
				result |= 18;
			}
			if (this.editorWidth != view.scrollDOM.clientWidth) {
				if (oracle.lineWrapping) measureContent = true;
				this.editorWidth = view.scrollDOM.clientWidth;
				result |= 16;
			}
			let scrollParent = scrollableParents(this.view.contentDOM, false).y;
			if (scrollParent != this.scrollParent) {
				this.scrollParent = scrollParent;
				this.scrollAnchorHeight = -1;
				this.scrollOffset = 0;
			}
			let scrollOffset = this.getScrollOffset();
			if (this.scrollOffset != scrollOffset) {
				this.scrollAnchorHeight = -1;
				this.scrollOffset = scrollOffset;
			}
			this.scrolledToBottom = isScrolledToBottom(this.scrollParent || view.win);
			let pixelViewport = (this.printing ? fullPixelRange : visiblePixelRange)(dom, this.paddingTop);
			let dTop = pixelViewport.top - this.pixelViewport.top, dBottom = pixelViewport.bottom - this.pixelViewport.bottom;
			this.pixelViewport = pixelViewport;
			let inView = this.pixelViewport.bottom > this.pixelViewport.top && this.pixelViewport.right > this.pixelViewport.left;
			if (inView != this.inView) {
				this.inView = inView;
				if (inView) measureContent = true;
			}
			if (!this.inView && !this.scrollTarget && !inWindow(view.dom)) return 0;
			let contentWidth = domRect.width, oldContentWidth = this.contentDOMWidth;
			if (oldContentWidth != contentWidth || this.editorHeight != view.scrollDOM.clientHeight) {
				this.contentDOMWidth = domRect.width;
				this.editorHeight = view.scrollDOM.clientHeight;
				result |= 16;
			}
			if (measureContent) {
				let lineHeights = view.docView.measureVisibleLineHeights(this.viewport);
				if (oracle.mustRefreshForHeights(lineHeights)) refresh = true;
				if (refresh || oracle.lineWrapping && Math.abs(contentWidth - oldContentWidth) > oracle.charWidth) {
					let { lineHeight, charWidth, textHeight } = view.docView.measureTextSize();
					refresh = lineHeight > 0 && oracle.refresh(whiteSpace, lineHeight, charWidth, textHeight, Math.max(5, contentWidth / charWidth), lineHeights);
					if (refresh) {
						view.docView.minWidth = 0;
						result |= 16;
					}
				}
				if (dTop > 0 && dBottom > 0) bias = Math.max(dTop, dBottom);
				else if (dTop < 0 && dBottom < 0) bias = Math.min(dTop, dBottom);
				clearHeightChangeFlag();
				for (let vp of this.viewports) {
					let heights = vp.from == this.viewport.from ? lineHeights : view.docView.measureVisibleLineHeights(vp);
					let wrapGaps = this.lineGaps.length && this.heightOracle.lineWrapping ? this.lineGaps : null;
					this.heightMap = (refresh ? HeightMap.empty().applyChanges(this.stateDeco, Text.empty, this.heightOracle, [new ChangedRange(0, 0, 0, view.state.doc.length)]) : this.heightMap).updateHeight(oracle, 0, refresh, new MeasuredHeights(vp.from, heights, wrapGaps));
				}
				if (heightChangeFlag) result |= 2;
			}
			let viewportChange = !this.viewportIsAppropriate(this.viewport, bias) || this.scrollTarget && (this.scrollTarget.range.head < this.viewport.from || this.scrollTarget.range.head > this.viewport.to);
			if (viewportChange) {
				if (result & 2) result |= this.updateScaler();
				this.viewport = this.getViewport(bias, this.scrollTarget);
				result |= this.updateForViewport();
			}
			if (result & 2 || viewportChange) this.updateViewportLines();
			if (this.lineGaps.length || this.viewport.to - this.viewport.from > 4e3) this.updateLineGaps(this.ensureLineGaps(refresh ? [] : this.lineGaps, view));
			result |= this.computeVisibleRanges();
			if (this.mustEnforceCursorAssoc) {
				this.mustEnforceCursorAssoc = false;
				view.docView.enforceCursorAssoc();
			}
			return result;
		}
		setMustMeasure() {
			if (!this.mustMeasureContent) this.mustMeasureContent = true;
		}
		get visibleTop() {
			return this.scaler.fromDOM(this.pixelViewport.top);
		}
		get visibleBottom() {
			return this.scaler.fromDOM(this.pixelViewport.bottom);
		}
		getViewport(bias, scrollTarget) {
			let marginTop = .5 - Math.max(-.5, Math.min(.5, bias / 1e3 / 2));
			let map = this.heightMap, oracle = this.heightOracle;
			let { visibleTop, visibleBottom } = this;
			let viewport = new Viewport(map.lineAt(visibleTop - marginTop * 1e3, QueryType.ByHeight, oracle, 0, 0).from, map.lineAt(visibleBottom + (1 - marginTop) * 1e3, QueryType.ByHeight, oracle, 0, 0).to);
			if (scrollTarget) {
				let { head } = scrollTarget.range;
				if (head < viewport.from || head > viewport.to) {
					let viewHeight = Math.min(this.editorHeight, this.pixelViewport.bottom - this.pixelViewport.top);
					let block = map.lineAt(head, QueryType.ByPos, oracle, 0, 0), topPos;
					if (scrollTarget.y == "center") topPos = (block.top + block.bottom) / 2 - viewHeight / 2;
					else if (scrollTarget.y == "start" || scrollTarget.y == "nearest" && head < viewport.from) topPos = block.top;
					else topPos = block.bottom - viewHeight;
					viewport = new Viewport(map.lineAt(topPos - 500, QueryType.ByHeight, oracle, 0, 0).from, map.lineAt(topPos + viewHeight + 500, QueryType.ByHeight, oracle, 0, 0).to);
				}
			}
			return viewport;
		}
		mapViewport(viewport, changes) {
			let from = changes.mapPos(viewport.from, -1), to = changes.mapPos(viewport.to, 1);
			return new Viewport(this.heightMap.lineAt(from, QueryType.ByPos, this.heightOracle, 0, 0).from, this.heightMap.lineAt(to, QueryType.ByPos, this.heightOracle, 0, 0).to);
		}
		viewportIsAppropriate({ from, to }, bias = 0) {
			if (!this.inView) return true;
			let { top } = this.heightMap.lineAt(from, QueryType.ByPos, this.heightOracle, 0, 0);
			let { bottom } = this.heightMap.lineAt(to, QueryType.ByPos, this.heightOracle, 0, 0);
			let { visibleTop, visibleBottom } = this;
			return (from == 0 || top <= visibleTop - Math.max(10, Math.min(-bias, 250))) && (to == this.state.doc.length || bottom >= visibleBottom + Math.max(10, Math.min(bias, 250))) && top > visibleTop - 2e3 && bottom < visibleBottom + 2e3;
		}
		mapLineGaps(gaps, changes) {
			if (!gaps.length || changes.empty) return gaps;
			let mapped = [];
			for (let gap of gaps) if (!changes.touchesRange(gap.from, gap.to)) mapped.push(new LineGap(changes.mapPos(gap.from), changes.mapPos(gap.to), gap.size, gap.displaySize));
			return mapped;
		}
		ensureLineGaps(current, mayMeasure) {
			let wrapping = this.heightOracle.lineWrapping;
			let margin = wrapping ? 1e4 : 2e3, halfMargin = margin >> 1, doubleMargin = margin << 1;
			if (this.defaultTextDirection != Direction.LTR && !wrapping) return [];
			let gaps = [];
			let addGap = (from, to, line, structure) => {
				if (to - from < halfMargin) return;
				let sel = this.state.selection.main, avoid = [sel.from];
				if (!sel.empty) avoid.push(sel.to);
				for (let pos of avoid) if (pos > from && pos < to) {
					addGap(from, pos - 10, line, structure);
					addGap(pos + 10, to, line, structure);
					return;
				}
				let gap = find(current, (gap) => gap.from >= line.from && gap.to <= line.to && Math.abs(gap.from - from) < halfMargin && Math.abs(gap.to - to) < halfMargin && !avoid.some((pos) => gap.from < pos && gap.to > pos));
				if (!gap) {
					if (to < line.to && mayMeasure && wrapping && mayMeasure.visibleRanges.some((r) => r.from <= to && r.to >= to)) {
						let lineStart = mayMeasure.moveToLineBoundary(EditorSelection.cursor(to), false, true).head;
						if (lineStart > from) to = lineStart;
					}
					let size = this.gapSize(line, from, to, structure);
					gap = new LineGap(from, to, size, wrapping || size < 2e6 ? size : 2e6);
				}
				gaps.push(gap);
			};
			let checkLine = (line) => {
				if (line.length < doubleMargin || line.type != BlockType.Text) return;
				let structure = lineStructure(line.from, line.to, this.stateDeco);
				if (structure.total < doubleMargin) return;
				let target = this.scrollTarget ? this.scrollTarget.range.head : null;
				let viewFrom, viewTo;
				if (wrapping) {
					let marginHeight = margin / this.heightOracle.lineLength * this.heightOracle.lineHeight;
					let top, bot;
					if (target != null) {
						let targetFrac = findFraction(structure, target);
						let spaceFrac = ((this.visibleBottom - this.visibleTop) / 2 + marginHeight) / line.height;
						top = targetFrac - spaceFrac;
						bot = targetFrac + spaceFrac;
					} else {
						top = (this.visibleTop - line.top - marginHeight) / line.height;
						bot = (this.visibleBottom - line.top + marginHeight) / line.height;
					}
					viewFrom = findPosition(structure, top);
					viewTo = findPosition(structure, bot);
				} else {
					let totalWidth = structure.total * this.heightOracle.charWidth;
					let marginWidth = margin * this.heightOracle.charWidth;
					let horizOffset = 0;
					if (totalWidth > 2e6) {
						for (let old of current) if (old.from >= line.from && old.from < line.to && old.size != old.displaySize && old.from * this.heightOracle.charWidth + horizOffset < this.pixelViewport.left) horizOffset = old.size - old.displaySize;
					}
					let pxLeft = this.pixelViewport.left + horizOffset, pxRight = this.pixelViewport.right + horizOffset;
					let left, right;
					if (target != null) {
						let targetFrac = findFraction(structure, target);
						let spaceFrac = ((pxRight - pxLeft) / 2 + marginWidth) / totalWidth;
						left = targetFrac - spaceFrac;
						right = targetFrac + spaceFrac;
					} else {
						left = (pxLeft - marginWidth) / totalWidth;
						right = (pxRight + marginWidth) / totalWidth;
					}
					viewFrom = findPosition(structure, left);
					viewTo = findPosition(structure, right);
				}
				if (viewFrom > line.from) addGap(line.from, viewFrom, line, structure);
				if (viewTo < line.to) addGap(viewTo, line.to, line, structure);
			};
			for (let line of this.viewportLines) if (Array.isArray(line.type)) line.type.forEach(checkLine);
			else checkLine(line);
			return gaps;
		}
		gapSize(line, from, to, structure) {
			let fraction = findFraction(structure, to) - findFraction(structure, from);
			if (this.heightOracle.lineWrapping) return line.height * fraction;
			else return structure.total * this.heightOracle.charWidth * fraction;
		}
		updateLineGaps(gaps) {
			if (!LineGap.same(gaps, this.lineGaps)) {
				this.lineGaps = gaps;
				this.lineGapDeco = Decoration.set(gaps.map((gap) => gap.draw(this, this.heightOracle.lineWrapping)));
			}
		}
		computeVisibleRanges(changes) {
			let deco = this.stateDeco;
			if (this.lineGaps.length) deco = deco.concat(this.lineGapDeco);
			let ranges = [];
			RangeSet.spans(deco, this.viewport.from, this.viewport.to, {
				span(from, to) {
					ranges.push({
						from,
						to
					});
				},
				point() {}
			}, 20);
			let changed = 0;
			if (ranges.length != this.visibleRanges.length) changed = 12;
			else for (let i = 0; i < ranges.length && !(changed & 8); i++) {
				let old = this.visibleRanges[i], nw = ranges[i];
				if (old.from != nw.from || old.to != nw.to) {
					changed |= 4;
					if (!(changes && changes.mapPos(old.from, -1) == nw.from && changes.mapPos(old.to, 1) == nw.to)) changed |= 8;
				}
			}
			this.visibleRanges = ranges;
			return changed;
		}
		lineBlockAt(pos) {
			return pos >= this.viewport.from && pos <= this.viewport.to && this.viewportLines.find((b) => b.from <= pos && b.to >= pos) || scaleBlock(this.heightMap.lineAt(pos, QueryType.ByPos, this.heightOracle, 0, 0), this.scaler);
		}
		lineBlockAtHeight(height) {
			return height >= this.viewportLines[0].top && height <= this.viewportLines[this.viewportLines.length - 1].bottom && this.viewportLines.find((l) => l.top <= height && l.bottom >= height) || scaleBlock(this.heightMap.lineAt(this.scaler.fromDOM(height), QueryType.ByHeight, this.heightOracle, 0, 0), this.scaler);
		}
		getScrollOffset() {
			return this.scrollParent == this.view.scrollDOM ? this.scrollParent.scrollTop * this.scaleY : (this.scrollParent ? this.scrollParent.getBoundingClientRect().top : 0) - this.view.contentDOM.getBoundingClientRect().top;
		}
		scrollAnchorAt(scrollOffset) {
			let block = this.lineBlockAtHeight(scrollOffset + 12 - this.paddingTop);
			return block.from >= this.viewport.from || this.viewportLines[0].top - scrollOffset > 200 ? block : this.viewportLines[0];
		}
		elementAtHeight(height) {
			return scaleBlock(this.heightMap.blockAt(this.scaler.fromDOM(height), this.heightOracle, 0, 0), this.scaler);
		}
		get docHeight() {
			return this.scaler.toDOM(this.heightMap.height);
		}
		get contentHeight() {
			return this.docHeight + this.paddingTop + this.paddingBottom;
		}
	};
	Viewport = class {
		constructor(from, to) {
			this.from = from;
			this.to = to;
		}
	};
	IdScaler = {
		toDOM(n) {
			return n;
		},
		fromDOM(n) {
			return n;
		},
		scale: 1,
		eq(other) {
			return other == this;
		}
	};
	BigScaler = class BigScaler {
		constructor(scale, viewports) {
			this.scale = scale;
			this.viewports = viewports;
		}
		static get(oracle, heightMap, viewports) {
			let vpHeight = 0, base = 0, domBase = 0;
			let vps = viewports.map(({ from, to }) => {
				let top = heightMap.lineAt(from, QueryType.ByPos, oracle, 0, 0).top;
				let bottom = heightMap.lineAt(to, QueryType.ByPos, oracle, 0, 0).bottom;
				vpHeight += bottom - top;
				return {
					from,
					to,
					top,
					bottom,
					domTop: 0,
					domBottom: 0
				};
			});
			if (heightMap.height - vpHeight < 10) return IdScaler;
			let scale = (7e6 - vpHeight) / (heightMap.height - vpHeight);
			for (let obj of vps) {
				obj.domTop = domBase + (obj.top - base) * scale;
				domBase = obj.domBottom = obj.domTop + (obj.bottom - obj.top);
				base = obj.bottom;
			}
			return new BigScaler(scale, vps);
		}
		toDOM(n) {
			for (let i = 0, base = 0, domBase = 0;; i++) {
				let vp = i < this.viewports.length ? this.viewports[i] : null;
				if (!vp || n < vp.top) return domBase + (n - base) * this.scale;
				if (n <= vp.bottom) return vp.domTop + (n - vp.top);
				base = vp.bottom;
				domBase = vp.domBottom;
			}
		}
		fromDOM(n) {
			for (let i = 0, base = 0, domBase = 0;; i++) {
				let vp = i < this.viewports.length ? this.viewports[i] : null;
				if (!vp || n < vp.domTop) return base + (n - domBase) / this.scale;
				if (n <= vp.domBottom) return vp.top + (n - vp.domTop);
				base = vp.bottom;
				domBase = vp.domBottom;
			}
		}
		eq(other) {
			if (!(other instanceof BigScaler)) return false;
			return this.scale == other.scale && this.viewports.length == other.viewports.length && this.viewports.every((vp, i) => vp.from == other.viewports[i].from && vp.to == other.viewports[i].to);
		}
	};
	theme$1 = /*@__PURE__*/ Facet.define({ combine: (strs) => strs.join(" ") });
	darkTheme = /*@__PURE__*/ Facet.define({ combine: (values) => values.indexOf(true) > -1 });
	baseThemeID = /*@__PURE__*/ StyleModule.newName();
	baseLightID = /*@__PURE__*/ StyleModule.newName();
	baseDarkID = /*@__PURE__*/ StyleModule.newName();
	lightDarkIDs = {
		"&light": "." + baseLightID,
		"&dark": "." + baseDarkID
	};
	baseTheme$1$1 = /*@__PURE__*/ buildTheme("." + baseThemeID, {
		"&": {
			position: "relative !important",
			boxSizing: "border-box",
			"&.cm-focused": { outline: "1px dotted #212121" },
			display: "flex !important",
			flexDirection: "column"
		},
		".cm-scroller": {
			display: "flex !important",
			alignItems: "flex-start !important",
			fontFamily: "monospace",
			lineHeight: 1.4,
			height: "100%",
			overflowX: "auto",
			position: "relative",
			zIndex: 0,
			overflowAnchor: "none"
		},
		".cm-content": {
			margin: 0,
			flexGrow: 2,
			flexShrink: 0,
			display: "block",
			whiteSpace: "pre",
			wordWrap: "normal",
			boxSizing: "border-box",
			minHeight: "100%",
			padding: "4px 0",
			outline: "none",
			"&[contenteditable=true]": { WebkitUserModify: "read-write-plaintext-only" }
		},
		".cm-lineWrapping": {
			whiteSpace_fallback: "pre-wrap",
			whiteSpace: "break-spaces",
			wordBreak: "break-word",
			overflowWrap: "anywhere",
			flexShrink: 1
		},
		"&light .cm-content": { caretColor: "black" },
		"&dark .cm-content": { caretColor: "white" },
		".cm-line": {
			display: "block",
			padding: "0 2px 0 6px"
		},
		".cm-layer": {
			userSelect: "none",
			position: "absolute",
			left: 0,
			top: 0,
			contain: "size style",
			"& > *": { position: "absolute" }
		},
		"&light .cm-selectionBackground": { background: "#d9d9d9" },
		"&dark .cm-selectionBackground": { background: "#222" },
		"&light.cm-focused > .cm-scroller > .cm-selectionLayer .cm-selectionBackground": { background: "#d7d4f0" },
		"&dark.cm-focused > .cm-scroller > .cm-selectionLayer .cm-selectionBackground": { background: "#233" },
		".cm-cursorLayer": { pointerEvents: "none" },
		"&.cm-focused > .cm-scroller > .cm-cursorLayer": { animation: "steps(1) cm-blink 1.2s infinite" },
		"@keyframes cm-blink": {
			"0%": {},
			"50%": { opacity: 0 },
			"100%": {}
		},
		"@keyframes cm-blink2": {
			"0%": {},
			"50%": { opacity: 0 },
			"100%": {}
		},
		".cm-cursor, .cm-dropCursor": {
			borderLeft: "1.2px solid black",
			marginLeft: "-0.6px",
			pointerEvents: "none"
		},
		".cm-cursor": { display: "none" },
		"&dark .cm-cursor": { borderLeftColor: "#ddd" },
		".cm-selectionHandle": {
			backgroundColor: "currentColor",
			width: "1.5px"
		},
		".cm-selectionHandle-start::before, .cm-selectionHandle-end::before": {
			content: "\"\"",
			backgroundColor: "inherit",
			borderRadius: "50%",
			width: "8px",
			height: "8px",
			position: "absolute",
			left: "-3.25px"
		},
		".cm-selectionHandle-start::before": { top: "-8px" },
		".cm-selectionHandle-end::before": { bottom: "-8px" },
		".cm-dropCursor": { position: "absolute" },
		"&.cm-focused > .cm-scroller > .cm-cursorLayer .cm-cursor": { display: "block" },
		".cm-iso": { unicodeBidi: "isolate" },
		".cm-announced": {
			position: "fixed",
			top: "-10000px"
		},
		"@media print": { ".cm-announced": { display: "none" } },
		"&light .cm-activeLine": { backgroundColor: "#cceeff44" },
		"&dark .cm-activeLine": { backgroundColor: "#99eeff33" },
		"&light .cm-specialChar": { color: "red" },
		"&dark .cm-specialChar": { color: "#f78" },
		".cm-gutters": {
			flexShrink: 0,
			display: "flex",
			height: "100%",
			boxSizing: "border-box",
			zIndex: 200
		},
		".cm-gutters-before": { insetInlineStart: 0 },
		".cm-gutters-after": { insetInlineEnd: 0 },
		"&light .cm-gutters": {
			backgroundColor: "#f5f5f5",
			color: "#6c6c6c",
			border: "0px solid #ddd",
			"&.cm-gutters-before": { borderRightWidth: "1px" },
			"&.cm-gutters-after": { borderLeftWidth: "1px" }
		},
		"&dark .cm-gutters": {
			backgroundColor: "#333338",
			color: "#ccc"
		},
		".cm-gutter": {
			display: "flex !important",
			flexDirection: "column",
			flexShrink: 0,
			boxSizing: "border-box",
			minHeight: "100%",
			overflow: "hidden"
		},
		".cm-gutterElement": { boxSizing: "border-box" },
		".cm-lineNumbers .cm-gutterElement": {
			padding: "0 3px 0 5px",
			minWidth: "20px",
			textAlign: "right",
			whiteSpace: "nowrap"
		},
		"&light .cm-activeLineGutter": { backgroundColor: "#e2f2ff" },
		"&dark .cm-activeLineGutter": { backgroundColor: "#222227" },
		".cm-panels": {
			boxSizing: "border-box",
			position: "sticky",
			left: 0,
			right: 0,
			zIndex: 300
		},
		"&light .cm-panels": {
			backgroundColor: "#f5f5f5",
			color: "black"
		},
		".cm-panels-top": { top: "0" },
		".cm-panels-bottom": { bottom: "0" },
		"&light .cm-panels-top": { borderBottom: "1px solid #ddd" },
		"&light .cm-panels-bottom": { borderTop: "1px solid #ddd" },
		"&dark .cm-panels": {
			backgroundColor: "#333338",
			color: "white"
		},
		".cm-dialog": {
			padding: "2px 19px 4px 6px",
			position: "relative",
			"& label": { fontSize: "80%" }
		},
		".cm-dialog-close": {
			position: "absolute",
			top: "3px",
			right: "4px",
			backgroundColor: "inherit",
			border: "none",
			font: "inherit",
			fontSize: "14px",
			padding: "0"
		},
		".cm-tab": {
			display: "inline-block",
			overflow: "hidden",
			verticalAlign: "bottom"
		},
		".cm-widgetBuffer": {
			verticalAlign: "baseline",
			height: "1em",
			width: 0,
			display: "inline"
		},
		".cm-placeholder": {
			color: "#888",
			display: "inline-block",
			verticalAlign: "top",
			userSelect: "none"
		},
		".cm-highlightSpace": {
			background: "radial-gradient(circle at 50% 55%, #aaa 20%, transparent 0) no-repeat",
			backgroundSize: ".4em",
			backgroundPosition: "calc(min(50%, 0px)) center"
		},
		".cm-highlightTab": {
			backgroundImage: `url('data:image/svg+xml,<svg xmlns="http://www.w3.org/2000/svg" width="200" height="20"><path stroke="%23888" stroke-width="1" fill="none" d="M1 10H196L190 5M190 15L196 10M197 4L197 16"/></svg>')`,
			backgroundSize: "auto 100%",
			backgroundPosition: "right 90%",
			backgroundRepeat: "no-repeat"
		},
		".cm-trailingSpace": { backgroundColor: "#ff332255" },
		".cm-button": {
			verticalAlign: "middle",
			color: "inherit",
			fontSize: "70%",
			padding: ".2em 1em",
			borderRadius: "1px"
		},
		"&light .cm-button": {
			backgroundImage: "linear-gradient(#eff1f5, #d9d9df)",
			border: "1px solid #888",
			"&:active": { backgroundImage: "linear-gradient(#b4b4b4, #d0d3d6)" }
		},
		"&dark .cm-button": {
			backgroundImage: "linear-gradient(#393939, #111)",
			border: "1px solid #888",
			"&:active": { backgroundImage: "linear-gradient(#111, #333)" }
		},
		".cm-textfield": {
			verticalAlign: "middle",
			color: "inherit",
			fontSize: "70%",
			border: "1px solid silver",
			padding: ".2em .5em"
		},
		"&light .cm-textfield": { backgroundColor: "white" },
		"&dark .cm-textfield": {
			border: "1px solid #555",
			backgroundColor: "inherit"
		}
	}, lightDarkIDs);
	observeOptions = {
		childList: true,
		characterData: true,
		subtree: true,
		attributes: true,
		characterDataOldValue: true
	};
	useCharData = browser.ie && browser.ie_version <= 11;
	DOMObserver = class {
		constructor(view) {
			this.view = view;
			this.active = false;
			this.editContext = null;
			this.selectionRange = new DOMSelectionState();
			this.selectionChanged = false;
			this.delayedFlush = -1;
			this.resizeTimeout = -1;
			this.queue = [];
			this.delayedAndroidKey = null;
			this.flushingAndroidKey = -1;
			this.lastChange = 0;
			this.scrollTargets = [];
			this.intersection = null;
			this.resizeScroll = null;
			this.intersecting = false;
			this.gapIntersection = null;
			this.gaps = [];
			this.printQuery = null;
			this.parentCheck = -1;
			this.dom = view.contentDOM;
			this.observer = new MutationObserver((mutations) => {
				for (let mut of mutations) this.queue.push(mut);
				if ((browser.ie && browser.ie_version <= 11 || browser.ios && view.composing) && mutations.some((m) => m.type == "childList" && m.removedNodes.length || m.type == "characterData" && m.oldValue.length > m.target.nodeValue.length)) this.flushSoon();
				else if (browser.ios && mutations.some((m) => m.type == "childList" && Array.prototype.some.call(m.addedNodes, isBlockElement))) this.flushSoon();
				else this.flush();
			});
			if (window.EditContext && browser.android && view.constructor.EDIT_CONTEXT !== false && !(browser.chrome && browser.chrome_version < 126)) {
				this.editContext = new EditContextManager(view);
				if (view.state.facet(editable)) view.contentDOM.editContext = this.editContext.editContext;
			}
			if (useCharData) this.onCharData = (event) => {
				this.queue.push({
					target: event.target,
					type: "characterData",
					oldValue: event.prevValue
				});
				this.flushSoon();
			};
			this.onSelectionChange = this.onSelectionChange.bind(this);
			this.onResize = this.onResize.bind(this);
			this.onPrint = this.onPrint.bind(this);
			this.onScroll = this.onScroll.bind(this);
			if (window.matchMedia) this.printQuery = window.matchMedia("print");
			if (typeof ResizeObserver == "function") {
				this.resizeScroll = new ResizeObserver(() => {
					var _a;
					if (((_a = this.view.docView) === null || _a === void 0 ? void 0 : _a.lastUpdate) < Date.now() - 75) this.onResize();
				});
				this.resizeScroll.observe(view.scrollDOM);
			}
			this.addWindowListeners(this.win = view.win);
			this.start();
			if (typeof IntersectionObserver == "function") {
				this.intersection = new IntersectionObserver((entries) => {
					if (this.parentCheck < 0) this.parentCheck = setTimeout(this.listenForScroll.bind(this), 1e3);
					if (entries.length > 0 && entries[entries.length - 1].intersectionRatio > 0 != this.intersecting) {
						this.intersecting = !this.intersecting;
						if (this.intersecting != this.view.inView) this.onScrollChanged(document.createEvent("Event"));
					}
				}, { threshold: [0, .001] });
				this.intersection.observe(this.dom);
				this.gapIntersection = new IntersectionObserver((entries) => {
					if (entries.length > 0 && entries[entries.length - 1].intersectionRatio > 0) this.onScrollChanged(document.createEvent("Event"));
				}, {});
			}
			this.listenForScroll();
			this.readSelectionRange();
		}
		onScrollChanged(e) {
			this.view.inputState.runHandlers("scroll", e);
			if (this.intersecting) this.view.measure();
		}
		onScroll(e) {
			if (this.intersecting) this.flush(this.pendingRecords().length > 0);
			if (this.editContext) this.view.requestMeasure(this.editContext.measureReq);
			this.onScrollChanged(e);
		}
		onResize() {
			if (this.resizeTimeout < 0) this.resizeTimeout = setTimeout(() => {
				this.resizeTimeout = -1;
				this.view.requestMeasure();
			}, 50);
		}
		onPrint(event) {
			if ((event.type == "change" || !event.type) && !event.matches) return;
			this.view.viewState.printing = true;
			this.view.measure();
			setTimeout(() => {
				this.view.viewState.printing = false;
				this.view.requestMeasure();
			}, 500);
		}
		updateGaps(gaps) {
			if (this.gapIntersection && (gaps.length != this.gaps.length || this.gaps.some((g, i) => g != gaps[i]))) {
				this.gapIntersection.disconnect();
				for (let gap of gaps) this.gapIntersection.observe(gap);
				this.gaps = gaps;
			}
		}
		onSelectionChange(event) {
			let wasChanged = this.selectionChanged;
			this.view.inputState.selectionchange();
			if (!this.readSelectionRange() || this.delayedAndroidKey) return;
			let { view } = this, sel = this.selectionRange;
			if (view.state.facet(editable) ? view.root.activeElement != this.dom : !hasSelection$1(this.dom, sel)) return;
			let context = sel.anchorNode && view.docView.tile.nearest(sel.anchorNode);
			if (context && context.isWidget() && context.widget.ignoreEvent(event)) {
				if (!wasChanged) this.selectionChanged = false;
				return;
			}
			if ((browser.ie && browser.ie_version <= 11 || browser.android && browser.chrome) && !view.state.selection.main.empty && sel.focusNode && isEquivalentPosition(sel.focusNode, sel.focusOffset, sel.anchorNode, sel.anchorOffset)) this.flushSoon();
			else this.flush(false);
		}
		readSelectionRange() {
			let { view } = this;
			let selection = view.dom.isConnected ? getSelection(view.root) : null;
			if (!selection) return false;
			let range = browser.safari && view.root.nodeType == 11 && view.root.activeElement == this.dom && safariSelectionRangeHack(this.view, selection) || selection;
			if (!range || this.selectionRange.eq(range)) return false;
			let local = hasSelection$1(this.dom, range);
			if (local && !this.selectionChanged && view.inputState.lastFocusTime > Date.now() - 200 && view.inputState.lastTouchTime < Date.now() - 300 && atElementStart(this.dom, range) && this.view.updateState == 0) {
				this.view.inputState.lastFocusTime = 0;
				view.docView.updateSelection();
				return false;
			}
			this.selectionRange.setRange(range);
			if (local) this.selectionChanged = true;
			return true;
		}
		setSelectionRange(anchor, head) {
			this.selectionRange.set(anchor.node, anchor.offset, head.node, head.offset);
			this.selectionChanged = false;
		}
		clearSelectionRange() {
			this.selectionRange.set(null, 0, null, 0);
		}
		listenForScroll() {
			this.parentCheck = -1;
			let i = 0, changed = null;
			for (let dom = this.dom; dom;) if (isElt(dom)) {
				if (!changed && i < this.scrollTargets.length && this.scrollTargets[i] == dom) i++;
				else if (!changed) changed = this.scrollTargets.slice(0, i);
				if (changed) changed.push(dom);
				dom = dom.assignedSlot || dom.parentNode;
			} else if (dom.nodeType == 11) dom = dom.host;
			else break;
			if (i < this.scrollTargets.length && !changed) changed = this.scrollTargets.slice(0, i);
			if (changed) {
				for (let dom of this.scrollTargets) dom.removeEventListener("scroll", this.onScroll);
				for (let dom of this.scrollTargets = changed) dom.addEventListener("scroll", this.onScroll);
			}
		}
		ignore(f) {
			if (!this.active) return f();
			try {
				this.stop();
				return f();
			} finally {
				this.start();
				this.clear();
			}
		}
		start() {
			if (this.active) return;
			this.observer.observe(this.dom, observeOptions);
			if (useCharData) this.dom.addEventListener("DOMCharacterDataModified", this.onCharData);
			this.active = true;
		}
		stop() {
			if (!this.active) return;
			this.active = false;
			this.observer.disconnect();
			if (useCharData) this.dom.removeEventListener("DOMCharacterDataModified", this.onCharData);
		}
		clear() {
			this.processRecords();
			this.queue.length = 0;
			this.selectionChanged = false;
		}
		delayAndroidKey(key, keyCode) {
			var _a;
			if (!this.delayedAndroidKey) {
				let flush = () => {
					let key = this.delayedAndroidKey;
					if (key) {
						this.clearDelayedAndroidKey();
						this.view.inputState.lastKeyCode = key.keyCode;
						this.view.inputState.lastKeyTime = Date.now();
						if (!this.flush() && key.force) dispatchKey(this.dom, key.key, key.keyCode);
					}
				};
				this.flushingAndroidKey = this.view.win.requestAnimationFrame(flush);
			}
			if (!this.delayedAndroidKey || key == "Enter") this.delayedAndroidKey = {
				key,
				keyCode,
				force: this.lastChange < Date.now() - 50 || !!((_a = this.delayedAndroidKey) === null || _a === void 0 ? void 0 : _a.force)
			};
		}
		clearDelayedAndroidKey() {
			this.win.cancelAnimationFrame(this.flushingAndroidKey);
			this.delayedAndroidKey = null;
			this.flushingAndroidKey = -1;
		}
		flushSoon() {
			if (this.delayedFlush < 0) this.delayedFlush = this.view.win.requestAnimationFrame(() => {
				this.delayedFlush = -1;
				this.flush();
			});
		}
		clearDelayedFlush() {
			if (this.delayedFlush >= 0) {
				this.view.win.cancelAnimationFrame(this.delayedFlush);
				this.delayedFlush = -1;
			}
		}
		forceFlush() {
			this.clearDelayedFlush();
			this.flush();
		}
		pendingRecords() {
			for (let mut of this.observer.takeRecords()) this.queue.push(mut);
			return this.queue;
		}
		processRecords() {
			let records = this.pendingRecords();
			if (records.length) {
				this.queue = [];
				this.view.viewState.setMustMeasure();
			}
			let from = -1, to = -1, typeOver = false;
			for (let record of records) {
				let range = this.readMutation(record);
				if (!range) continue;
				if (range.typeOver) typeOver = true;
				if (from == -1) ({from, to} = range);
				else {
					from = Math.min(range.from, from);
					to = Math.max(range.to, to);
				}
			}
			return {
				from,
				to,
				typeOver
			};
		}
		readChange() {
			let { from, to, typeOver } = this.processRecords();
			let newSel = this.selectionChanged && hasSelection$1(this.dom, this.selectionRange);
			if (from < 0 && !newSel) return null;
			if (from > -1) this.lastChange = Date.now();
			this.view.inputState.lastFocusTime = 0;
			this.selectionChanged = false;
			let change = new DOMChange(this.view, from, to, typeOver);
			this.view.docView.domChanged = { newSel: change.newSel ? change.newSel.main : null };
			return change;
		}
		flush(readSelection = true) {
			if (this.delayedFlush >= 0 || this.delayedAndroidKey) return false;
			if (readSelection) this.readSelectionRange();
			let selChange = this.selectionChanged, domChange = this.readChange();
			if (!domChange) {
				this.view.requestMeasure();
				return false;
			}
			let startState = this.view.state;
			let handled = applyDOMChange(this.view, domChange);
			if (this.view.state == startState && (domChange.domChanged || selChange)) this.view.update([]);
			return handled;
		}
		readMutation(rec) {
			let tile = this.view.docView.tile.nearest(rec.target);
			if (!tile || tile.isWidget()) return null;
			tile.markDirty(rec.type == "attributes");
			if (rec.type == "childList") {
				let childBefore = findChild(tile, rec.previousSibling || rec.target.previousSibling, -1);
				let childAfter = findChild(tile, rec.nextSibling || rec.target.nextSibling, 1);
				return {
					from: childBefore ? tile.posAfter(childBefore) : tile.posAtStart,
					to: childAfter ? tile.posBefore(childAfter) : tile.posAtEnd,
					typeOver: false
				};
			} else if (rec.type == "characterData") return {
				from: tile.posAtStart,
				to: tile.posAtEnd,
				typeOver: rec.target.nodeValue == rec.oldValue
			};
			else return null;
		}
		setWindow(win) {
			if (win != this.win) {
				this.removeWindowListeners(this.win);
				this.win = win;
				this.addWindowListeners(this.win);
			}
		}
		addWindowListeners(win) {
			win.addEventListener("resize", this.onResize);
			if (this.printQuery) {
				if (this.printQuery.addEventListener) this.printQuery.addEventListener("change", this.onPrint);
				else this.printQuery.addListener(this.onPrint);
			} else win.addEventListener("beforeprint", this.onPrint);
			win.addEventListener("scroll", this.onScroll);
			win.document.addEventListener("selectionchange", this.onSelectionChange);
		}
		removeWindowListeners(win) {
			win.removeEventListener("scroll", this.onScroll);
			win.removeEventListener("resize", this.onResize);
			if (this.printQuery) {
				if (this.printQuery.removeEventListener) this.printQuery.removeEventListener("change", this.onPrint);
				else this.printQuery.removeListener(this.onPrint);
			} else win.removeEventListener("beforeprint", this.onPrint);
			win.document.removeEventListener("selectionchange", this.onSelectionChange);
		}
		update(update) {
			if (this.editContext) {
				this.editContext.update(update);
				if (update.startState.facet(editable) != update.state.facet(editable)) update.view.contentDOM.editContext = update.state.facet(editable) ? this.editContext.editContext : null;
			}
		}
		destroy() {
			var _a, _b, _c;
			this.stop();
			(_a = this.intersection) === null || _a === void 0 || _a.disconnect();
			(_b = this.gapIntersection) === null || _b === void 0 || _b.disconnect();
			(_c = this.resizeScroll) === null || _c === void 0 || _c.disconnect();
			for (let dom of this.scrollTargets) dom.removeEventListener("scroll", this.onScroll);
			this.removeWindowListeners(this.win);
			clearTimeout(this.parentCheck);
			clearTimeout(this.resizeTimeout);
			this.win.cancelAnimationFrame(this.delayedFlush);
			this.win.cancelAnimationFrame(this.flushingAndroidKey);
			if (this.editContext) {
				this.view.contentDOM.editContext = null;
				this.editContext.destroy();
			}
		}
	};
	EditContextManager = class {
		constructor(view) {
			this.from = 0;
			this.to = 0;
			this.pendingContextChange = null;
			this.handlers = Object.create(null);
			this.composing = null;
			this.resetRange(view.state);
			let context = this.editContext = new window.EditContext({
				text: view.state.doc.sliceString(this.from, this.to),
				selectionStart: this.toContextPos(Math.max(this.from, Math.min(this.to, view.state.selection.main.anchor))),
				selectionEnd: this.toContextPos(view.state.selection.main.head)
			});
			this.handlers.textupdate = (e) => {
				let main = view.state.selection.main, { anchor, head } = main;
				let from = this.toEditorPos(e.updateRangeStart), to = this.toEditorPos(e.updateRangeEnd);
				if (view.inputState.composing >= 0 && !this.composing) this.composing = {
					contextBase: e.updateRangeStart,
					editorBase: from,
					drifted: false
				};
				let deletes = to - from > e.text.length;
				if (from == this.from && anchor < this.from) from = anchor;
				else if (to == this.to && anchor > this.to) to = anchor;
				let diff = findDiff(view.state.sliceDoc(from, to), e.text, (deletes ? main.from : main.to) - from, deletes ? "end" : null);
				if (!diff) {
					let newSel = EditorSelection.single(this.toEditorPos(e.selectionStart), this.toEditorPos(e.selectionEnd));
					if (!sameSelPos(newSel, main)) view.dispatch({
						selection: newSel,
						userEvent: "select"
					});
					return;
				}
				let change = {
					from: diff.from + from,
					to: diff.toA + from,
					insert: Text.of(e.text.slice(diff.from, diff.toB).split("\n"))
				};
				if ((browser.mac || browser.android) && change.from == head - 1 && /^\. ?$/.test(e.text) && view.contentDOM.getAttribute("autocorrect") == "off") change = {
					from,
					to,
					insert: Text.of([e.text.replace(".", " ")])
				};
				this.pendingContextChange = change;
				if (!view.state.readOnly) {
					let newLen = this.to - this.from + (change.to - change.from + change.insert.length);
					applyDOMChangeInner(view, change, EditorSelection.single(this.toEditorPos(e.selectionStart, newLen), this.toEditorPos(e.selectionEnd, newLen)));
				}
				if (this.pendingContextChange) {
					this.revertPending(view.state);
					this.setSelection(view.state);
				}
				if (change.from < change.to && !change.insert.length && view.inputState.composing >= 0 && !/[\\p{Alphabetic}\\p{Number}_]/.test(context.text.slice(Math.max(0, e.updateRangeStart - 1), Math.min(context.text.length, e.updateRangeStart + 1)))) this.handlers.compositionend(e);
			};
			this.handlers.characterboundsupdate = (e) => {
				let rects = [], prev = null;
				for (let i = this.toEditorPos(e.rangeStart), end = this.toEditorPos(e.rangeEnd); i < end; i++) {
					let rect = view.coordsForChar(i);
					prev = rect && new DOMRect(rect.left, rect.top, rect.right - rect.left, rect.bottom - rect.top) || prev || new DOMRect();
					rects.push(prev);
				}
				context.updateCharacterBounds(e.rangeStart, rects);
			};
			this.handlers.textformatupdate = (e) => {
				let deco = [];
				for (let format of e.getTextFormats()) {
					let lineStyle = format.underlineStyle, thickness = format.underlineThickness;
					if (!/none/i.test(lineStyle) && !/none/i.test(thickness)) {
						let from = this.toEditorPos(format.rangeStart), to = this.toEditorPos(format.rangeEnd);
						if (from < to) {
							let style = `text-decoration: underline ${/^[a-z]/.test(lineStyle) ? lineStyle + " " : lineStyle == "Dashed" ? "dashed " : lineStyle == "Squiggle" ? "wavy " : ""}${/thin/i.test(thickness) ? 1 : 2}px`;
							deco.push(Decoration.mark({ attributes: { style } }).range(from, to));
						}
					}
				}
				view.dispatch({ effects: setEditContextFormatting.of(Decoration.set(deco)) });
			};
			this.handlers.compositionstart = () => {
				if (view.inputState.composing < 0) {
					view.inputState.composing = 0;
					view.inputState.compositionFirstChange = true;
				}
			};
			this.handlers.compositionend = () => {
				view.inputState.composing = -1;
				view.inputState.compositionFirstChange = null;
				if (this.composing) {
					let { drifted } = this.composing;
					this.composing = null;
					if (drifted) this.reset(view.state);
				}
			};
			for (let event in this.handlers) context.addEventListener(event, this.handlers[event]);
			this.measureReq = { read: (view) => {
				let sel = getSelection(view.root);
				if (sel && sel.rangeCount) this.editContext.updateSelectionBounds(sel.getRangeAt(0).getBoundingClientRect());
			} };
		}
		applyEdits(update) {
			let off = 0, abort = false, pending = this.pendingContextChange;
			update.changes.iterChanges((fromA, toA, _fromB, _toB, insert) => {
				if (abort) return;
				let dLen = insert.length - (toA - fromA);
				if (pending && toA >= pending.to) {
					if (pending.from == fromA && pending.to == toA && pending.insert.eq(insert)) {
						pending = this.pendingContextChange = null;
						off += dLen;
						this.to += dLen;
						return;
					} else {
						pending = null;
						this.revertPending(update.state);
					}
				}
				fromA += off;
				toA += off;
				if (toA <= this.from) {
					this.from += dLen;
					this.to += dLen;
				} else if (fromA < this.to) {
					if (fromA < this.from || toA > this.to || this.to - this.from + insert.length > 3e4) {
						abort = true;
						return;
					}
					this.editContext.updateText(this.toContextPos(fromA), this.toContextPos(toA), insert.toString());
					this.to += dLen;
				}
				off += dLen;
			});
			if (pending && !abort) this.revertPending(update.state);
			return !abort;
		}
		update(update) {
			let reverted = this.pendingContextChange, startSel = update.startState.selection.main;
			if (this.composing && (this.composing.drifted || !update.changes.touchesRange(startSel.from, startSel.to) && update.transactions.some((tr) => !tr.isUserEvent("input.type") && tr.changes.touchesRange(this.from, this.to)))) {
				this.composing.drifted = true;
				this.composing.editorBase = update.changes.mapPos(this.composing.editorBase);
			} else if (!this.applyEdits(update) || !this.rangeIsValid(update.state)) {
				this.pendingContextChange = null;
				this.reset(update.state);
			} else if (update.docChanged || update.selectionSet || reverted) this.setSelection(update.state);
			if (update.geometryChanged || update.docChanged || update.selectionSet) update.view.requestMeasure(this.measureReq);
		}
		resetRange(state) {
			let { head } = state.selection.main;
			this.from = Math.max(0, head - 1e4);
			this.to = Math.min(state.doc.length, head + 1e4);
		}
		reset(state) {
			this.resetRange(state);
			this.editContext.updateText(0, this.editContext.text.length, state.doc.sliceString(this.from, this.to));
			this.setSelection(state);
		}
		revertPending(state) {
			let pending = this.pendingContextChange;
			this.pendingContextChange = null;
			this.editContext.updateText(this.toContextPos(pending.from), this.toContextPos(pending.from + pending.insert.length), state.doc.sliceString(pending.from, pending.to));
		}
		setSelection(state) {
			let { main } = state.selection;
			let start = this.toContextPos(Math.max(this.from, Math.min(this.to, main.anchor)));
			let end = this.toContextPos(main.head);
			if (this.editContext.selectionStart != start || this.editContext.selectionEnd != end) this.editContext.updateSelection(start, end);
		}
		rangeIsValid(state) {
			let { head } = state.selection.main;
			return !(this.from > 0 && head - this.from < 500 || this.to < state.doc.length && this.to - head < 500 || this.to - this.from > 3e4);
		}
		toEditorPos(contextPos, clipLen = this.to - this.from) {
			contextPos = Math.min(contextPos, clipLen);
			let c = this.composing;
			return c && c.drifted ? c.editorBase + (contextPos - c.contextBase) : contextPos + this.from;
		}
		toContextPos(editorPos) {
			let c = this.composing;
			return c && c.drifted ? c.contextBase + (editorPos - c.editorBase) : editorPos - this.from;
		}
		destroy() {
			for (let event in this.handlers) this.editContext.removeEventListener(event, this.handlers[event]);
		}
	};
	EditorView = class EditorView {
		/**
		The current editor state.
		*/
		get state() {
			return this.viewState.state;
		}
		/**
		To be able to display large documents without consuming too much
		memory or overloading the browser, CodeMirror only draws the
		code that is visible (plus a margin around it) to the DOM. This
		property tells you the extent of the current drawn viewport, in
		document positions.
		*/
		get viewport() {
			return this.viewState.viewport;
		}
		/**
		When there are, for example, large collapsed ranges in the
		viewport, its size can be a lot bigger than the actual visible
		content. Thus, if you are doing something like styling the
		content in the viewport, it is preferable to only do so for
		these ranges, which are the subset of the viewport that is
		actually drawn.
		*/
		get visibleRanges() {
			return this.viewState.visibleRanges;
		}
		/**
		Returns false when the editor is entirely scrolled out of view
		or otherwise hidden.
		*/
		get inView() {
			return this.viewState.inView;
		}
		/**
		Indicates whether the user is currently composing text via
		[IME](https://en.wikipedia.org/wiki/Input_method), and at least
		one change has been made in the current composition.
		*/
		get composing() {
			return !!this.inputState && this.inputState.composing > 0;
		}
		/**
		Indicates whether the user is currently in composing state. Note
		that on some platforms, like Android, this will be the case a
		lot, since just putting the cursor on a word starts a
		composition there.
		*/
		get compositionStarted() {
			return !!this.inputState && this.inputState.composing >= 0;
		}
		/**
		The document or shadow root that the view lives in.
		*/
		get root() {
			return this._root;
		}
		/**
		@internal
		*/
		get win() {
			return this.dom.ownerDocument.defaultView || window;
		}
		/**
		Construct a new view. You'll want to either provide a `parent`
		option, or put `view.dom` into your document after creating a
		view, so that the user can see the editor.
		*/
		constructor(config = {}) {
			var _a;
			this.plugins = [];
			this.pluginMap = /* @__PURE__ */ new Map();
			this.editorAttrs = {};
			this.contentAttrs = {};
			this.bidiCache = [];
			this.destroyed = false;
			/**
			@internal
			*/
			this.updateState = 2;
			/**
			@internal
			*/
			this.measureScheduled = -1;
			/**
			@internal
			*/
			this.measureRequests = [];
			this.clearAnnouncement = -1;
			this.contentDOM = document.createElement("div");
			this.scrollDOM = document.createElement("div");
			this.scrollDOM.tabIndex = -1;
			this.scrollDOM.className = "cm-scroller";
			this.scrollDOM.appendChild(this.contentDOM);
			this.announceDOM = document.createElement("div");
			this.announceDOM.className = "cm-announced";
			this.announceDOM.setAttribute("aria-live", "polite");
			this.dom = document.createElement("div");
			this.dom.appendChild(this.announceDOM);
			this.dom.appendChild(this.scrollDOM);
			if (config.parent) config.parent.appendChild(this.dom);
			let { dispatch } = config;
			this.dispatchTransactions = config.dispatchTransactions || dispatch && ((trs) => trs.forEach((tr) => dispatch(tr, this))) || ((trs) => this.update(trs));
			this.dispatch = this.dispatch.bind(this);
			this._root = config.root || getRoot(config.parent) || document;
			this.viewState = new ViewState(this, config.state || EditorState.create(config));
			if (config.scrollTo && config.scrollTo.is(scrollIntoView$1)) this.viewState.scrollTarget = config.scrollTo.value.clip(this.viewState.state);
			this.plugins = this.state.facet(viewPlugin).map((spec) => new PluginInstance(spec));
			for (let plugin of this.plugins) plugin.update(this);
			this.observer = new DOMObserver(this);
			this.inputState = new InputState(this);
			this.inputState.ensureHandlers(this.plugins);
			this.docView = new DocView(this);
			this.mountStyles();
			this.updateAttrs();
			this.updateState = 0;
			this.requestMeasure();
			if ((_a = document.fonts) === null || _a === void 0 ? void 0 : _a.ready) document.fonts.ready.then(() => {
				this.viewState.mustMeasureContent = "refresh";
				this.requestMeasure();
			});
		}
		dispatch(...input) {
			let trs = input.length == 1 && input[0] instanceof Transaction ? input : input.length == 1 && Array.isArray(input[0]) ? input[0] : [this.state.update(...input)];
			this.dispatchTransactions(trs, this);
		}
		/**
		Update the view for the given array of transactions. This will
		update the visible document and selection to match the state
		produced by the transactions, and notify view plugins of the
		change. You should usually call
		[`dispatch`](https://codemirror.net/6/docs/ref/#view.EditorView.dispatch) instead, which uses this
		as a primitive.
		*/
		update(transactions) {
			if (this.updateState != 0) throw new Error("Calls to EditorView.update are not allowed while an update is in progress");
			let redrawn = false, attrsChanged = false, update;
			let state = this.state;
			for (let tr of transactions) {
				if (tr.startState != state) throw new RangeError("Trying to update state with a transaction that doesn't start from the previous state.");
				state = tr.state;
			}
			if (this.destroyed) {
				this.viewState.state = state;
				return;
			}
			let focus = this.hasFocus, focusFlag = 0, dispatchFocus = null;
			if (transactions.some((tr) => tr.annotation(isFocusChange))) {
				this.inputState.notifiedFocused = focus;
				focusFlag = 1;
			} else if (focus != this.inputState.notifiedFocused) {
				this.inputState.notifiedFocused = focus;
				dispatchFocus = focusChangeTransaction(state, focus);
				if (!dispatchFocus) focusFlag = 1;
			}
			let pendingKey = this.observer.delayedAndroidKey, domChange = null;
			if (pendingKey) {
				this.observer.clearDelayedAndroidKey();
				domChange = this.observer.readChange();
			} else if (this.observer.delayedFlush > -1) {
				this.observer.clearDelayedFlush();
				domChange = this.observer.readChange();
			} else this.observer.clear();
			if (domChange && !this.state.doc.eq(state.doc) || !this.state.selection.eq(state.selection)) domChange = null;
			if (state.facet(EditorState.phrases) != this.state.facet(EditorState.phrases)) return this.setState(state);
			update = ViewUpdate.create(this, state, transactions);
			update.flags |= focusFlag;
			let scrollTarget = this.viewState.scrollTarget;
			try {
				this.updateState = 2;
				for (let tr of transactions) {
					if (scrollTarget) scrollTarget = scrollTarget.map(tr.changes);
					if (tr.scrollIntoView) {
						let { main } = tr.state.selection;
						let { x, y } = this.state.facet(EditorView.cursorScrollMargin);
						scrollTarget = new ScrollTarget(main.empty ? main : EditorSelection.cursor(main.head, main.head > main.anchor ? -1 : 1), "nearest", "nearest", y, x);
					}
					for (let e of tr.effects) if (e.is(scrollIntoView$1)) scrollTarget = e.value.clip(this.state);
				}
				this.viewState.update(update, scrollTarget);
				this.bidiCache = CachedOrder.update(this.bidiCache, update.changes);
				if (!update.empty) {
					this.updatePlugins(update);
					this.inputState.update(update);
				}
				redrawn = this.docView.update(update);
				if (this.state.facet(styleModule) != this.styleModules) this.mountStyles();
				attrsChanged = this.updateAttrs();
				this.showAnnouncements(transactions);
				this.docView.updateSelection(redrawn, transactions.some((tr) => tr.isUserEvent("select.pointer")));
			} finally {
				this.updateState = 0;
			}
			if (update.startState.facet(theme$1) != update.state.facet(theme$1)) this.viewState.setMustMeasure();
			if (redrawn || attrsChanged || scrollTarget || this.viewState.mustEnforceCursorAssoc || this.viewState.mustMeasureContent) this.requestMeasure();
			if (redrawn) this.docViewUpdate();
			if (!update.empty) for (let listener of this.state.facet(updateListener)) try {
				listener(update);
			} catch (e) {
				logException(this.state, e, "update listener");
			}
			if (dispatchFocus || domChange) Promise.resolve().then(() => {
				if (dispatchFocus && this.state == dispatchFocus.startState) this.dispatch(dispatchFocus);
				if (domChange) {
					if (!applyDOMChange(this, domChange) && pendingKey.force) dispatchKey(this.contentDOM, pendingKey.key, pendingKey.keyCode);
				}
			});
		}
		/**
		Reset the view to the given state. (This will cause the entire
		document to be redrawn and all view plugins to be reinitialized,
		so you should probably only use it when the new state isn't
		derived from the old state. Otherwise, use
		[`dispatch`](https://codemirror.net/6/docs/ref/#view.EditorView.dispatch) instead.)
		*/
		setState(newState) {
			if (this.updateState != 0) throw new Error("Calls to EditorView.setState are not allowed while an update is in progress");
			if (this.destroyed) {
				this.viewState.state = newState;
				return;
			}
			this.updateState = 2;
			let hadFocus = this.hasFocus;
			try {
				for (let plugin of this.plugins) plugin.destroy(this);
				this.viewState = new ViewState(this, newState);
				this.plugins = newState.facet(viewPlugin).map((spec) => new PluginInstance(spec));
				this.pluginMap.clear();
				for (let plugin of this.plugins) plugin.update(this);
				this.docView.destroy();
				this.docView = new DocView(this);
				this.inputState.ensureHandlers(this.plugins);
				this.mountStyles();
				this.updateAttrs();
				this.bidiCache = [];
			} finally {
				this.updateState = 0;
			}
			if (hadFocus) this.focus();
			this.requestMeasure();
		}
		updatePlugins(update) {
			let prevSpecs = update.startState.facet(viewPlugin), specs = update.state.facet(viewPlugin);
			if (prevSpecs != specs) {
				let newPlugins = [];
				for (let spec of specs) {
					let found = prevSpecs.indexOf(spec);
					if (found < 0) newPlugins.push(new PluginInstance(spec));
					else {
						let plugin = this.plugins[found];
						plugin.mustUpdate = update;
						newPlugins.push(plugin);
					}
				}
				for (let plugin of this.plugins) if (plugin.mustUpdate != update) plugin.destroy(this);
				this.plugins = newPlugins;
				this.pluginMap.clear();
			} else for (let p of this.plugins) p.mustUpdate = update;
			for (let i = 0; i < this.plugins.length; i++) this.plugins[i].update(this);
			if (prevSpecs != specs) this.inputState.ensureHandlers(this.plugins);
		}
		docViewUpdate() {
			for (let plugin of this.plugins) {
				let val = plugin.value;
				if (val && val.docViewUpdate) try {
					val.docViewUpdate(this);
				} catch (e) {
					logException(this.state, e, "doc view update listener");
				}
			}
		}
		/**
		@internal
		*/
		measure(flush = true) {
			if (this.destroyed) return;
			if (this.measureScheduled > -1) this.win.cancelAnimationFrame(this.measureScheduled);
			if (this.observer.delayedAndroidKey) {
				this.measureScheduled = -1;
				this.requestMeasure();
				return;
			}
			this.measureScheduled = 0;
			if (flush) this.observer.forceFlush();
			let updated = null;
			let scroll = this.viewState.scrollParent, scrollOffset = this.viewState.getScrollOffset();
			let { scrollAnchorPos, scrollAnchorHeight, scaleY: scrollScale } = this.viewState;
			if (Math.abs(scrollOffset - this.viewState.scrollOffset) > 1) scrollAnchorHeight = -1;
			this.viewState.scrollAnchorHeight = -1;
			try {
				for (let i = 0;; i++) {
					if (scrollAnchorHeight < 0) {
						if (isScrolledToBottom(scroll || this.win)) {
							scrollAnchorPos = -1;
							scrollAnchorHeight = this.viewState.heightMap.height / this.viewState.scaleY;
						} else {
							let block = this.viewState.scrollAnchorAt(scrollOffset);
							scrollAnchorPos = block.from;
							scrollAnchorHeight = block.top;
						}
						scrollScale = this.viewState.scaleY;
					}
					this.updateState = 1;
					let changed = this.viewState.measure();
					if (!changed && !this.measureRequests.length && this.viewState.scrollTarget == null) break;
					if (i > 5) {
						console.warn(this.measureRequests.length ? "Measure loop restarted more than 5 times" : "Viewport failed to stabilize");
						break;
					}
					let measuring = [];
					if (!(changed & 4)) [this.measureRequests, measuring] = [measuring, this.measureRequests];
					let measured = measuring.map((m) => {
						try {
							return m.read(this);
						} catch (e) {
							logException(this.state, e);
							return BadMeasure;
						}
					});
					let update = ViewUpdate.create(this, this.state, []), redrawn = false;
					update.flags |= changed;
					if (!updated) updated = update;
					else updated.flags |= changed;
					this.updateState = 2;
					if (!update.empty) {
						this.updatePlugins(update);
						this.inputState.update(update);
						this.updateAttrs();
						redrawn = this.docView.update(update);
						if (redrawn) this.docViewUpdate();
					}
					for (let i = 0; i < measuring.length; i++) if (measured[i] != BadMeasure) try {
						let m = measuring[i];
						if (m.write) m.write(measured[i], this);
					} catch (e) {
						logException(this.state, e);
					}
					if (redrawn) this.docView.updateSelection(true);
					if (!update.viewportChanged && this.measureRequests.length == 0) {
						if (this.viewState.editorHeight) {
							if (this.viewState.scrollTarget) {
								this.docView.scrollIntoView(this.viewState.scrollTarget);
								this.viewState.scrollTarget = null;
								scrollAnchorHeight = -1;
								continue;
							} else {
								let diff = (scrollAnchorPos < 0 ? this.viewState.heightMap.height : this.viewState.lineBlockAt(scrollAnchorPos).top) / this.viewState.scaleY - scrollAnchorHeight / scrollScale;
								if ((diff > 1 || diff < -1) && !(browser.ios && this.inputState.lastIOSMomentumScroll > Date.now() - 100) && (scroll == this.scrollDOM || this.hasFocus || Math.max(this.inputState.lastWheelEvent, this.inputState.lastTouchTime) > Date.now() - 100)) {
									scrollOffset = scrollOffset + diff;
									if (!scroll) this.win.scrollBy(0, diff);
									else if (scrollAnchorPos < 0) scroll.scrollTop = scroll.scrollHeight;
									else scroll.scrollTop += diff;
									scrollAnchorHeight = -1;
									continue;
								}
							}
						}
						break;
					}
				}
			} finally {
				this.updateState = 0;
				this.measureScheduled = -1;
			}
			if (updated && !updated.empty) for (let listener of this.state.facet(updateListener)) listener(updated);
		}
		/**
		Get the CSS classes for the currently active editor themes.
		*/
		get themeClasses() {
			return baseThemeID + " " + (this.state.facet(darkTheme) ? baseDarkID : baseLightID) + " " + this.state.facet(theme$1);
		}
		updateAttrs() {
			let editorAttrs = attrsFromFacet(this, editorAttributes, { class: "cm-editor" + (this.hasFocus ? " cm-focused " : " ") + this.themeClasses });
			let contentAttrs = {
				spellcheck: "false",
				autocorrect: "off",
				autocapitalize: "off",
				writingsuggestions: "false",
				translate: "no",
				contenteditable: !this.state.facet(editable) ? "false" : "true",
				class: "cm-content",
				style: `${browser.tabSize}: ${this.state.tabSize}`,
				role: "textbox",
				"aria-multiline": "true"
			};
			if (this.state.readOnly) contentAttrs["aria-readonly"] = "true";
			attrsFromFacet(this, contentAttributes, contentAttrs);
			let changed = this.observer.ignore(() => {
				let changedContent = updateAttrs(this.contentDOM, this.contentAttrs, contentAttrs);
				let changedEditor = updateAttrs(this.dom, this.editorAttrs, editorAttrs);
				return changedContent || changedEditor;
			});
			this.editorAttrs = editorAttrs;
			this.contentAttrs = contentAttrs;
			return changed;
		}
		showAnnouncements(trs) {
			let first = true;
			for (let tr of trs) for (let effect of tr.effects) if (effect.is(EditorView.announce)) {
				if (first) {
					this.announceDOM.textContent = "";
					this.win.clearTimeout(this.clearAnnouncement);
					this.clearAnnouncement = this.win.setTimeout(() => {
						this.announceDOM.textContent = "\xA0";
					}, 200);
					first = false;
				}
				let div = this.announceDOM.appendChild(document.createElement("div"));
				div.textContent = effect.value;
			}
		}
		mountStyles() {
			this.styleModules = this.state.facet(styleModule);
			let nonce = this.state.facet(EditorView.cspNonce);
			StyleModule.mount(this.root, this.styleModules.concat(baseTheme$1$1).reverse(), nonce ? { nonce } : void 0);
		}
		readMeasured() {
			if (this.updateState == 2) throw new Error("Reading the editor layout isn't allowed during an update");
			if (this.updateState == 0 && this.measureScheduled > -1) this.measure(false);
		}
		/**
		Schedule a layout measurement, optionally providing callbacks to
		do custom DOM measuring followed by a DOM write phase. Using
		this is preferable to reading DOM layout directly from, for
		example, an event handler, because it'll make sure measuring and
		drawing done by other components is synchronized, avoiding
		unnecessary DOM layout computations.
		*/
		requestMeasure(request) {
			if (this.measureScheduled < 0) this.measureScheduled = this.win.requestAnimationFrame(() => this.measure());
			if (request) {
				if (this.measureRequests.indexOf(request) > -1) return;
				if (request.key != null) {
					for (let i = 0; i < this.measureRequests.length; i++) if (this.measureRequests[i].key === request.key) {
						this.measureRequests[i] = request;
						return;
					}
				}
				this.measureRequests.push(request);
			}
		}
		/**
		Get the value of a specific plugin, if present. Note that
		plugins that crash can be dropped from a view, so even when you
		know you registered a given plugin, it is recommended to check
		the return value of this method.
		*/
		plugin(plugin) {
			let known = this.pluginMap.get(plugin);
			if (known === void 0 || known && known.plugin != plugin) this.pluginMap.set(plugin, known = this.plugins.find((p) => p.plugin == plugin) || null);
			return known && known.update(this).value;
		}
		/**
		The top position of the document, in screen coordinates. This
		may be negative when the editor is scrolled down. Points
		directly to the top of the first line, not above the padding.
		*/
		get documentTop() {
			return this.contentDOM.getBoundingClientRect().top + this.viewState.paddingTop;
		}
		/**
		Reports the padding above and below the document.
		*/
		get documentPadding() {
			return {
				top: this.viewState.paddingTop,
				bottom: this.viewState.paddingBottom
			};
		}
		/**
		If the editor is transformed with CSS, this provides the scale
		along the X axis. Otherwise, it will just be 1. Note that
		transforms other than translation and scaling are not supported.
		*/
		get scaleX() {
			return this.viewState.scaleX;
		}
		/**
		Provide the CSS transformed scale along the Y axis.
		*/
		get scaleY() {
			return this.viewState.scaleY;
		}
		/**
		Find the text line or block widget at the given vertical
		position (which is interpreted as relative to the [top of the
		document](https://codemirror.net/6/docs/ref/#view.EditorView.documentTop)).
		*/
		elementAtHeight(height) {
			this.readMeasured();
			return this.viewState.elementAtHeight(height);
		}
		/**
		Find the line block (see
		[`lineBlockAt`](https://codemirror.net/6/docs/ref/#view.EditorView.lineBlockAt)) at the given
		height, again interpreted relative to the [top of the
		document](https://codemirror.net/6/docs/ref/#view.EditorView.documentTop).
		*/
		lineBlockAtHeight(height) {
			this.readMeasured();
			return this.viewState.lineBlockAtHeight(height);
		}
		/**
		Get the extent and vertical position of all [line
		blocks](https://codemirror.net/6/docs/ref/#view.EditorView.lineBlockAt) in the viewport. Positions
		are relative to the [top of the
		document](https://codemirror.net/6/docs/ref/#view.EditorView.documentTop);
		*/
		get viewportLineBlocks() {
			return this.viewState.viewportLines;
		}
		/**
		Find the line block around the given document position. A line
		block is a range delimited on both sides by either a
		non-[hidden](https://codemirror.net/6/docs/ref/#view.Decoration^replace) line break, or the
		start/end of the document. It will usually just hold a line of
		text, but may be broken into multiple textblocks by block
		widgets.
		*/
		lineBlockAt(pos) {
			return this.viewState.lineBlockAt(pos);
		}
		/**
		The editor's total content height.
		*/
		get contentHeight() {
			return this.viewState.contentHeight;
		}
		/**
		Move a cursor position by [grapheme
		cluster](https://codemirror.net/6/docs/ref/#state.findClusterBreak). `forward` determines whether
		the motion is away from the line start, or towards it. In
		bidirectional text, the line is traversed in visual order, using
		the editor's [text direction](https://codemirror.net/6/docs/ref/#view.EditorView.textDirection).
		When the start position was the last one on the line, the
		returned position will be across the line break. If there is no
		further line, the original position is returned.
		
		By default, this method moves over a single cluster. The
		optional `by` argument can be used to move across more. It will
		be called with the first cluster as argument, and should return
		a predicate that determines, for each subsequent cluster,
		whether it should also be moved over.
		*/
		moveByChar(start, forward, by) {
			return skipAtoms(this, start, moveByChar(this, start, forward, by));
		}
		/**
		Move a cursor position across the next group of either
		[letters](https://codemirror.net/6/docs/ref/#state.EditorState.charCategorizer) or non-letter
		non-whitespace characters.
		*/
		moveByGroup(start, forward) {
			return skipAtoms(this, start, moveByChar(this, start, forward, (initial) => byGroup(this, start.head, initial)));
		}
		/**
		**\[DEPRECATED]** Get the cursor position visually at the start
		or end of a line.
		*/
		visualLineSide(line, end) {
			return end ? EditorSelection.cursor(line.to, 1) : EditorSelection.cursor(line.from, -1);
		}
		/**
		Move to the next line boundary in the given direction. If
		`includeWrap` is true, line wrapping is on, and there is a
		further wrap point on the current line, the wrap point will be
		returned. Otherwise this function will return the start or end
		of the line.
		*/
		moveToLineBoundary(start, forward, includeWrap = true) {
			return moveToLineBoundary(this, start, forward, includeWrap);
		}
		/**
		Move a cursor position vertically. When `distance` isn't given,
		it defaults to moving to the next line (including wrapped
		lines). Otherwise, `distance` should provide a positive distance
		in pixels.
		
		When `start` has a
		[`goalColumn`](https://codemirror.net/6/docs/ref/#state.SelectionRange.goalColumn), the vertical
		motion will use that as a target horizontal position. Otherwise,
		the cursor's own horizontal position is used. The returned
		cursor will have its goal column set to whichever column was
		used.
		*/
		moveVertically(start, forward, distance) {
			return skipAtoms(this, start, moveVertically(this, start, forward, distance));
		}
		/**
		Find the DOM parent node and offset (child offset if `node` is
		an element, character offset when it is a text node) at the
		given document position.
		
		Note that for positions that aren't currently in
		`visibleRanges`, the resulting DOM position isn't necessarily
		meaningful (it may just point before or after a placeholder
		element).
		*/
		domAtPos(pos, side = 1) {
			return this.docView.domAtPos(pos, side);
		}
		/**
		Find the document position at the given DOM node. Can be useful
		for associating positions with DOM events. Will raise an error
		when `node` isn't part of the editor content.
		*/
		posAtDOM(node, offset = 0) {
			return this.docView.posFromDOM(node, offset);
		}
		posAtCoords(coords, precise = true) {
			this.readMeasured();
			let found = posAtCoords(this, coords, precise);
			return found && found.pos;
		}
		posAndSideAtCoords(coords, precise = true) {
			this.readMeasured();
			return posAtCoords(this, coords, precise);
		}
		/**
		Get the screen coordinates at the given document position.
		`side` determines whether the coordinates are based on the
		element before (-1) or after (1) the position (if no element is
		available on the given side, the method will transparently use
		another strategy to get reasonable coordinates).
		*/
		coordsAtPos(pos, side = 1) {
			this.readMeasured();
			let line = this.state.doc.lineAt(pos), order = this.bidiSpans(line);
			let span = order[BidiSpan.find(order, pos - line.from, -1, side)];
			if (line.length && (pos == line.from && side < 0 || pos == line.to && side > 0) && span.dir != this.textDirectionAt(line.from)) {
				if (pos == line.to) {
					pos = line.from + span.from;
					side = 1;
				} else {
					pos = line.from + span.to;
					side = -1;
				}
			}
			return this.docView.coordsAt(pos, side, span.dir == Direction.RTL);
		}
		/**
		Return the rectangle around a given character. If `pos` does not
		point in front of a character that is in the viewport and
		rendered (i.e. not replaced, not a line break), this will return
		null. For space characters that are a line wrap point, this will
		return the position before the line break.
		*/
		coordsForChar(pos) {
			this.readMeasured();
			return this.docView.coordsForChar(pos);
		}
		/**
		The default width of a character in the editor. May not
		accurately reflect the width of all characters (given variable
		width fonts or styling of invididual ranges).
		*/
		get defaultCharacterWidth() {
			return this.viewState.heightOracle.charWidth;
		}
		/**
		The default height of a line in the editor. May not be accurate
		for all lines.
		*/
		get defaultLineHeight() {
			return this.viewState.heightOracle.lineHeight;
		}
		/**
		The text direction
		([`direction`](https://developer.mozilla.org/en-US/docs/Web/CSS/direction)
		CSS property) of the editor's content element.
		*/
		get textDirection() {
			return this.viewState.defaultTextDirection;
		}
		/**
		Find the text direction of the block at the given position, as
		assigned by CSS. If
		[`perLineTextDirection`](https://codemirror.net/6/docs/ref/#view.EditorView^perLineTextDirection)
		isn't enabled, or the given position is outside of the viewport,
		this will always return the same as
		[`textDirection`](https://codemirror.net/6/docs/ref/#view.EditorView.textDirection). Note that
		this may trigger a DOM layout.
		*/
		textDirectionAt(pos) {
			if (!this.state.facet(perLineTextDirection) || pos < this.viewport.from || pos > this.viewport.to) return this.textDirection;
			this.readMeasured();
			return this.docView.textDirectionAt(pos);
		}
		/**
		Whether this editor [wraps lines](https://codemirror.net/6/docs/ref/#view.EditorView.lineWrapping)
		(as determined by the
		[`white-space`](https://developer.mozilla.org/en-US/docs/Web/CSS/white-space)
		CSS property of its content element).
		*/
		get lineWrapping() {
			return this.viewState.heightOracle.lineWrapping;
		}
		/**
		Returns the bidirectional text structure of the given line
		(which should be in the current document) as an array of span
		objects. The order of these spans matches the [text
		direction](https://codemirror.net/6/docs/ref/#view.EditorView.textDirection)—if that is
		left-to-right, the leftmost spans come first, otherwise the
		rightmost spans come first.
		*/
		bidiSpans(line) {
			if (line.length > MaxBidiLine) return trivialOrder(line.length);
			let dir = this.textDirectionAt(line.from), isolates;
			for (let entry of this.bidiCache) if (entry.from == line.from && entry.dir == dir && (entry.fresh || isolatesEq(entry.isolates, isolates = getIsolatedRanges(this, line)))) return entry.order;
			if (!isolates) isolates = getIsolatedRanges(this, line);
			let order = computeOrder(line.text, dir, isolates);
			this.bidiCache.push(new CachedOrder(line.from, line.to, dir, isolates, true, order));
			return order;
		}
		/**
		Check whether the editor has focus.
		*/
		get hasFocus() {
			var _a;
			return (this.dom.ownerDocument.hasFocus() || browser.safari && ((_a = this.inputState) === null || _a === void 0 ? void 0 : _a.lastContextMenu) > Date.now() - 3e4) && this.root.activeElement == this.contentDOM;
		}
		/**
		Put focus on the editor.
		*/
		focus() {
			this.observer.ignore(() => {
				focusPreventScroll(this.contentDOM);
				this.docView.updateSelection();
			});
		}
		/**
		Update the [root](https://codemirror.net/6/docs/ref/##view.EditorViewConfig.root) in which the editor lives. This is only
		necessary when moving the editor's existing DOM to a new window or shadow root.
		*/
		setRoot(root) {
			if (this._root != root) {
				this._root = root;
				this.observer.setWindow((root.nodeType == 9 ? root : root.ownerDocument).defaultView || window);
				this.mountStyles();
			}
		}
		/**
		Clean up this editor view, removing its element from the
		document, unregistering event handlers, and notifying
		plugins. The view instance can no longer be used after
		calling this.
		*/
		destroy() {
			if (this.root.activeElement == this.contentDOM) this.contentDOM.blur();
			for (let plugin of this.plugins) plugin.destroy(this);
			this.plugins = [];
			this.inputState.destroy();
			this.docView.destroy();
			this.dom.remove();
			this.observer.destroy();
			this.win.clearTimeout(this.clearAnnouncement);
			if (this.measureScheduled > -1) this.win.cancelAnimationFrame(this.measureScheduled);
			this.destroyed = true;
		}
		/**
		Returns an effect that can be
		[added](https://codemirror.net/6/docs/ref/#state.TransactionSpec.effects) to a transaction to
		cause it to scroll the given position or range into view.
		*/
		static scrollIntoView(pos, options = {}) {
			var _a, _b, _c, _d;
			return scrollIntoView$1.of(new ScrollTarget(typeof pos == "number" ? EditorSelection.cursor(pos) : pos, (_a = options.y) !== null && _a !== void 0 ? _a : "nearest", (_b = options.x) !== null && _b !== void 0 ? _b : "nearest", (_c = options.yMargin) !== null && _c !== void 0 ? _c : 5, (_d = options.xMargin) !== null && _d !== void 0 ? _d : 5));
		}
		/**
		Return an effect that resets the editor to its current (at the
		time this method was called) scroll position. Note that this
		only affects the editor's own scrollable element, not parents.
		See also
		[`EditorViewConfig.scrollTo`](https://codemirror.net/6/docs/ref/#view.EditorViewConfig.scrollTo).
		
		The effect should be used with a document identical to the one
		it was created for. Failing to do so is not an error, but may
		not scroll to the expected position. You can
		[map](https://codemirror.net/6/docs/ref/#state.StateEffect.map) the effect to account for changes.
		*/
		scrollSnapshot() {
			let { scrollTop, scrollLeft } = this.scrollDOM;
			let ref = this.viewState.scrollAnchorAt(scrollTop);
			return scrollIntoView$1.of(new ScrollTarget(EditorSelection.cursor(ref.from), "start", "start", ref.top - scrollTop, scrollLeft, true));
		}
		/**
		Enable or disable tab-focus mode, which disables key bindings
		for Tab and Shift-Tab, letting the browser's default
		focus-changing behavior go through instead. This is useful to
		prevent trapping keyboard users in your editor.
		
		Without argument, this toggles the mode. With a boolean, it
		enables (true) or disables it (false). Given a number, it
		temporarily enables the mode until that number of milliseconds
		have passed or another non-Tab key is pressed.
		*/
		setTabFocusMode(to) {
			if (to == null) this.inputState.tabFocusMode = this.inputState.tabFocusMode < 0 ? 0 : -1;
			else if (typeof to == "boolean") this.inputState.tabFocusMode = to ? 0 : -1;
			else if (this.inputState.tabFocusMode != 0) this.inputState.tabFocusMode = Date.now() + to;
		}
		/**
		Returns an extension that can be used to add DOM event handlers.
		The value should be an object mapping event names to handler
		functions. For any given event, such functions are ordered by
		extension precedence, and the first handler to return true will
		be assumed to have handled that event, and no other handlers or
		built-in behavior will be activated for it. These are registered
		on the [content element](https://codemirror.net/6/docs/ref/#view.EditorView.contentDOM), except
		for `scroll` handlers, which will be called any time the
		editor's [scroll element](https://codemirror.net/6/docs/ref/#view.EditorView.scrollDOM) or one of
		its parent nodes is scrolled.
		*/
		static domEventHandlers(handlers) {
			return ViewPlugin.define(() => ({}), { eventHandlers: handlers });
		}
		/**
		Create an extension that registers DOM event observers. Contrary
		to event [handlers](https://codemirror.net/6/docs/ref/#view.EditorView^domEventHandlers),
		observers can't be prevented from running by a higher-precedence
		handler returning true. They also don't prevent other handlers
		and observers from running when they return true, and should not
		call `preventDefault`.
		*/
		static domEventObservers(observers) {
			return ViewPlugin.define(() => ({}), { eventObservers: observers });
		}
		/**
		Create a theme extension. The first argument can be a
		[`style-mod`](https://code.haverbeke.berlin/marijn/style-mod#documentation)
		style spec providing the styles for the theme. These will be
		prefixed with a generated class for the style.
		
		Because the selectors will be prefixed with a scope class, rule
		that directly match the editor's [wrapper
		element](https://codemirror.net/6/docs/ref/#view.EditorView.dom)—to which the scope class will be
		added—need to be explicitly differentiated by adding an `&` to
		the selector for that element—for example
		`&.cm-focused`.
		
		When `dark` is set to true, the theme will be marked as dark,
		which will cause the `&dark` rules from [base
		themes](https://codemirror.net/6/docs/ref/#view.EditorView^baseTheme) to be used (as opposed to
		`&light` when a light theme is active).
		*/
		static theme(spec, options) {
			let prefix = StyleModule.newName();
			let result = [theme$1.of(prefix), styleModule.of(buildTheme(`.${prefix}`, spec))];
			if (options && options.dark) result.push(darkTheme.of(true));
			return result;
		}
		/**
		Create an extension that adds styles to the base theme. Like
		with [`theme`](https://codemirror.net/6/docs/ref/#view.EditorView^theme), use `&` to indicate the
		place of the editor wrapper element when directly targeting
		that. You can also use `&dark` or `&light` instead to only
		target editors with a dark or light theme.
		*/
		static baseTheme(spec) {
			return Prec.lowest(styleModule.of(buildTheme("." + baseThemeID, spec, lightDarkIDs)));
		}
		/**
		Retrieve an editor view instance from the view's DOM
		representation.
		*/
		static findFromDOM(dom) {
			var _a;
			let content = dom.querySelector(".cm-content");
			let tile = content && Tile.get(content) || Tile.get(dom);
			return ((_a = tile === null || tile === void 0 ? void 0 : tile.root) === null || _a === void 0 ? void 0 : _a.view) || null;
		}
	};
	/**
	Facet to add a [style
	module](https://code.haverbeke.berlin/marijn/style-mod#documentation) to
	an editor view. The view will ensure that the module is
	mounted in its [document
	root](https://codemirror.net/6/docs/ref/#view.EditorView.constructor^config.root).
	*/
	EditorView.styleModule = styleModule;
	/**
	An input handler can override the way changes to the editable
	DOM content are handled. Handlers are passed the document
	positions between which the change was found, and the new
	content. When one returns true, no further input handlers are
	called and the default behavior is prevented.
	
	The `insert` argument can be used to get the default transaction
	that would be applied for this input. This can be useful when
	dispatching the custom behavior as a separate transaction.
	*/
	EditorView.inputHandler = inputHandler;
	/**
	Functions provided in this facet will be used to transform text
	pasted or dropped into the editor.
	*/
	EditorView.clipboardInputFilter = clipboardInputFilter;
	/**
	Transform text copied or dragged from the editor.
	*/
	EditorView.clipboardOutputFilter = clipboardOutputFilter;
	/**
	Scroll handlers can override how things are scrolled into view.
	If they return `true`, no further handling happens for the
	scrolling. If they return false, the default scroll behavior is
	applied. Scroll handlers should never initiate editor updates.
	*/
	EditorView.scrollHandler = scrollHandler;
	/**
	This facet can be used to provide functions that create effects
	to be dispatched when the editor's focus state changes.
	*/
	EditorView.focusChangeEffect = focusChangeEffect;
	/**
	By default, the editor assumes all its content has the same
	[text direction](https://codemirror.net/6/docs/ref/#view.Direction). Configure this with a `true`
	value to make it read the text direction of every (rendered)
	line separately.
	*/
	EditorView.perLineTextDirection = perLineTextDirection;
	/**
	Allows you to provide a function that should be called when the
	library catches an exception from an extension (mostly from view
	plugins, but may be used by other extensions to route exceptions
	from user-code-provided callbacks). This is mostly useful for
	debugging and logging. See [`logException`](https://codemirror.net/6/docs/ref/#view.logException).
	*/
	EditorView.exceptionSink = exceptionSink;
	/**
	A facet that can be used to register a function to be called
	every time the view updates.
	*/
	EditorView.updateListener = updateListener;
	/**
	Facet that controls whether the editor content DOM is editable.
	When its highest-precedence value is `false`, the element will
	not have its `contenteditable` attribute set. (Note that this
	doesn't affect API calls that change the editor content, even
	when those are bound to keys or buttons. See the
	[`readOnly`](https://codemirror.net/6/docs/ref/#state.EditorState.readOnly) facet for that.)
	*/
	EditorView.editable = editable;
	/**
	Allows you to influence the way mouse selection happens. The
	functions in this facet will be called for a `mousedown` event
	on the editor, and can return an object that overrides the way a
	selection is computed from that mouse click or drag.
	*/
	EditorView.mouseSelectionStyle = mouseSelectionStyle;
	/**
	Facet used to configure whether a given selection drag event
	should move or copy the selection. The given predicate will be
	called with the `mousedown` event, and can return `true` when
	the drag should move the content.
	*/
	EditorView.dragMovesSelection = dragMovesSelection$1;
	/**
	Facet used to configure whether a given selecting click adds a
	new range to the existing selection or replaces it entirely. The
	default behavior is to check `event.metaKey` on macOS, and
	`event.ctrlKey` elsewhere.
	*/
	EditorView.clickAddsSelectionRange = clickAddsSelectionRange;
	/**
	A facet that determines which [decorations](https://codemirror.net/6/docs/ref/#view.Decoration)
	are shown in the view. Decorations can be provided in two
	ways—directly, or via a function that takes an editor view.
	
	Only decoration sets provided directly are allowed to influence
	the editor's vertical layout structure. The ones provided as
	functions are called _after_ the new viewport has been computed,
	and thus **must not** introduce block widgets or replacing
	decorations that cover line breaks.
	
	If you want decorated ranges to behave like atomic units for
	cursor motion and deletion purposes, also provide the range set
	containing the decorations to
	[`EditorView.atomicRanges`](https://codemirror.net/6/docs/ref/#view.EditorView^atomicRanges).
	*/
	EditorView.decorations = decorations;
	/**
	[Block wrappers](https://codemirror.net/6/docs/ref/#view.BlockWrapper) provide a way to add DOM
	structure around editor lines and block widgets. Sets of
	wrappers are provided in a similar way to decorations, and are
	nested in a similar way when they overlap. A wrapper affects all
	lines and block widgets that start inside its range.
	*/
	EditorView.blockWrappers = blockWrappers;
	/**
	Facet that works much like
	[`decorations`](https://codemirror.net/6/docs/ref/#view.EditorView^decorations), but puts its
	inputs at the very bottom of the precedence stack, meaning mark
	decorations provided here will only be split by other, partially
	overlapping `outerDecorations` ranges, and wrap around all
	regular decorations. Use this for mark elements that should, as
	much as possible, remain in one piece.
	*/
	EditorView.outerDecorations = outerDecorations;
	/**
	Used to provide ranges that should be treated as atoms as far as
	cursor motion is concerned. This causes methods like
	[`moveByChar`](https://codemirror.net/6/docs/ref/#view.EditorView.moveByChar) and
	[`moveVertically`](https://codemirror.net/6/docs/ref/#view.EditorView.moveVertically) (and the
	commands built on top of them) to skip across such regions when
	a selection endpoint would enter them. This does _not_ prevent
	direct programmatic [selection
	updates](https://codemirror.net/6/docs/ref/#state.TransactionSpec.selection) from moving into such
	regions.
	*/
	EditorView.atomicRanges = atomicRanges;
	/**
	When range decorations add a `unicode-bidi: isolate` style, they
	should also include a
	[`bidiIsolate`](https://codemirror.net/6/docs/ref/#view.MarkDecorationSpec.bidiIsolate) property
	in their decoration spec, and be exposed through this facet, so
	that the editor can compute the proper text order. (Other values
	for `unicode-bidi`, except of course `normal`, are not
	supported.)
	*/
	EditorView.bidiIsolatedRanges = bidiIsolatedRanges;
	/**
	Can be used to specify the distance that scrolling cursor into
	view keeps it away from the sides of the editor, either as a
	single pixel number or two different values for the different
	axes. Defaults to 5 pixels on both axes.
	*/
	EditorView.cursorScrollMargin = /*@__PURE__*/ Facet.define({ combine: (inputs) => {
		let x = 5, y = 5;
		for (let i of inputs) if (typeof i == "number") x = y = i;
		else ({x, y} = i);
		return {
			x,
			y
		};
	} });
	/**
	Facet that allows extensions to inform the editor that they are
	covering a margin of the content at some side, to make it avoid
	displaying something that should be in view below that margin.
	
	The numbers provided should be screen coordinates positions up
	to which the content is covered at the given side. For example,
	a gutter at the left of the editor should provide the right side
	of its bounding rectangle in the `left` property.
	
	`elt` should hold the element doing the covering, or some other
	element in the same scrollable parent.
	*/
	EditorView.coveredMargins = coveredMargins;
	/**
	**Deprecated.** The old, flawed way to express
	[`coveredMargins`](https://codemirror.net/6/docs/ref/#view.EditorView^coveredMargins). Reserves
	space around the sides of the scrolling element that should be
	considered invisible. Not to be confused with
	[`cursorScrollMargin`](https://codemirror.net/6/docs/ref/#view.EditorView^cursorScrollMargin).
	*/
	EditorView.scrollMargins = scrollMargins;
	/**
	This facet records whether a dark theme is active. The extension
	returned by [`theme`](https://codemirror.net/6/docs/ref/#view.EditorView^theme) automatically
	includes an instance of this when the `dark` option is set to
	true.
	*/
	EditorView.darkTheme = darkTheme;
	/**
	Provides a Content Security Policy nonce to use when creating
	the style sheets for the editor. Holds the empty string when no
	nonce has been provided.
	*/
	EditorView.cspNonce = /*@__PURE__*/ Facet.define({ combine: (values) => values.length ? values[0] : "" });
	/**
	Facet that provides additional DOM attributes for the editor's
	editable DOM element.
	*/
	EditorView.contentAttributes = contentAttributes;
	/**
	Facet that provides DOM attributes for the editor's outer
	element.
	*/
	EditorView.editorAttributes = editorAttributes;
	/**
	An extension that enables line wrapping in the editor (by
	setting CSS `white-space` to `pre-wrap` in the content).
	*/
	EditorView.lineWrapping = /*@__PURE__*/ EditorView.contentAttributes.of({ "class": "cm-lineWrapping" });
	/**
	State effect used to include screen reader announcements in a
	transaction. These will be added to the DOM in a visually hidden
	element with `aria-live="polite"` set, and should be used to
	describe effects that are visually obvious but may not be
	noticed by screen reader users (such as moving to the next
	search match).
	*/
	EditorView.announce = /*@__PURE__*/ StateEffect.define();
	MaxBidiLine = 4096;
	BadMeasure = {};
	CachedOrder = class CachedOrder {
		constructor(from, to, dir, isolates, fresh, order) {
			this.from = from;
			this.to = to;
			this.dir = dir;
			this.isolates = isolates;
			this.fresh = fresh;
			this.order = order;
		}
		static update(cache, changes) {
			if (changes.empty && !cache.some((c) => c.fresh)) return cache;
			let result = [], lastDir = cache.length ? cache[cache.length - 1].dir : Direction.LTR;
			for (let i = Math.max(0, cache.length - 10); i < cache.length; i++) {
				let entry = cache[i];
				if (entry.dir == lastDir && !changes.touchesRange(entry.from, entry.to)) result.push(new CachedOrder(changes.mapPos(entry.from, 1), changes.mapPos(entry.to, -1), entry.dir, entry.isolates, false, entry.order));
			}
			return result;
		}
	};
	currentPlatform = browser.mac ? "mac" : browser.windows ? "win" : browser.linux ? "linux" : "key";
	handleKeyEvents = /*@__PURE__*/ Prec.default(/*@__PURE__*/ EditorView.domEventHandlers({ keydown(event, view) {
		return runHandlers(getKeymap(view.state), event, view, "editor");
	} }));
	keymap = /*@__PURE__*/ Facet.define({ enables: handleKeyEvents });
	Keymaps = /*@__PURE__*/ new WeakMap();
	storedPrefix = null;
	PrefixTimeout = 4e3;
	currentKeyEvent = null;
	RectangleMarker = class RectangleMarker {
		/**
		Create a marker with the given class and dimensions. If `width`
		is null, the DOM element will get no width style.
		*/
		constructor(className, left, top, width, height) {
			this.className = className;
			this.left = left;
			this.top = top;
			this.width = width;
			this.height = height;
		}
		draw() {
			let elt = document.createElement("div");
			elt.className = this.className;
			this.adjust(elt);
			return elt;
		}
		update(elt, prev) {
			if (prev.className != this.className) return false;
			this.adjust(elt);
			return true;
		}
		adjust(elt) {
			elt.style.left = this.left + "px";
			elt.style.top = this.top + "px";
			if (this.width != null) elt.style.width = this.width + "px";
			elt.style.height = this.height + "px";
		}
		eq(p) {
			return this.left == p.left && this.top == p.top && this.width == p.width && this.height == p.height && this.className == p.className;
		}
		/**
		Create a set of rectangles for the given selection range,
		assigning them theclass`className`. Will create a single
		rectangle for empty ranges, and a set of selection-style
		rectangles covering the range's content (in a bidi-aware
		way) for non-empty ones.
		*/
		static forRange(view, className, range) {
			if (range.empty) {
				let pos = view.coordsAtPos(range.head, range.assoc || 1);
				if (!pos) return [];
				let base = getBase(view);
				return [new RectangleMarker(className, pos.left - base.left, pos.top - base.top, null, pos.bottom - pos.top)];
			} else return rectanglesForRange(view, className, range);
		}
	};
	LayerView = class {
		constructor(view, layer) {
			this.view = view;
			this.layer = layer;
			this.drawn = [];
			this.scaleX = 1;
			this.scaleY = 1;
			this.measureReq = {
				read: this.measure.bind(this),
				write: this.draw.bind(this)
			};
			this.dom = view.scrollDOM.appendChild(document.createElement("div"));
			this.dom.classList.add("cm-layer");
			if (layer.above) this.dom.classList.add("cm-layer-above");
			if (layer.class) this.dom.classList.add(layer.class);
			this.scale();
			this.dom.setAttribute("aria-hidden", "true");
			this.setOrder(view.state);
			view.requestMeasure(this.measureReq);
			if (layer.mount) layer.mount(this.dom, view);
		}
		update(update) {
			if (update.startState.facet(layerOrder) != update.state.facet(layerOrder)) this.setOrder(update.state);
			if (this.layer.update(update, this.dom) || update.geometryChanged) {
				this.scale();
				update.view.requestMeasure(this.measureReq);
			}
		}
		docViewUpdate(view) {
			if (this.layer.updateOnDocViewUpdate !== false) view.requestMeasure(this.measureReq);
		}
		setOrder(state) {
			let pos = 0, order = state.facet(layerOrder);
			while (pos < order.length && order[pos] != this.layer) pos++;
			this.dom.style.zIndex = String((this.layer.above ? 150 : -1) - pos);
		}
		measure() {
			return this.layer.markers(this.view);
		}
		scale() {
			let { scaleX, scaleY } = this.view;
			if (scaleX != this.scaleX || scaleY != this.scaleY) {
				this.scaleX = scaleX;
				this.scaleY = scaleY;
				this.dom.style.transform = `scale(${1 / scaleX}, ${1 / scaleY})`;
			}
		}
		draw(markers) {
			if (markers.length != this.drawn.length || markers.some((p, i) => !sameMarker(p, this.drawn[i]))) {
				let old = this.dom.firstChild, oldI = 0;
				for (let marker of markers) if (marker.update && old && marker.constructor && this.drawn[oldI].constructor && marker.update(old, this.drawn[oldI])) {
					old = old.nextSibling;
					oldI++;
				} else this.dom.insertBefore(marker.draw(), old);
				while (old) {
					let next = old.nextSibling;
					old.remove();
					old = next;
				}
				this.drawn = markers;
				if (browser.webkit) this.dom.style.display = this.dom.firstChild ? "" : "none";
			}
		}
		destroy() {
			if (this.layer.destroy) this.layer.destroy(this.dom, this.view);
			this.dom.remove();
		}
	};
	layerOrder = /*@__PURE__*/ Facet.define();
	drawMainRange = !browser.ios;
	selectionBg = browser.gecko && browser.gecko_version == 153 ? "#ffffff01" : "transparent";
	hideNativeSelection = /*@__PURE__*/ Prec.highest(/*@__PURE__*/ EditorView.theme({
		".cm-line": {
			...drawMainRange ? { "& ::selection, &::selection": { backgroundColor: `${selectionBg} !important` } } : {},
			caretColor: "transparent !important"
		},
		".cm-content": {
			caretColor: "transparent !important",
			"& :focus": {
				caretColor: "initial !important",
				...drawMainRange ? { "&::selection, & ::selection": { backgroundColor: "Highlight !important" } } : {}
			}
		}
	}));
	MatchDecorator = class {
		/**
		Create a decorator.
		*/
		constructor(config) {
			const { regexp, decoration, decorate, boundary, maxLength = 1e3 } = config;
			if (!regexp.global) throw new RangeError("The regular expression given to MatchDecorator should have its 'g' flag set");
			this.regexp = regexp;
			if (decorate) this.addMatch = (match, view, from, add) => decorate(add, from, from + match[0].length, match, view);
			else if (typeof decoration == "function") this.addMatch = (match, view, from, add) => {
				let deco = decoration(match, view, from);
				if (deco) add(from, from + match[0].length, deco);
			};
			else if (decoration) this.addMatch = (match, _view, from, add) => add(from, from + match[0].length, decoration);
			else throw new RangeError("Either 'decorate' or 'decoration' should be provided to MatchDecorator");
			this.boundary = boundary;
			this.maxLength = maxLength;
		}
		/**
		Compute the full set of decorations for matches in the given
		view's viewport. You'll want to call this when initializing your
		plugin.
		*/
		createDeco(view) {
			let build = new RangeSetBuilder(), add = build.add.bind(build);
			for (let { from, to } of matchRanges(view, this.maxLength)) iterMatches(view.state.doc, this.regexp, from, to, (from, m) => this.addMatch(m, view, from, add));
			return build.finish();
		}
		/**
		Update a set of decorations for a view update. `deco` _must_ be
		the set of decorations produced by _this_ `MatchDecorator` for
		the view state before the update.
		*/
		updateDeco(update, deco) {
			let changeFrom = 1e9, changeTo = -1;
			if (update.docChanged) update.changes.iterChanges((_f, _t, from, to) => {
				if (to >= update.view.viewport.from && from <= update.view.viewport.to) {
					changeFrom = Math.min(from, changeFrom);
					changeTo = Math.max(to, changeTo);
				}
			});
			if (update.viewportMoved || changeTo - changeFrom > 1e3) return this.createDeco(update.view);
			if (changeTo > -1) return this.updateRange(update.view, deco.map(update.changes), changeFrom, changeTo);
			return deco;
		}
		updateRange(view, deco, updateFrom, updateTo) {
			for (let r of view.visibleRanges) {
				let from = Math.max(r.from, updateFrom), to = Math.min(r.to, updateTo);
				if (to >= from) {
					let fromLine = view.state.doc.lineAt(from), toLine = fromLine.to < to ? view.state.doc.lineAt(to) : fromLine;
					let start = Math.max(r.from, fromLine.from), end = Math.min(r.to, toLine.to);
					if (this.boundary) {
						for (; from > fromLine.from; from--) if (this.boundary.test(fromLine.text[from - 1 - fromLine.from])) {
							start = from;
							break;
						}
						for (; to < toLine.to; to++) if (this.boundary.test(toLine.text[to - toLine.from])) {
							end = to;
							break;
						}
					}
					let ranges = [], m;
					let add = (from, to, deco) => ranges.push(deco.range(from, to));
					if (fromLine == toLine) {
						this.regexp.lastIndex = start - fromLine.from;
						while ((m = this.regexp.exec(fromLine.text)) && m.index < end - fromLine.from) this.addMatch(m, view, m.index + fromLine.from, add);
					} else iterMatches(view.state.doc, this.regexp, start, end, (from, m) => this.addMatch(m, view, from, add));
					deco = deco.update({
						filterFrom: start,
						filterTo: end,
						filter: (from, to) => from < start || to > end,
						add: ranges
					});
				}
			}
			return deco;
		}
	};
	UnicodeRegexpSupport = /x/.unicode != null ? "gu" : "g";
	Outside = "-10000px";
	TooltipViewManager = class {
		constructor(view, facet, createTooltipView, removeTooltipView) {
			this.facet = facet;
			this.createTooltipView = createTooltipView;
			this.removeTooltipView = removeTooltipView;
			this.input = view.state.facet(facet);
			this.tooltips = this.input.filter((t) => t);
			let prev = null;
			this.tooltipViews = this.tooltips.map((t) => prev = createTooltipView(t, prev));
		}
		update(update, above) {
			var _a;
			let input = update.state.facet(this.facet);
			let tooltips = input.filter((x) => x);
			if (input === this.input) {
				for (let t of this.tooltipViews) if (t.update) t.update(update);
				return false;
			}
			let tooltipViews = [], newAbove = above ? [] : null;
			for (let i = 0; i < tooltips.length; i++) {
				let tip = tooltips[i], known = -1;
				if (!tip) continue;
				for (let i = 0; i < this.tooltips.length; i++) {
					let other = this.tooltips[i];
					if (other && other.create == tip.create) known = i;
				}
				if (known < 0) {
					tooltipViews[i] = this.createTooltipView(tip, i ? tooltipViews[i - 1] : null);
					if (newAbove) newAbove[i] = !!tip.above;
				} else {
					let tooltipView = tooltipViews[i] = this.tooltipViews[known];
					if (newAbove) newAbove[i] = above[known];
					if (tooltipView.update) tooltipView.update(update);
				}
			}
			for (let t of this.tooltipViews) if (tooltipViews.indexOf(t) < 0) {
				this.removeTooltipView(t);
				(_a = t.destroy) === null || _a === void 0 || _a.call(t);
			}
			if (above) {
				newAbove.forEach((val, i) => above[i] = val);
				above.length = newAbove.length;
			}
			this.input = input;
			this.tooltips = tooltips;
			this.tooltipViews = tooltipViews;
			return true;
		}
	};
	tooltipConfig = /*@__PURE__*/ Facet.define({ combine: (values) => {
		var _a, _b, _c;
		return {
			position: browser.ios ? "absolute" : ((_a = values.find((conf) => conf.position)) === null || _a === void 0 ? void 0 : _a.position) || "fixed",
			parent: ((_b = values.find((conf) => conf.parent)) === null || _b === void 0 ? void 0 : _b.parent) || null,
			tooltipSpace: ((_c = values.find((conf) => conf.tooltipSpace)) === null || _c === void 0 ? void 0 : _c.tooltipSpace) || windowSpace
		};
	} });
	knownHeight = /*@__PURE__*/ new WeakMap();
	tooltipPlugin = /*@__PURE__*/ ViewPlugin.fromClass(class {
		constructor(view) {
			this.view = view;
			this.above = [];
			this.inView = true;
			this.madeAbsolute = false;
			this.lastTransaction = 0;
			this.measureTimeout = -1;
			let config = view.state.facet(tooltipConfig);
			this.position = config.position;
			this.parent = config.parent;
			this.classes = view.themeClasses;
			this.createContainer();
			this.measureReq = {
				read: this.readMeasure.bind(this),
				write: this.writeMeasure.bind(this),
				key: this
			};
			this.resizeObserver = typeof ResizeObserver == "function" ? new ResizeObserver(() => this.measureSoon()) : null;
			this.manager = new TooltipViewManager(view, showTooltip, (t, p) => this.createTooltip(t, p), (t) => {
				if (this.resizeObserver) this.resizeObserver.unobserve(t.dom);
				t.dom.remove();
			});
			this.above = this.manager.tooltips.map((t) => !!t.above);
			this.intersectionObserver = typeof IntersectionObserver == "function" ? new IntersectionObserver((entries) => {
				if (Date.now() > this.lastTransaction - 50 && entries.length > 0 && entries[entries.length - 1].intersectionRatio < 1) this.measureSoon();
			}, { threshold: [1] }) : null;
			this.observeIntersection();
			view.win.addEventListener("resize", this.measureSoon = this.measureSoon.bind(this));
			this.maybeMeasure();
		}
		createContainer() {
			if (this.parent) {
				this.container = document.createElement("div");
				this.container.style.position = "relative";
				this.container.className = this.view.themeClasses;
				this.parent.appendChild(this.container);
			} else this.container = this.view.dom;
		}
		observeIntersection() {
			if (this.intersectionObserver) {
				this.intersectionObserver.disconnect();
				for (let tooltip of this.manager.tooltipViews) this.intersectionObserver.observe(tooltip.dom);
			}
		}
		measureSoon() {
			if (this.measureTimeout < 0) this.measureTimeout = setTimeout(() => {
				this.measureTimeout = -1;
				this.maybeMeasure();
			}, 50);
		}
		update(update) {
			if (update.transactions.length) this.lastTransaction = Date.now();
			let updated = this.manager.update(update, this.above);
			if (updated) this.observeIntersection();
			let shouldMeasure = updated || update.geometryChanged;
			let newConfig = update.state.facet(tooltipConfig);
			if (newConfig.position != this.position && !this.madeAbsolute) {
				this.position = newConfig.position;
				for (let t of this.manager.tooltipViews) t.dom.style.position = this.position;
				shouldMeasure = true;
			}
			if (newConfig.parent != this.parent) {
				if (this.parent) this.container.remove();
				this.parent = newConfig.parent;
				this.createContainer();
				for (let t of this.manager.tooltipViews) this.container.appendChild(t.dom);
				shouldMeasure = true;
			} else if (this.parent && this.view.themeClasses != this.classes) this.classes = this.container.className = this.view.themeClasses;
			if (shouldMeasure) this.maybeMeasure();
		}
		createTooltip(tooltip, prev) {
			let tooltipView = tooltip.create(this.view);
			let before = prev ? prev.dom : null;
			tooltipView.dom.classList.add("cm-tooltip");
			if (tooltip.arrow && !tooltipView.dom.querySelector(".cm-tooltip > .cm-tooltip-arrow")) {
				let arrow = document.createElement("div");
				arrow.className = "cm-tooltip-arrow";
				tooltipView.dom.appendChild(arrow);
			}
			tooltipView.dom.style.position = this.position;
			tooltipView.dom.style.top = Outside;
			tooltipView.dom.style.left = "0px";
			this.container.insertBefore(tooltipView.dom, before);
			if (tooltipView.mount) tooltipView.mount(this.view);
			if (this.resizeObserver) this.resizeObserver.observe(tooltipView.dom);
			return tooltipView;
		}
		destroy() {
			var _a, _b, _c;
			this.view.win.removeEventListener("resize", this.measureSoon);
			for (let tooltipView of this.manager.tooltipViews) {
				tooltipView.dom.remove();
				(_a = tooltipView.destroy) === null || _a === void 0 || _a.call(tooltipView);
			}
			if (this.parent) this.container.remove();
			(_b = this.resizeObserver) === null || _b === void 0 || _b.disconnect();
			(_c = this.intersectionObserver) === null || _c === void 0 || _c.disconnect();
			clearTimeout(this.measureTimeout);
		}
		readMeasure() {
			let scaleX = 1, scaleY = 1, makeAbsolute = false, fixedLeft = 0;
			if (this.position == "fixed" && this.manager.tooltipViews.length) {
				let { dom } = this.manager.tooltipViews[0];
				if (browser.safari) {
					if (dom.style.top == Outside && dom.style.left == "0px") {
						let rect = dom.getBoundingClientRect();
						makeAbsolute = Math.abs(rect.top + 1e4) > 1 || Math.abs(rect.left) > 1;
					}
				} else makeAbsolute = !!dom.offsetParent && dom.offsetParent != this.container.ownerDocument.body;
			}
			if (makeAbsolute || this.position == "absolute") {
				if (this.parent) {
					let rect = this.parent.getBoundingClientRect();
					if (rect.width && rect.height) {
						scaleX = rect.width / this.parent.offsetWidth;
						scaleY = rect.height / this.parent.offsetHeight;
					}
				} else ({scaleX, scaleY} = this.view.viewState);
			} else fixedLeft = fixedRange(this.view).left;
			return {
				visible: clipMargins(this.view.scrollDOM.getBoundingClientRect(), getCoveredMargins(this.view)),
				parent: this.parent ? this.container.getBoundingClientRect() : this.view.dom.getBoundingClientRect(),
				pos: this.manager.tooltips.map((t, i) => {
					let tv = this.manager.tooltipViews[i];
					return tv.getCoords ? tv.getCoords(t.pos) : this.view.coordsAtPos(t.pos);
				}),
				size: this.manager.tooltipViews.map(({ dom }) => dom.getBoundingClientRect()),
				space: this.view.state.facet(tooltipConfig).tooltipSpace(this.view),
				scaleX,
				scaleY,
				makeAbsolute,
				fixedLeft
			};
		}
		writeMeasure(measured) {
			var _a;
			if (measured.makeAbsolute) {
				this.madeAbsolute = true;
				this.position = "absolute";
				for (let t of this.manager.tooltipViews) t.dom.style.position = "absolute";
			}
			let { visible, space, scaleX, scaleY } = measured;
			let others = [];
			for (let i = 0; i < this.manager.tooltips.length; i++) {
				let tooltip = this.manager.tooltips[i], tView = this.manager.tooltipViews[i], { dom } = tView;
				let pos = measured.pos[i], size = measured.size[i];
				if (!pos || tooltip.clip !== false && (pos.bottom <= Math.max(visible.top, space.top) || pos.top >= Math.min(visible.bottom, space.bottom) || pos.right < Math.max(visible.left, space.left) - .1 || pos.left > Math.min(visible.right, space.right) + .1)) {
					dom.style.top = Outside;
					continue;
				}
				let arrow = tooltip.arrow ? tView.dom.querySelector(".cm-tooltip-arrow") : null;
				let arrowHeight = arrow ? 7 : 0;
				let width = size.right - size.left, height = (_a = knownHeight.get(tView)) !== null && _a !== void 0 ? _a : size.bottom - size.top;
				let offset = tView.offset || noOffset, ltr = this.view.textDirection == Direction.LTR;
				let left = size.width > space.right - space.left ? ltr ? space.left : space.right - size.width : ltr ? Math.max(space.left, Math.min(pos.left - (arrow ? 14 : 0) + offset.x, space.right - width)) : Math.min(Math.max(space.left, pos.left - width + (arrow ? 14 : 0) - offset.x), space.right - width);
				let above = this.above[i];
				if (!tooltip.strictSide && (above ? pos.top - height - arrowHeight - offset.y < space.top : pos.bottom + height + arrowHeight + offset.y > space.bottom) && above == space.bottom - pos.bottom > pos.top - space.top) above = this.above[i] = !above;
				let spaceVert = (above ? pos.top - space.top : space.bottom - pos.bottom) - arrowHeight;
				if (spaceVert < height && tView.resize !== false) {
					if (spaceVert < this.view.defaultLineHeight) {
						dom.style.top = Outside;
						continue;
					}
					knownHeight.set(tView, height);
					dom.style.height = (height = spaceVert) / scaleY + "px";
				} else if (dom.style.height) dom.style.height = "";
				let top = above ? pos.top - height - arrowHeight - offset.y : pos.bottom + arrowHeight + offset.y;
				let right = left + width;
				if (tView.overlap !== true) {
					for (let r of others) if (r.left < right && r.right > left && r.top < top + height && r.bottom > top) top = above ? r.top - height - 2 - arrowHeight : r.bottom + arrowHeight + 2;
				}
				if (this.position == "absolute") {
					dom.style.top = (top - measured.parent.top) / scaleY + "px";
					setLeftStyle(dom, (left - measured.parent.left) / scaleX);
				} else {
					dom.style.top = top / scaleY + "px";
					setLeftStyle(dom, (left - measured.fixedLeft) / scaleX);
				}
				if (arrow) {
					let arrowLeft = pos.left + (ltr ? offset.x : -offset.x) - (left + 14 - 7);
					arrow.style.left = arrowLeft / scaleX + "px";
				}
				if (tView.overlap !== true) others.push({
					left,
					top,
					right,
					bottom: top + height
				});
				dom.classList.toggle("cm-tooltip-above", above);
				dom.classList.toggle("cm-tooltip-below", !above);
				if (tView.positioned) tView.positioned(measured.space);
			}
		}
		maybeMeasure() {
			if (this.manager.tooltips.length) {
				if (this.view.inView) this.view.requestMeasure(this.measureReq);
				if (this.inView != this.view.inView) {
					this.inView = this.view.inView;
					if (!this.inView) for (let tv of this.manager.tooltipViews) tv.dom.style.top = Outside;
				}
			}
		}
	}, { eventObservers: { scroll() {
		this.maybeMeasure();
	} } });
	baseTheme$2 = /*@__PURE__*/ EditorView.baseTheme({
		".cm-tooltip": {
			zIndex: 500,
			boxSizing: "border-box"
		},
		"&light .cm-tooltip": {
			border: "1px solid #bbb",
			backgroundColor: "#f5f5f5"
		},
		"&light .cm-tooltip-section:not(:first-child)": { borderTop: "1px solid #bbb" },
		"&dark .cm-tooltip": {
			backgroundColor: "#333338",
			color: "white"
		},
		".cm-tooltip-arrow": {
			height: `7px`,
			width: `14px`,
			position: "absolute",
			zIndex: -1,
			overflow: "hidden",
			"&:before, &:after": {
				content: "''",
				position: "absolute",
				width: 0,
				height: 0,
				borderLeft: `7px solid transparent`,
				borderRight: `7px solid transparent`
			},
			".cm-tooltip-above &": {
				bottom: `-7px`,
				"&:before": { borderTop: `7px solid #bbb` },
				"&:after": {
					borderTop: `7px solid #f5f5f5`,
					bottom: "1px"
				}
			},
			".cm-tooltip-below &": {
				top: `-7px`,
				"&:before": { borderBottom: `7px solid #bbb` },
				"&:after": {
					borderBottom: `7px solid #f5f5f5`,
					top: "1px"
				}
			}
		},
		"&dark .cm-tooltip .cm-tooltip-arrow": {
			"&:before": {
				borderTopColor: "#333338",
				borderBottomColor: "#333338"
			},
			"&:after": {
				borderTopColor: "transparent",
				borderBottomColor: "transparent"
			}
		}
	});
	noOffset = {
		x: 0,
		y: 0
	};
	showTooltip = /*@__PURE__*/ Facet.define({ enables: [tooltipPlugin, baseTheme$2] });
	GutterMarker = class extends RangeValue {
		/**
		@internal
		*/
		compare(other) {
			return this == other || this.constructor == other.constructor && this.eq(other);
		}
		/**
		Compare this marker to another marker of the same type.
		*/
		eq(other) {
			return false;
		}
		/**
		Called if the marker has a `toDOM` method and its representation
		was removed from a gutter.
		*/
		destroy(dom) {}
	};
	GutterMarker.prototype.elementClass = "";
	GutterMarker.prototype.toDOM = void 0;
	GutterMarker.prototype.mapMode = MapMode.TrackBefore;
	GutterMarker.prototype.startSide = GutterMarker.prototype.endSide = -1;
	GutterMarker.prototype.point = true;
	gutterLineClass = /*@__PURE__*/ Facet.define();
	gutterWidgetClass = /*@__PURE__*/ Facet.define();
	defaults$1 = {
		class: "",
		renderEmptyElements: false,
		elementStyle: "",
		markers: () => RangeSet.empty,
		lineMarker: () => null,
		widgetMarker: () => null,
		lineMarkerChange: null,
		initialSpacer: null,
		updateSpacer: null,
		domEventHandlers: {},
		side: "before"
	};
	activeGutters = /*@__PURE__*/ Facet.define();
	unfixGutters = /*@__PURE__*/ Facet.define({ combine: (values) => values.some((x) => x) });
	gutterView = /*@__PURE__*/ ViewPlugin.fromClass(class {
		constructor(view) {
			this.view = view;
			this.domAfter = null;
			this.prevViewport = view.viewport;
			this.dom = document.createElement("div");
			this.dom.className = "cm-gutters cm-gutters-before";
			this.dom.setAttribute("aria-hidden", "true");
			this.dom.style.minHeight = this.view.contentHeight / this.view.scaleY + "px";
			this.gutters = view.state.facet(activeGutters).map((conf) => new SingleGutterView(view, conf));
			this.fixed = !view.state.facet(unfixGutters);
			for (let gutter of this.gutters) if (gutter.config.side == "after") this.getDOMAfter().appendChild(gutter.dom);
			else this.dom.appendChild(gutter.dom);
			if (this.fixed) this.dom.style.position = "sticky";
			this.syncGutters(false);
			view.scrollDOM.insertBefore(this.dom, view.contentDOM);
		}
		getDOMAfter() {
			if (!this.domAfter) {
				this.domAfter = document.createElement("div");
				this.domAfter.className = "cm-gutters cm-gutters-after";
				this.domAfter.setAttribute("aria-hidden", "true");
				this.domAfter.style.minHeight = this.view.contentHeight / this.view.scaleY + "px";
				this.domAfter.style.position = this.fixed ? "sticky" : "";
				this.view.scrollDOM.appendChild(this.domAfter);
			}
			return this.domAfter;
		}
		update(update) {
			if (this.updateGutters(update)) {
				let vpA = this.prevViewport, vpB = update.view.viewport;
				let vpOverlap = Math.min(vpA.to, vpB.to) - Math.max(vpA.from, vpB.from);
				this.syncGutters(vpOverlap < (vpB.to - vpB.from) * .8);
			}
			if (update.geometryChanged) {
				let min = this.view.contentHeight / this.view.scaleY + "px";
				this.dom.style.minHeight = min;
				if (this.domAfter) this.domAfter.style.minHeight = min;
			}
			if (this.view.state.facet(unfixGutters) != !this.fixed) {
				this.fixed = !this.fixed;
				this.dom.style.position = this.fixed ? "sticky" : "";
				if (this.domAfter) this.domAfter.style.position = this.fixed ? "sticky" : "";
			}
			this.prevViewport = update.view.viewport;
		}
		syncGutters(detach) {
			let after = this.dom.nextSibling;
			if (detach) {
				this.dom.remove();
				if (this.domAfter) this.domAfter.remove();
			}
			let lineClasses = RangeSet.iter(this.view.state.facet(gutterLineClass), this.view.viewport.from);
			let classSet = [];
			let contexts = this.gutters.map((gutter) => new UpdateContext(gutter, this.view.viewport, -this.view.documentPadding.top));
			for (let line of this.view.viewportLineBlocks) {
				if (classSet.length) classSet = [];
				if (Array.isArray(line.type)) {
					let first = true;
					for (let b of line.type) if (b.type == BlockType.Text && first) {
						advanceCursor(lineClasses, classSet, b.from);
						for (let cx of contexts) cx.line(this.view, b, classSet);
						first = false;
					} else if (b.widget) for (let cx of contexts) cx.widget(this.view, b);
				} else if (line.type == BlockType.Text) {
					advanceCursor(lineClasses, classSet, line.from);
					for (let cx of contexts) cx.line(this.view, line, classSet);
				} else if (line.widget) for (let cx of contexts) cx.widget(this.view, line);
			}
			for (let cx of contexts) cx.finish();
			if (detach) {
				this.view.scrollDOM.insertBefore(this.dom, after);
				if (this.domAfter) this.view.scrollDOM.appendChild(this.domAfter);
			}
		}
		updateGutters(update) {
			let prev = update.startState.facet(activeGutters), cur = update.state.facet(activeGutters);
			let change = update.docChanged || update.heightChanged || update.viewportChanged || !RangeSet.eq(update.startState.facet(gutterLineClass), update.state.facet(gutterLineClass), update.view.viewport.from, update.view.viewport.to);
			if (prev == cur) {
				for (let gutter of this.gutters) if (gutter.update(update)) change = true;
			} else {
				change = true;
				let gutters = [];
				for (let conf of cur) {
					let known = prev.indexOf(conf);
					if (known < 0) gutters.push(new SingleGutterView(this.view, conf));
					else {
						this.gutters[known].update(update);
						gutters.push(this.gutters[known]);
					}
				}
				for (let g of this.gutters) {
					g.dom.remove();
					if (gutters.indexOf(g) < 0) g.destroy();
				}
				for (let g of gutters) if (g.config.side == "after") this.getDOMAfter().appendChild(g.dom);
				else this.dom.appendChild(g.dom);
				this.gutters = gutters;
			}
			return change;
		}
		destroy() {
			for (let view of this.gutters) view.destroy();
			this.dom.remove();
			if (this.domAfter) this.domAfter.remove();
		}
	}, { provide: (plugin) => EditorView.coveredMargins.of((view) => {
		var _a;
		let value = view.plugin(plugin);
		if (!value || value.gutters.length == 0 || !value.fixed) return null;
		let before = value.dom.getBoundingClientRect();
		let after = (_a = value.domAfter) === null || _a === void 0 ? void 0 : _a.getBoundingClientRect();
		return view.textDirection == Direction.LTR ? {
			left: before.right,
			right: after === null || after === void 0 ? void 0 : after.left,
			elt: value.dom
		} : {
			right: before.left,
			left: after === null || after === void 0 ? void 0 : after.right,
			elt: value.dom
		};
	}) });
	UpdateContext = class {
		constructor(gutter, viewport, height) {
			this.gutter = gutter;
			this.height = height;
			this.i = 0;
			this.cursor = RangeSet.iter(gutter.markers, viewport.from);
		}
		addElement(view, block, markers) {
			let { gutter } = this, above = (block.top - this.height) / view.scaleY, height = block.height / view.scaleY;
			if (this.i == gutter.elements.length) {
				let newElt = new GutterElement(view, height, above, markers);
				gutter.elements.push(newElt);
				gutter.dom.appendChild(newElt.dom);
			} else gutter.elements[this.i].update(view, height, above, markers);
			this.height = block.bottom;
			this.i++;
		}
		line(view, line, extraMarkers) {
			let localMarkers = [];
			advanceCursor(this.cursor, localMarkers, line.from);
			if (extraMarkers.length) localMarkers = localMarkers.concat(extraMarkers);
			let forLine = this.gutter.config.lineMarker(view, line, localMarkers);
			if (forLine) localMarkers.unshift(forLine);
			let gutter = this.gutter;
			if (localMarkers.length == 0 && !gutter.config.renderEmptyElements) return;
			this.addElement(view, line, localMarkers);
		}
		widget(view, block) {
			let marker = this.gutter.config.widgetMarker(view, block.widget, block), markers = marker ? [marker] : null;
			for (let cls of view.state.facet(gutterWidgetClass)) {
				let marker = cls(view, block.widget, block);
				if (marker) (markers || (markers = [])).push(marker);
			}
			if (markers) this.addElement(view, block, markers);
		}
		finish() {
			let gutter = this.gutter;
			while (gutter.elements.length > this.i) {
				let last = gutter.elements.pop();
				gutter.dom.removeChild(last.dom);
				last.destroy();
			}
		}
	};
	SingleGutterView = class {
		constructor(view, config) {
			this.view = view;
			this.config = config;
			this.elements = [];
			this.spacer = null;
			this.dom = document.createElement("div");
			this.dom.className = "cm-gutter" + (this.config.class ? " " + this.config.class : "");
			for (let prop in config.domEventHandlers) this.dom.addEventListener(prop, (event) => {
				let target = event.target, y;
				if (target != this.dom && this.dom.contains(target)) {
					while (target.parentNode != this.dom) target = target.parentNode;
					let rect = target.getBoundingClientRect();
					y = (rect.top + rect.bottom) / 2;
				} else y = event.clientY;
				let line = view.lineBlockAtHeight(y - view.documentTop);
				if (config.domEventHandlers[prop](view, line, event)) event.preventDefault();
			});
			this.markers = asArray(config.markers(view));
			if (config.initialSpacer) {
				this.spacer = new GutterElement(view, 0, 0, [config.initialSpacer(view)]);
				this.dom.appendChild(this.spacer.dom);
				this.spacer.dom.style.cssText += "visibility: hidden; pointer-events: none";
			}
		}
		update(update) {
			let prevMarkers = this.markers;
			this.markers = asArray(this.config.markers(update.view));
			if (this.spacer && this.config.updateSpacer) {
				let updated = this.config.updateSpacer(this.spacer.markers[0], update);
				if (updated != this.spacer.markers[0]) this.spacer.update(update.view, 0, 0, [updated]);
			}
			let vp = update.view.viewport;
			return !RangeSet.eq(this.markers, prevMarkers, vp.from, vp.to) || (this.config.lineMarkerChange ? this.config.lineMarkerChange(update) : false);
		}
		destroy() {
			for (let elt of this.elements) elt.destroy();
		}
	};
	GutterElement = class {
		constructor(view, height, above, markers) {
			this.height = -1;
			this.above = 0;
			this.markers = [];
			this.dom = document.createElement("div");
			this.dom.className = "cm-gutterElement";
			this.update(view, height, above, markers);
		}
		update(view, height, above, markers) {
			if (this.height != height) {
				this.height = height;
				this.dom.style.height = height + "px";
			}
			if (this.above != above) this.dom.style.marginTop = (this.above = above) ? above + "px" : "";
			if (!sameMarkers(this.markers, markers)) this.setMarkers(view, markers);
		}
		setMarkers(view, markers) {
			let cls = "cm-gutterElement", domPos = this.dom.firstChild;
			for (let iNew = 0, iOld = 0;;) {
				let skipTo = iOld, marker = iNew < markers.length ? markers[iNew++] : null, matched = false;
				if (marker) {
					let c = marker.elementClass;
					if (c) cls += " " + c;
					for (let i = iOld; i < this.markers.length; i++) if (this.markers[i].compare(marker)) {
						skipTo = i;
						matched = true;
						break;
					}
				} else skipTo = this.markers.length;
				while (iOld < skipTo) {
					let next = this.markers[iOld++];
					if (next.toDOM) {
						next.destroy(domPos);
						let after = domPos.nextSibling;
						domPos.remove();
						domPos = after;
					}
				}
				if (!marker) break;
				if (marker.toDOM) {
					if (matched) domPos = domPos.nextSibling;
					else this.dom.insertBefore(marker.toDOM(view), domPos);
				}
				if (matched) iOld++;
			}
			this.dom.className = cls;
			this.markers = markers;
		}
		destroy() {
			this.setMarkers(null, []);
		}
	};
	lineNumberMarkers = /*@__PURE__*/ Facet.define();
	lineNumberWidgetMarker = /*@__PURE__*/ Facet.define();
	lineNumberConfig = /*@__PURE__*/ Facet.define({ combine(values) {
		return combineConfig(values, {
			formatNumber: String,
			domEventHandlers: {}
		}, { domEventHandlers(a, b) {
			let result = Object.assign({}, a);
			for (let event in b) {
				let exists = result[event], add = b[event];
				result[event] = exists ? (view, line, event) => exists(view, line, event) || add(view, line, event) : add;
			}
			return result;
		} });
	} });
	NumberMarker = class extends GutterMarker {
		constructor(number) {
			super();
			this.number = number;
		}
		eq(other) {
			return this.number == other.number;
		}
		toDOM() {
			return document.createTextNode(this.number);
		}
	};
	lineNumberGutter = /*@__PURE__*/ activeGutters.compute([lineNumberConfig], (state) => ({
		class: "cm-lineNumbers",
		renderEmptyElements: false,
		markers(view) {
			return view.state.facet(lineNumberMarkers);
		},
		lineMarker(view, line, others) {
			if (others.some((m) => m.toDOM)) return null;
			return new NumberMarker(formatNumber(view, view.state.doc.lineAt(line.from).number));
		},
		widgetMarker: (view, widget, block) => {
			for (let m of view.state.facet(lineNumberWidgetMarker)) {
				let result = m(view, widget, block);
				if (result) return result;
			}
			return null;
		},
		lineMarkerChange: (update) => update.startState.facet(lineNumberConfig) != update.state.facet(lineNumberConfig),
		initialSpacer(view) {
			return new NumberMarker(formatNumber(view, maxLineNumber(view.state.doc.lines)));
		},
		updateSpacer(spacer, update) {
			let max = formatNumber(update.view, maxLineNumber(update.view.state.doc.lines));
			return max == spacer.number ? spacer : new NumberMarker(max);
		},
		domEventHandlers: state.facet(lineNumberConfig).domEventHandlers,
		side: "before"
	}));
}));

// ../../../../../../..node_modules/@lezer/highlight/dist/index.js
function sameArray(a, b) {
	return a.length == b.length && a.every((x, i) => x == b[i]);
}
function powerSet(array) {
	let sets = [[]];
	for (let i = 0; i < array.length; i++) for (let j = 0, e = sets.length; j < e; j++) sets.push(sets[j].concat(array[i]));
	return sets.sort((a, b) => b.length - a.length);
}
/**
This function is used to add a set of tags to a language syntax
via [`NodeSet.extend`](#common.NodeSet.extend) or
[`LRParser.configure`](#lr.LRParser.configure).

The argument object maps node selectors to [highlighting
tags](#highlight.Tag) or arrays of tags.

Node selectors may hold one or more (space-separated) node paths.
Such a path can be a [node name](#common.NodeType.name), or
multiple node names (or `*` wildcards) separated by slash
characters, as in `"Block/Declaration/VariableName"`. Such a path
matches the final node but only if its direct parent nodes are the
other nodes mentioned. A `*` in such a path matches any parent,
but only a single level—wildcards that match multiple parents
aren't supported, both for efficiency reasons and because Lezer
trees make it rather hard to reason about what they would match.)

A path can be ended with `/...` to indicate that the tag assigned
to the node should also apply to all child nodes, even if they
match their own style (by default, only the innermost style is
used).

When a path ends in `!`, as in `Attribute!`, no further matching
happens for the node's child nodes, and the entire node gets the
given style.

In this notation, node names that contain `/`, `!`, `*`, or `...`
must be quoted as JSON strings.

For example:

```javascript
parser.configure({props: [
styleTags({
// Style Number and BigNumber nodes
"Number BigNumber": tags.number,
// Style Escape nodes whose parent is String
"String/Escape": tags.escape,
// Style anything inside Attributes nodes
"Attributes!": tags.meta,
// Add a style to all content inside Italic nodes
"Italic/...": tags.emphasis,
// Style InvalidString nodes as both `string` and `invalid`
"InvalidString": [tags.string, tags.invalid],
// Style the node named "/" as punctuation
'"/"': tags.punctuation
})
]})
```
*/
function styleTags(spec) {
	let byName = Object.create(null);
	for (let prop in spec) {
		let tags = spec[prop];
		if (!Array.isArray(tags)) tags = [tags];
		for (let part of prop.split(" ")) if (part) {
			let pieces = [], mode = 2, rest = part;
			for (let pos = 0;;) {
				if (rest == "..." && pos > 0 && pos + 3 == part.length) {
					mode = 1;
					break;
				}
				let m = /^"(?:[^"\\]|\\.)*?"|[^\/!]+/.exec(rest);
				if (!m) throw new RangeError("Invalid path: " + part);
				pieces.push(m[0] == "*" ? "" : m[0][0] == "\"" ? JSON.parse(m[0]) : m[0]);
				pos += m[0].length;
				if (pos == part.length) break;
				let next = part[pos++];
				if (pos == part.length && next == "!") {
					mode = 0;
					break;
				}
				if (next != "/") throw new RangeError("Invalid path: " + part);
				rest = part.slice(pos);
			}
			let last = pieces.length - 1, inner = pieces[last];
			if (!inner) throw new RangeError("Invalid path: " + part);
			byName[inner] = new Rule(tags, mode, last > 0 ? pieces.slice(0, last) : null).sort(byName[inner]);
		}
	}
	return ruleNodeProp.add(byName);
}
/**
Define a [highlighter](#highlight.Highlighter) from an array of
tag/class pairs. Classes associated with more specific tags will
take precedence.
*/
function tagHighlighter(tags, options) {
	let map = Object.create(null);
	for (let style of tags) if (!Array.isArray(style.tag)) map[style.tag.id] = style.class;
	else for (let tag of style.tag) map[tag.id] = style.class;
	let { scope, all = null } = options || {};
	return {
		style: (tags) => {
			let cls = all;
			for (let tag of tags) for (let sub of tag.set) {
				let tagClass = map[sub.id];
				if (tagClass) {
					cls = cls ? cls + " " + tagClass : tagClass;
					break;
				}
			}
			return cls;
		},
		scope
	};
}
function highlightTags(highlighters, tags) {
	let result = null;
	for (let highlighter of highlighters) {
		let value = highlighter.style(tags);
		if (value) result = result ? result + " " + value : value;
	}
	return result;
}
/**
Highlight the given [tree](#common.Tree) with the given
[highlighter](#highlight.Highlighter). Often, the higher-level
[`highlightCode`](#highlight.highlightCode) function is easier to
use.
*/
function highlightTree(tree, highlighter, putStyle, from = 0, to = tree.length) {
	let builder = new HighlightBuilder(from, Array.isArray(highlighter) ? highlighter : [highlighter], putStyle);
	builder.highlightRange(tree.cursor(), from, to, "", builder.highlighters);
	builder.flush(to);
}
/**
Match a syntax node's [highlight rules](#highlight.styleTags). If
there's a match, return its set of tags, and whether it is
opaque (uses a `!`) or applies to all child nodes (`/...`).
*/
function getStyleTags(node) {
	let rule = node.type.prop(ruleNodeProp);
	while (rule && rule.context && !node.matchContext(rule.context)) rule = rule.next;
	return rule || null;
}
var nextTagID, Tag$1, nextModifierID, Modifier, ruleNodeProp, Rule, HighlightBuilder, t, comment, name, typeName, propertyName, literal, string, number, content, heading, keyword, operator, punctuation, bracket, meta, tags$1, classHighlighter;
var init_dist$6 = __esmMin((() => {
	init_dist$8();
	nextTagID = 0;
	Tag$1 = class Tag$1 {
		/**
		@internal
		*/
		constructor(name, set, base, modified) {
			this.name = name;
			this.set = set;
			this.base = base;
			this.modified = modified;
			/**
			@internal
			*/
			this.id = nextTagID++;
		}
		toString() {
			let { name } = this;
			for (let mod of this.modified) if (mod.name) name = `${mod.name}(${name})`;
			return name;
		}
		static define(nameOrParent, parent) {
			let name = typeof nameOrParent == "string" ? nameOrParent : "?";
			if (nameOrParent instanceof Tag$1) parent = nameOrParent;
			if (parent === null || parent === void 0 ? void 0 : parent.base) throw new Error("Can not derive from a modified tag");
			let tag = new Tag$1(name, [], null, []);
			tag.set.push(tag);
			if (parent) for (let t of parent.set) tag.set.push(t);
			return tag;
		}
		/**
		Define a tag _modifier_, which is a function that, given a tag,
		will return a tag that is a subtag of the original. Applying the
		same modifier to a twice tag will return the same value (`m1(t1)
		== m1(t1)`) and applying multiple modifiers will, regardless or
		order, produce the same tag (`m1(m2(t1)) == m2(m1(t1))`).
		
		When multiple modifiers are applied to a given base tag, each
		smaller set of modifiers is registered as a parent, so that for
		example `m1(m2(m3(t1)))` is a subtype of `m1(m2(t1))`,
		`m1(m3(t1)`, and so on.
		*/
		static defineModifier(name) {
			let mod = new Modifier(name);
			return (tag) => {
				if (tag.modified.indexOf(mod) > -1) return tag;
				return Modifier.get(tag.base || tag, tag.modified.concat(mod).sort((a, b) => a.id - b.id));
			};
		}
	};
	nextModifierID = 0;
	Modifier = class Modifier {
		constructor(name) {
			this.name = name;
			this.instances = [];
			this.id = nextModifierID++;
		}
		static get(base, mods) {
			if (!mods.length) return base;
			let exists = mods[0].instances.find((t) => t.base == base && sameArray(mods, t.modified));
			if (exists) return exists;
			let set = [], tag = new Tag$1(base.name, set, base, mods);
			for (let m of mods) m.instances.push(tag);
			let configs = powerSet(mods);
			for (let parent of base.set) if (!parent.modified.length) for (let config of configs) set.push(Modifier.get(parent, config));
			return tag;
		}
	};
	ruleNodeProp = new NodeProp({ combine(a, b) {
		let cur, root, take;
		while (a || b) {
			if (!a || b && a.depth <= b.depth) {
				take = b;
				b = b.next;
			} else {
				take = a;
				a = a.next;
			}
			if (cur && cur.mode == take.mode && !take.context && !cur.context) continue;
			let copy = new Rule(take.tags, take.mode, take.context);
			if (cur) cur.next = copy;
			else root = copy;
			cur = copy;
		}
		return root;
	} });
	Rule = class {
		constructor(tags, mode, context, next) {
			this.tags = tags;
			this.mode = mode;
			this.context = context;
			this.next = next;
		}
		get opaque() {
			return this.mode == 0;
		}
		get inherit() {
			return this.mode == 1;
		}
		sort(other) {
			if (!other || other.depth < this.depth) {
				this.next = other;
				return this;
			}
			other.next = this.sort(other.next);
			return other;
		}
		get depth() {
			return this.context ? this.context.length : 0;
		}
	};
	Rule.empty = new Rule([], 2, null);
	HighlightBuilder = class {
		constructor(at, highlighters, span) {
			this.at = at;
			this.highlighters = highlighters;
			this.span = span;
			this.class = "";
		}
		startSpan(at, cls) {
			if (cls != this.class) {
				this.flush(at);
				if (at > this.at) this.at = at;
				this.class = cls;
			}
		}
		flush(to) {
			if (to > this.at && this.class) this.span(this.at, to, this.class);
		}
		highlightRange(cursor, from, to, inheritedClass, highlighters) {
			let { type, from: start, to: end } = cursor;
			if (start >= to || end <= from) return;
			if (type.isTop) highlighters = this.highlighters.filter((h) => !h.scope || h.scope(type));
			let cls = inheritedClass;
			let rule = getStyleTags(cursor) || Rule.empty;
			let tagCls = highlightTags(highlighters, rule.tags);
			if (tagCls) {
				if (cls) cls += " ";
				cls += tagCls;
				if (rule.mode == 1) inheritedClass += (inheritedClass ? " " : "") + tagCls;
			}
			this.startSpan(Math.max(from, start), cls);
			if (rule.opaque) return;
			let mounted = cursor.tree && cursor.tree.prop(NodeProp.mounted);
			if (mounted && mounted.overlay) {
				let inner = cursor.node.enter(mounted.overlay[0].from + start, 1);
				let innerHighlighters = this.highlighters.filter((h) => !h.scope || h.scope(mounted.tree.type));
				let hasChild = cursor.firstChild();
				for (let i = 0, pos = start;; i++) {
					let next = i < mounted.overlay.length ? mounted.overlay[i] : null;
					let nextPos = next ? next.from + start : end;
					let rangeFrom = Math.max(from, pos), rangeTo = Math.min(to, nextPos);
					if (rangeFrom < rangeTo && hasChild) while (cursor.from < rangeTo) {
						this.highlightRange(cursor, rangeFrom, rangeTo, inheritedClass, highlighters);
						this.startSpan(Math.min(rangeTo, cursor.to), cls);
						if (cursor.to >= nextPos || !cursor.nextSibling()) break;
					}
					if (!next || nextPos > to) break;
					pos = next.to + start;
					if (pos > from) {
						this.highlightRange(inner.cursor(), Math.max(from, next.from + start), Math.min(to, pos), "", innerHighlighters);
						this.startSpan(Math.min(to, pos), cls);
					}
				}
				if (hasChild) cursor.parent();
			} else if (cursor.firstChild()) {
				if (mounted) inheritedClass = "";
				do {
					if (cursor.to <= from) continue;
					if (cursor.from >= to) break;
					this.highlightRange(cursor, from, to, inheritedClass, highlighters);
					this.startSpan(Math.min(to, cursor.to), cls);
				} while (cursor.nextSibling());
				cursor.parent();
			}
		}
	};
	t = Tag$1.define;
	comment = t();
	name = t();
	typeName = t(name);
	propertyName = t(name);
	literal = t();
	string = t(literal);
	number = t(literal);
	content = t();
	heading = t(content);
	keyword = t();
	operator = t();
	punctuation = t();
	bracket = t(punctuation);
	meta = t();
	tags$1 = {
		/**
		A comment.
		*/
		comment,
		/**
		A line [comment](#highlight.tags.comment).
		*/
		lineComment: t(comment),
		/**
		A block [comment](#highlight.tags.comment).
		*/
		blockComment: t(comment),
		/**
		A documentation [comment](#highlight.tags.comment).
		*/
		docComment: t(comment),
		/**
		Any kind of identifier.
		*/
		name,
		/**
		The [name](#highlight.tags.name) of a variable.
		*/
		variableName: t(name),
		/**
		A type [name](#highlight.tags.name).
		*/
		typeName,
		/**
		A tag name (subtag of [`typeName`](#highlight.tags.typeName)).
		*/
		tagName: t(typeName),
		/**
		A property or field [name](#highlight.tags.name).
		*/
		propertyName,
		/**
		An attribute name (subtag of [`propertyName`](#highlight.tags.propertyName)).
		*/
		attributeName: t(propertyName),
		/**
		The [name](#highlight.tags.name) of a class.
		*/
		className: t(name),
		/**
		A label [name](#highlight.tags.name).
		*/
		labelName: t(name),
		/**
		A namespace [name](#highlight.tags.name).
		*/
		namespace: t(name),
		/**
		The [name](#highlight.tags.name) of a macro.
		*/
		macroName: t(name),
		/**
		A literal value.
		*/
		literal,
		/**
		A string [literal](#highlight.tags.literal).
		*/
		string,
		/**
		A documentation [string](#highlight.tags.string).
		*/
		docString: t(string),
		/**
		A character literal (subtag of [string](#highlight.tags.string)).
		*/
		character: t(string),
		/**
		An attribute value (subtag of [string](#highlight.tags.string)).
		*/
		attributeValue: t(string),
		/**
		A number [literal](#highlight.tags.literal).
		*/
		number,
		/**
		An integer [number](#highlight.tags.number) literal.
		*/
		integer: t(number),
		/**
		A floating-point [number](#highlight.tags.number) literal.
		*/
		float: t(number),
		/**
		A boolean [literal](#highlight.tags.literal).
		*/
		bool: t(literal),
		/**
		Regular expression [literal](#highlight.tags.literal).
		*/
		regexp: t(literal),
		/**
		An escape [literal](#highlight.tags.literal), for example a
		backslash escape in a string.
		*/
		escape: t(literal),
		/**
		A color [literal](#highlight.tags.literal).
		*/
		color: t(literal),
		/**
		A URL [literal](#highlight.tags.literal).
		*/
		url: t(literal),
		/**
		A language keyword.
		*/
		keyword,
		/**
		The [keyword](#highlight.tags.keyword) for the self or this
		object.
		*/
		self: t(keyword),
		/**
		The [keyword](#highlight.tags.keyword) for null.
		*/
		null: t(keyword),
		/**
		A [keyword](#highlight.tags.keyword) denoting some atomic value.
		*/
		atom: t(keyword),
		/**
		A [keyword](#highlight.tags.keyword) that represents a unit.
		*/
		unit: t(keyword),
		/**
		A modifier [keyword](#highlight.tags.keyword).
		*/
		modifier: t(keyword),
		/**
		A [keyword](#highlight.tags.keyword) that acts as an operator.
		*/
		operatorKeyword: t(keyword),
		/**
		A control-flow related [keyword](#highlight.tags.keyword).
		*/
		controlKeyword: t(keyword),
		/**
		A [keyword](#highlight.tags.keyword) that defines something.
		*/
		definitionKeyword: t(keyword),
		/**
		A [keyword](#highlight.tags.keyword) related to defining or
		interfacing with modules.
		*/
		moduleKeyword: t(keyword),
		/**
		An operator.
		*/
		operator,
		/**
		An [operator](#highlight.tags.operator) that dereferences something.
		*/
		derefOperator: t(operator),
		/**
		Arithmetic-related [operator](#highlight.tags.operator).
		*/
		arithmeticOperator: t(operator),
		/**
		Logical [operator](#highlight.tags.operator).
		*/
		logicOperator: t(operator),
		/**
		Bit [operator](#highlight.tags.operator).
		*/
		bitwiseOperator: t(operator),
		/**
		Comparison [operator](#highlight.tags.operator).
		*/
		compareOperator: t(operator),
		/**
		[Operator](#highlight.tags.operator) that updates its operand.
		*/
		updateOperator: t(operator),
		/**
		[Operator](#highlight.tags.operator) that defines something.
		*/
		definitionOperator: t(operator),
		/**
		Type-related [operator](#highlight.tags.operator).
		*/
		typeOperator: t(operator),
		/**
		Control-flow [operator](#highlight.tags.operator).
		*/
		controlOperator: t(operator),
		/**
		Program or markup punctuation.
		*/
		punctuation,
		/**
		[Punctuation](#highlight.tags.punctuation) that separates
		things.
		*/
		separator: t(punctuation),
		/**
		Bracket-style [punctuation](#highlight.tags.punctuation).
		*/
		bracket,
		/**
		Angle [brackets](#highlight.tags.bracket) (usually `<` and `>`
		tokens).
		*/
		angleBracket: t(bracket),
		/**
		Square [brackets](#highlight.tags.bracket) (usually `[` and `]`
		tokens).
		*/
		squareBracket: t(bracket),
		/**
		Parentheses (usually `(` and `)` tokens). Subtag of
		[bracket](#highlight.tags.bracket).
		*/
		paren: t(bracket),
		/**
		Braces (usually `{` and `}` tokens). Subtag of
		[bracket](#highlight.tags.bracket).
		*/
		brace: t(bracket),
		/**
		Content, for example plain text in XML or markup documents.
		*/
		content,
		/**
		[Content](#highlight.tags.content) that represents a heading.
		*/
		heading,
		/**
		A level 1 [heading](#highlight.tags.heading).
		*/
		heading1: t(heading),
		/**
		A level 2 [heading](#highlight.tags.heading).
		*/
		heading2: t(heading),
		/**
		A level 3 [heading](#highlight.tags.heading).
		*/
		heading3: t(heading),
		/**
		A level 4 [heading](#highlight.tags.heading).
		*/
		heading4: t(heading),
		/**
		A level 5 [heading](#highlight.tags.heading).
		*/
		heading5: t(heading),
		/**
		A level 6 [heading](#highlight.tags.heading).
		*/
		heading6: t(heading),
		/**
		A prose [content](#highlight.tags.content) separator (such as a horizontal rule).
		*/
		contentSeparator: t(content),
		/**
		[Content](#highlight.tags.content) that represents a list.
		*/
		list: t(content),
		/**
		[Content](#highlight.tags.content) that represents a quote.
		*/
		quote: t(content),
		/**
		[Content](#highlight.tags.content) that is emphasized.
		*/
		emphasis: t(content),
		/**
		[Content](#highlight.tags.content) that is styled strong.
		*/
		strong: t(content),
		/**
		[Content](#highlight.tags.content) that is part of a link.
		*/
		link: t(content),
		/**
		[Content](#highlight.tags.content) that is styled as code or
		monospace.
		*/
		monospace: t(content),
		/**
		[Content](#highlight.tags.content) that has a strike-through
		style.
		*/
		strikethrough: t(content),
		/**
		Inserted text in a change-tracking format.
		*/
		inserted: t(),
		/**
		Deleted text.
		*/
		deleted: t(),
		/**
		Changed text.
		*/
		changed: t(),
		/**
		An invalid or unsyntactic element.
		*/
		invalid: t(),
		/**
		Metadata or meta-instruction.
		*/
		meta,
		/**
		[Metadata](#highlight.tags.meta) that applies to the entire
		document.
		*/
		documentMeta: t(meta),
		/**
		[Metadata](#highlight.tags.meta) that annotates or adds
		attributes to a given syntactic element.
		*/
		annotation: t(meta),
		/**
		Processing instruction or preprocessor directive. Subtag of
		[meta](#highlight.tags.meta).
		*/
		processingInstruction: t(meta),
		/**
		[Modifier](#highlight.Tag^defineModifier) that indicates that a
		given element is being defined. Expected to be used with the
		various [name](#highlight.tags.name) tags.
		*/
		definition: Tag$1.defineModifier("definition"),
		/**
		[Modifier](#highlight.Tag^defineModifier) that indicates that
		something is constant. Mostly expected to be used with
		[variable names](#highlight.tags.variableName).
		*/
		constant: Tag$1.defineModifier("constant"),
		/**
		[Modifier](#highlight.Tag^defineModifier) used to indicate that
		a [variable](#highlight.tags.variableName) or [property
		name](#highlight.tags.propertyName) is being called or defined
		as a function.
		*/
		function: Tag$1.defineModifier("function"),
		/**
		[Modifier](#highlight.Tag^defineModifier) that can be applied to
		[names](#highlight.tags.name) to indicate that they belong to
		the language's standard environment.
		*/
		standard: Tag$1.defineModifier("standard"),
		/**
		[Modifier](#highlight.Tag^defineModifier) that indicates a given
		[names](#highlight.tags.name) is local to some scope.
		*/
		local: Tag$1.defineModifier("local"),
		/**
		A generic variant [modifier](#highlight.Tag^defineModifier) that
		can be used to tag language-specific alternative variants of
		some common tag. It is recommended for themes to define special
		forms of at least the [string](#highlight.tags.string) and
		[variable name](#highlight.tags.variableName) tags, since those
		come up a lot.
		*/
		special: Tag$1.defineModifier("special")
	};
	for (let name in tags$1) {
		let val = tags$1[name];
		if (val instanceof Tag$1) val.name = name;
	}
	classHighlighter = tagHighlighter([
		{
			tag: tags$1.link,
			class: "tok-link"
		},
		{
			tag: tags$1.heading,
			class: "tok-heading"
		},
		{
			tag: tags$1.emphasis,
			class: "tok-emphasis"
		},
		{
			tag: tags$1.strong,
			class: "tok-strong"
		},
		{
			tag: tags$1.keyword,
			class: "tok-keyword"
		},
		{
			tag: tags$1.atom,
			class: "tok-atom"
		},
		{
			tag: tags$1.bool,
			class: "tok-bool"
		},
		{
			tag: tags$1.url,
			class: "tok-url"
		},
		{
			tag: tags$1.labelName,
			class: "tok-labelName"
		},
		{
			tag: tags$1.inserted,
			class: "tok-inserted"
		},
		{
			tag: tags$1.deleted,
			class: "tok-deleted"
		},
		{
			tag: tags$1.literal,
			class: "tok-literal"
		},
		{
			tag: tags$1.string,
			class: "tok-string"
		},
		{
			tag: tags$1.number,
			class: "tok-number"
		},
		{
			tag: [
				tags$1.regexp,
				tags$1.escape,
				tags$1.special(tags$1.string)
			],
			class: "tok-string2"
		},
		{
			tag: tags$1.variableName,
			class: "tok-variableName"
		},
		{
			tag: tags$1.local(tags$1.variableName),
			class: "tok-variableName tok-local"
		},
		{
			tag: tags$1.definition(tags$1.variableName),
			class: "tok-variableName tok-definition"
		},
		{
			tag: tags$1.special(tags$1.variableName),
			class: "tok-variableName2"
		},
		{
			tag: tags$1.definition(tags$1.propertyName),
			class: "tok-propertyName tok-definition"
		},
		{
			tag: tags$1.typeName,
			class: "tok-typeName"
		},
		{
			tag: tags$1.namespace,
			class: "tok-namespace"
		},
		{
			tag: tags$1.className,
			class: "tok-className"
		},
		{
			tag: tags$1.macroName,
			class: "tok-macroName"
		},
		{
			tag: tags$1.propertyName,
			class: "tok-propertyName"
		},
		{
			tag: tags$1.operator,
			class: "tok-operator"
		},
		{
			tag: tags$1.comment,
			class: "tok-comment"
		},
		{
			tag: tags$1.meta,
			class: "tok-meta"
		},
		{
			tag: tags$1.invalid,
			class: "tok-invalid"
		},
		{
			tag: tags$1.punctuation,
			class: "tok-punctuation"
		}
	]);
}));

// ../../../../../../..node_modules/@codemirror/streamparser/dist/index.js
function countCol(string, end, tabSize, startIndex = 0, startValue = 0) {
	if (end == null) {
		end = string.search(/[^\s\u00a0]/);
		if (end == -1) end = string.length;
	}
	let n = startValue;
	for (let i = startIndex; i < end; i++) if (string.charCodeAt(i) == 9) n += tabSize - n % tabSize;
	else n++;
	return n;
}
var StringStream;
var init_dist$5 = __esmMin((() => {
	StringStream = class {
		/**
		Create a stream.
		*/
		constructor(string, tabSize, indentUnit, overrideIndent) {
			this.string = string;
			this.tabSize = tabSize;
			this.indentUnit = indentUnit;
			this.overrideIndent = overrideIndent;
			/**
			The current position on the line.
			*/
			this.pos = 0;
			/**
			The start position of the current token.
			*/
			this.start = 0;
			this.lastColumnPos = 0;
			this.lastColumnValue = 0;
		}
		/**
		True if we are at the end of the line.
		*/
		eol() {
			return this.pos >= this.string.length;
		}
		/**
		True if we are at the start of the line.
		*/
		sol() {
			return this.pos == 0;
		}
		/**
		Get the next code unit after the current position, or undefined
		if we're at the end of the line.
		*/
		peek() {
			return this.string.charAt(this.pos) || void 0;
		}
		/**
		Read the next code unit and advance `this.pos`.
		*/
		next() {
			if (this.pos < this.string.length) return this.string.charAt(this.pos++);
		}
		/**
		Match the next character against the given string, regular
		expression, or predicate. Consume and return it if it matches.
		*/
		eat(match) {
			let ch = this.string.charAt(this.pos);
			let ok;
			if (typeof match == "string") ok = ch == match;
			else ok = ch && (match instanceof RegExp ? match.test(ch) : match(ch));
			if (ok) {
				++this.pos;
				return ch;
			}
		}
		/**
		Continue matching characters that match the given string,
		regular expression, or predicate function. Return true if any
		characters were consumed.
		*/
		eatWhile(match) {
			let start = this.pos;
			while (this.eat(match));
			return this.pos > start;
		}
		/**
		Consume whitespace ahead of `this.pos`. Return true if any was
		found.
		*/
		eatSpace() {
			let start = this.pos;
			while (/[\s\u00a0]/.test(this.string.charAt(this.pos))) ++this.pos;
			return this.pos > start;
		}
		/**
		Move to the end of the line.
		*/
		skipToEnd() {
			this.pos = this.string.length;
		}
		/**
		Move to directly before the given character, if found on the
		current line.
		*/
		skipTo(ch) {
			let found = this.string.indexOf(ch, this.pos);
			if (found > -1) {
				this.pos = found;
				return true;
			}
		}
		/**
		Move back `n` characters.
		*/
		backUp(n) {
			this.pos -= n;
		}
		/**
		Get the column position at `this.pos`.
		*/
		column() {
			if (this.lastColumnPos < this.start) {
				this.lastColumnValue = countCol(this.string, this.start, this.tabSize, this.lastColumnPos, this.lastColumnValue);
				this.lastColumnPos = this.start;
			}
			return this.lastColumnValue;
		}
		/**
		Get the indentation column of the current line.
		*/
		indentation() {
			var _a;
			return (_a = this.overrideIndent) !== null && _a !== void 0 ? _a : countCol(this.string, null, this.tabSize);
		}
		/**
		Match the input against the given string or regular expression
		(which should start with a `^`). Return true or the regexp match
		if it matches.
		
		Unless `consume` is set to `false`, this will move `this.pos`
		past the matched text.
		
		When matching a string `caseInsensitive` can be set to true to
		make the match case-insensitive.
		*/
		match(pattern, consume, caseInsensitive) {
			if (typeof pattern == "string") {
				let cased = (str) => caseInsensitive ? str.toLowerCase() : str;
				if (cased(this.string.substr(this.pos, pattern.length)) == cased(pattern)) {
					if (consume !== false) this.pos += pattern.length;
					return true;
				} else return null;
			} else {
				let match = this.string.slice(this.pos).match(pattern);
				if (match && match.index > 0) return null;
				if (match && consume !== false) this.pos += match[0].length;
				return match;
			}
		}
		/**
		Get the current token.
		*/
		current() {
			return this.string.slice(this.start, this.pos);
		}
	};
}));

// ../../../../../../..node_modules/@codemirror/language/dist/index.js
/**
Helper function to define a facet (to be added to the top syntax
node(s) for a language via
[`languageDataProp`](https://codemirror.net/6/docs/ref/#language.languageDataProp)), that will be
used to associate language data with the language. You
probably only need this when subclassing
[`Language`](https://codemirror.net/6/docs/ref/#language.Language).
*/
function defineLanguageFacet(baseData) {
	return Facet.define({ combine: baseData ? (values) => values.concat(baseData) : void 0 });
}
function topNodeAt(state, pos, side) {
	let topLang = state.facet(language$1), tree = syntaxTree(state).topNode;
	if (!topLang || topLang.allowsNesting) {
		for (let node = tree; node; node = node.enter(pos, side, IterMode.ExcludeBuffers | IterMode.EnterBracketed)) if (node.type.isTop) tree = node;
	}
	return tree;
}
/**
Get the syntax tree for a state, which is the current (possibly
incomplete) parse tree of the active
[language](https://codemirror.net/6/docs/ref/#language.Language), or the empty tree if there is no
language available.
*/
function syntaxTree(state) {
	let field = state.field(Language.state, false);
	return field ? field.tree : Tree.empty;
}
function cutFragments(fragments, from, to) {
	return TreeFragment.applyChanges(fragments, [{
		fromA: from,
		toA: to,
		fromB: from,
		toB: to
	}]);
}
/**
Return the _column width_ of an indent unit in the state.
Determined by the [`indentUnit`](https://codemirror.net/6/docs/ref/#language.indentUnit)
facet, and [`tabSize`](https://codemirror.net/6/docs/ref/#state.EditorState^tabSize) when that
contains tabs.
*/
function getIndentUnit(state) {
	let unit = state.facet(indentUnit$1);
	return unit.charCodeAt(0) == 9 ? state.tabSize * unit.length : unit.length;
}
function bracketedAligned(context) {
	let tree = context.node;
	let openToken = tree.childAfter(tree.from), last = tree.lastChild;
	if (!openToken) return null;
	let sim = context.options.simulateBreak;
	let openLine = context.state.doc.lineAt(openToken.from);
	let lineEnd = sim == null || sim <= openLine.from ? openLine.to : Math.min(openLine.to, sim);
	for (let pos = openToken.to;;) {
		let next = tree.childAfter(pos);
		if (!next || next == last) return null;
		if (!next.type.isSkipped) {
			if (next.from >= lineEnd) return null;
			let space = /^ */.exec(openLine.text.slice(openToken.to - openLine.from))[0].length;
			return {
				from: openToken.from,
				to: openToken.to + space
			};
		}
		pos = next.to;
	}
}
/**
An indentation strategy for delimited (usually bracketed) nodes.
Will, by default, indent one unit more than the parent's base
indent unless the line starts with a closing token. When `align`
is true and there are non-skipped nodes on the node's opening
line, the content of the node will be aligned with the end of the
opening node, like this:

foo(bar,
baz)
*/
function delimitedIndent({ closing, align = true, units = 1 }) {
	return (context) => delimitedStrategy(context, align, units, closing);
}
function delimitedStrategy(context, align, units, closing, closedAt) {
	let after = context.textAfter, space = after.match(/^\s*/)[0].length;
	let closed = closing && after.slice(space, space + closing.length) == closing || closedAt == context.pos + space;
	let aligned = align ? bracketedAligned(context) : null;
	if (aligned) return closed ? context.column(aligned.from) : context.column(aligned.to);
	return context.baseIndent + (closed ? 0 : context.unit * units);
}
/**
[Fold](https://codemirror.net/6/docs/ref/#language.foldNodeProp) function that folds everything but
the first and the last child of a syntax node. Useful for nodes
that start and end with delimiters.
*/
function foldInside(node) {
	let first = node.firstChild, last = node.lastChild;
	return first && first.to < last.from ? {
		from: first.to,
		to: last.type.isError ? node.to : last.from
	} : null;
}
function syntaxFolding(state, start, end) {
	let tree = syntaxTree(state);
	if (tree.length < end) return null;
	let stack = tree.resolveStack(end, 1);
	let found = null;
	for (let iter = stack; iter; iter = iter.next) {
		let cur = iter.node;
		if (cur.to <= end || cur.from > end) continue;
		if (found && cur.from < start) break;
		let prop = cur.type.prop(foldNodeProp);
		if (prop && (cur.to < tree.length - 50 || tree.length == state.doc.length || !isUnfinished(cur))) {
			let value = prop(cur, state);
			if (value && value.from <= end && value.from >= start && value.to > end) found = value;
		}
	}
	return found;
}
function isUnfinished(node) {
	let ch = node.lastChild;
	return ch && ch.to == node.to && ch.type.isError;
}
/**
Check whether the given line is foldable. First asks any fold
services registered through
[`foldService`](https://codemirror.net/6/docs/ref/#language.foldService), and if none of them return
a result, tries to query the [fold node
prop](https://codemirror.net/6/docs/ref/#language.foldNodeProp) of syntax nodes that cover the end
of the line.
*/
function foldable(state, lineStart, lineEnd) {
	for (let service of state.facet(foldService)) {
		let result = service(state, lineStart, lineEnd);
		if (result) return result;
	}
	return syntaxFolding(state, lineStart, lineEnd);
}
function mapRange(range, mapping) {
	let from = mapping.mapPos(range.from, 1), to = mapping.mapPos(range.to, -1);
	return from >= to ? void 0 : {
		from,
		to
	};
}
function clearTouchedFolds(folded, from, to = from) {
	let touched = false;
	folded.between(from, to, (a, b) => {
		if (a < to && b > from) touched = true;
	});
	return !touched ? folded : folded.update({
		filterFrom: from,
		filterTo: to,
		filter: (a, b) => a >= to || b <= from
	});
}
function findFold(state, from, to) {
	var _a;
	let found = null;
	(_a = state.field(foldState, false)) === null || _a === void 0 || _a.between(from, to, (from, to) => {
		if (!found || found.from > from) found = {
			from,
			to
		};
	});
	return found;
}
function foldExists(folded, from, to) {
	let found = false;
	folded.between(from, from, (a, b) => {
		if (a == from && b == to) found = true;
	});
	return found;
}
/**
Create an extension that configures code folding.
*/
function codeFolding(config) {
	let result = [foldState, baseTheme$1];
	if (config) result.push(foldConfig.of(config));
	return result;
}
function widgetToDOM(view, prepared) {
	let { state } = view, conf = state.facet(foldConfig);
	let onclick = (event) => {
		let line = view.lineBlockAt(view.posAtDOM(event.target));
		let folded = findFold(view.state, line.from, line.to);
		if (folded) view.dispatch({ effects: unfoldEffect.of(folded) });
		event.preventDefault();
	};
	if (conf.placeholderDOM) return conf.placeholderDOM(view, onclick, prepared);
	let element = document.createElement("span");
	element.textContent = conf.placeholderText;
	element.setAttribute("aria-label", state.phrase("folded code"));
	element.title = state.phrase("unfold");
	element.className = "cm-foldPlaceholder";
	element.onclick = onclick;
	return element;
}
/**
Create an extension that registers a fold gutter, which shows a
fold status indicator before foldable lines (which can be clicked
to fold or unfold the line).
*/
function foldGutter(config = {}) {
	let fullConfig = {
		...foldGutterDefaults,
		...config
	};
	let canFold = new FoldMarker(fullConfig, true), canUnfold = new FoldMarker(fullConfig, false);
	let markers = ViewPlugin.fromClass(class {
		constructor(view) {
			this.from = view.viewport.from;
			this.markers = this.buildMarkers(view);
		}
		update(update) {
			if (update.docChanged || update.viewportChanged || update.startState.facet(language$1) != update.state.facet(language$1) || update.startState.field(foldState, false) != update.state.field(foldState, false) || syntaxTree(update.startState) != syntaxTree(update.state) || fullConfig.foldingChanged(update)) this.markers = this.buildMarkers(update.view);
		}
		buildMarkers(view) {
			let builder = new RangeSetBuilder();
			for (let line of view.viewportLineBlocks) {
				let mark = findFold(view.state, line.from, line.to) ? canUnfold : foldable(view.state, line.from, line.to) ? canFold : null;
				if (mark) builder.add(line.from, line.from, mark);
			}
			return builder.finish();
		}
	});
	let { domEventHandlers } = fullConfig;
	return [
		markers,
		gutter({
			class: "cm-foldGutter",
			markers(view) {
				var _a;
				return ((_a = view.plugin(markers)) === null || _a === void 0 ? void 0 : _a.markers) || RangeSet.empty;
			},
			initialSpacer() {
				return new FoldMarker(fullConfig, false);
			},
			domEventHandlers: {
				...domEventHandlers,
				click: (view, line, event) => {
					if (domEventHandlers.click && domEventHandlers.click(view, line, event)) return true;
					let folded = findFold(view.state, line.from, line.to);
					if (folded) {
						view.dispatch({ effects: unfoldEffect.of(folded) });
						return true;
					}
					let range = foldable(view.state, line.from, line.to);
					if (range) {
						view.dispatch({ effects: foldEffect.of(range) });
						return true;
					}
					return false;
				}
			}
		}),
		codeFolding()
	];
}
function getHighlighters(state) {
	let main = state.facet(highlighterFacet);
	return main.length ? main : state.facet(fallbackHighlighter);
}
/**
Wrap a highlighter in an editor extension that uses it to apply
syntax highlighting to the editor content.

When multiple (non-fallback) styles are provided, the styling
applied is the union of the classes they emit.
*/
function syntaxHighlighting(highlighter, options) {
	let ext = [treeHighlighter], themeType;
	if (highlighter instanceof HighlightStyle) {
		if (highlighter.module) ext.push(EditorView.styleModule.of(highlighter.module));
		themeType = highlighter.themeType;
	}
	if (options === null || options === void 0 ? void 0 : options.fallback) ext.push(fallbackHighlighter.of(highlighter));
	else if (themeType) ext.push(highlighterFacet.computeN([EditorView.darkTheme], (state) => {
		return state.facet(EditorView.darkTheme) == (themeType == "dark") ? [highlighter] : [];
	}));
	else ext.push(highlighterFacet.of(highlighter));
	return ext;
}
function fullParser(spec) {
	return {
		name: spec.name || "",
		token: spec.token,
		blankLine: spec.blankLine || (() => {}),
		startState: spec.startState || (() => true),
		copyState: spec.copyState || defaultCopyState,
		indent: spec.indent || (() => null),
		languageData: spec.languageData || {},
		tokenTable: spec.tokenTable || noTokens,
		mergeTokens: spec.mergeTokens !== false
	};
}
function defaultCopyState(state) {
	if (typeof state != "object") return state;
	let newState = {};
	for (let prop in state) {
		let val = state[prop];
		newState[prop] = val instanceof Array ? val.slice() : val;
	}
	return newState;
}
function findState(lang, tree, off, startPos, before) {
	let state = off >= startPos && off + tree.length <= before && tree.prop(lang.stateAfter);
	if (state) return {
		state: lang.streamParser.copyState(state),
		pos: off + tree.length
	};
	for (let i = tree.children.length - 1; i >= 0; i--) {
		let child = tree.children[i], pos = off + tree.positions[i];
		let found = child instanceof Tree && pos < before && findState(lang, child, pos, startPos, before);
		if (found) return found;
	}
	return null;
}
function cutTree(lang, tree, from, to, inside) {
	if (inside && from <= 0 && to >= tree.length) return tree;
	if (!inside && from == 0 && tree.type == lang.topNode) inside = true;
	for (let i = tree.children.length - 1; i >= 0; i--) {
		let pos = tree.positions[i], child = tree.children[i], inner;
		if (pos < to && child instanceof Tree) {
			if (!(inner = cutTree(lang, child, from - pos, to - pos, inside))) break;
			return !inside ? inner : new Tree(tree.type, tree.children.slice(0, i).concat(inner), tree.positions.slice(0, i + 1), pos + inner.length);
		}
	}
	return null;
}
function findStartInFragments(lang, fragments, startPos, endPos, editorState) {
	for (let f of fragments) {
		let from = f.from + (f.openStart ? 25 : 0), to = f.to - (f.openEnd ? 25 : 0);
		let found = from <= startPos && to > startPos && findState(lang, f.tree, 0 - f.offset, startPos, to), tree;
		if (found && found.pos <= endPos && (tree = cutTree(lang, f.tree, startPos + f.offset, found.pos + f.offset, false))) return {
			state: found.state,
			tree
		};
	}
	return {
		state: lang.streamParser.startState(editorState ? getIndentUnit(editorState) : 4),
		tree: Tree.empty
	};
}
function readToken$1(token, stream, state) {
	stream.start = stream.pos;
	for (let i = 0; i < 10; i++) {
		let result = token(stream, state);
		if (stream.pos > stream.start) return result;
	}
	throw new Error("Stream parser failed to advance stream.");
}
function warnForPart(part, msg) {
	if (warned.indexOf(part) > -1) return;
	warned.push(part);
	console.warn(msg);
}
function createTokenType(extra, tagStr) {
	let tags$1$1 = [];
	for (let name of tagStr.split(" ")) {
		let found = [];
		for (let part of name.split(".")) {
			let value = extra[part] || tags$1[part];
			if (!value) warnForPart(part, `Unknown highlighting tag ${part}`);
			else if (typeof value == "function") {
				if (!found.length) warnForPart(part, `Modifier ${part} used at start of tag`);
				else found = found.map(value);
			} else if (found.length) warnForPart(part, `Tag ${part} used as modifier`);
			else found = Array.isArray(value) ? value : [value];
		}
		for (let tag of found) tags$1$1.push(tag);
	}
	if (!tags$1$1.length) return 0;
	let name = tagStr.replace(/ /g, "_"), key = name + " " + tags$1$1.map((t) => t.id);
	let known = byTag[key];
	if (known) return known.id;
	let type = byTag[key] = NodeType.define({
		id: typeArray.length,
		name,
		props: [styleTags({ [name]: tags$1$1 })]
	});
	typeArray.push(type);
	return type.id;
}
function docID(data, lang) {
	let type = NodeType.define({
		id: typeArray.length,
		name: "Document",
		props: [languageDataProp.add(() => data), indentNodeProp.add(() => (cx) => lang.getIndent(cx))],
		top: true
	});
	typeArray.push(type);
	return type;
}
var _a, languageDataProp, sublanguageProp, Language, LRLanguage, DocInput, currentContext, ParseContext, LanguageState, requestIdle, isInputPending, parseWorker, language$1, LanguageSupport, LanguageDescription, indentUnit$1, indentNodeProp, foldService, foldNodeProp, foldEffect, unfoldEffect, foldState, defaultConfig, foldConfig, foldWidget, PreparedFoldWidget, foldGutterDefaults, FoldMarker, baseTheme$1, HighlightStyle, highlighterFacet, fallbackHighlighter, TreeHighlighter, treeHighlighter, defaultHighlightStyle, bracketMatchingHandle, IndentedFrom, StreamLanguage, Parse$1, noTokens, typeArray, nodeSet, warned, byTag, defaultTable, TokenTable, defaultTokenTable, marks;
var init_dist$4 = __esmMin((() => {
	init_dist$8();
	init_dist$9();
	init_dist$7();
	init_dist$6();
	init_style_mod();
	init_dist$5();
	;
	languageDataProp = /*@__PURE__*/ new NodeProp();
	sublanguageProp = /*@__PURE__*/ new NodeProp();
	Language = class {
		/**
		Construct a language object. If you need to invoke this
		directly, first define a data facet with
		[`defineLanguageFacet`](https://codemirror.net/6/docs/ref/#language.defineLanguageFacet), and then
		configure your parser to [attach](https://codemirror.net/6/docs/ref/#language.languageDataProp) it
		to the language's outer syntax node.
		*/
		constructor(data, parser, extraExtensions = [], name = "") {
			this.data = data;
			this.name = name;
			if (!EditorState.prototype.hasOwnProperty("tree")) Object.defineProperty(EditorState.prototype, "tree", { get() {
				return syntaxTree(this);
			} });
			this.parser = parser;
			this.extension = [language$1.of(this), EditorState.languageData.of((state, pos, side) => {
				let top = topNodeAt(state, pos, side), data = top.type.prop(languageDataProp);
				if (!data) return [];
				let base = state.facet(data), sub = top.type.prop(sublanguageProp);
				if (sub) {
					let innerNode = top.resolve(pos - top.from, side);
					for (let sublang of sub) if (sublang.test(innerNode, state)) {
						let data = state.facet(sublang.facet);
						return sublang.type == "replace" ? data : data.concat(base);
					}
				}
				return base;
			})].concat(extraExtensions);
		}
		/**
		Query whether this language is active at the given position.
		*/
		isActiveAt(state, pos, side = -1) {
			return topNodeAt(state, pos, side).type.prop(languageDataProp) == this.data;
		}
		/**
		Find the document regions that were parsed using this language.
		The returned regions will _include_ any nested languages rooted
		in this language, when those exist.
		*/
		findRegions(state) {
			let lang = state.facet(language$1);
			if ((lang === null || lang === void 0 ? void 0 : lang.data) == this.data) return [{
				from: 0,
				to: state.doc.length
			}];
			if (!lang || !lang.allowsNesting) return [];
			let result = [];
			let explore = (tree, from) => {
				if (tree.prop(languageDataProp) == this.data) {
					result.push({
						from,
						to: from + tree.length
					});
					return;
				}
				let mount = tree.prop(NodeProp.mounted);
				if (mount) {
					if (mount.tree.prop(languageDataProp) == this.data) {
						if (mount.overlay) for (let r of mount.overlay) result.push({
							from: r.from + from,
							to: r.to + from
						});
						else result.push({
							from,
							to: from + tree.length
						});
						return;
					} else if (mount.overlay) {
						let size = result.length;
						explore(mount.tree, mount.overlay[0].from + from);
						if (result.length > size) return;
					}
				}
				for (let i = 0; i < tree.children.length; i++) {
					let ch = tree.children[i];
					if (ch instanceof Tree) explore(ch, tree.positions[i] + from);
				}
			};
			explore(syntaxTree(state), 0);
			return result;
		}
		/**
		Indicates whether this language allows nested languages. The
		default implementation returns true.
		*/
		get allowsNesting() {
			return true;
		}
	};
	/**
	@internal
	*/
	Language.setState = /*@__PURE__*/ StateEffect.define();
	LRLanguage = class LRLanguage extends Language {
		constructor(data, parser, name) {
			super(data, parser, [], name);
			this.parser = parser;
		}
		/**
		Define a language from a parser.
		*/
		static define(spec) {
			let data = defineLanguageFacet(spec.languageData);
			return new LRLanguage(data, spec.parser.configure({ props: [languageDataProp.add((type) => type.isTop ? data : void 0)] }), spec.name);
		}
		/**
		Create a new instance of this language with a reconfigured
		version of its parser and optionally a new name.
		*/
		configure(options, name) {
			return new LRLanguage(this.data, this.parser.configure(options), name || this.name);
		}
		get allowsNesting() {
			return this.parser.hasWrappers();
		}
	};
	DocInput = class {
		/**
		Create an input object for the given document.
		*/
		constructor(doc) {
			this.doc = doc;
			this.cursorPos = 0;
			this.string = "";
			this.cursor = doc.iter();
		}
		get length() {
			return this.doc.length;
		}
		syncTo(pos) {
			this.string = this.cursor.next(pos - this.cursorPos).value;
			this.cursorPos = pos + this.string.length;
			return this.cursorPos - this.string.length;
		}
		chunk(pos) {
			this.syncTo(pos);
			return this.string;
		}
		get lineChunks() {
			return true;
		}
		read(from, to) {
			let stringStart = this.cursorPos - this.string.length;
			if (from < stringStart || to >= this.cursorPos) return this.doc.sliceString(from, to);
			else return this.string.slice(from - stringStart, to - stringStart);
		}
	};
	currentContext = null;
	ParseContext = class ParseContext {
		constructor(parser, state, fragments = [], tree, treeLen, viewport, skipped, scheduleOn) {
			this.parser = parser;
			this.state = state;
			this.fragments = fragments;
			this.tree = tree;
			this.treeLen = treeLen;
			this.viewport = viewport;
			this.skipped = skipped;
			this.scheduleOn = scheduleOn;
			this.parse = null;
			/**
			@internal
			*/
			this.tempSkipped = [];
		}
		/**
		@internal
		*/
		static create(parser, state, viewport) {
			return new ParseContext(parser, state, [], Tree.empty, 0, viewport, [], null);
		}
		startParse() {
			return this.parser.startParse(new DocInput(this.state.doc), this.fragments);
		}
		/**
		@internal
		*/
		work(until, upto) {
			if (upto != null && upto >= this.state.doc.length) upto = void 0;
			if (this.tree != Tree.empty && this.isDone(upto !== null && upto !== void 0 ? upto : this.state.doc.length)) {
				this.takeTree();
				return true;
			}
			return this.withContext(() => {
				var _a;
				if (typeof until == "number") {
					let endTime = Date.now() + until;
					until = () => Date.now() > endTime;
				}
				if (!this.parse) this.parse = this.startParse();
				if (upto != null && (this.parse.stoppedAt == null || this.parse.stoppedAt > upto) && upto < this.state.doc.length) this.parse.stopAt(upto);
				for (;;) {
					let done = this.parse.advance();
					if (done) {
						this.fragments = this.withoutTempSkipped(TreeFragment.addTree(done, this.fragments, this.parse.stoppedAt != null));
						this.treeLen = (_a = this.parse.stoppedAt) !== null && _a !== void 0 ? _a : this.state.doc.length;
						this.tree = done;
						this.parse = null;
						if (this.treeLen < (upto !== null && upto !== void 0 ? upto : this.state.doc.length)) this.parse = this.startParse();
						else return true;
					}
					if (until()) return false;
				}
			});
		}
		/**
		@internal
		*/
		takeTree() {
			let pos, tree;
			if (this.parse && (pos = this.parse.parsedPos) >= this.treeLen) {
				if (this.parse.stoppedAt == null || this.parse.stoppedAt > pos) this.parse.stopAt(pos);
				this.withContext(() => {
					while (!(tree = this.parse.advance()));
				});
				this.treeLen = pos;
				this.tree = tree;
				this.fragments = this.withoutTempSkipped(TreeFragment.addTree(this.tree, this.fragments, true));
				this.parse = null;
			}
		}
		withContext(f) {
			let prev = currentContext;
			currentContext = this;
			try {
				return f();
			} finally {
				currentContext = prev;
			}
		}
		withoutTempSkipped(fragments) {
			for (let r; r = this.tempSkipped.pop();) fragments = cutFragments(fragments, r.from, r.to);
			return fragments;
		}
		/**
		@internal
		*/
		changes(changes, newState) {
			let { fragments, tree, treeLen, viewport, skipped } = this;
			this.takeTree();
			if (!changes.empty) {
				let ranges = [];
				changes.iterChangedRanges((fromA, toA, fromB, toB) => ranges.push({
					fromA,
					toA,
					fromB,
					toB
				}));
				fragments = TreeFragment.applyChanges(fragments, ranges);
				tree = Tree.empty;
				treeLen = 0;
				viewport = {
					from: changes.mapPos(viewport.from, -1),
					to: changes.mapPos(viewport.to, 1)
				};
				if (this.skipped.length) {
					skipped = [];
					for (let r of this.skipped) {
						let from = changes.mapPos(r.from, 1), to = changes.mapPos(r.to, -1);
						if (from < to) skipped.push({
							from,
							to
						});
					}
				}
			}
			return new ParseContext(this.parser, newState, fragments, tree, treeLen, viewport, skipped, this.scheduleOn);
		}
		/**
		@internal
		*/
		updateViewport(viewport) {
			if (this.viewport.from == viewport.from && this.viewport.to == viewport.to) return false;
			this.viewport = viewport;
			let startLen = this.skipped.length;
			for (let i = 0; i < this.skipped.length; i++) {
				let { from, to } = this.skipped[i];
				if (from < viewport.to && to > viewport.from) {
					this.fragments = cutFragments(this.fragments, from, to);
					this.skipped.splice(i--, 1);
				}
			}
			if (this.skipped.length >= startLen) return false;
			this.reset();
			return true;
		}
		/**
		@internal
		*/
		reset() {
			if (this.parse) {
				this.takeTree();
				this.parse = null;
			}
		}
		/**
		Notify the parse scheduler that the given region was skipped
		because it wasn't in view, and the parse should be restarted
		when it comes into view.
		*/
		skipUntilInView(from, to) {
			this.skipped.push({
				from,
				to
			});
		}
		/**
		Returns a parser intended to be used as placeholder when
		asynchronously loading a nested parser. It'll skip its input and
		mark it as not-really-parsed, so that the next update will parse
		it again.
		
		When `until` is given, a reparse will be scheduled when that
		promise resolves.
		*/
		static getSkippingParser(until) {
			return new class extends Parser {
				createParse(input, fragments, ranges) {
					let from = ranges[0].from, to = ranges[ranges.length - 1].to;
					return {
						parsedPos: from,
						advance() {
							let cx = currentContext;
							if (cx) {
								for (let r of ranges) cx.tempSkipped.push(r);
								if (until) cx.scheduleOn = cx.scheduleOn ? Promise.all([cx.scheduleOn, until]) : until;
							}
							this.parsedPos = to;
							return new Tree(NodeType.none, [], [], to - from);
						},
						stoppedAt: null,
						stopAt() {}
					};
				}
			}();
		}
		/**
		@internal
		*/
		isDone(upto) {
			upto = Math.min(upto, this.state.doc.length);
			let frags = this.fragments;
			return this.treeLen >= upto && frags.length && frags[0].from == 0 && frags[0].to >= upto;
		}
		/**
		Get the context for the current parse, or `null` if no editor
		parse is in progress.
		*/
		static get() {
			return currentContext;
		}
	};
	LanguageState = class LanguageState {
		constructor(context) {
			this.context = context;
			this.tree = context.tree;
		}
		apply(tr) {
			if (!tr.docChanged && this.tree == this.context.tree) return this;
			let newCx = this.context.changes(tr.changes, tr.state);
			let upto = this.context.treeLen == tr.startState.doc.length ? void 0 : Math.max(tr.changes.mapPos(this.context.treeLen), newCx.viewport.to);
			if (!newCx.work(20, upto)) newCx.takeTree();
			return new LanguageState(newCx);
		}
		static init(state) {
			let vpTo = Math.min(3e3, state.doc.length);
			let parseState = ParseContext.create(state.facet(language$1).parser, state, {
				from: 0,
				to: vpTo
			});
			if (!parseState.work(20, vpTo)) parseState.takeTree();
			return new LanguageState(parseState);
		}
	};
	Language.state = /*@__PURE__*/ StateField.define({
		create: LanguageState.init,
		update(value, tr) {
			for (let e of tr.effects) if (e.is(Language.setState)) return e.value;
			if (tr.startState.facet(language$1) != tr.state.facet(language$1)) return LanguageState.init(tr.state);
			return value.apply(tr);
		}
	});
	requestIdle = (callback) => {
		let timeout = setTimeout(() => callback(), 500);
		return () => clearTimeout(timeout);
	};
	if (typeof requestIdleCallback != "undefined") requestIdle = (callback) => {
		let idle = -1, timeout = setTimeout(() => {
			idle = requestIdleCallback(callback, { timeout: 400 });
		}, 100);
		return () => idle < 0 ? clearTimeout(timeout) : cancelIdleCallback(idle);
	};
	isInputPending = typeof navigator != "undefined" && ((_a = navigator.scheduling) === null || _a === void 0 ? void 0 : _a.isInputPending) ? () => navigator.scheduling.isInputPending() : null;
	parseWorker = /*@__PURE__*/ ViewPlugin.fromClass(class ParseWorker {
		constructor(view) {
			this.view = view;
			this.working = null;
			this.workScheduled = 0;
			this.chunkEnd = -1;
			this.chunkBudget = -1;
			this.work = this.work.bind(this);
			this.scheduleWork();
		}
		update(update) {
			let cx = this.view.state.field(Language.state).context;
			if (cx.updateViewport(update.view.viewport) || this.view.viewport.to > cx.treeLen) this.scheduleWork();
			if (update.docChanged || update.selectionSet) {
				if (this.view.hasFocus) this.chunkBudget += 50;
				this.scheduleWork();
			}
			this.checkAsyncSchedule(cx);
		}
		scheduleWork() {
			if (this.working) return;
			let { state } = this.view, field = state.field(Language.state);
			if (field.tree != field.context.tree || !field.context.isDone(state.doc.length)) this.working = requestIdle(this.work);
		}
		work(deadline) {
			this.working = null;
			let now = Date.now();
			if (this.chunkEnd < now && (this.chunkEnd < 0 || this.view.hasFocus)) {
				this.chunkEnd = now + 3e4;
				this.chunkBudget = 3e3;
			}
			if (this.chunkBudget <= 0) return;
			let { state, viewport: { to: vpTo } } = this.view, field = state.field(Language.state);
			if (field.tree == field.context.tree && field.context.isDone(vpTo + 1e5)) return;
			let endTime = Date.now() + Math.min(this.chunkBudget, 100, deadline && !isInputPending ? Math.max(25, deadline.timeRemaining() - 5) : 1e9);
			let viewportFirst = field.context.treeLen < vpTo && state.doc.length > vpTo + 1e3;
			let done = field.context.work(() => {
				return isInputPending && isInputPending() || Date.now() > endTime;
			}, vpTo + (viewportFirst ? 0 : 1e5));
			this.chunkBudget -= Date.now() - now;
			if (done || this.chunkBudget <= 0) {
				field.context.takeTree();
				this.view.dispatch({ effects: Language.setState.of(new LanguageState(field.context)) });
			}
			if (this.chunkBudget > 0 && !(done && !viewportFirst)) this.scheduleWork();
			this.checkAsyncSchedule(field.context);
		}
		checkAsyncSchedule(cx) {
			if (cx.scheduleOn) {
				this.workScheduled++;
				cx.scheduleOn.then(() => this.scheduleWork()).catch((err) => logException(this.view.state, err)).then(() => this.workScheduled--);
				cx.scheduleOn = null;
			}
		}
		destroy() {
			if (this.working) this.working();
		}
		isWorking() {
			return !!(this.working || this.workScheduled > 0);
		}
	}, { eventHandlers: { focus() {
		this.scheduleWork();
	} } });
	language$1 = /*@__PURE__*/ Facet.define({
		combine(languages) {
			return languages.length ? languages[0] : null;
		},
		enables: (language) => [
			Language.state,
			parseWorker,
			EditorView.contentAttributes.compute([language], (state) => {
				let lang = state.facet(language);
				return lang && lang.name ? { "data-language": lang.name } : {};
			})
		]
	});
	LanguageSupport = class {
		/**
		Create a language support object.
		*/
		constructor(language, support = []) {
			this.language = language;
			this.support = support;
			this.extension = [language, support];
		}
	};
	LanguageDescription = class LanguageDescription {
		constructor(name, alias, extensions, filename, loadFunc, support = void 0) {
			this.name = name;
			this.alias = alias;
			this.extensions = extensions;
			this.filename = filename;
			this.loadFunc = loadFunc;
			this.support = support;
			this.loading = null;
		}
		/**
		Start loading the the language. Will return a promise that
		resolves to a [`LanguageSupport`](https://codemirror.net/6/docs/ref/#language.LanguageSupport)
		object when the language successfully loads.
		*/
		load() {
			return this.loading || (this.loading = this.loadFunc().then((support) => this.support = support, (err) => {
				this.loading = null;
				throw err;
			}));
		}
		/**
		Create a language description.
		*/
		static of(spec) {
			let { load, support } = spec;
			if (!load) {
				if (!support) throw new RangeError("Must pass either 'load' or 'support' to LanguageDescription.of");
				load = () => Promise.resolve(support);
			}
			return new LanguageDescription(spec.name, (spec.alias || []).concat(spec.name).map((s) => s.toLowerCase()), spec.extensions || [], spec.filename, load, support);
		}
		/**
		Look for a language in the given array of descriptions that
		matches the filename. Will first match
		[`filename`](https://codemirror.net/6/docs/ref/#language.LanguageDescription.filename) patterns,
		and then [extensions](https://codemirror.net/6/docs/ref/#language.LanguageDescription.extensions),
		and return the first language that matches.
		*/
		static matchFilename(descs, filename) {
			for (let d of descs) if (d.filename && d.filename.test(filename)) return d;
			let ext = /\.([^.]+)$/.exec(filename);
			if (ext) {
				for (let d of descs) if (d.extensions.indexOf(ext[1]) > -1) return d;
			}
			return null;
		}
		/**
		Look for a language whose name or alias matches the the given
		name (case-insensitively). If `fuzzy` is true, and no direct
		matchs is found, this'll also search for a language whose name
		or alias occurs in the string (for names shorter than three
		characters, only when surrounded by non-word characters).
		*/
		static matchLanguageName(descs, name, fuzzy = true) {
			name = name.toLowerCase();
			for (let d of descs) if (d.alias.some((a) => a == name)) return d;
			if (fuzzy) for (let d of descs) for (let a of d.alias) {
				let found = name.indexOf(a);
				if (found > -1 && (a.length > 2 || !/\w/.test(name[found - 1]) && !/\w/.test(name[found + a.length]))) return d;
			}
			return null;
		}
	};
	indentUnit$1 = /*@__PURE__*/ Facet.define({ combine: (values) => {
		if (!values.length) return "  ";
		let unit = values[0];
		if (!unit || /\S/.test(unit) || Array.from(unit).some((e) => e != unit[0])) throw new Error("Invalid indent unit: " + JSON.stringify(values[0]));
		return unit;
	} });
	indentNodeProp = /*@__PURE__*/ new NodeProp();
	foldService = /*@__PURE__*/ Facet.define();
	foldNodeProp = /*@__PURE__*/ new NodeProp();
	foldEffect = /*@__PURE__*/ StateEffect.define({ map: mapRange });
	unfoldEffect = /*@__PURE__*/ StateEffect.define({ map: mapRange });
	foldState = /*@__PURE__*/ StateField.define({
		create() {
			return Decoration.none;
		},
		update(folded, tr) {
			if (tr.isUserEvent("delete")) tr.changes.iterChangedRanges((fromA, toA) => folded = clearTouchedFolds(folded, fromA, toA));
			folded = folded.map(tr.changes);
			let rangesToFold = [];
			for (let e of tr.effects) if (e.is(foldEffect) && !foldExists(folded, e.value.from, e.value.to)) rangesToFold.push(e.value);
			else if (e.is(unfoldEffect)) folded = folded.update({
				filter: (from, to) => e.value.from != from || e.value.to != to,
				filterFrom: e.value.from,
				filterTo: e.value.to
			});
			if (rangesToFold.length) {
				let { preparePlaceholder } = tr.state.facet(foldConfig);
				let decorations = rangesToFold.map((value) => {
					return (!preparePlaceholder ? foldWidget : Decoration.replace({ widget: new PreparedFoldWidget(preparePlaceholder(tr.state, value)) })).range(value.from, value.to);
				});
				folded = folded.update({ add: decorations });
			}
			if (tr.selection) folded = clearTouchedFolds(folded, tr.selection.main.head);
			return folded;
		},
		provide: (f) => EditorView.decorations.from(f),
		toJSON(folded, state) {
			let ranges = [];
			folded.between(0, state.doc.length, (from, to) => {
				ranges.push(from, to);
			});
			return ranges;
		},
		fromJSON(value) {
			if (!Array.isArray(value) || value.length % 2) throw new RangeError("Invalid JSON for fold state");
			let ranges = [];
			for (let i = 0; i < value.length;) {
				let from = value[i++], to = value[i++];
				if (typeof from != "number" || typeof to != "number") throw new RangeError("Invalid JSON for fold state");
				ranges.push(foldWidget.range(from, to));
			}
			return Decoration.set(ranges, true);
		}
	});
	defaultConfig = {
		placeholderDOM: null,
		preparePlaceholder: null,
		placeholderText: "…"
	};
	foldConfig = /*@__PURE__*/ Facet.define({ combine(values) {
		return combineConfig(values, defaultConfig);
	} });
	foldWidget = /*@__PURE__*/ Decoration.replace({ widget: /*@__PURE__*/ new class extends WidgetType {
		toDOM(view) {
			return widgetToDOM(view, null);
		}
	}() });
	PreparedFoldWidget = class extends WidgetType {
		constructor(value) {
			super();
			this.value = value;
		}
		eq(other) {
			return this.value == other.value;
		}
		toDOM(view) {
			return widgetToDOM(view, this.value);
		}
	};
	foldGutterDefaults = {
		openText: "⌄",
		closedText: "›",
		markerDOM: null,
		domEventHandlers: {},
		foldingChanged: () => false
	};
	FoldMarker = class extends GutterMarker {
		constructor(config, open) {
			super();
			this.config = config;
			this.open = open;
		}
		eq(other) {
			return this.config == other.config && this.open == other.open;
		}
		toDOM(view) {
			if (this.config.markerDOM) return this.config.markerDOM(this.open);
			let span = document.createElement("span");
			span.textContent = this.open ? this.config.openText : this.config.closedText;
			span.title = view.state.phrase(this.open ? "Fold line" : "Unfold line");
			return span;
		}
	};
	baseTheme$1 = /*@__PURE__*/ EditorView.baseTheme({
		".cm-foldPlaceholder": {
			backgroundColor: "#eee",
			border: "1px solid #ddd",
			color: "#888",
			borderRadius: ".2em",
			margin: "0 1px",
			padding: "0 1px",
			cursor: "pointer"
		},
		".cm-foldGutter span": {
			padding: "0 1px",
			cursor: "pointer"
		}
	});
	HighlightStyle = class HighlightStyle {
		constructor(specs, options) {
			this.specs = specs;
			let modSpec;
			function def(spec) {
				let cls = StyleModule.newName();
				(modSpec || (modSpec = Object.create(null)))["." + cls] = spec;
				return cls;
			}
			const all = typeof options.all == "string" ? options.all : options.all ? def(options.all) : void 0;
			const scopeOpt = options.scope;
			this.scope = scopeOpt instanceof Language ? (type) => type.prop(languageDataProp) == scopeOpt.data : scopeOpt ? (type) => type == scopeOpt : void 0;
			this.style = tagHighlighter(specs.map((style) => ({
				tag: style.tag,
				class: style.class || def(Object.assign({}, style, { tag: null }))
			})), { all }).style;
			this.module = modSpec ? new StyleModule(modSpec) : null;
			this.themeType = options.themeType;
		}
		/**
		Create a highlighter style that associates the given styles to
		the given tags. The specs must be objects that hold a style tag
		or array of tags in their `tag` property, and either a single
		`class` property providing a static CSS class (for highlighter
		that rely on external styling), or a
		[`style-mod`](https://code.haverbeke.berlin/marijn/style-mod#documentation)-style
		set of CSS properties (which define the styling for those tags).
		
		The CSS rules created for a highlighter will be emitted in the
		order of the spec's properties. That means that for elements that
		have multiple tags associated with them, styles defined further
		down in the list will have a higher CSS precedence than styles
		defined earlier.
		*/
		static define(specs, options) {
			return new HighlightStyle(specs, options || {});
		}
	};
	highlighterFacet = /*@__PURE__*/ Facet.define();
	fallbackHighlighter = /*@__PURE__*/ Facet.define({ combine(values) {
		return values.length ? [values[0]] : null;
	} });
	TreeHighlighter = class {
		constructor(view) {
			this.markCache = Object.create(null);
			this.tree = syntaxTree(view.state);
			this.decorations = this.buildDeco(view, getHighlighters(view.state));
			this.decoratedTo = view.viewport.to;
		}
		update(update) {
			let tree = syntaxTree(update.state), highlighters = getHighlighters(update.state);
			let styleChange = highlighters != getHighlighters(update.startState);
			let { viewport } = update.view, decoratedToMapped = update.changes.mapPos(this.decoratedTo, 1);
			if (tree.length < viewport.to && !styleChange && tree.type == this.tree.type && decoratedToMapped >= viewport.to) {
				this.decorations = this.decorations.map(update.changes);
				this.decoratedTo = decoratedToMapped;
			} else if (tree != this.tree || update.viewportChanged || styleChange) {
				this.tree = tree;
				this.decorations = this.buildDeco(update.view, highlighters);
				this.decoratedTo = viewport.to;
			}
		}
		buildDeco(view, highlighters) {
			if (!highlighters || !this.tree.length) return Decoration.none;
			let builder = new RangeSetBuilder();
			for (let { from, to } of view.visibleRanges) highlightTree(this.tree, highlighters, (from, to, style) => {
				builder.add(from, to, this.markCache[style] || (this.markCache[style] = Decoration.mark({ class: style })));
			}, from, to);
			return builder.finish();
		}
	};
	treeHighlighter = /*@__PURE__*/ Prec.high(/*@__PURE__*/ ViewPlugin.fromClass(TreeHighlighter, { decorations: (v) => v.decorations }));
	defaultHighlightStyle = /*@__PURE__*/ HighlightStyle.define([
		{
			tag: tags$1.meta,
			color: "#404740"
		},
		{
			tag: tags$1.link,
			textDecoration: "underline"
		},
		{
			tag: tags$1.heading,
			textDecoration: "underline",
			fontWeight: "bold"
		},
		{
			tag: tags$1.emphasis,
			fontStyle: "italic"
		},
		{
			tag: tags$1.strong,
			fontWeight: "bold"
		},
		{
			tag: tags$1.strikethrough,
			textDecoration: "line-through"
		},
		{
			tag: tags$1.keyword,
			color: "#708"
		},
		{
			tag: [
				tags$1.atom,
				tags$1.bool,
				tags$1.url,
				tags$1.contentSeparator,
				tags$1.labelName
			],
			color: "#219"
		},
		{
			tag: [tags$1.literal, tags$1.inserted],
			color: "#164"
		},
		{
			tag: [tags$1.string, tags$1.deleted],
			color: "#a11"
		},
		{
			tag: [
				tags$1.regexp,
				tags$1.escape,
				/*@__PURE__*/ tags$1.special(tags$1.string)
			],
			color: "#e40"
		},
		{
			tag: /*@__PURE__*/ tags$1.definition(tags$1.variableName),
			color: "#00f"
		},
		{
			tag: /*@__PURE__*/ tags$1.local(tags$1.variableName),
			color: "#30a"
		},
		{
			tag: [tags$1.typeName, tags$1.namespace],
			color: "#085"
		},
		{
			tag: tags$1.className,
			color: "#167"
		},
		{
			tag: [/*@__PURE__*/ tags$1.special(tags$1.variableName), tags$1.macroName],
			color: "#256"
		},
		{
			tag: /*@__PURE__*/ tags$1.definition(tags$1.propertyName),
			color: "#00c"
		},
		{
			tag: tags$1.comment,
			color: "#940"
		},
		{
			tag: tags$1.invalid,
			color: "#f00"
		}
	]);
	bracketMatchingHandle = /*@__PURE__*/ new NodeProp();
	IndentedFrom = /*@__PURE__*/ new WeakMap();
	StreamLanguage = class StreamLanguage extends Language {
		constructor(parser) {
			let data = defineLanguageFacet(parser.languageData);
			let p = fullParser(parser), self;
			let impl = new class extends Parser {
				createParse(input, fragments, ranges) {
					return new Parse$1(self, input, fragments, ranges);
				}
			}();
			super(data, impl, [], parser.name);
			this.topNode = docID(data, this);
			self = this;
			this.streamParser = p;
			this.stateAfter = new NodeProp({ perNode: true });
			this.tokenTable = parser.tokenTable ? new TokenTable(p.tokenTable) : defaultTokenTable;
		}
		/**
		Define a stream language.
		*/
		static define(spec) {
			return new StreamLanguage(spec);
		}
		/**
		@internal
		*/
		getIndent(cx) {
			let from = void 0;
			let { overrideIndentation } = cx.options;
			if (overrideIndentation) {
				from = IndentedFrom.get(cx.state);
				if (from != null && from < cx.pos - 1e4) from = void 0;
			}
			let start = findState(this, cx.node.tree, cx.node.from, cx.node.from, from !== null && from !== void 0 ? from : cx.pos), statePos, state;
			if (start) {
				state = start.state;
				statePos = start.pos + 1;
			} else {
				state = this.streamParser.startState(cx.unit);
				statePos = cx.node.from;
			}
			if (cx.pos - statePos > 1e4) return null;
			while (statePos < cx.pos) {
				let line = cx.state.doc.lineAt(statePos), end = Math.min(cx.pos, line.to);
				if (line.length) {
					let indentation = overrideIndentation ? overrideIndentation(line.from) : -1;
					let stream = new StringStream(line.text, cx.state.tabSize, cx.unit, indentation < 0 ? void 0 : indentation);
					while (stream.pos < end - line.from) readToken$1(this.streamParser.token, stream, state);
				} else this.streamParser.blankLine(state, cx.unit);
				if (end == cx.pos) break;
				statePos = line.to + 1;
			}
			let line = cx.lineAt(cx.pos);
			if (overrideIndentation && from == null) IndentedFrom.set(cx.state, line.from);
			return this.streamParser.indent(state, /^\s*(.*)/.exec(line.text)[1], cx);
		}
		get allowsNesting() {
			return false;
		}
	};
	Parse$1 = class {
		constructor(lang, input, fragments, ranges) {
			this.lang = lang;
			this.input = input;
			this.fragments = fragments;
			this.ranges = ranges;
			this.stoppedAt = null;
			this.chunks = [];
			this.chunkPos = [];
			this.chunk = [];
			this.chunkReused = void 0;
			this.rangeIndex = 0;
			this.to = ranges[ranges.length - 1].to;
			let context = ParseContext.get(), from = ranges[0].from;
			let { state, tree } = findStartInFragments(lang, fragments, from, this.to, context === null || context === void 0 ? void 0 : context.state);
			this.state = state;
			this.parsedPos = this.chunkStart = from + tree.length;
			for (let i = 0; i < tree.children.length; i++) {
				this.chunks.push(tree.children[i]);
				this.chunkPos.push(tree.positions[i]);
			}
			if (context && this.parsedPos < context.viewport.from - 1e5 && ranges.some((r) => r.from <= context.viewport.from && r.to >= context.viewport.from)) {
				this.state = this.lang.streamParser.startState(getIndentUnit(context.state));
				context.skipUntilInView(this.parsedPos, context.viewport.from);
				this.parsedPos = context.viewport.from;
			}
			this.moveRangeIndex();
		}
		advance() {
			let context = ParseContext.get();
			let parseEnd = this.stoppedAt == null ? this.to : Math.min(this.to, this.stoppedAt);
			let end = Math.min(parseEnd, this.chunkStart + 512);
			if (context) end = Math.min(end, context.viewport.to);
			while (this.parsedPos < end) this.parseLine(context);
			if (this.chunkStart < this.parsedPos) this.finishChunk();
			if (this.parsedPos >= parseEnd) return this.finish();
			if (context && this.parsedPos >= context.viewport.to) {
				context.skipUntilInView(this.parsedPos, parseEnd);
				return this.finish();
			}
			return null;
		}
		stopAt(pos) {
			this.stoppedAt = pos;
		}
		lineAfter(pos) {
			let chunk = this.input.chunk(pos);
			if (!this.input.lineChunks) {
				let eol = chunk.indexOf("\n");
				if (eol > -1) chunk = chunk.slice(0, eol);
			} else if (chunk == "\n") chunk = "";
			return pos + chunk.length <= this.to ? chunk : chunk.slice(0, this.to - pos);
		}
		nextLine() {
			let from = this.parsedPos, line = this.lineAfter(from), end = from + line.length;
			for (let index = this.rangeIndex;;) {
				let rangeEnd = this.ranges[index].to;
				if (rangeEnd >= end) break;
				line = line.slice(0, rangeEnd - (end - line.length));
				index++;
				if (index == this.ranges.length) break;
				let rangeStart = this.ranges[index].from;
				let after = this.lineAfter(rangeStart);
				line += after;
				end = rangeStart + after.length;
			}
			return {
				line,
				end
			};
		}
		skipGapsTo(pos, offset, side) {
			for (;;) {
				let end = this.ranges[this.rangeIndex].to, offPos = pos + offset;
				if (side > 0 ? end > offPos : end >= offPos) break;
				let start = this.ranges[++this.rangeIndex].from;
				offset += start - end;
			}
			return offset;
		}
		moveRangeIndex() {
			while (this.ranges[this.rangeIndex].to < this.parsedPos) this.rangeIndex++;
		}
		emitToken(id, from, to, offset) {
			let size = 4;
			if (this.ranges.length > 1) {
				offset = this.skipGapsTo(from, offset, 1);
				from += offset;
				let len0 = this.chunk.length;
				offset = this.skipGapsTo(to, offset, -1);
				to += offset;
				size += this.chunk.length - len0;
			}
			let last = this.chunk.length - 4;
			if (this.lang.streamParser.mergeTokens && size == 4 && last >= 0 && this.chunk[last] == id && this.chunk[last + 2] == from) this.chunk[last + 2] = to;
			else this.chunk.push(id, from, to, size);
			return offset;
		}
		parseLine(context) {
			let { line, end } = this.nextLine(), offset = 0, { streamParser } = this.lang;
			let stream = new StringStream(line, context ? context.state.tabSize : 4, context ? getIndentUnit(context.state) : 2);
			if (stream.eol()) streamParser.blankLine(this.state, stream.indentUnit);
			else while (!stream.eol()) {
				let token = readToken$1(streamParser.token, stream, this.state);
				if (token) offset = this.emitToken(this.lang.tokenTable.resolve(token), this.parsedPos + stream.start, this.parsedPos + stream.pos, offset);
				if (stream.start > 1e4) break;
			}
			this.parsedPos = end;
			this.moveRangeIndex();
			if (this.parsedPos < this.to) this.parsedPos++;
		}
		finishChunk() {
			let tree = Tree.build({
				buffer: this.chunk,
				start: this.chunkStart,
				length: this.parsedPos - this.chunkStart,
				nodeSet,
				topID: 0,
				maxBufferLength: 512,
				reused: this.chunkReused
			});
			tree = new Tree(tree.type, tree.children, tree.positions, tree.length, [[this.lang.stateAfter, this.lang.streamParser.copyState(this.state)]]);
			this.chunks.push(tree);
			this.chunkPos.push(this.chunkStart - this.ranges[0].from);
			this.chunk = [];
			this.chunkReused = void 0;
			this.chunkStart = this.parsedPos;
		}
		finish() {
			return new Tree(this.lang.topNode, this.chunks, this.chunkPos, this.parsedPos - this.ranges[0].from).balance();
		}
	};
	noTokens = /*@__PURE__*/ Object.create(null);
	typeArray = [NodeType.none];
	nodeSet = /*@__PURE__*/ new NodeSet(typeArray);
	warned = [];
	byTag = /*@__PURE__*/ Object.create(null);
	defaultTable = /*@__PURE__*/ Object.create(null);
	for (let [legacyName, name] of [
		["variable", "variableName"],
		["variable-2", "variableName.special"],
		["string-2", "string.special"],
		["def", "variableName.definition"],
		["tag", "tagName"],
		["attribute", "attributeName"],
		["type", "typeName"],
		["builtin", "variableName.standard"],
		["qualifier", "modifier"],
		["error", "invalid"],
		["header", "heading"],
		["property", "propertyName"]
	]) defaultTable[legacyName] = /*@__PURE__*/ createTokenType(noTokens, name);
	TokenTable = class {
		constructor(extra) {
			this.extra = extra;
			this.table = Object.assign(Object.create(null), defaultTable);
		}
		resolve(tag) {
			return !tag ? 0 : this.table[tag] || (this.table[tag] = createTokenType(this.extra, tag));
		}
	};
	defaultTokenTable = /*@__PURE__*/ new TokenTable(noTokens);
	marks = {
		rtl: /*@__PURE__*/ Decoration.mark({
			class: "cm-iso",
			inclusive: true,
			attributes: { dir: "rtl" },
			bidiIsolate: Direction.RTL
		}),
		ltr: /*@__PURE__*/ Decoration.mark({
			class: "cm-iso",
			inclusive: true,
			attributes: { dir: "ltr" },
			bidiIsolate: Direction.LTR
		}),
		auto: /*@__PURE__*/ Decoration.mark({
			class: "cm-iso",
			inclusive: true,
			attributes: { dir: "auto" },
			bidiIsolate: null
		})
	};
}));

// ../../../../../../..node_modules/@lezer/markdown/dist/index.js
function skipForList(bl, cx, line) {
	if (line.pos == line.text.length || bl != cx.block && line.indent >= cx.stack[line.depth + 1].value + line.baseIndent) return true;
	if (line.indent >= line.baseIndent + 4) return false;
	let size = (bl.type == Type.OrderedList ? isOrderedList : isBulletList)(line, cx, false);
	return size > 0 && (bl.type != Type.BulletList || isHorizontalRule(line, cx, false) < 0) && line.text.charCodeAt(line.pos + size - 1) == bl.value;
}
function space(ch) {
	return ch == 32 || ch == 9 || ch == 10 || ch == 13;
}
function skipSpace(line, i = 0) {
	while (i < line.length && space(line.charCodeAt(i))) i++;
	return i;
}
function skipSpaceBack(line, i, to) {
	while (i > to && space(line.charCodeAt(i - 1))) i--;
	return i;
}
function isFencedCode(line) {
	if (line.next != 96 && line.next != 126) return -1;
	let pos = line.pos + 1;
	while (pos < line.text.length && line.text.charCodeAt(pos) == line.next) pos++;
	if (pos < line.pos + 3) return -1;
	if (line.next == 96) {
		for (let i = pos; i < line.text.length; i++) if (line.text.charCodeAt(i) == 96) return -1;
	}
	return pos;
}
function isBlockquote(line) {
	return line.next != 62 ? -1 : line.text.charCodeAt(line.pos + 1) == 32 ? 2 : 1;
}
function isHorizontalRule(line, cx, breaking) {
	if (line.next != 42 && line.next != 45 && line.next != 95) return -1;
	let count = 1;
	for (let pos = line.pos + 1; pos < line.text.length; pos++) {
		let ch = line.text.charCodeAt(pos);
		if (ch == line.next) count++;
		else if (!space(ch)) return -1;
	}
	if (breaking && line.next == 45 && isSetextUnderline(line) > -1 && line.depth == cx.stack.length && cx.parser.leafBlockParsers.indexOf(DefaultLeafBlocks.SetextHeading) > -1) return -1;
	return count < 3 ? -1 : 1;
}
function inList(cx, type) {
	for (let i = cx.stack.length - 1; i >= 0; i--) if (cx.stack[i].type == type) return true;
	return false;
}
function isBulletList(line, cx, breaking) {
	return (line.next == 45 || line.next == 43 || line.next == 42) && (line.pos == line.text.length - 1 || space(line.text.charCodeAt(line.pos + 1))) && (!breaking || inList(cx, Type.BulletList) || line.skipSpace(line.pos + 2) < line.text.length) ? 1 : -1;
}
function isOrderedList(line, cx, breaking) {
	let pos = line.pos, next = line.next;
	for (;;) {
		if (next >= 48 && next <= 57) pos++;
		else break;
		if (pos == line.text.length) return -1;
		next = line.text.charCodeAt(pos);
	}
	if (pos == line.pos || pos > line.pos + 9 || next != 46 && next != 41 || pos < line.text.length - 1 && !space(line.text.charCodeAt(pos + 1)) || breaking && !inList(cx, Type.OrderedList) && (line.skipSpace(pos + 1) == line.text.length || pos > line.pos + 1 || line.next != 49)) return -1;
	return pos + 1 - line.pos;
}
function isAtxHeading(line) {
	if (line.next != 35) return -1;
	let pos = line.pos + 1;
	while (pos < line.text.length && line.text.charCodeAt(pos) == 35) pos++;
	if (pos < line.text.length && !space(line.text.charCodeAt(pos))) return -1;
	let size = pos - line.pos;
	return size > 6 ? -1 : size;
}
function isSetextUnderline(line) {
	if (line.next != 45 && line.next != 61 || line.indent >= line.baseIndent + 4) return -1;
	let pos = line.pos + 1;
	while (pos < line.text.length && line.text.charCodeAt(pos) == line.next) pos++;
	let end = pos;
	while (pos < line.text.length && space(line.text.charCodeAt(pos))) pos++;
	return pos == line.text.length ? end : -1;
}
function isHTMLBlock(line, _cx, breaking) {
	if (line.next != 60) return -1;
	let rest = line.text.slice(line.pos);
	for (let i = 0, e = HTMLBlockStyle.length - (breaking ? 1 : 0); i < e; i++) if (HTMLBlockStyle[i][0].test(rest)) return i;
	return -1;
}
function getListIndent(line, pos) {
	let indentAfter = line.countIndent(pos, line.pos, line.indent);
	let skipped = line.skipSpace(pos);
	let indented = line.countIndent(skipped, pos, indentAfter);
	return indented >= indentAfter + 5 || skipped == line.text.length ? indentAfter + 1 : indented;
}
function addCodeText(marks, from, to) {
	let last = marks.length - 1;
	if (last >= 0 && marks[last].to == from && marks[last].type == Type.CodeText) marks[last].to = to;
	else marks.push(elt(Type.CodeText, from, to));
}
function lineEnd(text, pos) {
	for (; pos < text.length; pos++) {
		let next = text.charCodeAt(pos);
		if (next == 10) break;
		if (!space(next)) return -1;
	}
	return pos;
}
function injectGaps(ranges, rangeI, tree, offset, dummies) {
	let rangeEnd = ranges[rangeI].to;
	let children = [], positions = [], start = tree.from + offset;
	function movePastNext(upto, inclusive) {
		while (inclusive ? upto >= rangeEnd : upto > rangeEnd) {
			let size = ranges[rangeI + 1].from - rangeEnd;
			offset += size;
			upto += size;
			rangeI++;
			rangeEnd = ranges[rangeI].to;
		}
	}
	for (let ch = tree.firstChild; ch; ch = ch.nextSibling) {
		movePastNext(ch.from + offset, true);
		let from = ch.from + offset, node, reuse = dummies.get(ch.tree);
		if (reuse) node = reuse;
		else if (ch.to + offset > rangeEnd) {
			node = injectGaps(ranges, rangeI, ch, offset, dummies);
			movePastNext(ch.to + offset, false);
		} else node = ch.toTree();
		children.push(node);
		positions.push(from - start);
	}
	movePastNext(tree.to + offset, false);
	return new Tree(tree.type, children, positions, tree.to + offset - start, tree.tree ? tree.tree.propValues : void 0);
}
function nonEmpty(a) {
	return a != null && a.length > 0;
}
function resolveConfig(spec) {
	if (!Array.isArray(spec)) return spec;
	if (spec.length == 0) return null;
	let conf = resolveConfig(spec[0]);
	if (spec.length == 1) return conf;
	let rest = resolveConfig(spec.slice(1));
	if (!rest || !conf) return conf || rest;
	let conc = (a, b) => (a || none$2).concat(b || none$2);
	let wrapA = conf.wrap, wrapB = rest.wrap;
	return {
		props: conc(conf.props, rest.props),
		defineNodes: conc(conf.defineNodes, rest.defineNodes),
		parseBlock: conc(conf.parseBlock, rest.parseBlock),
		parseInline: conc(conf.parseInline, rest.parseInline),
		remove: conc(conf.remove, rest.remove),
		wrap: !wrapA ? wrapB : !wrapB ? wrapA : (inner, input, fragments, ranges) => wrapA(wrapB(inner, input, fragments, ranges), input, fragments, ranges)
	};
}
function findName(names, name) {
	let found = names.indexOf(name);
	if (found < 0) throw new RangeError(`Position specified relative to unknown parser ${name}`);
	return found;
}
function elt(type, from, to, children) {
	return new Element$1(type, from, to, children);
}
function finishLink(cx, content, type, start, startPos) {
	let { text } = cx, next = cx.char(startPos), endPos = startPos;
	content.unshift(elt(Type.LinkMark, start, start + (type == Type.Image ? 2 : 1)));
	content.push(elt(Type.LinkMark, startPos - 1, startPos));
	if (next == 40) {
		let pos = cx.skipSpace(startPos + 1);
		let dest = parseURL(text, pos - cx.offset, cx.offset), title;
		if (dest) {
			pos = cx.skipSpace(dest.to);
			if (pos != dest.to) {
				title = parseLinkTitle(text, pos - cx.offset, cx.offset);
				if (title) pos = cx.skipSpace(title.to);
			}
		}
		if (cx.char(pos) == 41) {
			content.push(elt(Type.LinkMark, startPos, startPos + 1));
			endPos = pos + 1;
			if (dest) content.push(dest);
			if (title) content.push(title);
			content.push(elt(Type.LinkMark, pos, endPos));
		}
	} else if (next == 91) {
		let label = parseLinkLabel(text, startPos - cx.offset, cx.offset, false);
		if (label) {
			content.push(label);
			endPos = label.to;
		}
	}
	return elt(type, start, endPos, content);
}
function parseURL(text, start, offset) {
	if (text.charCodeAt(start) == 60) {
		for (let pos = start + 1, esc = false; pos < text.length; pos++) {
			let ch = text.charCodeAt(pos);
			if (ch == 62 && !esc) return elt(Type.URL, start + offset, pos + 1 + offset);
			if (ch == 60 && !esc || ch == 10) return false;
			esc = !esc && ch == 92;
		}
		return null;
	} else {
		let depth = 0, pos = start;
		for (let escaped = false; pos < text.length; pos++) {
			let ch = text.charCodeAt(pos);
			if (space(ch)) break;
			else if (escaped) escaped = false;
			else if (ch == 40) depth++;
			else if (ch == 41) {
				if (!depth) break;
				depth--;
			} else if (ch == 92) escaped = true;
		}
		return pos > start ? elt(Type.URL, start + offset, pos + offset) : pos == text.length ? null : false;
	}
}
function parseLinkTitle(text, start, offset) {
	let next = text.charCodeAt(start);
	if (next != 39 && next != 34 && next != 40) return false;
	let end = next == 40 ? 41 : next;
	for (let pos = start + 1, escaped = false; pos < text.length; pos++) {
		let ch = text.charCodeAt(pos);
		if (escaped) escaped = false;
		else if (ch == end) return elt(Type.LinkTitle, start + offset, pos + 1 + offset);
		else if (ch == 92) escaped = true;
	}
	return null;
}
function parseLinkLabel(text, start, offset, requireNonWS) {
	for (let escaped = false, pos = start + 1, end = Math.min(text.length, pos + 1e3); pos < end; pos++) {
		let ch = text.charCodeAt(pos);
		if (escaped) escaped = false;
		else if (ch == 93) return requireNonWS ? false : elt(Type.LinkLabel, start + offset, pos + 1 + offset);
		else {
			if (requireNonWS && !space(ch)) requireNonWS = false;
			if (ch == 91) return false;
			else if (ch == 92) escaped = true;
		}
	}
	return null;
}
function injectMarks(elements, marks) {
	if (!marks.length) return elements;
	if (!elements.length) return marks;
	let elts = elements.slice(), eI = 0;
	for (let mark of marks) {
		while (eI < elts.length && elts[eI].to < mark.to) eI++;
		if (eI < elts.length && elts[eI].from < mark.from) {
			let e = elts[eI];
			if (e instanceof Element$1) elts[eI] = new Element$1(e.type, e.from, e.to, injectMarks(e.children, [mark]));
		} else elts.splice(eI++, 0, mark);
	}
	return elts;
}
function findBlankLine(from, to, input) {
	for (let pos = to, inBlank = false; pos > from;) {
		let start = Math.max(from, pos - 256);
		let chunk = input.read(start, pos);
		for (let i = chunk.length - 1; i >= 0; i--) {
			let ch = chunk.charCodeAt(i);
			if (ch == 10) {
				if (inBlank) return start + i;
				inBlank = true;
			} else if (!space(ch) && ch != 62) inBlank = false;
		}
		pos = start;
	}
	return from;
}
function canStopAfterLastChild(tree) {
	while (tree.type.isAnonymous) {
		let last = tree.children[tree.children.length - 1];
		if (last instanceof Tree) tree = last;
		else return false;
	}
	return tree.type.is("Block") && NotLast.indexOf(tree.type.id) < 0;
}
function toRelative(abs, ranges) {
	let pos = abs;
	for (let i = 1; i < ranges.length; i++) {
		let gapFrom = ranges[i - 1].to, gapTo = ranges[i].from;
		if (gapFrom < abs) pos -= gapTo - gapFrom;
	}
	return pos;
}
function leftOverSpace(node, from, to) {
	let ranges = [];
	for (let n = node.firstChild, pos = from;; n = n.nextSibling) {
		let nextPos = n ? n.from : to;
		if (nextPos > pos) ranges.push({
			from: pos,
			to: nextPos
		});
		if (!n) break;
		pos = n.to;
	}
	return ranges;
}
/**
Create a Markdown extension to enable nested parsing on code
blocks and/or embedded HTML.
*/
function parseCode(config) {
	let { codeParser, htmlParser } = config;
	return { wrap: parseMixed((node, input) => {
		let id = node.type.id;
		if (codeParser && (id == Type.CodeBlock || id == Type.FencedCode)) {
			let info = "";
			if (id == Type.FencedCode) {
				let infoNode = node.node.getChild(Type.CodeInfo);
				if (infoNode) info = input.read(infoNode.from, infoNode.to);
			}
			let parser = codeParser(info);
			if (parser) return {
				parser,
				overlay: (node) => node.type.id == Type.CodeText,
				bracketed: id == Type.FencedCode
			};
		} else if (htmlParser && (id == Type.HTMLBlock || id == Type.HTMLTag || id == Type.CommentBlock)) return {
			parser: htmlParser,
			overlay: leftOverSpace(node.node, node.from, node.to)
		};
		return null;
	}) };
}
function parseRow(cx, line, startI = 0, elts, offset = 0) {
	let count = 0, first = true, cellStart = -1, cellEnd = -1, esc = false;
	let parseCell = () => {
		elts.push(cx.elt("TableCell", offset + cellStart, offset + cellEnd, cx.parser.parseInline(line.slice(cellStart, cellEnd), offset + cellStart)));
	};
	for (let i = startI; i < line.length; i++) {
		let next = line.charCodeAt(i);
		if (next == 124 && !esc) {
			if (!first || cellStart > -1) count++;
			first = false;
			if (elts) {
				if (cellStart > -1) parseCell();
				elts.push(cx.elt("TableDelimiter", i + offset, i + offset + 1));
			}
			cellStart = cellEnd = -1;
		} else if (esc || next != 32 && next != 9) {
			if (cellStart < 0) cellStart = i;
			cellEnd = i + 1;
		}
		esc = !esc && next == 92;
	}
	if (cellStart > -1) {
		count++;
		if (elts) parseCell();
	}
	return count;
}
function hasPipe(str, start) {
	for (let i = start; i < str.length; i++) {
		let next = str.charCodeAt(i);
		if (next == 124) return true;
		if (next == 92) i++;
	}
	return false;
}
function count(str, from, to, ch) {
	let result = 0;
	for (let i = from; i < to; i++) if (str[i] == ch) result++;
	return result;
}
function autolinkURLEnd(text, from) {
	urlRE.lastIndex = from;
	let m = urlRE.exec(text);
	if (!m || lastTwoDomainWords.exec(m[0])[0].indexOf("_") > -1) return -1;
	let end = from + m[0].length;
	for (;;) {
		let last = text[end - 1], m;
		if (/[?!.,:*_~]/.test(last) || last == ")" && count(text, from, end, ")") > count(text, from, end, "(")) end--;
		else if (last == ";" && (m = /&(?:#\d+|#x[a-f\d]+|\w+);$/.exec(text.slice(from, end)))) end = from + m.index;
		else break;
	}
	return end;
}
function autolinkEmailEnd(text, from) {
	emailRE.lastIndex = from;
	let m = emailRE.exec(text);
	if (!m) return -1;
	let last = m[0][m[0].length - 1];
	return last == "_" || last == "-" ? -1 : from + m[0].length - (last == "." ? 1 : 0);
}
function parseSubSuper(ch, node, mark) {
	return (cx, next, pos) => {
		if (next != ch || cx.char(pos + 1) == ch) return -1;
		let elts = [cx.elt(mark, pos, pos + 1)];
		for (let i = pos + 1; i < cx.end; i++) {
			let next = cx.char(i);
			if (next == ch) return cx.addElement(cx.elt(node, pos, i + 1, elts.concat(cx.elt(mark, i, i + 1))));
			if (next == 92) elts.push(cx.elt("Escape", i, i++ + 2));
			if (space(next)) break;
		}
		return -1;
	};
}
var CompositeBlock, Type, LeafBlock, Line, DefaultSkipMarkup, EmptyLine, CommentEnd, ProcessingEnd, HTMLBlockStyle, DefaultBlockParsers, LinkReferenceParser, SetextHeadingParser, DefaultLeafBlocks, DefaultEndLeaf, scanLineResult, BlockContext, MarkdownParser, nodeTypes, none$2, Buffer$1, Element$1, TreeElement, EmphasisUnderscore, EmphasisAsterisk, LinkStart, ImageStart, InlineDelimiter, Escapable, Punctuation, DefaultInline, InlineContext, NotLast, FragmentCursor$1, markdownHighlighting, parser$4, StrikethroughDelim, Strikethrough, delimiterLine, TableParser, Table, TaskParser, TaskList, autolinkRE, urlRE, lastTwoDomainWords, emailRE, xmppResourceRE, Autolink, GFM, Superscript, Subscript, Emoji;
var init_dist$3 = __esmMin((() => {
	init_dist$8();
	init_dist$6();
	CompositeBlock = class CompositeBlock {
		static create(type, value, from, parentHash, end) {
			let hash = parentHash + (parentHash << 8) + type + (value << 4) | 0;
			return new CompositeBlock(type, value, from, hash, end, [], []);
		}
		constructor(type, value, from, hash, end, children, positions) {
			this.type = type;
			this.value = value;
			this.from = from;
			this.hash = hash;
			this.end = end;
			this.children = children;
			this.positions = positions;
			/**
			@internal Used only in list items
			*/
			this.blank = false;
			this.hashProp = [[NodeProp.contextHash, hash]];
		}
		addChild(child, pos) {
			if (child.prop(NodeProp.contextHash) != this.hash) child = new Tree(child.type, child.children, child.positions, child.length, this.hashProp);
			this.children.push(child);
			this.positions.push(pos);
		}
		toTree(nodeSet, end = this.end) {
			let last = this.children.length - 1;
			if (last >= 0) end = Math.max(end, this.positions[last] + this.children[last].length + this.from);
			return new Tree(nodeSet.types[this.type], this.children, this.positions, end - this.from).balance({ makeTree: (children, positions, length) => new Tree(NodeType.none, children, positions, length, this.hashProp) });
		}
	};
	;
	(function(Type) {
		Type[Type["Document"] = 1] = "Document";
		Type[Type["CodeBlock"] = 2] = "CodeBlock";
		Type[Type["FencedCode"] = 3] = "FencedCode";
		Type[Type["Blockquote"] = 4] = "Blockquote";
		Type[Type["HorizontalRule"] = 5] = "HorizontalRule";
		Type[Type["BulletList"] = 6] = "BulletList";
		Type[Type["OrderedList"] = 7] = "OrderedList";
		Type[Type["ListItem"] = 8] = "ListItem";
		Type[Type["ATXHeading1"] = 9] = "ATXHeading1";
		Type[Type["ATXHeading2"] = 10] = "ATXHeading2";
		Type[Type["ATXHeading3"] = 11] = "ATXHeading3";
		Type[Type["ATXHeading4"] = 12] = "ATXHeading4";
		Type[Type["ATXHeading5"] = 13] = "ATXHeading5";
		Type[Type["ATXHeading6"] = 14] = "ATXHeading6";
		Type[Type["SetextHeading1"] = 15] = "SetextHeading1";
		Type[Type["SetextHeading2"] = 16] = "SetextHeading2";
		Type[Type["HTMLBlock"] = 17] = "HTMLBlock";
		Type[Type["LinkReference"] = 18] = "LinkReference";
		Type[Type["Paragraph"] = 19] = "Paragraph";
		Type[Type["CommentBlock"] = 20] = "CommentBlock";
		Type[Type["ProcessingInstructionBlock"] = 21] = "ProcessingInstructionBlock";
		Type[Type["Escape"] = 22] = "Escape";
		Type[Type["Entity"] = 23] = "Entity";
		Type[Type["HardBreak"] = 24] = "HardBreak";
		Type[Type["Emphasis"] = 25] = "Emphasis";
		Type[Type["StrongEmphasis"] = 26] = "StrongEmphasis";
		Type[Type["Link"] = 27] = "Link";
		Type[Type["Image"] = 28] = "Image";
		Type[Type["InlineCode"] = 29] = "InlineCode";
		Type[Type["HTMLTag"] = 30] = "HTMLTag";
		Type[Type["Comment"] = 31] = "Comment";
		Type[Type["ProcessingInstruction"] = 32] = "ProcessingInstruction";
		Type[Type["Autolink"] = 33] = "Autolink";
		Type[Type["HeaderMark"] = 34] = "HeaderMark";
		Type[Type["QuoteMark"] = 35] = "QuoteMark";
		Type[Type["ListMark"] = 36] = "ListMark";
		Type[Type["LinkMark"] = 37] = "LinkMark";
		Type[Type["EmphasisMark"] = 38] = "EmphasisMark";
		Type[Type["CodeMark"] = 39] = "CodeMark";
		Type[Type["CodeText"] = 40] = "CodeText";
		Type[Type["CodeInfo"] = 41] = "CodeInfo";
		Type[Type["LinkTitle"] = 42] = "LinkTitle";
		Type[Type["LinkLabel"] = 43] = "LinkLabel";
		Type[Type["URL"] = 44] = "URL";
	})(Type || (Type = {}));
	LeafBlock = class {
		/**
		@internal
		*/
		constructor(start, content) {
			this.start = start;
			this.content = content;
			/**
			@internal
			*/
			this.marks = [];
			/**
			The block parsers active for this block.
			*/
			this.parsers = [];
		}
	};
	Line = class {
		constructor() {
			/**
			The line's full text.
			*/
			this.text = "";
			/**
			The base indent provided by the composite contexts (that have
			been handled so far).
			*/
			this.baseIndent = 0;
			/**
			The string position corresponding to the base indent.
			*/
			this.basePos = 0;
			/**
			The number of contexts handled @internal
			*/
			this.depth = 0;
			/**
			Any markers (i.e. block quote markers) parsed for the contexts.
			A block parser that moves across lines, covering such marks, may
			need to include these in its node structure.
			*/
			this.markers = [];
			/**
			The position of the next non-whitespace character beyond any
			list, blockquote, or other composite block markers.
			*/
			this.pos = 0;
			/**
			The column of the next non-whitespace character.
			*/
			this.indent = 0;
			/**
			The character code of the character after `pos`.
			*/
			this.next = -1;
		}
		/**
		@internal
		*/
		forward() {
			if (this.basePos > this.pos) this.forwardInner();
		}
		/**
		@internal
		*/
		forwardInner() {
			let newPos = this.skipSpace(this.basePos);
			this.indent = this.countIndent(newPos, this.pos, this.indent);
			this.pos = newPos;
			this.next = newPos == this.text.length ? -1 : this.text.charCodeAt(newPos);
		}
		/**
		Skip whitespace after the given position, return the position of
		the next non-space character or the end of the line if there's
		only space after `from`.
		*/
		skipSpace(from) {
			return skipSpace(this.text, from);
		}
		/**
		@internal
		*/
		reset(text) {
			this.text = text;
			this.baseIndent = this.basePos = this.pos = this.indent = 0;
			this.forwardInner();
			this.depth = 1;
			while (this.markers.length) this.markers.pop();
		}
		/**
		Move the line's base position forward to the given position.
		This should only be called by composite [block
		parsers](#BlockParser.parse) or [markup skipping
		functions](#NodeSpec.composite).
		*/
		moveBase(to) {
			this.basePos = to;
			this.baseIndent = this.countIndent(to, this.pos, this.indent);
		}
		/**
		Move the line's base position forward to the given _column_.
		*/
		moveBaseColumn(indent) {
			this.baseIndent = indent;
			this.basePos = this.findColumn(indent);
		}
		/**
		Store a composite-block-level marker. Should be called from
		[markup skipping functions](#NodeSpec.composite) when they
		consume any non-whitespace characters.
		*/
		addMarker(elt) {
			this.markers.push(elt);
		}
		/**
		Find the column position at `to`, optionally starting at a given
		position and column.
		*/
		countIndent(to, from = 0, indent = 0) {
			for (let i = from; i < to; i++) indent += this.text.charCodeAt(i) == 9 ? 4 - indent % 4 : 1;
			return indent;
		}
		/**
		Find the position corresponding to the given column.
		*/
		findColumn(goal) {
			let i = 0;
			for (let indent = 0; i < this.text.length && indent < goal; i++) indent += this.text.charCodeAt(i) == 9 ? 4 - indent % 4 : 1;
			return i;
		}
		/**
		@internal
		*/
		scrub() {
			if (!this.baseIndent) return this.text;
			let result = "";
			for (let i = 0; i < this.basePos; i++) result += " ";
			return result + this.text.slice(this.basePos);
		}
	};
	DefaultSkipMarkup = {
		[Type.Blockquote](bl, cx, line) {
			if (line.next != 62) return false;
			line.markers.push(elt(Type.QuoteMark, cx.lineStart + line.pos, cx.lineStart + line.pos + 1));
			line.moveBase(line.pos + (space(line.text.charCodeAt(line.pos + 1)) ? 2 : 1));
			bl.end = cx.lineStart + line.text.length;
			return true;
		},
		[Type.ListItem](bl, cx, line) {
			if (line.next < 0) {
				if (bl.blank) return false;
			} else {
				if (line.indent < line.baseIndent + bl.value) return false;
				bl.blank = false;
			}
			line.moveBaseColumn(line.baseIndent + bl.value);
			return true;
		},
		[Type.OrderedList]: skipForList,
		[Type.BulletList]: skipForList,
		[Type.Document]() {
			return true;
		}
	};
	EmptyLine = /^[ \t]*$/;
	CommentEnd = /-->/;
	ProcessingEnd = /\?>/;
	HTMLBlockStyle = [
		[/^<(?:script|pre|style|textarea)(?:\s|>|$)/i, /<\/(?:script|pre|style|textarea)>/i],
		[/^\s*<!--/, CommentEnd],
		[/^\s*<\?/, ProcessingEnd],
		[/^\s*<![A-Z]/, />/],
		[/^\s*<!\[CDATA\[/, /\]\]>/],
		[/^\s*<\/?(?:address|article|aside|base|basefont|blockquote|body|caption|center|col|colgroup|dd|details|dialog|dir|div|dl|dt|fieldset|figcaption|figure|footer|form|frame|frameset|h1|h2|h3|h4|h5|h6|head|header|hr|html|iframe|legend|li|link|main|menu|menuitem|nav|noframes|ol|optgroup|option|p|param|section|source|summary|table|tbody|td|tfoot|th|thead|title|tr|track|ul)(?:\s|\/?>|$)/i, EmptyLine],
		[/^\s*(?:<\/[a-z][\w-]*\s*>|<[a-z][\w-]*(\s+[a-z:_][\w-.]*(?:\s*=\s*(?:[^\s"'=<>`]+|'[^']*'|"[^"]*"))?)*\s*>)\s*$/i, EmptyLine]
	];
	DefaultBlockParsers = {
		LinkReference: void 0,
		IndentedCode(cx, line) {
			let base = line.baseIndent + 4;
			if (line.indent < base) return false;
			let start = line.findColumn(base);
			let from = cx.lineStart + start, to = cx.lineStart + line.text.length;
			let marks = [], pendingMarks = [];
			addCodeText(marks, from, to);
			while (cx.nextLine() && line.depth >= cx.stack.length) if (line.pos == line.text.length) {
				addCodeText(pendingMarks, cx.lineStart - 1, cx.lineStart);
				for (let m of line.markers) pendingMarks.push(m);
			} else if (line.indent < base) break;
			else {
				if (pendingMarks.length) {
					for (let m of pendingMarks) if (m.type == Type.CodeText) addCodeText(marks, m.from, m.to);
					else marks.push(m);
					pendingMarks = [];
				}
				addCodeText(marks, cx.lineStart - 1, cx.lineStart);
				for (let m of line.markers) marks.push(m);
				to = cx.lineStart + line.text.length;
				let codeStart = cx.lineStart + line.findColumn(line.baseIndent + 4);
				if (codeStart < to) addCodeText(marks, codeStart, to);
			}
			if (pendingMarks.length) {
				pendingMarks = pendingMarks.filter((m) => m.type != Type.CodeText);
				if (pendingMarks.length) line.markers = pendingMarks.concat(line.markers);
			}
			cx.addNode(cx.buffer.writeElements(marks, -from).finish(Type.CodeBlock, to - from), from);
			return true;
		},
		FencedCode(cx, line) {
			let fenceEnd = isFencedCode(line);
			if (fenceEnd < 0) return false;
			let from = cx.lineStart + line.pos, ch = line.next, len = fenceEnd - line.pos;
			let infoFrom = line.skipSpace(fenceEnd), infoTo = skipSpaceBack(line.text, line.text.length, infoFrom);
			let marks = [elt(Type.CodeMark, from, from + len)];
			if (infoFrom < infoTo) marks.push(elt(Type.CodeInfo, cx.lineStart + infoFrom, cx.lineStart + infoTo));
			for (let first = true, empty = true, hasLine = false; cx.nextLine() && line.depth >= cx.stack.length; first = false) {
				let i = line.pos;
				if (line.indent - line.baseIndent < 4) while (i < line.text.length && line.text.charCodeAt(i) == ch) i++;
				if (i - line.pos >= len && line.skipSpace(i) == line.text.length) {
					for (let m of line.markers) marks.push(m);
					if (empty && hasLine) addCodeText(marks, cx.lineStart - 1, cx.lineStart);
					marks.push(elt(Type.CodeMark, cx.lineStart + line.pos, cx.lineStart + i));
					cx.nextLine();
					break;
				} else {
					hasLine = true;
					if (!first) {
						addCodeText(marks, cx.lineStart - 1, cx.lineStart);
						empty = false;
					}
					for (let m of line.markers) marks.push(m);
					let textStart = cx.lineStart + line.basePos, textEnd = cx.lineStart + line.text.length;
					if (textStart < textEnd) {
						addCodeText(marks, textStart, textEnd);
						empty = false;
					}
				}
			}
			cx.addNode(cx.buffer.writeElements(marks, -from).finish(Type.FencedCode, cx.prevLineEnd() - from), from);
			return true;
		},
		Blockquote(cx, line) {
			let size = isBlockquote(line);
			if (size < 0) return false;
			cx.startContext(Type.Blockquote, line.pos);
			cx.addNode(Type.QuoteMark, cx.lineStart + line.pos, cx.lineStart + line.pos + 1);
			line.moveBase(line.pos + size);
			return null;
		},
		HorizontalRule(cx, line) {
			if (isHorizontalRule(line, cx, false) < 0) return false;
			let from = cx.lineStart + line.pos;
			cx.nextLine();
			cx.addNode(Type.HorizontalRule, from);
			return true;
		},
		BulletList(cx, line) {
			let size = isBulletList(line, cx, false);
			if (size < 0) return false;
			if (cx.block.type != Type.BulletList) cx.startContext(Type.BulletList, line.basePos, line.next);
			let newBase = getListIndent(line, line.pos + 1);
			cx.startContext(Type.ListItem, line.basePos, newBase - line.baseIndent);
			cx.addNode(Type.ListMark, cx.lineStart + line.pos, cx.lineStart + line.pos + size);
			line.moveBaseColumn(newBase);
			cx.block.blank = line.basePos == line.text.length;
			return null;
		},
		OrderedList(cx, line) {
			let size = isOrderedList(line, cx, false);
			if (size < 0) return false;
			if (cx.block.type != Type.OrderedList) cx.startContext(Type.OrderedList, line.basePos, line.text.charCodeAt(line.pos + size - 1));
			let newBase = getListIndent(line, line.pos + size);
			cx.startContext(Type.ListItem, line.basePos, newBase - line.baseIndent);
			cx.addNode(Type.ListMark, cx.lineStart + line.pos, cx.lineStart + line.pos + size);
			line.moveBaseColumn(newBase);
			cx.block.blank = line.basePos == line.text.length;
			return null;
		},
		ATXHeading(cx, line) {
			let size = isAtxHeading(line);
			if (size < 0) return false;
			let off = line.pos, from = cx.lineStart + off;
			let endOfSpace = skipSpaceBack(line.text, line.text.length, off), after = endOfSpace;
			while (after > off && line.text.charCodeAt(after - 1) == line.next) after--;
			if (after == endOfSpace || after == off || !space(line.text.charCodeAt(after - 1))) after = line.text.length;
			let buf = cx.buffer.write(Type.HeaderMark, 0, size).writeElements(cx.parser.parseInline(line.text.slice(off + size + 1, after), from + size + 1), -from);
			if (after < line.text.length) buf.write(Type.HeaderMark, after - off, endOfSpace - off);
			let node = buf.finish(Type.ATXHeading1 - 1 + size, line.text.length - off);
			cx.nextLine();
			cx.addNode(node, from);
			return true;
		},
		HTMLBlock(cx, line) {
			let type = isHTMLBlock(line, cx, false);
			if (type < 0) return false;
			let from = cx.lineStart + line.pos, end = HTMLBlockStyle[type][1];
			let marks = [], trailing = end != EmptyLine;
			while (!end.test(line.text) && cx.nextLine()) {
				if (line.depth < cx.stack.length) {
					trailing = false;
					break;
				}
				for (let m of line.markers) marks.push(m);
			}
			if (trailing) cx.nextLine();
			let nodeType = end == CommentEnd ? Type.CommentBlock : end == ProcessingEnd ? Type.ProcessingInstructionBlock : Type.HTMLBlock;
			let to = cx.prevLineEnd();
			cx.addNode(cx.buffer.writeElements(marks, -from).finish(nodeType, to - from), from);
			return true;
		},
		SetextHeading: void 0
	};
	LinkReferenceParser = class {
		constructor(leaf) {
			this.stage = 0;
			this.elts = [];
			this.pos = 0;
			this.start = leaf.start;
			this.advance(leaf.content);
		}
		nextLine(cx, line, leaf) {
			if (this.stage == -1) return false;
			let content = leaf.content + "\n" + line.scrub();
			let finish = this.advance(content);
			if (finish > -1 && finish < content.length) return this.complete(cx, leaf, finish);
			return false;
		}
		finish(cx, leaf) {
			if ((this.stage == 2 || this.stage == 3) && skipSpace(leaf.content, this.pos) == leaf.content.length) return this.complete(cx, leaf, leaf.content.length);
			return false;
		}
		complete(cx, leaf, len) {
			cx.addLeafElement(leaf, elt(Type.LinkReference, this.start, this.start + len, this.elts));
			return true;
		}
		nextStage(elt) {
			if (elt) {
				this.pos = elt.to - this.start;
				this.elts.push(elt);
				this.stage++;
				return true;
			}
			if (elt === false) this.stage = -1;
			return false;
		}
		advance(content) {
			for (;;) if (this.stage == -1) return -1;
			else if (this.stage == 0) {
				if (!this.nextStage(parseLinkLabel(content, this.pos, this.start, true))) return -1;
				if (content.charCodeAt(this.pos) != 58) return this.stage = -1;
				this.elts.push(elt(Type.LinkMark, this.pos + this.start, this.pos + this.start + 1));
				this.pos++;
			} else if (this.stage == 1) {
				if (!this.nextStage(parseURL(content, skipSpace(content, this.pos), this.start))) return -1;
			} else if (this.stage == 2) {
				let skip = skipSpace(content, this.pos), end = 0;
				if (skip > this.pos) {
					let title = parseLinkTitle(content, skip, this.start);
					if (title) {
						let titleEnd = lineEnd(content, title.to - this.start);
						if (titleEnd > 0) {
							this.nextStage(title);
							end = titleEnd;
						}
					}
				}
				if (!end) end = lineEnd(content, this.pos);
				return end > 0 && end < content.length ? end : -1;
			} else return lineEnd(content, this.pos);
		}
	};
	SetextHeadingParser = class {
		nextLine(cx, line, leaf) {
			let underline = line.depth < cx.stack.length ? -1 : isSetextUnderline(line);
			let next = line.next;
			if (underline < 0) return false;
			let underlineMark = elt(Type.HeaderMark, cx.lineStart + line.pos, cx.lineStart + underline);
			for (let m of line.markers) leaf.marks.push(m);
			cx.nextLine();
			cx.addLeafElement(leaf, elt(next == 61 ? Type.SetextHeading1 : Type.SetextHeading2, leaf.start, cx.prevLineEnd(), [...cx.parser.parseInline(leaf.content, leaf.start), underlineMark]));
			return true;
		}
		finish() {
			return false;
		}
	};
	DefaultLeafBlocks = {
		LinkReference(_, leaf) {
			return leaf.content.charCodeAt(0) == 91 ? new LinkReferenceParser(leaf) : null;
		},
		SetextHeading() {
			return new SetextHeadingParser();
		}
	};
	DefaultEndLeaf = [
		(_, line) => isAtxHeading(line) >= 0,
		(_, line) => isFencedCode(line) >= 0,
		(_, line) => isBlockquote(line) >= 0,
		(p, line) => isBulletList(line, p, true) >= 0,
		(p, line) => isOrderedList(line, p, true) >= 0,
		(p, line) => isHorizontalRule(line, p, true) >= 0,
		(p, line) => isHTMLBlock(line, p, true) >= 0
	];
	scanLineResult = {
		text: "",
		end: 0
	};
	BlockContext = class {
		/**
		@internal
		*/
		constructor(parser, input, fragments, ranges) {
			this.parser = parser;
			this.input = input;
			this.ranges = ranges;
			this.line = new Line();
			this.atEnd = false;
			/**
			For reused nodes on gaps, we can't directly put the original
			node into the tree, since that may be bigger than its parent.
			When this happens, we create a dummy tree that is replaced by
			the proper node in `injectGaps` @internal
			*/
			this.reusePlaceholders = /* @__PURE__ */ new Map();
			this.stoppedAt = null;
			/**
			The range index that absoluteLineStart points into @internal
			*/
			this.rangeI = 0;
			this.to = ranges[ranges.length - 1].to;
			this.lineStart = this.absoluteLineStart = this.absoluteLineEnd = ranges[0].from;
			this.block = CompositeBlock.create(Type.Document, 0, this.lineStart, 0, 0);
			this.stack = [this.block];
			this.fragments = fragments.length ? new FragmentCursor$1(fragments, input) : null;
			this.readLine();
		}
		get parsedPos() {
			return this.absoluteLineStart;
		}
		advance() {
			if (this.stoppedAt != null && this.absoluteLineStart > this.stoppedAt) return this.finish();
			let { line } = this;
			for (;;) {
				for (let markI = 0;;) {
					let next = line.depth < this.stack.length ? this.stack[this.stack.length - 1] : null;
					while (markI < line.markers.length && (!next || line.markers[markI].from < next.end)) {
						let mark = line.markers[markI++];
						this.addNode(mark.type, mark.from, mark.to);
					}
					if (!next) break;
					this.finishContext();
				}
				if (line.pos < line.text.length) break;
				if (!this.nextLine()) return this.finish();
			}
			if (this.fragments && this.reuseFragment(line.basePos)) return null;
			start: for (;;) {
				for (let type of this.parser.blockParsers) if (type) {
					let result = type(this, line);
					if (result != false) {
						if (result == true) return null;
						line.forward();
						continue start;
					}
				}
				break;
			}
			if (line.pos == line.text.length) return this.nextLine() ? null : this.finish();
			let leaf = new LeafBlock(this.lineStart + line.pos, line.text.slice(line.pos));
			for (let parse of this.parser.leafBlockParsers) if (parse) {
				let parser = parse(this, leaf);
				if (parser) leaf.parsers.push(parser);
			}
			lines: while (this.nextLine()) {
				if (line.pos == line.text.length) break;
				if (line.indent < line.baseIndent + 4) {
					for (let stop of this.parser.endLeafBlock) if (stop(this, line, leaf)) break lines;
				}
				for (let parser of leaf.parsers) if (parser.nextLine(this, line, leaf)) return null;
				leaf.content += "\n" + line.scrub();
				for (let m of line.markers) leaf.marks.push(m);
			}
			this.finishLeaf(leaf);
			return null;
		}
		stopAt(pos) {
			if (this.stoppedAt != null && this.stoppedAt < pos) throw new RangeError("Can't move stoppedAt forward");
			this.stoppedAt = pos;
		}
		reuseFragment(start) {
			if (!this.fragments.moveTo(this.absoluteLineStart + start, this.absoluteLineStart) || !this.fragments.matches(this.block.hash)) return false;
			let taken = this.fragments.takeNodes(this);
			if (!taken) return false;
			this.absoluteLineStart += taken;
			this.lineStart = toRelative(this.absoluteLineStart, this.ranges);
			this.moveRangeI();
			if (this.absoluteLineStart < this.to) {
				this.lineStart++;
				this.absoluteLineStart++;
				this.readLine();
			} else {
				this.atEnd = true;
				this.readLine();
			}
			return true;
		}
		/**
		The number of parent blocks surrounding the current block.
		*/
		get depth() {
			return this.stack.length;
		}
		/**
		Get the type of the parent block at the given depth. When no
		depth is passed, return the type of the innermost parent.
		*/
		parentType(depth = this.depth - 1) {
			return this.parser.nodeSet.types[this.stack[depth].type];
		}
		/**
		Move to the next input line. This should only be called by
		(non-composite) [block parsers](#BlockParser.parse) that consume
		the line directly, or leaf block parser
		[`nextLine`](#LeafBlockParser.nextLine) methods when they
		consume the current line (and return true).
		*/
		nextLine() {
			this.lineStart += this.line.text.length;
			if (this.absoluteLineEnd >= this.to) {
				this.absoluteLineStart = this.absoluteLineEnd;
				this.atEnd = true;
				this.readLine();
				return false;
			} else {
				this.lineStart++;
				this.absoluteLineStart = this.absoluteLineEnd + 1;
				this.moveRangeI();
				this.readLine();
				return true;
			}
		}
		/**
		Retrieve the text of the line after the current one, without
		actually moving the context's current line forward.
		*/
		peekLine() {
			return this.scanLine(this.absoluteLineEnd + 1).text;
		}
		moveRangeI() {
			while (this.rangeI < this.ranges.length - 1 && this.absoluteLineStart >= this.ranges[this.rangeI].to) {
				this.rangeI++;
				this.absoluteLineStart = Math.max(this.absoluteLineStart, this.ranges[this.rangeI].from);
			}
		}
		/**
		@internal
		Collect the text for the next line.
		*/
		scanLine(start) {
			let r = scanLineResult;
			r.end = start;
			if (start >= this.to) r.text = "";
			else {
				r.text = this.lineChunkAt(start);
				r.end += r.text.length;
				if (this.ranges.length > 1) {
					let textOffset = this.absoluteLineStart, rangeI = this.rangeI;
					while (this.ranges[rangeI].to < r.end) {
						rangeI++;
						let nextFrom = this.ranges[rangeI].from;
						let after = this.lineChunkAt(nextFrom);
						r.end = nextFrom + after.length;
						r.text = r.text.slice(0, this.ranges[rangeI - 1].to - textOffset) + after;
						textOffset = r.end - r.text.length;
					}
				}
			}
			return r;
		}
		/**
		@internal
		Populate this.line with the content of the next line. Skip
		leading characters covered by composite blocks.
		*/
		readLine() {
			let { line } = this, { text, end } = this.scanLine(this.absoluteLineStart);
			this.absoluteLineEnd = end;
			line.reset(text);
			for (; line.depth < this.stack.length; line.depth++) {
				let cx = this.stack[line.depth], handler = this.parser.skipContextMarkup[cx.type];
				if (!handler) throw new Error("Unhandled block context " + Type[cx.type]);
				let marks = this.line.markers.length;
				if (!handler(cx, this, line)) {
					if (this.line.markers.length > marks) cx.end = this.line.markers[this.line.markers.length - 1].to;
					line.forward();
					break;
				}
				line.forward();
			}
		}
		lineChunkAt(pos) {
			let next = this.input.chunk(pos), text;
			if (!this.input.lineChunks) {
				let eol = next.indexOf("\n");
				text = eol < 0 ? next : next.slice(0, eol);
			} else text = next == "\n" ? "" : next;
			return pos + text.length > this.to ? text.slice(0, this.to - pos) : text;
		}
		/**
		The end position of the previous line.
		*/
		prevLineEnd() {
			return this.atEnd ? this.lineStart : this.lineStart - 1;
		}
		/**
		@internal
		*/
		startContext(type, start, value = 0) {
			this.block = CompositeBlock.create(type, value, this.lineStart + start, this.block.hash, this.lineStart + this.line.text.length);
			this.stack.push(this.block);
		}
		/**
		Start a composite block. Should only be called from [block
		parser functions](#BlockParser.parse) that return null.
		*/
		startComposite(type, start, value = 0) {
			this.startContext(this.parser.getNodeType(type), start, value);
		}
		/**
		@internal
		*/
		addNode(block, from, to) {
			if (typeof block == "number") block = new Tree(this.parser.nodeSet.types[block], none$2, none$2, (to !== null && to !== void 0 ? to : this.prevLineEnd()) - from);
			this.block.addChild(block, from - this.block.from);
		}
		/**
		Add a block element. Can be called by [block
		parsers](#BlockParser.parse).
		*/
		addElement(elt) {
			this.block.addChild(elt.toTree(this.parser.nodeSet), elt.from - this.block.from);
		}
		/**
		Add a block element from a [leaf parser](#LeafBlockParser). This
		makes sure any extra composite block markup (such as blockquote
		markers) inside the block are also added to the syntax tree.
		*/
		addLeafElement(leaf, elt) {
			this.addNode(this.buffer.writeElements(injectMarks(elt.children, leaf.marks), -elt.from).finish(elt.type, elt.to - elt.from), elt.from);
		}
		/**
		@internal
		*/
		finishContext() {
			let cx = this.stack.pop();
			let top = this.stack[this.stack.length - 1];
			top.addChild(cx.toTree(this.parser.nodeSet), cx.from - top.from);
			this.block = top;
		}
		finish() {
			while (this.stack.length > 1) this.finishContext();
			return this.addGaps(this.block.toTree(this.parser.nodeSet, this.lineStart));
		}
		addGaps(tree) {
			return this.ranges.length > 1 ? injectGaps(this.ranges, 0, tree.topNode, this.ranges[0].from, this.reusePlaceholders) : tree;
		}
		/**
		@internal
		*/
		finishLeaf(leaf) {
			for (let parser of leaf.parsers) if (parser.finish(this, leaf)) return;
			let inline = injectMarks(this.parser.parseInline(leaf.content, leaf.start), leaf.marks);
			this.addNode(this.buffer.writeElements(inline, -leaf.start).finish(Type.Paragraph, leaf.content.length), leaf.start);
		}
		elt(type, from, to, children) {
			if (typeof type == "string") return elt(this.parser.getNodeType(type), from, to, children);
			return new TreeElement(type, from);
		}
		/**
		@internal
		*/
		get buffer() {
			return new Buffer$1(this.parser.nodeSet);
		}
	};
	MarkdownParser = class MarkdownParser extends Parser {
		/**
		@internal
		*/
		constructor(nodeSet, blockParsers, leafBlockParsers, blockNames, endLeafBlock, skipContextMarkup, inlineParsers, inlineNames, wrappers) {
			super();
			this.nodeSet = nodeSet;
			this.blockParsers = blockParsers;
			this.leafBlockParsers = leafBlockParsers;
			this.blockNames = blockNames;
			this.endLeafBlock = endLeafBlock;
			this.skipContextMarkup = skipContextMarkup;
			this.inlineParsers = inlineParsers;
			this.inlineNames = inlineNames;
			this.wrappers = wrappers;
			/**
			@internal
			*/
			this.nodeTypes = Object.create(null);
			for (let t of nodeSet.types) this.nodeTypes[t.name] = t.id;
		}
		createParse(input, fragments, ranges) {
			let parse = new BlockContext(this, input, fragments, ranges);
			for (let w of this.wrappers) parse = w(parse, input, fragments, ranges);
			return parse;
		}
		/**
		Reconfigure the parser.
		*/
		configure(spec) {
			let config = resolveConfig(spec);
			if (!config) return this;
			let { nodeSet, skipContextMarkup } = this;
			let blockParsers = this.blockParsers.slice(), leafBlockParsers = this.leafBlockParsers.slice(), blockNames = this.blockNames.slice(), inlineParsers = this.inlineParsers.slice(), inlineNames = this.inlineNames.slice(), endLeafBlock = this.endLeafBlock.slice(), wrappers = this.wrappers;
			if (nonEmpty(config.defineNodes)) {
				skipContextMarkup = Object.assign({}, skipContextMarkup);
				let nodeTypes = nodeSet.types.slice(), styles;
				for (let s of config.defineNodes) {
					let { name, block, composite, style } = typeof s == "string" ? { name: s } : s;
					if (nodeTypes.some((t) => t.name == name)) continue;
					if (composite) skipContextMarkup[nodeTypes.length] = (bl, cx, line) => composite(cx, line, bl.value);
					let id = nodeTypes.length;
					let group = composite ? ["Block", "BlockContext"] : !block ? void 0 : id >= Type.ATXHeading1 && id <= Type.SetextHeading2 ? [
						"Block",
						"LeafBlock",
						"Heading"
					] : ["Block", "LeafBlock"];
					nodeTypes.push(NodeType.define({
						id,
						name,
						props: group && [[NodeProp.group, group]]
					}));
					if (style) {
						if (!styles) styles = {};
						if (Array.isArray(style) || style instanceof Tag$1) styles[name] = style;
						else Object.assign(styles, style);
					}
				}
				nodeSet = new NodeSet(nodeTypes);
				if (styles) nodeSet = nodeSet.extend(styleTags(styles));
			}
			if (nonEmpty(config.props)) nodeSet = nodeSet.extend(...config.props);
			if (nonEmpty(config.remove)) for (let rm of config.remove) {
				let block = this.blockNames.indexOf(rm), inline = this.inlineNames.indexOf(rm);
				if (block > -1) blockParsers[block] = leafBlockParsers[block] = void 0;
				if (inline > -1) inlineParsers[inline] = void 0;
			}
			if (nonEmpty(config.parseBlock)) for (let spec of config.parseBlock) {
				let found = blockNames.indexOf(spec.name);
				if (found > -1) {
					blockParsers[found] = spec.parse;
					leafBlockParsers[found] = spec.leaf;
				} else {
					let pos = spec.before ? findName(blockNames, spec.before) : spec.after ? findName(blockNames, spec.after) + 1 : blockNames.length - 1;
					blockParsers.splice(pos, 0, spec.parse);
					leafBlockParsers.splice(pos, 0, spec.leaf);
					blockNames.splice(pos, 0, spec.name);
				}
				if (spec.endLeaf) endLeafBlock.push(spec.endLeaf);
			}
			if (nonEmpty(config.parseInline)) for (let spec of config.parseInline) {
				let found = inlineNames.indexOf(spec.name);
				if (found > -1) inlineParsers[found] = spec.parse;
				else {
					let pos = spec.before ? findName(inlineNames, spec.before) : spec.after ? findName(inlineNames, spec.after) + 1 : inlineNames.length - 1;
					inlineParsers.splice(pos, 0, spec.parse);
					inlineNames.splice(pos, 0, spec.name);
				}
			}
			if (config.wrap) wrappers = wrappers.concat(config.wrap);
			return new MarkdownParser(nodeSet, blockParsers, leafBlockParsers, blockNames, endLeafBlock, skipContextMarkup, inlineParsers, inlineNames, wrappers);
		}
		/**
		@internal
		*/
		getNodeType(name) {
			let found = this.nodeTypes[name];
			if (found == null) throw new RangeError(`Unknown node type '${name}'`);
			return found;
		}
		/**
		Parse the given piece of inline text at the given offset,
		returning an array of [`Element`](#Element) objects representing
		the inline content.
		*/
		parseInline(text, offset) {
			let cx = new InlineContext(this, text, offset);
			outer: for (let pos = offset; pos < cx.end;) {
				let next = cx.char(pos);
				for (let token of this.inlineParsers) if (token) {
					let result = token(cx, next, pos);
					if (result >= 0) {
						pos = result;
						continue outer;
					}
				}
				pos++;
			}
			return cx.resolveMarkers(0);
		}
	};
	nodeTypes = [NodeType.none];
	for (let i = 1, name; name = Type[i]; i++) nodeTypes[i] = NodeType.define({
		id: i,
		name,
		props: i >= Type.Escape ? [] : [[NodeProp.group, i in DefaultSkipMarkup ? ["Block", "BlockContext"] : ["Block", "LeafBlock"]]],
		top: name == "Document"
	});
	none$2 = [];
	Buffer$1 = class {
		constructor(nodeSet) {
			this.nodeSet = nodeSet;
			this.content = [];
			this.nodes = [];
		}
		write(type, from, to, children = 0) {
			this.content.push(type, from, to, 4 + children * 4);
			return this;
		}
		writeElements(elts, offset = 0) {
			for (let e of elts) e.writeTo(this, offset);
			return this;
		}
		finish(type, length) {
			return Tree.build({
				buffer: this.content,
				nodeSet: this.nodeSet,
				reused: this.nodes,
				topID: type,
				length
			});
		}
	};
	Element$1 = class {
		/**
		@internal
		*/
		constructor(type, from, to, children = none$2) {
			this.type = type;
			this.from = from;
			this.to = to;
			this.children = children;
		}
		/**
		@internal
		*/
		writeTo(buf, offset) {
			let startOff = buf.content.length;
			buf.writeElements(this.children, offset);
			buf.content.push(this.type, this.from + offset, this.to + offset, buf.content.length + 4 - startOff);
		}
		/**
		@internal
		*/
		toTree(nodeSet) {
			return new Buffer$1(nodeSet).writeElements(this.children, -this.from).finish(this.type, this.to - this.from);
		}
	};
	TreeElement = class {
		constructor(tree, from) {
			this.tree = tree;
			this.from = from;
		}
		get to() {
			return this.from + this.tree.length;
		}
		get type() {
			return this.tree.type.id;
		}
		get children() {
			return none$2;
		}
		writeTo(buf, offset) {
			buf.nodes.push(this.tree);
			buf.content.push(buf.nodes.length - 1, this.from + offset, this.to + offset, -1);
		}
		toTree() {
			return this.tree;
		}
	};
	EmphasisUnderscore = {
		resolve: "Emphasis",
		mark: "EmphasisMark"
	};
	EmphasisAsterisk = {
		resolve: "Emphasis",
		mark: "EmphasisMark"
	};
	LinkStart = {};
	ImageStart = {};
	InlineDelimiter = class {
		constructor(type, from, to, side, size = to - from) {
			this.type = type;
			this.from = from;
			this.to = to;
			this.side = side;
			this.size = size;
		}
	};
	Escapable = "!\"#$%&'()*+,-./:;<=>?@[\\]^_`{|}~";
	Punctuation = /[!"#$%&'()*+,\-.\/:;<=>?@\[\\\]^_`{|}~\xA1\u2010-\u2027]/;
	try {
		Punctuation = new RegExp("[\\p{S}|\\p{P}]", "u");
	} catch (_) {}
	DefaultInline = {
		Escape(cx, next, start) {
			if (next != 92 || start == cx.end - 1) return -1;
			let escaped = cx.char(start + 1);
			for (let i = 0; i < 32; i++) if (Escapable.charCodeAt(i) == escaped) return cx.append(elt(Type.Escape, start, start + 2));
			return -1;
		},
		Entity(cx, next, start) {
			if (next != 38) return -1;
			let m = /^(?:#\d+|#x[a-f\d]+|\w+);/i.exec(cx.slice(start + 1, start + 31));
			return m ? cx.append(elt(Type.Entity, start, start + 1 + m[0].length)) : -1;
		},
		InlineCode(cx, next, start) {
			if (next != 96 || start && cx.char(start - 1) == 96) return -1;
			let pos = start + 1;
			while (pos < cx.end && cx.char(pos) == 96) pos++;
			let size = pos - start, curSize = 0;
			for (; pos < cx.end; pos++) if (cx.char(pos) == 96) {
				curSize++;
				if (curSize == size && cx.char(pos + 1) != 96) return cx.append(elt(Type.InlineCode, start, pos + 1, [elt(Type.CodeMark, start, start + size), elt(Type.CodeMark, pos + 1 - size, pos + 1)]));
			} else curSize = 0;
			return -1;
		},
		HTMLTag(cx, next, start) {
			if (next != 60 || start == cx.end - 1) return -1;
			let after = cx.slice(start + 1, cx.end);
			let url = /^(?:[a-z][-\w+.]+:[^\s>]+|[a-z\d.!#$%&'*+/=?^_`{|}~-]+@[a-z\d](?:[a-z\d-]{0,61}[a-z\d])?(?:\.[a-z\d](?:[a-z\d-]{0,61}[a-z\d])?)*)>/i.exec(after);
			if (url) return cx.append(elt(Type.Autolink, start, start + 1 + url[0].length, [
				elt(Type.LinkMark, start, start + 1),
				elt(Type.URL, start + 1, start + url[0].length),
				elt(Type.LinkMark, start + url[0].length, start + 1 + url[0].length)
			]));
			let comment = /^!--(?:-?>|[^]*?-->)/.exec(after);
			if (comment) return cx.append(elt(Type.Comment, start, start + 1 + comment[0].length));
			let procInst = /^\?[^]*?\?>/.exec(after);
			if (procInst) return cx.append(elt(Type.ProcessingInstruction, start, start + 1 + procInst[0].length));
			let m = /^(?:![A-Z][^]*?>|!\[CDATA\[[^]*?\]\]>|\/[a-zA-Z][\w-]*\s*>|[a-zA-Z][\w-]*(\s+[a-zA-Z:_][\w-.:]*(?:\s*=\s*(?:[^\s"'=<>`]+|'[^']*'|"[^"]*"))?)*\s*\/?>)/.exec(after);
			if (!m) return -1;
			return cx.append(elt(Type.HTMLTag, start, start + 1 + m[0].length));
		},
		Emphasis(cx, next, start) {
			if (next != 95 && next != 42) return -1;
			let pos = start + 1;
			while (cx.char(pos) == next) pos++;
			let before = cx.slice(start - 1, start), after = cx.slice(pos, pos + 1);
			let pBefore = Punctuation.test(before), pAfter = Punctuation.test(after);
			let sBefore = /\s|^$/.test(before), sAfter = /\s|^$/.test(after);
			let leftFlanking = !sAfter && (!pAfter || sBefore || pBefore);
			let rightFlanking = !sBefore && (!pBefore || sAfter || pAfter);
			let canOpen = leftFlanking && (next == 42 || !rightFlanking || pBefore);
			let canClose = rightFlanking && (next == 42 || !leftFlanking || pAfter);
			return cx.append(new InlineDelimiter(next == 95 ? EmphasisUnderscore : EmphasisAsterisk, start, pos, (canOpen ? 1 : 0) | (canClose ? 2 : 0)));
		},
		HardBreak(cx, next, start) {
			if (next == 92 && cx.char(start + 1) == 10) return cx.append(elt(Type.HardBreak, start, start + 2));
			if (next == 32) {
				let pos = start + 1;
				while (cx.char(pos) == 32) pos++;
				if (cx.char(pos) == 10 && pos >= start + 2) return cx.append(elt(Type.HardBreak, start, pos + 1));
			}
			return -1;
		},
		Link(cx, next, start) {
			return next == 91 ? cx.append(new InlineDelimiter(LinkStart, start, start + 1, 1)) : -1;
		},
		Image(cx, next, start) {
			return next == 33 && cx.char(start + 1) == 91 ? cx.append(new InlineDelimiter(ImageStart, start, start + 2, 1)) : -1;
		},
		LinkEnd(cx, next, start) {
			if (next != 93) return -1;
			for (let i = cx.parts.length - 1; i >= 0; i--) {
				let part = cx.parts[i];
				if (part instanceof InlineDelimiter && (part.type == LinkStart || part.type == ImageStart)) {
					if (!part.side || cx.skipSpace(part.to) == start && !/[(\[]/.test(cx.slice(start + 1, start + 2))) {
						cx.parts[i] = null;
						return -1;
					}
					let content = cx.takeContent(i);
					let link = cx.parts[i] = finishLink(cx, content, part.type == LinkStart ? Type.Link : Type.Image, part.from, start + 1);
					if (part.type == LinkStart) for (let j = 0; j < i; j++) {
						let p = cx.parts[j];
						if (p instanceof InlineDelimiter && p.type == LinkStart) p.side = 0;
					}
					return link.to;
				}
			}
			return -1;
		}
	};
	InlineContext = class {
		/**
		@internal
		*/
		constructor(parser, text, offset) {
			this.parser = parser;
			this.text = text;
			this.offset = offset;
			/**
			@internal
			*/
			this.parts = [];
		}
		/**
		Get the character code at the given (document-relative)
		position.
		*/
		char(pos) {
			return pos >= this.end ? -1 : this.text.charCodeAt(pos - this.offset);
		}
		/**
		The position of the end of this inline section.
		*/
		get end() {
			return this.offset + this.text.length;
		}
		/**
		Get a substring of this inline section. Again uses
		document-relative positions.
		*/
		slice(from, to) {
			return this.text.slice(from - this.offset, to - this.offset);
		}
		/**
		@internal
		*/
		append(elt) {
			this.parts.push(elt);
			return elt.to;
		}
		/**
		Add a [delimiter](#DelimiterType) at this given position. `open`
		and `close` indicate whether this delimiter is opening, closing,
		or both. Returns the end of the delimiter, for convenient
		returning from [parse functions](#InlineParser.parse).
		*/
		addDelimiter(type, from, to, open, close) {
			return this.append(new InlineDelimiter(type, from, to, (open ? 1 : 0) | (close ? 2 : 0)));
		}
		/**
		Returns true when there is an unmatched link or image opening
		token before the current position.
		*/
		get hasOpenLink() {
			for (let i = this.parts.length - 1; i >= 0; i--) {
				let part = this.parts[i];
				if (part instanceof InlineDelimiter && (part.type == LinkStart || part.type == ImageStart)) return true;
			}
			return false;
		}
		/**
		Add an inline element. Returns the end of the element.
		*/
		addElement(elt) {
			return this.append(elt);
		}
		/**
		Resolve markers between this.parts.length and from, wrapping matched markers in the
		appropriate node and updating the content of this.parts. @internal
		*/
		resolveMarkers(from) {
			for (let i = from; i < this.parts.length; i++) {
				let close = this.parts[i];
				if (!(close instanceof InlineDelimiter && close.type.resolve && close.side & 2)) continue;
				let emp = close.type == EmphasisUnderscore || close.type == EmphasisAsterisk;
				let closeSize = close.to - close.from;
				let open, j = i - 1;
				for (; j >= from; j--) {
					let part = this.parts[j];
					if (part instanceof InlineDelimiter && part.side & 1 && part.type == close.type && !(emp && (close.side & 1 || part.side & 2) && (part.size + close.size) % 3 == 0 && (part.size % 3 || close.size % 3))) {
						open = part;
						break;
					}
				}
				if (!open) continue;
				let type = close.type.resolve, content = [];
				let start = open.from, end = close.to;
				if (emp) {
					let size = Math.min(2, open.to - open.from, closeSize);
					start = open.to - size;
					end = close.from + size;
					type = size == 1 ? "Emphasis" : "StrongEmphasis";
				}
				if (open.type.mark) content.push(this.elt(open.type.mark, start, open.to));
				for (let k = j + 1; k < i; k++) {
					if (this.parts[k] instanceof Element$1) content.push(this.parts[k]);
					this.parts[k] = null;
				}
				if (close.type.mark) content.push(this.elt(close.type.mark, close.from, end));
				let element = this.elt(type, start, end, content);
				this.parts[j] = emp && open.from != start ? new InlineDelimiter(open.type, open.from, start, open.side, open.size) : null;
				if (this.parts[i] = emp && close.to != end ? new InlineDelimiter(close.type, end, close.to, close.side, close.size) : null) this.parts.splice(i, 0, element);
				else this.parts[i] = element;
			}
			let result = [];
			for (let i = from; i < this.parts.length; i++) {
				let part = this.parts[i];
				if (part instanceof Element$1) result.push(part);
			}
			return result;
		}
		/**
		Find an opening delimiter of the given type. Returns `null` if
		no delimiter is found, or an index that can be passed to
		[`takeContent`](#InlineContext.takeContent) otherwise.
		*/
		findOpeningDelimiter(type) {
			for (let i = this.parts.length - 1; i >= 0; i--) {
				let part = this.parts[i];
				if (part instanceof InlineDelimiter && part.type == type && part.side & 1) return i;
			}
			return null;
		}
		/**
		Remove all inline elements and delimiters starting from the
		given index (which you should get from
		[`findOpeningDelimiter`](#InlineContext.findOpeningDelimiter),
		resolve delimiters inside of them, and return them as an array
		of elements.
		*/
		takeContent(startIndex) {
			let content = this.resolveMarkers(startIndex);
			this.parts.length = startIndex;
			return content;
		}
		/**
		Return the delimiter at the given index. Mostly useful to get
		additional info out of a delimiter index returned by
		[`findOpeningDelimiter`](#InlineContext.findOpeningDelimiter).
		Returns null if there is no delimiter at this index.
		*/
		getDelimiterAt(index) {
			let part = this.parts[index];
			return part instanceof InlineDelimiter ? part : null;
		}
		/**
		Skip space after the given (document) position, returning either
		the position of the next non-space character or the end of the
		section.
		*/
		skipSpace(from) {
			return skipSpace(this.text, from - this.offset) + this.offset;
		}
		elt(type, from, to, children) {
			if (typeof type == "string") return elt(this.parser.getNodeType(type), from, to, children);
			return new TreeElement(type, from);
		}
	};
	/**
	The opening delimiter type used by the standard link parser.
	*/
	InlineContext.linkStart = LinkStart;
	/**
	Opening delimiter type used for standard images.
	*/
	InlineContext.imageStart = ImageStart;
	/**
	The delimiter type used for `*` emphasis notation.
	*/
	InlineContext.emphasisAsterisk = EmphasisAsterisk;
	/**
	Delimiter type for `_` emphasis notation.
	*/
	InlineContext.emphasisUnderscore = EmphasisUnderscore;
	NotLast = [
		Type.CodeBlock,
		Type.ListItem,
		Type.OrderedList,
		Type.BulletList
	];
	FragmentCursor$1 = class {
		constructor(fragments, input) {
			this.fragments = fragments;
			this.input = input;
			this.i = 0;
			this.fragment = null;
			this.fragmentEnd = -1;
			this.cursor = null;
			if (fragments.length) this.fragment = fragments[this.i++];
		}
		nextFragment() {
			this.fragment = this.i < this.fragments.length ? this.fragments[this.i++] : null;
			this.cursor = null;
			this.fragmentEnd = -1;
		}
		moveTo(pos, lineStart) {
			while (this.fragment && this.fragment.to <= pos) this.nextFragment();
			if (!this.fragment || this.fragment.from > (pos ? pos - 1 : 0)) return false;
			if (this.fragmentEnd < 0) this.fragmentEnd = this.fragment.openEnd ? findBlankLine(this.fragment.from, this.fragment.to, this.input) : this.fragment.to;
			let c = this.cursor;
			if (!c) {
				c = this.cursor = this.fragment.tree.cursor(IterMode.IncludeAnonymous | IterMode.IgnoreMounts);
				c.firstChild();
			}
			let rPos = pos + this.fragment.offset;
			while (c.to <= rPos) if (!c.parent()) return false;
			for (;;) {
				if (c.from >= rPos) return this.fragment.from <= lineStart;
				if (!c.childAfter(rPos)) return false;
			}
		}
		matches(hash) {
			let tree = this.cursor.tree;
			while (tree && tree.type.isAnonymous && tree.children[0] instanceof Tree) tree = tree.children[0];
			return tree && tree.prop(NodeProp.contextHash) == hash;
		}
		takeNodes(cx) {
			let cur = this.cursor, off = this.fragment.offset, fragEnd = this.fragmentEnd - (this.fragment.openEnd ? 1 : 0);
			let start = cx.absoluteLineStart, end = start, blockI = cx.block.children.length;
			let maxAnonSize = cx.lineStart - cx.block.from >> 2;
			let prevEnd = end, prevI = blockI;
			scan: for (;;) {
				if (cur.to - off > Math.min(fragEnd, cx.to) || cur.type.isAnonymous && cur.tree && (cur.to - cur.from > maxAnonSize || !canStopAfterLastChild(cur.tree))) {
					if (cur.type.isAnonymous && cur.firstChild()) continue;
					break;
				}
				let pos = toRelative(cur.from - off, cx.ranges);
				if (cur.to - off <= cx.ranges[cx.rangeI].to) cx.addNode(cur.tree, pos);
				else {
					let dummy = new Tree(cx.parser.nodeSet.types[Type.Paragraph], [], [], 0, cx.block.hashProp);
					cx.reusePlaceholders.set(dummy, cur.tree);
					cx.addNode(dummy, pos);
				}
				if (cur.type.isAnonymous || cur.type.is("Block")) {
					if (cur.type.isAnonymous || NotLast.indexOf(cur.type.id) < 0) {
						end = prevEnd = cur.to - off;
						blockI = prevI = cx.block.children.length;
					} else {
						end = prevEnd;
						blockI = prevI;
						if (cur.type.id == Type.ListItem) {
							prevEnd = cur.to - off;
							prevI = cx.block.children.length;
						}
					}
				}
				for (;;) {
					if (cur.nextSibling()) continue scan;
					if (!cur.parent() || !cur.type.isAnonymous) break scan;
				}
			}
			while (cx.block.children.length > blockI) {
				cx.block.children.pop();
				cx.block.positions.pop();
			}
			return end - start;
		}
	};
	markdownHighlighting = styleTags({
		"Blockquote/...": tags$1.quote,
		HorizontalRule: tags$1.contentSeparator,
		"ATXHeading1/... SetextHeading1/...": tags$1.heading1,
		"ATXHeading2/... SetextHeading2/...": tags$1.heading2,
		"ATXHeading3/...": tags$1.heading3,
		"ATXHeading4/...": tags$1.heading4,
		"ATXHeading5/...": tags$1.heading5,
		"ATXHeading6/...": tags$1.heading6,
		"Comment CommentBlock": tags$1.comment,
		Escape: tags$1.escape,
		Entity: tags$1.character,
		"Emphasis/...": tags$1.emphasis,
		"StrongEmphasis/...": tags$1.strong,
		"Link/... Image/...": tags$1.link,
		"OrderedList/... BulletList/...": tags$1.list,
		"BlockQuote/...": tags$1.quote,
		"InlineCode CodeText": tags$1.monospace,
		"URL Autolink": tags$1.url,
		"HeaderMark HardBreak QuoteMark ListMark LinkMark EmphasisMark CodeMark": tags$1.processingInstruction,
		"CodeInfo LinkLabel": tags$1.labelName,
		LinkTitle: tags$1.string,
		Paragraph: tags$1.content
	});
	parser$4 = new MarkdownParser(new NodeSet(nodeTypes).extend(markdownHighlighting), Object.keys(DefaultBlockParsers).map((n) => DefaultBlockParsers[n]), Object.keys(DefaultBlockParsers).map((n) => DefaultLeafBlocks[n]), Object.keys(DefaultBlockParsers), DefaultEndLeaf, DefaultSkipMarkup, Object.keys(DefaultInline).map((n) => DefaultInline[n]), Object.keys(DefaultInline), []);
	StrikethroughDelim = {
		resolve: "Strikethrough",
		mark: "StrikethroughMark"
	};
	Strikethrough = {
		defineNodes: [{
			name: "Strikethrough",
			style: { "Strikethrough/...": tags$1.strikethrough }
		}, {
			name: "StrikethroughMark",
			style: tags$1.processingInstruction
		}],
		parseInline: [{
			name: "Strikethrough",
			parse(cx, next, pos) {
				if (next != 126 || cx.char(pos + 1) != 126 || cx.char(pos + 2) == 126) return -1;
				let before = cx.slice(pos - 1, pos), after = cx.slice(pos + 2, pos + 3);
				let sBefore = /\s|^$/.test(before), sAfter = /\s|^$/.test(after);
				let pBefore = Punctuation.test(before), pAfter = Punctuation.test(after);
				return cx.addDelimiter(StrikethroughDelim, pos, pos + 2, !sAfter && (!pAfter || sBefore || pBefore), !sBefore && (!pBefore || sAfter || pAfter));
			},
			after: "Emphasis"
		}]
	};
	delimiterLine = /^(?:\s*>)*(?:\s*\|)?(\s*:?-+:?\s*\|)+(\s*:?-+:?\s*)?$/;
	TableParser = class {
		constructor() {
			this.rows = null;
		}
		nextLine(cx, line, leaf) {
			if (this.rows == null) {
				this.rows = false;
				let lineText;
				if ((line.next == 45 || line.next == 58 || line.next == 124) && delimiterLine.test(lineText = line.text.slice(line.pos))) {
					let firstRow = [];
					if (parseRow(cx, leaf.content, 0, firstRow, leaf.start) == parseRow(cx, lineText, 0)) this.rows = [cx.elt("TableHeader", leaf.start, leaf.start + leaf.content.length, firstRow), cx.elt("TableDelimiter", cx.lineStart + line.pos, cx.lineStart + line.text.length)];
				}
			} else if (this.rows) {
				let content = [];
				parseRow(cx, line.text, line.pos, content, cx.lineStart);
				this.rows.push(cx.elt("TableRow", cx.lineStart + line.pos, cx.lineStart + line.text.length, content));
			}
			return false;
		}
		finish(cx, leaf) {
			if (!this.rows) return false;
			cx.addLeafElement(leaf, cx.elt("Table", leaf.start, leaf.start + leaf.content.length, this.rows));
			return true;
		}
	};
	Table = {
		defineNodes: [
			{
				name: "Table",
				block: true
			},
			{
				name: "TableHeader",
				style: { "TableHeader/...": tags$1.heading }
			},
			"TableRow",
			{
				name: "TableCell",
				style: tags$1.content
			},
			{
				name: "TableDelimiter",
				style: tags$1.processingInstruction
			}
		],
		parseBlock: [{
			name: "Table",
			leaf(_, leaf) {
				return hasPipe(leaf.content, 0) ? new TableParser() : null;
			},
			endLeaf(cx, line, leaf) {
				if (leaf.parsers.some((p) => p instanceof TableParser) || !hasPipe(line.text, line.basePos)) return false;
				let next = cx.peekLine();
				return delimiterLine.test(next) && parseRow(cx, line.text, line.basePos) == parseRow(cx, next, line.basePos);
			},
			before: "SetextHeading"
		}]
	};
	TaskParser = class {
		nextLine() {
			return false;
		}
		finish(cx, leaf) {
			cx.addLeafElement(leaf, cx.elt("Task", leaf.start, leaf.start + leaf.content.length, [cx.elt("TaskMarker", leaf.start, leaf.start + 3), ...cx.parser.parseInline(leaf.content.slice(3), leaf.start + 3)]));
			return true;
		}
	};
	TaskList = {
		defineNodes: [{
			name: "Task",
			block: true,
			style: tags$1.list
		}, {
			name: "TaskMarker",
			style: tags$1.atom
		}],
		parseBlock: [{
			name: "TaskList",
			leaf(cx, leaf) {
				return /^\[[ xX]\][ \t]/.test(leaf.content) && cx.parentType().name == "ListItem" ? new TaskParser() : null;
			},
			after: "SetextHeading"
		}]
	};
	autolinkRE = /(www\.)|(https?:\/\/)|([\w.+-]{1,100}@)|(mailto:|xmpp:)/gy;
	urlRE = /[\w-]+(\.[\w-]+)+(:\d+)?(\/[^\s<]*)?/gy;
	lastTwoDomainWords = /[\w-]+\.[\w-]+($|[/:])/;
	emailRE = /[\w.+-]+@[\w-]+(\.[\w.-]+)+/gy;
	xmppResourceRE = /\/[a-zA-Z\d@.]+/gy;
	Autolink = { parseInline: [{
		name: "Autolink",
		parse(cx, next, absPos) {
			let pos = absPos - cx.offset;
			if (pos && /\w/.test(cx.text[pos - 1])) return -1;
			autolinkRE.lastIndex = pos;
			let m = autolinkRE.exec(cx.text), end = -1;
			if (!m) return -1;
			if (m[1] || m[2]) {
				end = autolinkURLEnd(cx.text, pos + m[0].length);
				if (end > -1 && cx.hasOpenLink) end = pos + /([^\[\]]|\[[^\]]*\])*/.exec(cx.text.slice(pos, end))[0].length;
			} else if (m[3]) end = autolinkEmailEnd(cx.text, pos);
			else {
				end = autolinkEmailEnd(cx.text, pos + m[0].length);
				if (end > -1 && m[0] == "xmpp:") {
					xmppResourceRE.lastIndex = end;
					m = xmppResourceRE.exec(cx.text);
					if (m) end = m.index + m[0].length;
				}
			}
			if (end < 0) return -1;
			cx.addElement(cx.elt("URL", absPos, end + cx.offset));
			return end + cx.offset;
		}
	}] };
	GFM = [
		Table,
		TaskList,
		Strikethrough,
		Autolink
	];
	Superscript = {
		defineNodes: [{
			name: "Superscript",
			style: tags$1.special(tags$1.content)
		}, {
			name: "SuperscriptMark",
			style: tags$1.processingInstruction
		}],
		parseInline: [{
			name: "Superscript",
			parse: parseSubSuper(94, "Superscript", "SuperscriptMark")
		}]
	};
	Subscript = {
		defineNodes: [{
			name: "Subscript",
			style: tags$1.special(tags$1.content)
		}, {
			name: "SubscriptMark",
			style: tags$1.processingInstruction
		}],
		parseInline: [{
			name: "Subscript",
			parse: parseSubSuper(126, "Subscript", "SubscriptMark")
		}]
	};
	Emoji = {
		defineNodes: [{
			name: "Emoji",
			style: tags$1.character
		}],
		parseInline: [{
			name: "Emoji",
			parse(cx, next, pos) {
				let match;
				if (next != 58 || !(match = /^[a-zA-Z_0-9]+:/.exec(cx.slice(pos + 1, cx.end)))) return -1;
				return cx.addElement(cx.elt("Emoji", pos, pos + 1 + match[0].length));
			}
		}]
	};
}));

// ../../../CoreEditor/src/common/utils.ts
init_dist$3();
const isChrome = /Chrome/.test(navigator.userAgent);
const isReleaseMode = typeof window.webkit?.messageHandlers === "object";
/**
* Try to get the current editor.
*
* Returns null when `window.editor` is either the host `<div id="editor">`
* (named element reference on Window, browser quirks),
* or before an EditorView is assigned to it.
*/
function tryGetEditor() {
	const editor = window.editor;
	if (typeof editor?.dispatch === "function") return editor;
	return null;
}
function almostEqual(a, b) {
	return Math.abs(a - b) < .001;
}
function getViewportScale() {
	return window.visualViewport?.scale ?? document.documentElement.clientWidth / window.innerWidth;
}

// ../../../CoreEditor/src/common/store.ts
const globalState = {
	colors: void 0,
	contextMenuOpenTime: 0,
	gutterHovered: false,
	hasModalSheet: false
};

// ../../../CoreEditor/src/modules/lines/index.ts
function linesWithRange(from, to) {
	const doc = window.editor.state.doc;
	const lines = [];
	const start = doc.lineAt(from).number;
	const end = doc.lineAt(to).number;
	for (let ln = start; ln <= end; ++ln) lines.push(doc.line(ln));
	return lines;
}
function getVisibleLines() {
	return window.editor.visibleRanges.map(({ from, to }) => linesWithRange(from, to)).flat();
}
function getLineElement(pos) {
	let node = window.editor.domAtPos(pos).node;
	while (node && !(node instanceof HTMLElement && node.classList.contains("cm-line"))) node = node.parentNode;
	return node;
}
const canvas$1 = document.createElement("canvas");

// ../../../CoreEditor/src/styling/helper.ts
init_dist$7();
init_dist$9();
function optionalVariableStyles(variables) {
	const tokenStyles = {};
	const ancestorStyles = {};
	for (const [selector, properties] of Object.entries(variables)) {
		const declarations = {};
		for (const [property, variable] of Object.entries(properties)) {
			declarations[property] = `var(${variable}, revert-rule)`;
			const query = ancestorStyles[`@container style(${variable})`] ??= {};
			query[selector] = { [property]: `var(${variable})` };
		}
		tokenStyles[selector] = declarations;
	}
	return {
		"@supports (color: revert-rule)": tokenStyles,
		"@supports not (color: revert-rule)": ancestorStyles
	};
}
function createBlockPlugin(builder, eventHandlers) {
	return ViewPlugin.fromClass(class {}, {
		provide: () => EditorView.blockWrappers.of((editor) => {
			window.editor = editor;
			try {
				return builder();
			} catch (error) {
				console.error(error);
				return RangeSet.empty;
			}
		}),
		eventHandlers
	});
}
function createDecoPlugin(builder, eventHandlers) {
	return ViewPlugin.fromClass(class {}, {
		provide: () => EditorView.decorations.of((editor) => {
			window.editor = editor;
			try {
				return builder();
			} catch (error) {
				console.error(error);
				return Decoration.none;
			}
		}),
		eventHandlers
	});
}
/**
* Get line deco ranges for a text range, which can be multiple lines.
*/
function lineDecoRanges(from, to, className, attributes) {
	const doc = window.editor.state.doc;
	const decos = [];
	const start = doc.lineAt(from).number;
	const end = doc.lineAt(to).number;
	for (let index = start; index <= end; ++index) {
		const line = doc.line(index);
		const deco = Decoration.line({
			class: className,
			attributes
		});
		decos.push(deco.range(line.from, line.from));
	}
	return decos;
}
/**
* Returns a css style in { 'color': foo, 'text-shadow': bar } format from a css string like "color: foo; text-shadow: bar".
*
* Note that, the input string must exactly follow the format, this is not an error-tolerant approach.
*/
function shadowableTextColor(input) {
	if (!input.includes("; ")) return {
		"color": input,
		"text-shadow": "none"
	};
	return input.split("; ").reduce((acc, cur) => {
		const parts = cur.split(": ");
		acc[parts[0]] = parts[1];
		return acc;
	}, {});
}
function adjustAlpha(color, alpha) {
	const match = color.match(/^#([0-9a-f]{3,4}|[0-9a-f]{6}|[0-9a-f]{8})$/i);
	if (match === null) return `color-mix(in srgb, ${color} ${alpha * 100}%, transparent)`;
	let hex = match[1];
	if (hex.length <= 4) hex = [...hex].map((value) => value.repeat(2)).join("");
	const rgb = hex.slice(0, 6);
	const existingAlpha = hex.length === 8 ? parseInt(hex.slice(6), 16) / 255 : 1;
	return `#${rgb}${Math.round(existingAlpha * alpha * 255).toString(16).padStart(2, "0")}`;
}
function createPreviewButtonImage(color) {
	const strokeColor = encodeURIComponent(color);
	const strokeWidth = "1.5";
	return `url('data:image/svg+xml,<svg viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg"><path d="M2.42012 12.7132C2.28394 12.4975 2.21584 12.3897 2.17772 12.2234C2.14909 12.0985 2.14909 11.9015 2.17772 11.7766C2.21584 11.6103 2.28394 11.5025 2.42012 11.2868C3.54553 9.50484 6.8954 5 12.0004 5C17.1054 5 20.4553 9.50484 21.5807 11.2868C21.7169 11.5025 21.785 11.6103 21.8231 11.7766C21.8517 11.9015 21.8517 12.0985 21.8231 12.2234C21.785 12.3897 21.7169 12.4975 21.5807 12.7132C20.4553 14.4952 17.1054 19 12.0004 19C6.8954 19 3.54553 14.4952 2.42012 12.7132Z" stroke="${strokeColor}" stroke-width="${strokeWidth}"/><path d="M12.0004 15C13.6573 15 15.0004 13.6569 15.0004 12C15.0004 10.3431 13.6573 9 12.0004 9C10.3435 9 9.0004 10.3431 9.0004 12C9.0004 13.6569 10.3435 15 12.0004 15Z" stroke="${strokeColor}" stroke-width="${strokeWidth}"/></svg>')`;
}

// ../../../CoreEditor/src/styling/builder.ts
init_dist$6();
const listMark = Tag$1.define();
const tableMark = Tag$1.define(listMark);
const tags = {
	...tags$1,
	inlineCode: Tag$1.define(),
	codeInfo: Tag$1.define(),
	codeMark: Tag$1.define(),
	listMark,
	tableMark,
	quoteMark: Tag$1.define(),
	linkMark: Tag$1.define(),
	linkDefinition: Tag$1.define(),
	setextHeading1: Tag$1.define(),
	setextHeading2: Tag$1.define()
};
const sharedStyles = {
	"& > .cm-scroller > .cm-content": {
		paddingTop: "2px",
		paddingRight: "12px",
		paddingBottom: "var(--typewriter-bottom-padding, 50vh)"
	},
	".cm-content": { caretColor: "transparent" },
	".cm-cursor, .cm-dropCursor": {
		borderLeftWidth: "2px",
		borderRadius: "1px"
	},
	"&.cm-focused > .cm-scroller > .cm-cursorLayer": { animation: "cm-blink infinite" },
	"@keyframes cm-blink": {
		"40%, 90%": { opacity: 1 },
		"60%, 70%": { opacity: 0 }
	},
	"@keyframes cm-blink2": {
		"40%, 90%": { opacity: 1 },
		"60%, 70%": { opacity: 0 }
	},
	".cm-foldGutter": {
		padding: "0 4px",
		color: "transparent",
		transition: "color 0s",
		transitionDelay: "0s"
	},
	".cm-foldGutter, .cm-foldPlaceholder": {
		fontFamily: "Menlo, monospace !important",
		transform: "translateY(-0.1em)"
	},
	".cm-foldPlaceholder": {
		margin: "0 4px",
		padding: "0 4px",
		borderRadius: "3px",
		border: "none"
	},
	".cm-gutters": {
		borderRight: "none",
		fontFamily: "ui-monospace, monospace"
	},
	".cm-activeLineGutter": { backgroundColor: "inherit" },
	".cm-snippetFieldPosition": { borderLeft: "none" },
	".cm-tooltip-autocomplete": {
		overflow: "auto",
		marginTop: "5px",
		borderRadius: "8px",
		maxWidth: "1280px"
	},
	".cm-tooltip-autocomplete ul": {
		maxHeight: "var(--tooltip-completion-max-height) !important",
		padding: "4px !important"
	},
	".cm-tooltip-autocomplete ul li": {
		padding: "4px !important",
		lineHeight: "1.2 !important"
	},
	".cm-visibleTab": (() => {
		const prefix = isChrome ? "-webkit-mask" : "mask";
		const attributes = {};
		attributes[`${prefix}-image`] = "url('data:image/svg+xml,<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"200\" height=\"20\"><path stroke=\"%23888\" stroke-width=\"1.2\" fill=\"none\" stroke-linecap=\"round\" stroke-linejoin=\"round\" d=\"M190.5 5l6 5m-6 5l6-5M1 10h195\"/></svg>')";
		attributes[`${prefix}-size`] = "auto 100%";
		attributes[`${prefix}-position`] = "right 90%";
		attributes[`${prefix}-repeat`] = "no-repeat";
		return attributes;
	})(),
	".cm-visibleSpace::before, .cm-visibleLineBreak::before": {
		content: "attr(content)",
		position: "absolute",
		pointerEvents: "none"
	},
	".cm-md-monospace, .cm-md-monospace *, .cm-md-codeBlock *, .cm-md-table *": { fontFamily: "var(--markedit-monospace-font-family, ui-monospace, monospace)" },
	".cm-md-inlineCodeStart": {
		borderTopLeftRadius: "3px",
		borderBottomLeftRadius: "3px"
	},
	".cm-md-inlineCodeEnd": {
		borderTopRightRadius: "3px",
		borderBottomRightRadius: "3px"
	},
	".cm-md-tableMark": { fontWeight: "500" }
};
const sharedHighlights = [
	{
		tag: tags.strong,
		fontWeight: "bolder"
	},
	{
		tag: [tags.emphasis, tags.quote],
		fontStyle: "italic"
	},
	{
		tag: tags.strikethrough,
		textDecoration: "line-through"
	},
	{
		tag: tags.link,
		textDecoration: "underline"
	},
	{
		tag: tags.monospace,
		fontFamily: "var(--markedit-monospace-font-family, ui-monospace, monospace)"
	}
];

// ../../../CoreEditor/src/styling/themes/colors.ts
const lightBase = {
	red: "#82071e",
	green: "#116329",
	gray1: "#8e8e93",
	gray2: "#aeaeb2",
	gray3: "#c7c7cc",
	gray4: "#d1d1d6",
	gray5: "#e5e5ea",
	gray6: "#f2f2f7"
};
const darkBase = {
	red: "#ffa198",
	green: "#7ee787",
	gray1: "#8e8e93",
	gray2: "#636366",
	gray3: "#48484a",
	gray4: "#3a3a3c",
	gray5: "#2c2c2e",
	gray6: "#1c1c1e"
};

// ../../../CoreEditor/src/styling/themes/github-light.ts
const colors$12 = {
	accent: "#0550ae",
	text: "#1f2328",
	comment: "#6e7781",
	background: "#ffffff",
	caret: "#0969da",
	selection: "#add6ff",
	activeLine: "#eaeef280",
	matchingBracket: "#4ac26b40",
	lineNumber: "#8c959f",
	searchMatch: "#fae17d80",
	selectionHighlight: "#4ac26b40",
	visibleSpace: "#afb8c1",
	lighterBackground: "#6e77811a",
	bracketBorder: "#4ac26b99"
};

// ../../../CoreEditor/src/styling/themes/github-dark.ts
const colors$11 = {
	accent: "#79c0ff",
	text: "#e6edf3",
	comment: "#8b949e",
	background: "#0d1117",
	caret: "#2f81f7",
	selection: "#264f78",
	activeLine: "#6e76811a",
	matchingBracket: "#3fb95040",
	lineNumber: "#6e7681",
	searchMatch: "#f2cc6080",
	selectionHighlight: "#3fb95040",
	visibleSpace: "#484f58",
	lighterBackground: "#6e76811a",
	bracketBorder: "#3fb95099"
};

// ../../../CoreEditor/src/styling/themes/xcode-light.ts
const palette$8 = {
	text: "#000000",
	brown: "#815f03"
};
const colors$10 = {
	accent: "#0b4f79",
	text: palette$8.text,
	comment: "#5d6c79",
	background: "#ffffff",
	caret: palette$8.text,
	selection: "#a4cdff",
	activeLine: "#e8f2ff",
	matchingBracket: "#326d7440",
	lineNumber: "#a6a6a6",
	searchMatch: "#e4e4e4",
	selectionHighlight: "#e9eef9",
	visibleSpace: "#cccccc",
	lighterBackground: "#cccccc4c"
};

// ../../../CoreEditor/src/styling/themes/xcode-dark.ts
const palette$7 = {
	text: "#ffffffd9",
	brown: "#bf8555"
};
const colors$9 = {
	accent: "#5dd8ff",
	text: palette$7.text,
	comment: "#6c7986",
	background: "#1f1f24",
	caret: palette$7.text,
	selection: "#515b70",
	activeLine: "#23252b",
	matchingBracket: "#67b7a440",
	lineNumber: "#747478",
	searchMatch: "#545558",
	selectionHighlight: "#4d5465",
	visibleSpace: "#888888",
	lighterBackground: "#88888840"
};

// ../../../CoreEditor/src/styling/themes/dracula.ts
const palette$6 = {
	yellow: "#f1fa8c",
	gold: "#ffb86c",
	gray: "#6272a4"
};
const colors$8 = {
	accent: "#bd93f9",
	text: "#f8f8f2",
	comment: palette$6.gray,
	background: "#282a36",
	caret: "#aeafad",
	selection: "#44475a",
	activeLine: "#0000",
	matchingBracket: "#263032",
	lineNumber: palette$6.gray,
	searchMatch: "#ffffff40",
	selectionHighlight: "#424450",
	visibleSpace: "#ffffff1a",
	lighterBackground: "#ffffff0d",
	lineBorder: "#454759",
	bracketBorder: "#888888"
};

// ../../../CoreEditor/src/styling/themes/cobalt.ts
const palette$5 = {
	accent: "#ffc600",
	cyan: "#9effff"
};
const colors$7 = {
	accent: palette$5.accent,
	text: "#e1efff",
	comment: "#0088ff",
	background: "#193549",
	caret: palette$5.accent,
	selection: "#0050A4",
	activeLine: "#1F4662",
	matchingBracket: "#0d3a58",
	lineNumber: "#aaaaaa",
	searchMatch: "#cad40f66",
	selectionHighlight: "#0050a480",
	visibleSpace: "#ffffff52",
	lighterBackground: "#ffffff1a",
	lineBorder: "#234e6d",
	bracketBorder: "#ffc60080"
};

// ../../../CoreEditor/src/styling/themes/minimal-light.ts
const colors$6 = {
	accent: { accent: "#000000" }.accent,
	text: darkBase.gray4,
	comment: darkBase.gray1,
	background: "#ffffff",
	caret: "#007aff",
	lineNumber: lightBase.gray1,
	matchingBracket: lightBase.gray3,
	selection: lightBase.gray4,
	activeLine: colors$12.activeLine,
	searchMatch: colors$12.searchMatch,
	selectionHighlight: colors$12.selectionHighlight,
	visibleSpace: colors$12.visibleSpace,
	lighterBackground: colors$12.lighterBackground
};

// ../../../CoreEditor/src/styling/themes/minimal-dark.ts
const colors$5 = {
	accent: { accent: "#ffffff" }.accent,
	text: lightBase.gray4,
	comment: lightBase.gray1,
	background: "#1e1e1e",
	caret: "#007aff",
	lineNumber: darkBase.gray1,
	matchingBracket: darkBase.gray3,
	selection: darkBase.gray4,
	activeLine: colors$11.activeLine,
	searchMatch: colors$11.searchMatch,
	selectionHighlight: colors$11.selectionHighlight,
	visibleSpace: colors$11.visibleSpace,
	lighterBackground: colors$11.lighterBackground
};

// ../../../CoreEditor/src/styling/themes/synthwave84.ts
const palette$4 = {
	orange: "#f97e72",
	yellow: "#f4eee4",
	green: "#72f1b8",
	blue: "#2fe2f9"
};
const colors$4 = {
	accent: "color: #f92aad; text-shadow: 0 0 2px #100c0f, 0 0 5px #dc078e33, 0 0 10px #fff3",
	text: "#f0eff1",
	comment: "#848bbd",
	background: "#262335",
	caret: palette$4.orange,
	selection: "#ffffff20",
	activeLine: "#0000",
	matchingBracket: "#34294f66",
	lineNumber: "#ffffff73",
	searchMatch: "#d18616bb",
	selectionHighlight: "#ffffff20",
	visibleSpace: "#444351",
	lighterBackground: "#44435166",
	lineBorder: "#7059ab66",
	bracketBorder: "#495495"
};
const glows = {
	yellow: shadowableTextColor(`color: ${palette$4.yellow}; text-shadow: 0 0 2px #393a33, 0 0 8px #f39f0575, 0 0 2px #f39f0575`),
	green: shadowableTextColor(`color: ${palette$4.green}; text-shadow: 0 0 2px #100c0f, 0 0 10px #257c5575, 0 0 35px #21272475`),
	blue: shadowableTextColor("color: #fdfdfd; text-shadow: 0 0 2px #001716, 0 0 3px #03edf975, 0 0 5px #03edf975, 0 0 8px #03edf975"),
	red: shadowableTextColor("color: #fff5f6; text-shadow: 0 0 2px #000, 0 0 10px #fc1f2c75, 0 0 5px #fc1f2c75, 0 0 25px #fc1f2c75")
};

// ../../../CoreEditor/src/styling/themes/rose-pine-dawn.ts
const palette$3 = {
	lightGray: "#9893a5",
	darkGray: "#797593"
};
const colors$3 = {
	accent: "#56949f",
	text: "#575279",
	comment: palette$3.lightGray,
	background: "#faf4ed",
	caret: palette$3.lightGray,
	selection: "#6e6a8640",
	activeLine: "#6e6a860d",
	matchingBracket: "#0000",
	lineNumber: palette$3.darkGray,
	searchMatch: "#6e6a864c",
	selectionHighlight: "#6e6a864c",
	visibleSpace: palette$3.lightGray,
	lighterBackground: adjustAlpha(palette$3.lightGray, .15),
	bracketBorder: palette$3.darkGray
};

// ../../../CoreEditor/src/styling/themes/rose-pine.ts
const palette$2 = {
	lightGray: "#6e6a86",
	darkGray: "#908caa"
};
const colors$2 = {
	accent: "#9ccfd8",
	text: "#e0def4",
	comment: palette$2.lightGray,
	background: "#191724",
	caret: palette$2.lightGray,
	selection: "#6e6a8666",
	activeLine: "#6e6a861a",
	matchingBracket: "#0000",
	lineNumber: palette$2.darkGray,
	searchMatch: "#6e6a8666",
	selectionHighlight: "#6e6a8666",
	visibleSpace: palette$2.lightGray,
	lighterBackground: adjustAlpha(palette$2.lightGray, .4),
	bracketBorder: palette$2.darkGray
};

// ../../../CoreEditor/src/styling/themes/solarized-light.ts
const palette$1 = {
	gray: "#eee8d5",
	grass: "#859900"
};
const colors$1 = {
	accent: "#268bd2",
	text: "#586e75",
	comment: "#93a1a1",
	background: "#fdf6e3",
	caret: "#586e75",
	selection: palette$1.gray,
	activeLine: palette$1.gray,
	matchingBracket: "#d9dac1",
	lineNumber: "#9ca8a6",
	searchMatch: "#f4c09d",
	selectionHighlight: "#f4c09d80",
	visibleSpace: "#586e7580",
	lighterBackground: "#586e751a",
	bracketBorder: "#b9b9b9"
};

// ../../../CoreEditor/src/styling/themes/solarized-dark.ts
const palette = {
	gray: "#073642",
	grass: "#859900"
};
const colors = {
	accent: "#268bd2",
	text: "#93a1a1",
	comment: "#657b83",
	background: "#002b36",
	caret: "#93a1a1",
	selection: palette.gray,
	activeLine: palette.gray,
	matchingBracket: "#083d3d",
	lineNumber: "#566c74",
	searchMatch: "#584032",
	selectionHighlight: "#005a6faa",
	visibleSpace: "#93a1a180",
	lighterBackground: "#93a1a11a",
	bracketBorder: "#888888"
};

// ../../../../../../..node_modules/@lezer/lr/dist/index.js
function decodeArray(input, Type = Uint16Array) {
	if (typeof input != "string") return input;
	let array = null;
	for (let pos = 0, out = 0; pos < input.length;) {
		let value = 0;
		for (;;) {
			let next = input.charCodeAt(pos++), stop = false;
			if (next == 126) {
				value = 65535;
				break;
			}
			if (next >= 92) next--;
			if (next >= 34) next--;
			let digit = next - 32;
			if (digit >= 46) {
				digit -= 46;
				stop = true;
			}
			value += digit;
			if (stop) break;
			value *= 46;
		}
		if (array) array[out++] = value;
		else array = new Type(value);
	}
	return array;
}
function readToken(data, input, stack, group, precTable, precOffset) {
	let state = 0, groupMask = 1 << group, { dialect } = stack.p.parser;
	scan: for (;;) {
		if ((groupMask & data[state]) == 0) break;
		let accEnd = data[state + 1];
		for (let i = state + 3; i < accEnd; i += 2) if ((data[i + 1] & groupMask) > 0) {
			let term = data[i];
			if (dialect.allows(term) && (input.token.value == -1 || input.token.value == term || overrides(term, input.token.value, precTable, precOffset))) {
				input.acceptToken(term);
				break;
			}
		}
		let next = input.next, low = 0, high = data[state + 2];
		if (input.next < 0 && high > low && data[accEnd + high * 3 - 3] == 65535) {
			state = data[accEnd + high * 3 - 1];
			continue scan;
		}
		for (; low < high;) {
			let mid = low + high >> 1;
			let index = accEnd + mid + (mid << 1);
			let from = data[index], to = data[index + 1] || 65536;
			if (next < from) high = mid;
			else if (next >= to) low = mid + 1;
			else {
				state = data[index + 2];
				input.advance();
				continue scan;
			}
		}
		break;
	}
}
function findOffset(data, start, term) {
	for (let i = start, next; (next = data[i]) != 65535; i++) if (next == term) return i - start;
	return -1;
}
function overrides(token, prev, tableData, tableOffset) {
	let iPrev = findOffset(tableData, tableOffset, prev);
	return iPrev < 0 || findOffset(tableData, tableOffset, token) < iPrev;
}
function cutAt(tree, pos, side) {
	let cursor = tree.cursor(IterMode.IncludeAnonymous);
	cursor.moveTo(pos);
	for (;;) if (!(side < 0 ? cursor.childBefore(pos) : cursor.childAfter(pos))) for (;;) {
		if ((side < 0 ? cursor.to < pos : cursor.from > pos) && !cursor.type.isError) return side < 0 ? Math.max(0, Math.min(cursor.to - 1, pos - 25)) : Math.min(tree.length, Math.max(cursor.from + 1, pos + 25));
		if (side < 0 ? cursor.prevSibling() : cursor.nextSibling()) break;
		if (!cursor.parent()) return side < 0 ? 0 : tree.length;
	}
}
function pushStackDedup(stack, newStacks) {
	for (let i = 0; i < newStacks.length; i++) {
		let other = newStacks[i];
		if (other.pos == stack.pos && other.sameState(stack)) {
			if (newStacks[i].score < stack.score) newStacks[i] = stack;
			return;
		}
	}
	newStacks.push(stack);
}
function wrapContextOp(op) {
	if (!op) return id;
	if (op.length < 3) return op;
	return (context, arg, stack, input, pos) => op(context, arg, stack, input.reset(pos));
}
function pair$1(data, off) {
	return data[off] | data[off + 1] << 16;
}
function findFinished(stacks) {
	let best = null;
	for (let stack of stacks) {
		let stopped = stack.p.stoppedAt;
		if ((stack.pos == stack.p.stream.end || stopped != null && stack.pos > stopped) && stack.p.parser.stateFlag(stack.state, 2) && (!best || best.score < stack.score)) best = stack;
	}
	return best;
}
function getSpecializer(spec) {
	if (spec.external) {
		let mask = spec.extend ? 1 : 0;
		return (value, stack) => spec.external(value, stack) << 1 | mask;
	}
	return spec.get;
}
var Stack, StackContext, SimulatedStack, StackBufferCursor, CachedToken, nullToken, InputStream, TokenGroup, LocalTokenGroup, ExternalTokenizer, verbose, stackIDs, FragmentCursor, TokenCache, Parse, Dialect, id, ContextTracker, LRParser;
var init_dist$2 = __esmMin((() => {
	init_dist$8();
	Stack = class Stack {
		/**
		@internal
		*/
		constructor(p, stack, state, reducePos, pos, score, buffer, bufferBase, curContext, lookAhead = 0, parent) {
			this.p = p;
			this.stack = stack;
			this.state = state;
			this.reducePos = reducePos;
			this.pos = pos;
			this.score = score;
			this.buffer = buffer;
			this.bufferBase = bufferBase;
			this.curContext = curContext;
			this.lookAhead = lookAhead;
			this.parent = parent;
		}
		/**
		@internal
		*/
		toString() {
			return `[${this.stack.filter((_, i) => i % 3 == 0).concat(this.state)}]@${this.pos}${this.score ? "!" + this.score : ""}`;
		}
		/**
		@internal
		*/
		static start(p, state, pos = 0) {
			let cx = p.parser.context;
			return new Stack(p, [], state, pos, pos, 0, [], 0, cx ? new StackContext(cx, cx.start) : null, 0, null);
		}
		/**
		The stack's current [context](#lr.ContextTracker) value, if
		any. Its type will depend on the context tracker's type
		parameter, or it will be `null` if there is no context
		tracker.
		*/
		get context() {
			return this.curContext ? this.curContext.context : null;
		}
		/**
		@internal
		*/
		pushState(state, start) {
			this.stack.push(this.state, start, this.bufferBase + this.buffer.length);
			this.state = state;
		}
		/**
		@internal
		*/
		reduce(action) {
			var _a;
			let depth = action >> 19, type = action & 65535;
			let { parser } = this.p;
			let lookaheadRecord = this.reducePos < this.pos - 25 && this.setLookAhead(this.pos);
			let dPrec = parser.dynamicPrecedence(type);
			if (dPrec) this.score += dPrec;
			if (depth == 0) {
				if (type < parser.minRepeatTerm && this.reducePos < this.pos) this.reducePos = this.pos;
				this.pushState(parser.getGoto(this.state, type, true), this.reducePos);
				if (type < parser.minRepeatTerm) this.storeNode(type, this.reducePos, this.reducePos, lookaheadRecord ? 8 : 4, true);
				this.reduceContext(type, this.reducePos);
				return;
			}
			let base = this.stack.length - (depth - 1) * 3 - (action & 262144 ? 6 : 0);
			let start = base ? this.stack[base - 2] : this.p.ranges[0].from;
			if (type < parser.minRepeatTerm && start == this.reducePos && this.reducePos < this.pos) this.reducePos = this.pos;
			let size = this.reducePos - start;
			if (size >= 2e3 && !((_a = this.p.parser.nodeSet.types[type]) === null || _a === void 0 ? void 0 : _a.isAnonymous)) {
				if (start == this.p.lastBigReductionStart) {
					this.p.bigReductionCount++;
					this.p.lastBigReductionSize = size;
				} else if (this.p.lastBigReductionSize < size) {
					this.p.bigReductionCount = 1;
					this.p.lastBigReductionStart = start;
					this.p.lastBigReductionSize = size;
				}
			}
			let bufferBase = base ? this.stack[base - 1] : 0, count = this.bufferBase + this.buffer.length - bufferBase;
			if (type < parser.minRepeatTerm || action & 131072) {
				let pos = parser.stateFlag(this.state, 1) ? this.pos : this.reducePos;
				this.storeNode(type, start, pos, count + 4, true);
			}
			if (action & 262144) this.state = this.stack[base];
			else {
				let baseStateID = this.stack[base - 3];
				this.state = parser.getGoto(baseStateID, type, true);
			}
			while (this.stack.length > base) this.stack.pop();
			this.reduceContext(type, start);
		}
		/**
		@internal
		*/
		storeNode(term, start, end, size = 4, mustSink = false) {
			if (term == 0 && (!this.stack.length || this.stack[this.stack.length - 1] < this.buffer.length + this.bufferBase)) {
				let top = this.buffer.length;
				if (top > 0 && this.buffer[top - 4] == 0 && this.buffer[top - 1] > -1) {
					if (start == end) return;
					if (this.buffer[top - 2] >= start) {
						this.buffer[top - 2] = end;
						return;
					}
				}
			}
			if (!mustSink || this.pos == end) this.buffer.push(term, start, end, size);
			else {
				let index = this.buffer.length;
				if (index > 0 && (this.buffer[index - 4] != 0 || this.buffer[index - 1] < 0)) {
					let mustMove = false;
					for (let scan = index; scan > 0 && this.buffer[scan - 2] > end; scan -= 4) if (this.buffer[scan - 1] >= 0) {
						mustMove = true;
						break;
					}
					if (mustMove) while (index > 0 && this.buffer[index - 2] > end) {
						this.buffer[index] = this.buffer[index - 4];
						this.buffer[index + 1] = this.buffer[index - 3];
						this.buffer[index + 2] = this.buffer[index - 2];
						this.buffer[index + 3] = this.buffer[index - 1];
						index -= 4;
						if (size > 4) size -= 4;
					}
				}
				this.buffer[index] = term;
				this.buffer[index + 1] = start;
				this.buffer[index + 2] = end;
				this.buffer[index + 3] = size;
			}
		}
		/**
		@internal
		*/
		shift(action, type, start, end) {
			if (action & 131072) this.pushState(action & 65535, this.pos);
			else if ((action & 262144) == 0) {
				let nextState = action, { parser } = this.p;
				this.pos = end;
				let skipped = parser.stateFlag(nextState, 1);
				if (!skipped && (end > start || type <= parser.maxNode)) this.reducePos = end;
				this.pushState(nextState, skipped ? start : Math.min(start, this.reducePos));
				this.shiftContext(type, start);
				if (type <= parser.maxNode) this.buffer.push(type, start, end, 4);
			} else {
				this.pos = end;
				this.shiftContext(type, start);
				if (type <= this.p.parser.maxNode) this.buffer.push(type, start, end, 4);
			}
		}
		/**
		@internal
		*/
		apply(action, next, nextStart, nextEnd) {
			if (action & 65536) this.reduce(action);
			else this.shift(action, next, nextStart, nextEnd);
		}
		/**
		@internal
		*/
		useNode(value, next, start) {
			let index = this.p.reused.length - 1;
			if (index < 0 || this.p.reused[index] != value) {
				this.p.reused.push(value);
				index++;
			}
			let end = this.reducePos = this.pos = start + value.length;
			this.pushState(next, start);
			this.buffer.push(index, start, end, -1);
			if (this.curContext) this.updateContext(this.curContext.tracker.reuse(this.curContext.context, value, this, this.p.stream, this.pos - value.length));
		}
		/**
		@internal
		*/
		split() {
			let parent = this;
			let off = parent.buffer.length;
			if (off && parent.buffer[off - 4] == 0) off -= 4;
			while (off > 0 && parent.buffer[off - 2] > parent.reducePos) off -= 4;
			let buffer = parent.buffer.slice(off), base = parent.bufferBase + off;
			while (parent && base == parent.bufferBase) parent = parent.parent;
			return new Stack(this.p, this.stack.slice(), this.state, this.reducePos, this.pos, this.score, buffer, base, this.curContext, this.lookAhead, parent);
		}
		/**
		@internal
		*/
		recoverByDelete(next, nextEnd) {
			let isNode = next <= this.p.parser.maxNode;
			if (isNode) this.storeNode(next, this.pos, nextEnd, 4);
			this.storeNode(0, this.pos, nextEnd, isNode ? 8 : 4);
			this.pos = this.reducePos = nextEnd;
			this.score -= 190;
		}
		/**
		Check if the given term would be able to be shifted (optionally
		after some reductions) on this stack. This can be useful for
		external tokenizers that want to make sure they only provide a
		given token when it applies.
		*/
		canShift(term) {
			for (let sim = new SimulatedStack(this);;) {
				let action = this.p.parser.stateSlot(sim.state, 4) || this.p.parser.hasAction(sim.state, term);
				if (action == 0) return false;
				if ((action & 65536) == 0) return true;
				sim.reduce(action);
			}
		}
		/**
		@internal
		*/
		recoverByInsert(next) {
			if (this.stack.length >= 300) return [];
			let nextStates = this.p.parser.nextStates(this.state);
			if (nextStates.length > 8 || this.stack.length >= 120) {
				let best = [];
				for (let i = 0, s; i < nextStates.length; i += 2) if ((s = nextStates[i + 1]) != this.state && this.p.parser.hasAction(s, next)) best.push(nextStates[i], s);
				if (this.stack.length < 120) for (let i = 0; best.length < 8 && i < nextStates.length; i += 2) {
					let s = nextStates[i + 1];
					if (!best.some((v, i) => i & 1 && v == s)) best.push(nextStates[i], s);
				}
				nextStates = best;
			}
			let result = [];
			for (let i = 0; i < nextStates.length && result.length < 4; i += 2) {
				let s = nextStates[i + 1];
				if (s == this.state) continue;
				let stack = this.split();
				stack.pushState(s, this.pos);
				stack.storeNode(0, stack.pos, stack.pos, 4, true);
				stack.shiftContext(nextStates[i], this.pos);
				stack.reducePos = this.pos;
				stack.score -= 200;
				result.push(stack);
			}
			return result;
		}
		/**
		@internal
		*/
		forceReduce() {
			let { parser } = this.p;
			let reduce = parser.stateSlot(this.state, 5);
			if ((reduce & 65536) == 0) return false;
			if (!parser.validAction(this.state, reduce)) {
				let depth = reduce >> 19, term = reduce & 65535;
				let target = this.stack.length - depth * 3;
				if (target < 0 || parser.getGoto(this.stack[target], term, false) < 0) {
					let backup = this.findForcedReduction();
					if (backup == null) return false;
					reduce = backup;
				}
				this.storeNode(0, this.pos, this.pos, 4, true);
				this.score -= 100;
			}
			this.reducePos = this.pos;
			this.reduce(reduce);
			return true;
		}
		/**
		Try to scan through the automaton to find some kind of reduction
		that can be applied. Used when the regular ForcedReduce field
		isn't a valid action. @internal
		*/
		findForcedReduction() {
			let { parser } = this.p, seen = [];
			let explore = (state, depth) => {
				if (seen.includes(state)) return;
				seen.push(state);
				return parser.allActions(state, (action) => {
					if (action & 393216);
					else if (action & 65536) {
						let rDepth = (action >> 19) - depth;
						if (rDepth > 1) {
							let term = action & 65535, target = this.stack.length - rDepth * 3;
							if (target >= 0 && parser.getGoto(this.stack[target], term, false) >= 0) return rDepth << 19 | 65536 | term;
						}
					} else {
						let found = explore(action, depth + 1);
						if (found != null) return found;
					}
				});
			};
			return explore(this.state, 0);
		}
		/**
		@internal
		*/
		forceAll() {
			while (!this.p.parser.stateFlag(this.state, 2)) if (!this.forceReduce()) {
				this.storeNode(0, this.pos, this.pos, 4, true);
				break;
			}
			return this;
		}
		/**
		Check whether this state has no further actions (assumed to be a direct descendant of the
		top state, since any other states must be able to continue
		somehow). @internal
		*/
		get deadEnd() {
			if (this.stack.length != 3) return false;
			let { parser } = this.p;
			return parser.data[parser.stateSlot(this.state, 1)] == 65535 && !parser.stateSlot(this.state, 4);
		}
		/**
		Restart the stack (put it back in its start state). Only safe
		when this.stack.length == 3 (state is directly below the top
		state). @internal
		*/
		restart() {
			this.storeNode(0, this.pos, this.pos, 4, true);
			this.state = this.stack[0];
			this.stack.length = 0;
		}
		/**
		@internal
		*/
		sameState(other) {
			if (this.state != other.state || this.stack.length != other.stack.length) return false;
			for (let i = 0; i < this.stack.length; i += 3) if (this.stack[i] != other.stack[i]) return false;
			return true;
		}
		/**
		Get the parser used by this stack.
		*/
		get parser() {
			return this.p.parser;
		}
		/**
		Test whether a given dialect (by numeric ID, as exported from
		the terms file) is enabled.
		*/
		dialectEnabled(dialectID) {
			return this.p.parser.dialect.flags[dialectID];
		}
		shiftContext(term, start) {
			if (this.curContext) this.updateContext(this.curContext.tracker.shift(this.curContext.context, term, this, this.p.stream, start));
		}
		reduceContext(term, start) {
			if (this.curContext) this.updateContext(this.curContext.tracker.reduce(this.curContext.context, term, this, this.p.stream, start));
		}
		/**
		@internal
		*/
		emitContext() {
			let last = this.buffer.length - 1;
			if (last < 0 || this.buffer[last] != -3) this.storeNode(this.curContext.hash, this.reducePos, this.reducePos, -3, true);
		}
		/**
		@internal
		*/
		emitLookAhead() {
			let last = this.buffer.length - 1;
			if (last < 0 || this.buffer[last] != -4) this.buffer.push(this.lookAhead, this.pos, this.pos, -4);
		}
		updateContext(context) {
			if (context != this.curContext.context) {
				let newCx = new StackContext(this.curContext.tracker, context);
				if (newCx.hash != this.curContext.hash) this.emitContext();
				this.curContext = newCx;
			}
		}
		/**
		@internal
		*/
		setLookAhead(lookAhead) {
			if (lookAhead <= this.lookAhead) return false;
			this.emitLookAhead();
			this.lookAhead = lookAhead;
			return true;
		}
		/**
		@internal
		*/
		close() {
			if (this.curContext && this.curContext.tracker.strict) this.emitContext();
			if (this.lookAhead > 0) this.emitLookAhead();
		}
	};
	StackContext = class {
		constructor(tracker, context) {
			this.tracker = tracker;
			this.context = context;
			this.hash = tracker.strict ? tracker.hash(context) : 0;
		}
	};
	SimulatedStack = class {
		constructor(start) {
			this.start = start;
			this.state = start.state;
			this.stack = start.stack;
			this.base = this.stack.length;
		}
		reduce(action) {
			let term = action & 65535, depth = action >> 19;
			if (depth == 0) {
				if (this.stack == this.start.stack) this.stack = this.stack.slice();
				this.stack.push(this.state, 0, 0);
				this.base += 3;
			} else this.base -= (depth - 1) * 3;
			let goto = this.start.p.parser.getGoto(this.stack[this.base - 3], term, true);
			this.state = goto;
		}
	};
	StackBufferCursor = class StackBufferCursor {
		constructor(stack, pos, index) {
			this.stack = stack;
			this.pos = pos;
			this.index = index;
			this.buffer = stack.buffer;
			if (this.index == 0) this.maybeNext();
		}
		static create(stack, pos = stack.bufferBase + stack.buffer.length) {
			return new StackBufferCursor(stack, pos, pos - stack.bufferBase);
		}
		maybeNext() {
			let next = this.stack.parent;
			if (next != null) {
				this.index = this.stack.bufferBase - next.bufferBase;
				this.stack = next;
				this.buffer = next.buffer;
			}
		}
		get id() {
			return this.buffer[this.index - 4];
		}
		get start() {
			return this.buffer[this.index - 3];
		}
		get end() {
			return this.buffer[this.index - 2];
		}
		get size() {
			return this.buffer[this.index - 1];
		}
		next() {
			this.index -= 4;
			this.pos -= 4;
			if (this.index == 0) this.maybeNext();
		}
		fork() {
			return new StackBufferCursor(this.stack, this.pos, this.index);
		}
	};
	CachedToken = class {
		constructor() {
			this.start = -1;
			this.value = -1;
			this.end = -1;
			this.extended = -1;
			this.lookAhead = 0;
			this.mask = 0;
			this.context = 0;
		}
	};
	nullToken = new CachedToken();
	InputStream = class {
		/**
		@internal
		*/
		constructor(input, ranges) {
			this.input = input;
			this.ranges = ranges;
			/**
			@internal
			*/
			this.chunk = "";
			/**
			@internal
			*/
			this.chunkOff = 0;
			/**
			Backup chunk
			*/
			this.chunk2 = "";
			this.chunk2Pos = 0;
			/**
			The character code of the next code unit in the input, or -1
			when the stream is at the end of the input.
			*/
			this.next = -1;
			/**
			@internal
			*/
			this.token = nullToken;
			this.rangeIndex = 0;
			this.pos = this.chunkPos = ranges[0].from;
			this.range = ranges[0];
			this.end = ranges[ranges.length - 1].to;
			this.readNext();
		}
		/**
		@internal
		*/
		resolveOffset(offset, assoc) {
			let range = this.range, index = this.rangeIndex;
			let pos = this.pos + offset;
			while (pos < range.from) {
				if (!index) return null;
				let next = this.ranges[--index];
				pos -= range.from - next.to;
				range = next;
			}
			while (assoc < 0 ? pos > range.to : pos >= range.to) {
				if (index == this.ranges.length - 1) return null;
				let next = this.ranges[++index];
				pos += next.from - range.to;
				range = next;
			}
			return pos;
		}
		/**
		@internal
		*/
		clipPos(pos) {
			if (pos >= this.range.from && pos < this.range.to) return pos;
			for (let range of this.ranges) if (range.to > pos) return Math.max(pos, range.from);
			return this.end;
		}
		/**
		Look at a code unit near the stream position. `.peek(0)` equals
		`.next`, `.peek(-1)` gives you the previous character, and so
		on.
		
		Note that looking around during tokenizing creates dependencies
		on potentially far-away content, which may reduce the
		effectiveness incremental parsing—when looking forward—or even
		cause invalid reparses when looking backward more than 25 code
		units, since the library does not track lookbehind.
		*/
		peek(offset) {
			let idx = this.chunkOff + offset, pos, result;
			if (idx >= 0 && idx < this.chunk.length) {
				pos = this.pos + offset;
				result = this.chunk.charCodeAt(idx);
			} else {
				let resolved = this.resolveOffset(offset, 1);
				if (resolved == null) return -1;
				pos = resolved;
				if (pos >= this.chunk2Pos && pos < this.chunk2Pos + this.chunk2.length) result = this.chunk2.charCodeAt(pos - this.chunk2Pos);
				else {
					let i = this.rangeIndex, range = this.range;
					while (range.to <= pos) range = this.ranges[++i];
					this.chunk2 = this.input.chunk(this.chunk2Pos = pos);
					if (pos + this.chunk2.length > range.to) this.chunk2 = this.chunk2.slice(0, range.to - pos);
					result = this.chunk2.charCodeAt(0);
				}
			}
			if (pos >= this.token.lookAhead) this.token.lookAhead = pos + 1;
			return result;
		}
		/**
		Accept a token. By default, the end of the token is set to the
		current stream position, but you can pass an offset (relative to
		the stream position) to change that.
		*/
		acceptToken(token, endOffset = 0) {
			let end = endOffset ? this.resolveOffset(endOffset, -1) : this.pos;
			if (end == null || end < this.token.start) throw new RangeError("Token end out of bounds");
			this.token.value = token;
			this.token.end = end;
		}
		/**
		Accept a token ending at a specific given position.
		*/
		acceptTokenTo(token, endPos) {
			this.token.value = token;
			this.token.end = endPos;
		}
		getChunk() {
			if (this.pos >= this.chunk2Pos && this.pos < this.chunk2Pos + this.chunk2.length) {
				let { chunk, chunkPos } = this;
				this.chunk = this.chunk2;
				this.chunkPos = this.chunk2Pos;
				this.chunk2 = chunk;
				this.chunk2Pos = chunkPos;
				this.chunkOff = this.pos - this.chunkPos;
			} else {
				this.chunk2 = this.chunk;
				this.chunk2Pos = this.chunkPos;
				let nextChunk = this.input.chunk(this.pos);
				let end = this.pos + nextChunk.length;
				this.chunk = end > this.range.to ? nextChunk.slice(0, this.range.to - this.pos) : nextChunk;
				this.chunkPos = this.pos;
				this.chunkOff = 0;
			}
		}
		readNext() {
			if (this.chunkOff >= this.chunk.length) {
				this.getChunk();
				if (this.chunkOff == this.chunk.length) return this.next = -1;
			}
			return this.next = this.chunk.charCodeAt(this.chunkOff);
		}
		/**
		Move the stream forward N (defaults to 1) code units. Returns
		the new value of [`next`](#lr.InputStream.next).
		*/
		advance(n = 1) {
			this.chunkOff += n;
			while (this.pos + n >= this.range.to) {
				if (this.rangeIndex == this.ranges.length - 1) return this.setDone();
				n -= this.range.to - this.pos;
				this.range = this.ranges[++this.rangeIndex];
				this.pos = this.range.from;
			}
			this.pos += n;
			if (this.pos >= this.token.lookAhead) this.token.lookAhead = this.pos + 1;
			return this.readNext();
		}
		setDone() {
			this.pos = this.chunkPos = this.end;
			this.range = this.ranges[this.rangeIndex = this.ranges.length - 1];
			this.chunk = "";
			return this.next = -1;
		}
		/**
		@internal
		*/
		reset(pos, token) {
			if (token) {
				this.token = token;
				token.start = pos;
				token.lookAhead = pos + 1;
				token.value = token.extended = -1;
			} else this.token = nullToken;
			if (this.pos != pos) {
				this.pos = pos;
				if (pos == this.end) {
					this.setDone();
					return this;
				}
				while (pos < this.range.from) this.range = this.ranges[--this.rangeIndex];
				while (pos >= this.range.to) this.range = this.ranges[++this.rangeIndex];
				if (pos >= this.chunkPos && pos < this.chunkPos + this.chunk.length) this.chunkOff = pos - this.chunkPos;
				else {
					this.chunk = "";
					this.chunkOff = 0;
				}
				this.readNext();
			}
			return this;
		}
		/**
		@internal
		*/
		read(from, to) {
			if (from >= this.chunkPos && to <= this.chunkPos + this.chunk.length) return this.chunk.slice(from - this.chunkPos, to - this.chunkPos);
			if (from >= this.chunk2Pos && to <= this.chunk2Pos + this.chunk2.length) return this.chunk2.slice(from - this.chunk2Pos, to - this.chunk2Pos);
			if (from >= this.range.from && to <= this.range.to) return this.input.read(from, to);
			let result = "";
			for (let r of this.ranges) {
				if (r.from >= to) break;
				if (r.to > from) result += this.input.read(Math.max(r.from, from), Math.min(r.to, to));
			}
			return result;
		}
	};
	TokenGroup = class {
		constructor(data, id) {
			this.data = data;
			this.id = id;
		}
		token(input, stack) {
			let { parser } = stack.p;
			readToken(this.data, input, stack, this.id, parser.data, parser.tokenPrecTable);
		}
	};
	TokenGroup.prototype.contextual = TokenGroup.prototype.fallback = TokenGroup.prototype.extend = false;
	LocalTokenGroup = class {
		constructor(data, precTable, elseToken) {
			this.precTable = precTable;
			this.elseToken = elseToken;
			this.data = typeof data == "string" ? decodeArray(data) : data;
		}
		token(input, stack) {
			let start = input.pos, skipped = 0;
			for (;;) {
				let atEof = input.next < 0, nextPos = input.resolveOffset(1, 1);
				readToken(this.data, input, stack, 0, this.data, this.precTable);
				if (input.token.value > -1) break;
				if (this.elseToken == null) return;
				if (!atEof) skipped++;
				if (nextPos == null) break;
				input.reset(nextPos, input.token);
			}
			if (skipped) {
				input.reset(start, input.token);
				input.acceptToken(this.elseToken, skipped);
			}
		}
	};
	LocalTokenGroup.prototype.contextual = TokenGroup.prototype.fallback = TokenGroup.prototype.extend = false;
	ExternalTokenizer = class {
		/**
		Create a tokenizer. The first argument is the function that,
		given an input stream, scans for the types of tokens it
		recognizes at the stream's position, and calls
		[`acceptToken`](#lr.InputStream.acceptToken) when it finds
		one.
		*/
		constructor(token, options = {}) {
			this.token = token;
			this.contextual = !!options.contextual;
			this.fallback = !!options.fallback;
			this.extend = !!options.extend;
		}
	};
	verbose = typeof process != "undefined" && process.env && /\bparse\b/.test(process.env.LOG);
	stackIDs = null;
	FragmentCursor = class {
		constructor(fragments, minRepeat) {
			this.fragments = fragments;
			this.minRepeat = minRepeat;
			this.i = 0;
			this.fragment = null;
			this.safeFrom = -1;
			this.safeTo = -1;
			this.trees = [];
			this.start = [];
			this.index = [];
			this.lastRepeat = null;
			this.lastRepeatPos = -1;
			this.nextFragment();
		}
		nextFragment() {
			let fr = this.fragment = this.i == this.fragments.length ? null : this.fragments[this.i++];
			if (fr) {
				this.safeFrom = fr.openStart ? cutAt(fr.tree, fr.from + fr.offset, 1) - fr.offset : fr.from;
				this.safeTo = fr.openEnd ? cutAt(fr.tree, fr.to + fr.offset, -1) - fr.offset : fr.to;
				while (this.trees.length) {
					this.trees.pop();
					this.start.pop();
					this.index.pop();
				}
				this.trees.push(fr.tree);
				this.start.push(-fr.offset);
				this.index.push(0);
				this.nextStart = this.safeFrom;
			} else this.nextStart = 1e9;
		}
		nodeAt(pos) {
			if (pos < this.nextStart) return null;
			while (this.fragment && this.safeTo <= pos) this.nextFragment();
			if (!this.fragment) return null;
			for (;;) {
				let last = this.trees.length - 1;
				if (last < 0) {
					this.nextFragment();
					return null;
				}
				if (pos < this.safeFrom) return null;
				let top = this.trees[last], index = this.index[last];
				if (index == top.children.length) {
					this.trees.pop();
					this.start.pop();
					this.index.pop();
					continue;
				}
				let next = top.children[index];
				let start = this.start[last] + top.positions[index];
				if (start > pos) {
					this.nextStart = start;
					return null;
				}
				if (next instanceof Tree) {
					let storeRepeat = start > this.lastRepeatPos && next.type.id >= this.minRepeat;
					if (start == pos || storeRepeat) {
						let end = start + next.length, lookahead;
						if (start >= this.safeFrom && end <= this.safeTo && (!(lookahead = next.prop(NodeProp.lookAhead)) || end + lookahead < this.fragment.to)) {
							if (storeRepeat) {
								this.lastRepeat = next;
								this.lastRepeatPos = start;
							}
							if (start == pos) return next;
						}
					}
					this.index[last]++;
					if (start + next.length >= Math.max(this.safeFrom, pos)) {
						this.trees.push(next);
						this.start.push(start);
						this.index.push(0);
					}
				} else {
					this.index[last]++;
					this.nextStart = start + next.length;
				}
			}
		}
	};
	TokenCache = class {
		constructor(parser, stream) {
			this.stream = stream;
			this.tokens = [];
			this.mainToken = null;
			this.actions = [];
			this.tokens = parser.tokenizers.map((_) => new CachedToken());
		}
		getActions(stack) {
			let actionIndex = 0;
			let main = null;
			let { parser } = stack.p, { tokenizers } = parser;
			let mask = parser.stateSlot(stack.state, 3);
			let context = stack.curContext ? stack.curContext.hash : 0;
			let lookAhead = 0;
			for (let i = 0; i < tokenizers.length; i++) {
				if ((1 << i & mask) == 0) continue;
				let tokenizer = tokenizers[i], token = this.tokens[i];
				if (main && !tokenizer.fallback) continue;
				if (tokenizer.contextual || token.start != stack.pos || token.mask != mask || token.context != context) {
					this.updateCachedToken(token, tokenizer, stack);
					token.mask = mask;
					token.context = context;
				}
				if (token.lookAhead > token.end + 25) lookAhead = Math.max(token.lookAhead, lookAhead);
				if (token.value != 0) {
					let startIndex = actionIndex;
					if (token.extended > -1) actionIndex = this.addActions(stack, token.extended, token.end, actionIndex);
					actionIndex = this.addActions(stack, token.value, token.end, actionIndex);
					if (!tokenizer.extend) {
						main = token;
						if (actionIndex > startIndex) break;
					}
				}
			}
			while (this.actions.length > actionIndex) this.actions.pop();
			if (lookAhead) stack.setLookAhead(lookAhead);
			if (!main && stack.pos == this.stream.end) {
				main = new CachedToken();
				main.value = stack.p.parser.eofTerm;
				main.start = main.end = stack.pos;
				actionIndex = this.addActions(stack, main.value, main.end, actionIndex);
			}
			this.mainToken = main;
			return this.actions;
		}
		getMainToken(stack) {
			if (this.mainToken) return this.mainToken;
			let main = new CachedToken(), { pos, p } = stack;
			main.start = pos;
			main.end = Math.min(pos + 1, p.stream.end);
			main.value = pos == p.stream.end ? p.parser.eofTerm : 0;
			return main;
		}
		updateCachedToken(token, tokenizer, stack) {
			let start = this.stream.clipPos(stack.pos);
			tokenizer.token(this.stream.reset(start, token), stack);
			if (token.value > -1) {
				let { parser } = stack.p;
				for (let i = 0; i < parser.specialized.length; i++) if (parser.specialized[i] == token.value) {
					let result = parser.specializers[i](this.stream.read(token.start, token.end), stack);
					if (result >= 0 && stack.p.parser.dialect.allows(result >> 1)) {
						if ((result & 1) == 0) token.value = result >> 1;
						else token.extended = result >> 1;
						break;
					}
				}
			} else {
				token.value = 0;
				token.end = this.stream.clipPos(start + 1);
			}
		}
		putAction(action, token, end, index) {
			for (let i = 0; i < index; i += 3) if (this.actions[i] == action) return index;
			this.actions[index++] = action;
			this.actions[index++] = token;
			this.actions[index++] = end;
			return index;
		}
		addActions(stack, token, end, index) {
			let { state } = stack, { parser } = stack.p, { data } = parser;
			for (let set = 0; set < 2; set++) for (let i = parser.stateSlot(state, set ? 2 : 1);; i += 3) {
				if (data[i] == 65535) {
					if (data[i + 1] == 1) i = pair$1(data, i + 2);
					else {
						if (index == 0 && data[i + 1] == 2) index = this.putAction(pair$1(data, i + 2), token, end, index);
						break;
					}
				}
				if (data[i] == token) index = this.putAction(pair$1(data, i + 1), token, end, index);
			}
			return index;
		}
	};
	Parse = class {
		constructor(parser, input, fragments, ranges) {
			this.parser = parser;
			this.input = input;
			this.ranges = ranges;
			this.recovering = 0;
			this.nextStackID = 9812;
			this.minStackPos = 0;
			this.reused = [];
			this.stoppedAt = null;
			this.lastBigReductionStart = -1;
			this.lastBigReductionSize = 0;
			this.bigReductionCount = 0;
			this.stream = new InputStream(input, ranges);
			this.tokens = new TokenCache(parser, this.stream);
			this.topTerm = parser.top[1];
			let { from } = ranges[0];
			this.stacks = [Stack.start(this, parser.top[0], from)];
			this.fragments = fragments.length && this.stream.end - from > parser.bufferLength * 4 ? new FragmentCursor(fragments, parser.minRepeatTerm) : null;
		}
		get parsedPos() {
			return this.minStackPos;
		}
		advance() {
			let stacks = this.stacks, pos = this.minStackPos;
			let newStacks = this.stacks = [];
			let stopped, stoppedTokens;
			if (this.bigReductionCount > 300 && stacks.length == 1) {
				let [s] = stacks;
				while (s.forceReduce() && s.stack.length && s.stack[s.stack.length - 2] >= this.lastBigReductionStart);
				this.bigReductionCount = this.lastBigReductionSize = 0;
			}
			for (let i = 0; i < stacks.length; i++) {
				let stack = stacks[i];
				for (;;) {
					this.tokens.mainToken = null;
					if (stack.pos > pos) newStacks.push(stack);
					else if (this.advanceStack(stack, newStacks, stacks)) continue;
					else {
						if (!stopped) {
							stopped = [];
							stoppedTokens = [];
						}
						stopped.push(stack);
						let tok = this.tokens.getMainToken(stack);
						stoppedTokens.push(tok.value, tok.end);
					}
					break;
				}
			}
			if (!newStacks.length) {
				let finished = stopped && findFinished(stopped);
				if (finished) {
					if (verbose) console.log("Finish with " + this.stackID(finished));
					return this.stackToTree(finished);
				}
				if (this.parser.strict) {
					if (verbose && stopped) console.log("Stuck with token " + (this.tokens.mainToken ? this.parser.getName(this.tokens.mainToken.value) : "none"));
					throw new SyntaxError("No parse at " + pos);
				}
				if (!this.recovering) this.recovering = 5;
			}
			if (this.recovering && stopped) {
				let finished = this.stoppedAt != null && stopped[0].pos > this.stoppedAt ? stopped[0] : this.runRecovery(stopped, stoppedTokens, newStacks);
				if (finished) {
					if (verbose) console.log("Force-finish " + this.stackID(finished));
					return this.stackToTree(finished.forceAll());
				}
			}
			if (this.recovering) {
				let maxRemaining = this.recovering == 1 ? 1 : this.recovering * 3;
				if (newStacks.length > maxRemaining) {
					newStacks.sort((a, b) => b.score - a.score);
					while (newStacks.length > maxRemaining) newStacks.pop();
				}
				if (newStacks.some((s) => s.reducePos > pos)) this.recovering--;
			} else if (newStacks.length > 1) {
				outer: for (let i = 0; i < newStacks.length - 1; i++) {
					let stack = newStacks[i];
					for (let j = i + 1; j < newStacks.length; j++) {
						let other = newStacks[j];
						if (stack.sameState(other) || stack.buffer.length > 500 && other.buffer.length > 500) {
							if ((stack.score - other.score || stack.buffer.length - other.buffer.length) > 0) newStacks.splice(j--, 1);
							else {
								newStacks.splice(i--, 1);
								continue outer;
							}
						}
					}
				}
				if (newStacks.length > 12) {
					newStacks.sort((a, b) => b.score - a.score);
					newStacks.splice(12, newStacks.length - 12);
				}
			}
			this.minStackPos = newStacks[0].pos;
			for (let i = 1; i < newStacks.length; i++) if (newStacks[i].pos < this.minStackPos) this.minStackPos = newStacks[i].pos;
			return null;
		}
		stopAt(pos) {
			if (this.stoppedAt != null && this.stoppedAt < pos) throw new RangeError("Can't move stoppedAt forward");
			this.stoppedAt = pos;
		}
		tryReuse(stack, start, tree, repeatOnly) {
			if (!tree) return null;
			let strictCx = stack.curContext && stack.curContext.tracker.strict, cxHash = strictCx ? stack.curContext.hash : 0;
			for (; tree;) {
				let match = this.parser.nodeSet.types[tree.type.id] != tree.type ? -1 : this.parser.getGoto(stack.state, tree.type.id);
				if (match > -1 && tree.length && (!strictCx || (tree.prop(NodeProp.contextHash) || 0) == cxHash)) {
					stack.useNode(tree, match, start);
					return tree;
				}
				if (tree.children.length == 0 || tree.positions[0] > 0) break;
				let inner = tree.children[0];
				if (inner instanceof Tree && (!repeatOnly || inner.type.id >= this.parser.minRepeatTerm)) tree = inner;
				else break;
			}
			return null;
		}
		advanceStack(stack, stacks, split) {
			let start = stack.pos, { parser } = this;
			let base = verbose ? this.stackID(stack) + " -> " : "";
			if (this.stoppedAt != null && start > this.stoppedAt) return stack.forceReduce() ? stack : null;
			if (this.fragments) {
				let reused = stack.reducePos < start && stack.buffer.length && stack.buffer[stack.buffer.length - 2] <= stack.reducePos && this.fragments.lastRepeatPos == stack.reducePos && this.tryReuse(stack, stack.reducePos, this.fragments.lastRepeat, true) || this.tryReuse(stack, start, this.fragments.nodeAt(start), false);
				if (reused) {
					if (verbose) console.log(base + this.stackID(stack) + ` (via reuse of ${parser.getName(reused.type.id)})`);
					return true;
				}
			}
			let defaultReduce = parser.stateSlot(stack.state, 4);
			if (defaultReduce > 0) {
				stack.reduce(defaultReduce);
				if (verbose) console.log(base + this.stackID(stack) + ` (via always-reduce ${parser.getName(defaultReduce & 65535)})`);
				return true;
			}
			if (stack.stack.length >= 8400) while (stack.stack.length > 6e3 && stack.forceReduce());
			let actions = this.tokens.getActions(stack);
			for (let i = 0; i < actions.length;) {
				let action = actions[i++], term = actions[i++], end = actions[i++];
				let last = i == actions.length || !split;
				let localStack = last ? stack : stack.split();
				let main = this.tokens.mainToken;
				localStack.apply(action, term, main ? main.start : localStack.pos, end);
				if (verbose) console.log(base + this.stackID(localStack) + ` (via ${(action & 65536) == 0 ? "shift" : `reduce of ${parser.getName(action & 65535)}`} for ${parser.getName(term)} @ ${start}${localStack == stack ? "" : ", split"})`);
				if (last) return true;
				else if (localStack.pos > start) stacks.push(localStack);
				else split.push(localStack);
			}
			return false;
		}
		advanceFully(stack, newStacks) {
			let pos = stack.pos;
			for (;;) {
				if (!this.advanceStack(stack, null, null)) return false;
				if (stack.pos > pos) {
					pushStackDedup(stack, newStacks);
					return true;
				}
			}
		}
		runRecovery(stacks, tokens, newStacks) {
			let finished = null, restarted = false;
			for (let i = 0; i < stacks.length; i++) {
				let stack = stacks[i], token = tokens[i << 1], tokenEnd = tokens[(i << 1) + 1];
				let base = verbose ? this.stackID(stack) + " -> " : "";
				if (stack.deadEnd) {
					if (restarted) continue;
					restarted = true;
					stack.restart();
					if (verbose) console.log(base + this.stackID(stack) + " (restarted)");
					if (this.advanceFully(stack, newStacks)) continue;
				}
				let force = stack.split(), forceBase = base;
				for (let j = 0; j < 10 && force.forceReduce(); j++) {
					if (verbose) console.log(forceBase + this.stackID(force) + " (via force-reduce)");
					if (this.advanceFully(force, newStacks)) break;
					if (verbose) forceBase = this.stackID(force) + " -> ";
				}
				for (let insert of stack.recoverByInsert(token)) {
					if (verbose) console.log(base + this.stackID(insert) + " (via recover-insert)");
					this.advanceFully(insert, newStacks);
				}
				if (this.stream.end > stack.pos) {
					if (tokenEnd == stack.pos) {
						tokenEnd++;
						token = 0;
					}
					stack.recoverByDelete(token, tokenEnd);
					if (verbose) console.log(base + this.stackID(stack) + ` (via recover-delete ${this.parser.getName(token)})`);
					pushStackDedup(stack, newStacks);
				} else if (!finished || finished.score < force.score) finished = force;
			}
			return finished;
		}
		stackToTree(stack) {
			stack.close();
			return Tree.build({
				buffer: StackBufferCursor.create(stack),
				nodeSet: this.parser.nodeSet,
				topID: this.topTerm,
				maxBufferLength: this.parser.bufferLength,
				reused: this.reused,
				start: this.ranges[0].from,
				length: stack.pos - this.ranges[0].from,
				minRepeatType: this.parser.minRepeatTerm
			});
		}
		stackID(stack) {
			let id = (stackIDs || (stackIDs = /* @__PURE__ */ new WeakMap())).get(stack);
			if (!id) stackIDs.set(stack, id = String.fromCodePoint(this.nextStackID++));
			return id + stack;
		}
	};
	Dialect = class {
		constructor(source, flags, disabled) {
			this.source = source;
			this.flags = flags;
			this.disabled = disabled;
		}
		allows(term) {
			return !this.disabled || this.disabled[term] == 0;
		}
	};
	id = (x) => x;
	ContextTracker = class {
		/**
		Define a context tracker.
		*/
		constructor(spec) {
			this.start = spec.start;
			this.shift = wrapContextOp(spec.shift);
			this.reduce = wrapContextOp(spec.reduce);
			this.reuse = wrapContextOp(spec.reuse);
			this.hash = spec.hash || (() => 0);
			this.strict = spec.strict !== false;
		}
	};
	LRParser = class LRParser extends Parser {
		/**
		@internal
		*/
		constructor(spec) {
			super();
			/**
			@internal
			*/
			this.wrappers = [];
			if (spec.version != 14) throw new RangeError(`Parser version (${spec.version}) doesn't match runtime version (14)`);
			let nodeNames = spec.nodeNames.split(" ");
			this.minRepeatTerm = nodeNames.length;
			for (let i = 0; i < spec.repeatNodeCount; i++) nodeNames.push("");
			let topTerms = Object.keys(spec.topRules).map((r) => spec.topRules[r][1]);
			let nodeProps = [];
			for (let i = 0; i < nodeNames.length; i++) nodeProps.push([]);
			function setProp(nodeID, prop, value) {
				nodeProps[nodeID].push([prop, prop.deserialize(String(value))]);
			}
			if (spec.nodeProps) for (let propSpec of spec.nodeProps) {
				let prop = propSpec[0];
				if (typeof prop == "string") prop = NodeProp[prop];
				for (let i = 1; i < propSpec.length;) {
					let next = propSpec[i++];
					if (next >= 0) setProp(next, prop, propSpec[i++]);
					else {
						let value = propSpec[i + -next];
						for (let j = -next; j > 0; j--) setProp(propSpec[i++], prop, value);
						i++;
					}
				}
			}
			this.nodeSet = new NodeSet(nodeNames.map((name, i) => NodeType.define({
				name: i >= this.minRepeatTerm ? void 0 : name,
				id: i,
				props: nodeProps[i],
				top: topTerms.indexOf(i) > -1,
				error: i == 0,
				skipped: spec.skippedNodes && spec.skippedNodes.indexOf(i) > -1
			})));
			if (spec.propSources) this.nodeSet = this.nodeSet.extend(...spec.propSources);
			this.strict = false;
			this.bufferLength = DefaultBufferLength;
			let tokenArray = decodeArray(spec.tokenData);
			this.context = spec.context;
			this.specializerSpecs = spec.specialized || [];
			this.specialized = new Uint16Array(this.specializerSpecs.length);
			for (let i = 0; i < this.specializerSpecs.length; i++) this.specialized[i] = this.specializerSpecs[i].term;
			this.specializers = this.specializerSpecs.map(getSpecializer);
			this.states = decodeArray(spec.states, Uint32Array);
			this.data = decodeArray(spec.stateData);
			this.goto = decodeArray(spec.goto);
			this.maxTerm = spec.maxTerm;
			this.tokenizers = spec.tokenizers.map((value) => typeof value == "number" ? new TokenGroup(tokenArray, value) : value);
			this.topRules = spec.topRules;
			this.dialects = spec.dialects || {};
			this.dynamicPrecedences = spec.dynamicPrecedences || null;
			this.tokenPrecTable = spec.tokenPrec;
			this.termNames = spec.termNames || null;
			this.maxNode = this.nodeSet.types.length - 1;
			this.dialect = this.parseDialect();
			this.top = this.topRules[Object.keys(this.topRules)[0]];
		}
		createParse(input, fragments, ranges) {
			let parse = new Parse(this, input, fragments, ranges);
			for (let w of this.wrappers) parse = w(parse, input, fragments, ranges);
			return parse;
		}
		/**
		Get a goto table entry @internal
		*/
		getGoto(state, term, loose = false) {
			let table = this.goto;
			if (term >= table[0]) return -1;
			for (let pos = table[term + 1];;) {
				let groupTag = table[pos++], last = groupTag & 1;
				let target = table[pos++];
				if (last && loose) return target;
				for (let end = pos + (groupTag >> 1); pos < end; pos++) if (table[pos] == state) return target;
				if (last) return -1;
			}
		}
		/**
		Check if this state has an action for a given terminal @internal
		*/
		hasAction(state, terminal) {
			let data = this.data;
			for (let set = 0; set < 2; set++) for (let i = this.stateSlot(state, set ? 2 : 1), next;; i += 3) {
				if ((next = data[i]) == 65535) {
					if (data[i + 1] == 1) next = data[i = pair$1(data, i + 2)];
					else if (data[i + 1] == 2) return pair$1(data, i + 2);
					else break;
				}
				if (next == terminal || next == 0) return pair$1(data, i + 1);
			}
			return 0;
		}
		/**
		@internal
		*/
		stateSlot(state, slot) {
			return this.states[state * 6 + slot];
		}
		/**
		@internal
		*/
		stateFlag(state, flag) {
			return (this.stateSlot(state, 0) & flag) > 0;
		}
		/**
		@internal
		*/
		validAction(state, action) {
			return !!this.allActions(state, (a) => a == action ? true : null);
		}
		/**
		@internal
		*/
		allActions(state, action) {
			let deflt = this.stateSlot(state, 4);
			let result = deflt ? action(deflt) : void 0;
			for (let i = this.stateSlot(state, 1); result == null; i += 3) {
				if (this.data[i] == 65535) {
					if (this.data[i + 1] == 1) i = pair$1(this.data, i + 2);
					else break;
				}
				result = action(pair$1(this.data, i + 1));
			}
			return result;
		}
		/**
		Get the states that can follow this one through shift actions or
		goto jumps. @internal
		*/
		nextStates(state) {
			let result = [];
			for (let i = this.stateSlot(state, 1);; i += 3) {
				if (this.data[i] == 65535) {
					if (this.data[i + 1] == 1) i = pair$1(this.data, i + 2);
					else break;
				}
				if ((this.data[i + 2] & 1) == 0) {
					let value = this.data[i + 1];
					if (!result.some((v, i) => i & 1 && v == value)) result.push(this.data[i], value);
				}
			}
			return result;
		}
		/**
		Configure the parser. Returns a new parser instance that has the
		given settings modified. Settings not provided in `config` are
		kept from the original parser.
		*/
		configure(config) {
			let copy = Object.assign(Object.create(LRParser.prototype), this);
			if (config.props) copy.nodeSet = this.nodeSet.extend(...config.props);
			if (config.top) {
				let info = this.topRules[config.top];
				if (!info) throw new RangeError(`Invalid top rule name ${config.top}`);
				copy.top = info;
			}
			if (config.tokenizers) copy.tokenizers = this.tokenizers.map((t) => {
				let found = config.tokenizers.find((r) => r.from == t);
				return found ? found.to : t;
			});
			if (config.specializers) {
				copy.specializers = this.specializers.slice();
				copy.specializerSpecs = this.specializerSpecs.map((s, i) => {
					let found = config.specializers.find((r) => r.from == s.external);
					if (!found) return s;
					let spec = Object.assign(Object.assign({}, s), { external: found.to });
					copy.specializers[i] = getSpecializer(spec);
					return spec;
				});
			}
			if (config.contextTracker) copy.context = config.contextTracker;
			if (config.dialect) copy.dialect = this.parseDialect(config.dialect);
			if (config.strict != null) copy.strict = config.strict;
			if (config.wrap) copy.wrappers = copy.wrappers.concat(config.wrap);
			if (config.bufferLength != null) copy.bufferLength = config.bufferLength;
			return copy;
		}
		/**
		Tells you whether any [parse wrappers](#lr.ParserConfig.wrap)
		are registered for this parser.
		*/
		hasWrappers() {
			return this.wrappers.length > 0;
		}
		/**
		Returns the name associated with a given term. This will only
		work for all terms when the parser was generated with the
		`--names` option. By default, only the names of tagged terms are
		stored.
		*/
		getName(term) {
			return this.termNames ? this.termNames[term] : String(term <= this.maxNode && this.nodeSet.types[term].name || term);
		}
		/**
		The eof term id is always allocated directly after the node
		types. @internal
		*/
		get eofTerm() {
			return this.maxNode + 1;
		}
		/**
		The type of top node produced by the parser.
		*/
		get topNode() {
			return this.nodeSet.types[this.top[1]];
		}
		/**
		@internal
		*/
		dynamicPrecedence(term) {
			let prec = this.dynamicPrecedences;
			return prec == null ? 0 : prec[term] || 0;
		}
		/**
		@internal
		*/
		parseDialect(dialect) {
			let values = Object.keys(this.dialects), flags = values.map(() => false);
			if (dialect) for (let part of dialect.split(" ")) {
				let id = values.indexOf(part);
				if (id >= 0) flags[id] = true;
			}
			let disabled = null;
			for (let i = 0; i < values.length; i++) if (!flags[i]) for (let j = this.dialects[values[i]], id; (id = this.data[j++]) != 65535;) (disabled || (disabled = new Uint8Array(this.maxTerm + 1)))[id] = 1;
			return new Dialect(dialect, flags, disabled);
		}
		/**
		Used by the output of the parser generator. Not available to
		user code. @hide
		*/
		static deserialize(spec) {
			return new LRParser(spec);
		}
	};
}));

// ../../../../../../..node_modules/@lezer/yaml/dist/index.js
init_dist$2();
init_dist$6();
const blockEnd = 63;
const eof = 64;
const DirectiveEnd = 1;
const DocEnd = 2;
const sequenceStartMark = 3;
const sequenceContinueMark = 4;
const explicitMapStartMark = 5;
const explicitMapContinueMark = 6;
const flowMapMark = 7;
const mapStartMark = 65;
const mapContinueMark = 66;
const Literal = 8;
const QuotedLiteral = 9;
const Anchor = 10;
const Alias = 11;
const Tag = 12;
const BlockLiteralContent = 13;
const BracketL = 19;
const FlowSequence = 20;
const Colon = 29;
const BraceL = 33;
const FlowMapping = 34;
const BlockLiteralHeader = 47;
const type_Top = 0;
const type_Seq = 1;
const type_Map = 2;
const type_Flow = 3;
const type_Lit = 4;
var Context$1 = class {
	constructor(parent, depth, type) {
		this.parent = parent;
		this.depth = depth;
		this.type = type;
		this.hash = (parent ? parent.hash + parent.hash << 8 : 0) + depth + (depth << 4) + type;
	}
};
Context$1.top = new Context$1(null, -1, type_Top);
function findColumn(input, pos) {
	for (let col = 0, p = pos - input.pos - 1;; p--, col++) {
		let ch = input.peek(p);
		if (isBreakSpace(ch) || ch == -1) return col;
	}
}
function isNonBreakSpace(ch) {
	return ch == 32 || ch == 9;
}
function isBreakSpace(ch) {
	return ch == 10 || ch == 13;
}
function isSpace(ch) {
	return isNonBreakSpace(ch) || isBreakSpace(ch);
}
function isSep(ch) {
	return ch < 0 || isSpace(ch);
}
const indentation = new ContextTracker({
	start: Context$1.top,
	reduce(context, term) {
		return context.type == type_Flow && (term == FlowSequence || term == FlowMapping) ? context.parent : context;
	},
	shift(context, term, stack, input) {
		if (term == sequenceStartMark) return new Context$1(context, findColumn(input, input.pos), type_Seq);
		if (term == mapStartMark || term == explicitMapStartMark) return new Context$1(context, findColumn(input, input.pos), type_Map);
		if (term == blockEnd) return context.parent;
		if (term == BracketL || term == BraceL) return new Context$1(context, 0, type_Flow);
		if (term == BlockLiteralContent && context.type == type_Lit) return context.parent;
		if (term == BlockLiteralHeader) {
			let indent = /[1-9]/.exec(input.read(input.pos, stack.pos));
			if (indent) return new Context$1(context, context.depth + +indent[0], type_Lit);
		}
		return context;
	},
	hash(context) {
		return context.hash;
	}
});
function three(input, ch, off = 0) {
	return input.peek(off) == ch && input.peek(off + 1) == ch && input.peek(off + 2) == ch && isSep(input.peek(off + 3));
}
const newlines = new ExternalTokenizer((input, stack) => {
	if (input.next == -1 && stack.canShift(eof)) return input.acceptToken(eof);
	let prev = input.peek(-1);
	if ((isBreakSpace(prev) || prev < 0) && stack.context.type != type_Flow) {
		if (three(input, 45)) {
			if (stack.canShift(blockEnd)) input.acceptToken(blockEnd);
			else return input.acceptToken(DirectiveEnd, 3);
		}
		if (three(input, 46)) {
			if (stack.canShift(blockEnd)) input.acceptToken(blockEnd);
			else return input.acceptToken(DocEnd, 3);
		}
		let depth = 0;
		while (input.next == 32) {
			depth++;
			input.advance();
		}
		if ((depth < stack.context.depth || depth == stack.context.depth && stack.context.type == type_Seq && (input.next != 45 || !isSep(input.peek(1)))) && input.next != -1 && !isBreakSpace(input.next) && input.next != 35) input.acceptToken(blockEnd, -depth);
	}
}, { contextual: true });
const blockMark = new ExternalTokenizer((input, stack) => {
	if (stack.context.type == type_Flow) {
		if (input.next == 63) {
			input.advance();
			if (isSep(input.next)) input.acceptToken(flowMapMark);
		}
		return;
	}
	if (input.next == 45) {
		input.advance();
		if (isSep(input.next)) input.acceptToken(stack.context.type == type_Seq && stack.context.depth == findColumn(input, input.pos - 1) ? sequenceContinueMark : sequenceStartMark);
	} else if (input.next == 63) {
		input.advance();
		if (isSep(input.next)) input.acceptToken(stack.context.type == type_Map && stack.context.depth == findColumn(input, input.pos - 1) ? explicitMapContinueMark : explicitMapStartMark);
	} else {
		let start = input.pos;
		for (;;) if (isNonBreakSpace(input.next)) {
			if (input.pos == start) return;
			input.advance();
		} else if (input.next == 33) readTag(input);
		else if (input.next == 38) readAnchor(input);
		else if (input.next == 42) {
			readAnchor(input);
			break;
		} else if (input.next == 39 || input.next == 34) {
			if (readQuoted(input, true)) break;
			return;
		} else if (input.next == 91 || input.next == 123) {
			if (!scanBrackets(input)) return;
			break;
		} else {
			readPlain(input, true, false, 0);
			break;
		}
		while (isNonBreakSpace(input.next)) input.advance();
		if (input.next == 58) {
			if (input.pos == start && stack.canShift(Colon)) return;
			if (isSep(input.peek(1))) input.acceptTokenTo(stack.context.type == type_Map && stack.context.depth == findColumn(input, start) ? mapContinueMark : mapStartMark, start);
		}
	}
}, { contextual: true });
function uriChar(ch) {
	return ch > 32 && ch < 127 && ch != 34 && ch != 37 && ch != 44 && ch != 60 && ch != 62 && ch != 92 && ch != 94 && ch != 96 && ch != 123 && ch != 124 && ch != 125;
}
function hexChar(ch) {
	return ch >= 48 && ch <= 57 || ch >= 97 && ch <= 102 || ch >= 65 && ch <= 70;
}
function readUriChar(input, quoted) {
	if (input.next == 37) {
		input.advance();
		if (hexChar(input.next)) input.advance();
		if (hexChar(input.next)) input.advance();
		return true;
	} else if (uriChar(input.next) || quoted && input.next == 44) {
		input.advance();
		return true;
	}
	return false;
}
function readTag(input) {
	input.advance();
	if (input.next == 60) {
		input.advance();
		for (;;) if (!readUriChar(input, true)) {
			if (input.next == 62) input.advance();
			break;
		}
	} else while (readUriChar(input, false));
}
function readAnchor(input) {
	input.advance();
	while (!isSep(input.next) && charTag(input.next) != "f") input.advance();
}
function readQuoted(input, scan) {
	let quote = input.next, lineBreak = false, start = input.pos;
	input.advance();
	for (;;) {
		let ch = input.next;
		if (ch < 0) break;
		input.advance();
		if (ch == quote) {
			if (ch == 39) {
				if (input.next == 39) input.advance();
				else break;
			} else break;
		} else if (ch == 92 && quote == 34) {
			if (input.next >= 0) input.advance();
		} else if (isBreakSpace(ch)) {
			if (scan) return false;
			lineBreak = true;
		} else if (scan && input.pos >= start + 1024) return false;
	}
	return !lineBreak;
}
function scanBrackets(input) {
	for (let stack = [], end = input.pos + 1024;;) if (input.next == 91 || input.next == 123) {
		stack.push(input.next);
		input.advance();
	} else if (input.next == 39 || input.next == 34) {
		if (!readQuoted(input, true)) return false;
	} else if (input.next == 93 || input.next == 125) {
		if (stack[stack.length - 1] != input.next - 2) return false;
		stack.pop();
		input.advance();
		if (!stack.length) return true;
	} else if (input.next < 0 || input.pos > end || isBreakSpace(input.next)) return false;
	else input.advance();
}
const charTable = "iiisiiissisfissssssssssssisssiiissssssssssssssssssssssssssfsfssissssssssssssssssssssssssssfif";
function charTag(ch) {
	if (ch < 33) return "u";
	if (ch > 125) return "s";
	return charTable[ch - 33];
}
function isSafe(ch, inFlow) {
	let tag = charTag(ch);
	return tag != "u" && !(inFlow && tag == "f");
}
function readPlain(input, scan, inFlow, indent) {
	if (charTag(input.next) == "s" || (input.next == 63 || input.next == 58 || input.next == 45) && isSafe(input.peek(1), inFlow)) input.advance();
	else return false;
	let start = input.pos;
	for (;;) {
		let next = input.next, off = 0, lineIndent = indent + 1;
		while (isSpace(next)) {
			if (isBreakSpace(next)) {
				if (scan) return false;
				lineIndent = 0;
			} else lineIndent++;
			next = input.peek(++off);
		}
		if (!(next >= 0 && (next == 58 ? isSafe(input.peek(off + 1), inFlow) : next == 35 ? input.peek(off - 1) != 32 : isSafe(next, inFlow))) || !inFlow && lineIndent <= indent || lineIndent == 0 && !inFlow && (three(input, 45, off) || three(input, 46, off))) break;
		if (scan && charTag(next) == "f") return false;
		for (let i = off; i >= 0; i--) input.advance();
		if (scan && input.pos > start + 1024) return false;
	}
	return true;
}
const literals = new ExternalTokenizer((input, stack) => {
	if (input.next == 33) {
		readTag(input);
		input.acceptToken(Tag);
	} else if (input.next == 38 || input.next == 42) {
		let token = input.next == 38 ? Anchor : Alias;
		readAnchor(input);
		input.acceptToken(token);
	} else if (input.next == 39 || input.next == 34) {
		readQuoted(input, false);
		input.acceptToken(QuotedLiteral);
	} else if (readPlain(input, false, stack.context.type == type_Flow, stack.context.depth)) input.acceptToken(Literal);
});
const blockLiteral = new ExternalTokenizer((input, stack) => {
	let indent = stack.context.type == type_Lit ? stack.context.depth : -1, upto = input.pos;
	scan: for (;;) {
		let depth = 0, next = input.next;
		while (next == 32) next = input.peek(++depth);
		if (!depth && (three(input, 45, depth) || three(input, 46, depth))) break;
		if (!isBreakSpace(next)) {
			if (indent < 0) indent = Math.max(stack.context.depth + 1, depth);
			if (depth < indent) break;
		}
		for (;;) {
			if (input.next < 0) break scan;
			let isBreak = isBreakSpace(input.next);
			input.advance();
			if (isBreak) continue scan;
			upto = input.pos;
		}
	}
	input.acceptTokenTo(BlockLiteralContent, upto);
});
const yamlHighlighting = styleTags({
	DirectiveName: tags$1.keyword,
	DirectiveContent: tags$1.attributeValue,
	"DirectiveEnd DocEnd": tags$1.meta,
	QuotedLiteral: tags$1.string,
	BlockLiteralHeader: tags$1.special(tags$1.string),
	BlockLiteralContent: tags$1.content,
	Literal: tags$1.content,
	"Key/Literal Key/QuotedLiteral": tags$1.definition(tags$1.propertyName),
	"Anchor Alias": tags$1.labelName,
	Tag: tags$1.typeName,
	Comment: tags$1.lineComment,
	": , -": tags$1.separator,
	"?": tags$1.punctuation,
	"[ ]": tags$1.squareBracket,
	"{ }": tags$1.brace
});
const parser$3 = LRParser.deserialize({
	version: 14,
	states: "5lQ!ZQgOOO#PQfO'#CpO#uQfO'#DOOOQR'#Dv'#DvO$qQgO'#DRO%gQdO'#DUO%nQgO'#DUO&ROaO'#D[OOQR'#Du'#DuO&{QgO'#D^O'rQgO'#D`OOQR'#Dt'#DtO(iOqO'#DbOOQP'#Dj'#DjO(zQaO'#CmO)YQgO'#CmOOQP'#Cm'#CmQ)jQaOOQ)uQgOOQ]QgOOO*PQdO'#CrO*nQdO'#CtOOQO'#Dw'#DwO+]Q`O'#CxO+hQdO'#CwO+rQ`O'#CwOOQO'#Cv'#CvO+wQdO'#CvOOQO'#Cq'#CqO,UQ`O,59[O,^QfO,59[OOQR,59[,59[OOQO'#Cx'#CxO,eQ`O'#DPO,pQdO'#DPOOQO'#Dx'#DxO,zQdO'#DxO-XQ`O,59jO-aQfO,59jOOQR,59j,59jOOQR'#DS'#DSO-hQcO,59mO-sQgO'#DVO.TQ`O'#DVO.YQcO,59pOOQR'#DX'#DXO#|QfO'#DWO.hQcO'#DWOOQR,59v,59vO.yOWO,59vO/OOaO,59vO/WOaO,59vO/cQgO'#D_OOQR,59x,59xO0VQgO'#DaOOQR,59z,59zOOQP,59|,59|O0yOaO,59|O1ROaO,59|O1aOqO,59|OOQP-E7h-E7hO1oQgO,59XOOQP,59X,59XO2PQaO'#DeO2_QgO'#DeO2oQgO'#DkOOQP'#Dk'#DkQ)jQaOOO3PQdO'#CsOOQO,59^,59^O3kQdO'#CuOOQO,59`,59`OOQO,59c,59cO4VQdO,59cO4aQdO'#CzO4kQ`O'#CzOOQO,59b,59bOOQU,5:Q,5:QOOQR1G.v1G.vO4pQ`O1G.vOOQU-E7d-E7dO4xQdO,59kOOQO,59k,59kO5SQdO'#DQO5^Q`O'#DQOOQO,5:d,5:dOOQU,5:R,5:ROOQR1G/U1G/UO5cQ`O1G/UOOQU-E7e-E7eO5kQgO'#DhO5xQcO1G/XOOQR1G/X1G/XOOQR,59q,59qO6TQgO,59qO6eQdO'#DiO6lQgO'#DiO7PQcO1G/[OOQR1G/[1G/[OOQR,59r,59rO#|QfO,59rOOQR1G/b1G/bO7_OWO1G/bO7dOaO1G/bOOQR,59y,59yOOQR,59{,59{OOQP1G/h1G/hO7lOaO1G/hO7tOaO1G/hO8POaO1G/hOOQP1G.s1G.sO8_QgO,5:POOQP,5:P,5:POOQP,5:V,5:VOOQP-E7i-E7iOOQO,59_,59_OOQO,59a,59aOOQO1G.}1G.}OOQO,59f,59fO8oQdO,59fOOQR7+$b7+$bP,XQ`O'#DfOOQO1G/V1G/VOOQO,59l,59lO8yQdO,59lOOQR7+$p7+$pP9TQ`O'#DgOOQR'#DT'#DTOOQR,5:S,5:SOOQR-E7f-E7fOOQR7+$s7+$sOOQR1G/]1G/]O9YQgO'#DYO9jQ`O'#DYOOQR,5:T,5:TO#|QfO'#DZO9oQcO'#DZOOQR-E7g-E7gOOQR7+$v7+$vOOQR1G/^1G/^OOQR7+$|7+$|O:QOWO7+$|OOQP7+%S7+%SO:VOaO7+%SO:_OaO7+%SOOQP1G/k1G/kOOQO1G/Q1G/QOOQO1G/W1G/WOOQR,59t,59tO:jQgO,59tOOQR,59u,59uO#|QfO,59uOOQR<<Hh<<HhOOQP<<Hn<<HnO:zOaO<<HnOOQR1G/`1G/`OOQR1G/a1G/aOOQPAN>YAN>Y",
	stateData: ";S~O!fOS!gOS^OS~OP_OQbORSOTUOWROXROYYOZZO[XOcPOqQO!PVO!V[O!cTO~O`cO~P]OVkOWROXROYeOZfO[dOcPOmhOqQO~OboO~P!bOVtOWROXROYeOZfO[dOcPOmrOqQO~OpwO~P#WORSOTUOWROXROYYOZZO[XOcPOqQO!PVO!cTO~OSvP!avP!bvP~P#|OWROXROYeOZfO[dOcPOqQO~OmzO~P%OOm!OOUzP!azP!bzP!dzP~P#|O^!SO!b!QO!f!TO!g!RO~ORSOTUOWROXROcPOqQO!PVO!cTO~OY!UOP!QXQ!QX!V!QX!`!QXS!QX!a!QX!b!QXU!QXm!QX!d!QX~P&aO[!WOP!SXQ!SX!V!SX!`!SXS!SX!a!SX!b!SXU!SXm!SX!d!SX~P&aO^!ZO!W![O!b!YO!f!]O!g!YO~OP!_O!V[OQaX!`aX~OPaXQaX!VaX!`aX~P#|OP!bOQ!cO!V[O~OP_O!V[O~P#|OWROXROY!fOcPOqQObfXmfXofXpfX~OWROXRO[!hOcPOqQObhXmhXohXphX~ObeXmlXoeX~ObkXokX~P%OOm!kO~Om!lObnPonP~P%OOb!pOo!oO~Ob!pO~P!bOm!sOosXpsX~OosXpsX~P%OOm!uOotPptP~P%OOo!xOp!yO~Op!yO~P#WOS!|O!a#OO!b#OO~OUyX!ayX!byX!dyX~P#|Om#QO~OU#SO!a#UO!b#UO!d#RO~Om#WOUzX!azX!bzX!dzX~O]#XO~O!b#XO!g#YO~O^#ZO!b#XO!g#YO~OP!RXQ!RX!V!RX!`!RXS!RX!a!RX!b!RXU!RXm!RX!d!RX~P&aOP!TXQ!TX!V!TX!`!TXS!TX!a!TX!b!TXU!TXm!TX!d!TX~P&aO!b#^O!g#^O~O^#_O!b#^O!f#`O!g#^O~O^#_O!W#aO!b#^O!g#^O~OPaaQaa!Vaa!`aa~P#|OP#cO!V[OQ!XX!`!XX~OP!XXQ!XX!V!XX!`!XX~P#|OP_O!V[OQ!_X!`!_X~P#|OWROXROcPOqQObgXmgXogXpgX~OWROXROcPOqQObiXmiXoiXpiX~Obkaoka~P%OObnXonX~P%OOm#kO~Ob#lOo!oO~Oosapsa~P%OOotXptX~P%OOm#pO~Oo!xOp#qO~OSwP!awP!bwP~P#|OS!|O!a#vO!b#vO~OUya!aya!bya!dya~P#|Om#xO~P%OOm#{OU}P!a}P!b}P!d}P~P#|OU#SO!a$OO!b$OO!d#RO~O]$QO~O!b$QO!g$RO~O!b$SO!g$SO~O^$TO!b$SO!g$SO~O^$TO!b$SO!f$UO!g$SO~OP!XaQ!Xa!V!Xa!`!Xa~P#|Obnaona~P%OOotapta~P%OOo!xO~OU|X!a|X!b|X!d|X~P#|Om$ZO~Om$]OU}X!a}X!b}X!d}X~O]$^O~O!b$_O!g$_O~O^$`O!b$_O!g$_O~OU|a!a|a!b|a!d|a~P#|O!b$cO!g$cO~O",
	goto: ",]!mPPPPPPPPPPPPPPPPP!nPP!v#v#|$`#|$c$f$j$nP%VPPP!v%Y%^%a%{&O%a&R&U&X&_&b%aP&e&{&e'O'RPP']'a'g'm's'y(XPPPPPPPP(_)e*X+c,VUaObcR#e!c!{ROPQSTUXY_bcdehknrtvz!O!U!W!_!b!c!f!h!k!l!s!u!|#Q#R#S#W#c#k#p#x#{$Z$]QmPR!qnqfPQThknrtv!k!l!s!u#R#k#pR!gdR!ieTlPnTjPnSiPnSqQvQ{TQ!mkQ!trQ!vtR#y#RR!nkTsQvR!wt!RWOSUXY_bcz!O!U!W!_!b!c!|#Q#S#W#c#x#{$Z$]RySR#t!|R|TR|UQ!PUR#|#SR#z#RR#z#SyZOSU_bcz!O!_!b!c!|#Q#S#W#c#x#{$Z$]R!VXR!XYa]O^abc!a!c!eT!da!eQnPR!rnQvQR!{vQ!}yR#u!}Q#T|R#}#TW^Obc!cS!^^!aT!aa!eQ!eaR#f!eW`Obc!cQxSS}U#SQ!`_Q#PzQ#V!OQ#b!_Q#d!bQ#s!|Q#w#QQ$P#WQ$V#cQ$Y#xQ$[#{Q$a$ZR$b$]xZOSU_bcz!O!_!b!c!|#Q#S#W#c#x#{$Z$]Q!VXQ!XYQ#[!UR#]!W!QWOSUXY_bcz!O!U!W!_!b!c!|#Q#S#W#c#x#{$Z$]pfPQThknrtv!k!l!s!u#R#k#pQ!gdQ!ieQ#g!fR#h!hSgPn^pQTkrtv#RQ!jhQ#i!kQ#j!lQ#n!sQ#o!uQ$W#kR$X#pQuQR!zv",
	nodeNames: "⚠ DirectiveEnd DocEnd - - ? ? ? Literal QuotedLiteral Anchor Alias Tag BlockLiteralContent Comment Stream BOM Document ] [ FlowSequence Item Tagged Anchored Anchored Tagged FlowMapping Pair Key : Pair , } { FlowMapping Pair Pair BlockSequence Item Item BlockMapping Pair Pair Key Pair Pair BlockLiteral BlockLiteralHeader Tagged Anchored Anchored Tagged Directive DirectiveName DirectiveContent Document",
	maxTerm: 74,
	context: indentation,
	nodeProps: [
		[
			"isolate",
			-3,
			8,
			9,
			14,
			""
		],
		[
			"openedBy",
			18,
			"[",
			32,
			"{"
		],
		[
			"closedBy",
			19,
			"]",
			33,
			"}"
		]
	],
	propSources: [yamlHighlighting],
	skippedNodes: [0],
	repeatNodeCount: 6,
	tokenData: "-Y~RnOX#PXY$QYZ$]Z]#P]^$]^p#Ppq$Qqs#Pst$btu#Puv$yv|#P|}&e}![#P![!]'O!]!`#P!`!a'i!a!}#P!}#O*g#O#P#P#P#Q+Q#Q#o#P#o#p+k#p#q'i#q#r,U#r;'S#P;'S;=`#z<%l?HT#P?HT?HU,o?HUO#PQ#UU!WQOY#PZp#Ppq#hq;'S#P;'S;=`#z<%lO#PQ#kTOY#PZs#Pt;'S#P;'S;=`#z<%lO#PQ#}P;=`<%l#P~$VQ!f~XY$Qpq$Q~$bO!g~~$gS^~OY$bZ;'S$b;'S;=`$s<%lO$b~$vP;=`<%l$bR%OX!WQOX%kXY#PZ]%k]^#P^p%kpq#hq;'S%k;'S;=`&_<%lO%kR%rX!WQ!VPOX%kXY#PZ]%k]^#P^p%kpq#hq;'S%k;'S;=`&_<%lO%kR&bP;=`<%l%kR&lUoP!WQOY#PZp#Ppq#hq;'S#P;'S;=`#z<%lO#PR'VUmP!WQOY#PZp#Ppq#hq;'S#P;'S;=`#z<%lO#PR'p[!PP!WQOY#PZp#Ppq#hq{#P{|(f|}#P}!O(f!O!R#P!R![)p![;'S#P;'S;=`#z<%lO#PR(mW!PP!WQOY#PZp#Ppq#hq!R#P!R![)V![;'S#P;'S;=`#z<%lO#PR)^U!PP!WQOY#PZp#Ppq#hq;'S#P;'S;=`#z<%lO#PR)wY!PP!WQOY#PZp#Ppq#hq{#P{|)V|}#P}!O)V!O;'S#P;'S;=`#z<%lO#PR*nUcP!WQOY#PZp#Ppq#hq;'S#P;'S;=`#z<%lO#PR+XUbP!WQOY#PZp#Ppq#hq;'S#P;'S;=`#z<%lO#PR+rUqP!WQOY#PZp#Ppq#hq;'S#P;'S;=`#z<%lO#PR,]UpP!WQOY#PZp#Ppq#hq;'S#P;'S;=`#z<%lO#PR,vU`P!WQOY#PZp#Ppq#hq;'S#P;'S;=`#z<%lO#P",
	tokenizers: [
		newlines,
		blockMark,
		literals,
		blockLiteral,
		0,
		1
	],
	topRules: { "Stream": [0, 15] },
	tokenPrec: 0
});

// ../../../../../../..node_modules/@codemirror/lang-yaml/dist/index.js
init_dist$4();
init_dist$8();
init_dist$6();
init_dist$2();
const parser$2 = /*@__PURE__*/ LRParser.deserialize({
	version: 14,
	states: "!vOQOPOOO]OPO'#C_OhOPO'#C^OOOO'#Cc'#CcOpOPO'#CaQOOOOOO{OPOOOOOO'#Cb'#CbO!WOPO'#C`O!`OPO,58xOOOO-E6a-E6aOOOO-E6`-E6`OOOO'#C_'#C_OOOO1G.d1G.d",
	stateData: "!h~OXPOYROWTP~OWVXXRXYRX~OYVOXSP~OXROYROWTX~OXROYROWTP~OYVOXSX~OX[O~OXY~",
	goto: "vWPPX[beioRUOQQOR]XRXQTTOUQWQRZWSSOURYS",
	nodeNames: "⚠ Document Frontmatter DashLine FrontmatterContent Body",
	maxTerm: 10,
	skippedNodes: [0],
	repeatNodeCount: 2,
	tokenData: "$z~RXOYnYZ!^Z]n]^!^^}n}!O!i!O;'Sn;'S;=`!c<%lOn~qXOYnYZ!^Z]n]^!^^;'Sn;'S;=`!c<%l~n~On~~!^~!cOY~~!fP;=`<%ln~!lZOYnYZ!^Z]n]^!^^}n}!O#_!O;'Sn;'S;=`!c<%l~n~On~~!^~#bZOYnYZ!^Z]n]^!^^}n}!O$T!O;'Sn;'S;=`!c<%l~n~On~~!^~$WXOYnYZ$sZ]n]^$s^;'Sn;'S;=`!c<%l~n~On~~$s~$zOX~Y~",
	tokenizers: [0],
	topRules: { "Document": [0, 1] },
	tokenPrec: 67
});
/**
A language provider based on the [Lezer YAML
parser](https://github.com/lezer-parser/yaml), extended with
highlighting and indentation information.
*/
const yamlLanguage = /*@__PURE__*/ LRLanguage.define({
	name: "yaml",
	parser: /*@__PURE__*/ parser$3.configure({ props: [/*@__PURE__*/ indentNodeProp.add({
		Stream: (cx) => {
			for (let before = cx.node.resolve(cx.pos, -1); before && before.to >= cx.pos; before = before.parent) {
				if (before.name == "BlockLiteralContent" && before.from < before.to) return cx.baseIndentFor(before);
				if (before.name == "BlockLiteral") return cx.baseIndentFor(before) + cx.unit;
				if (before.name == "BlockSequence" || before.name == "BlockMapping") return cx.column(before.firstChild.from, 1);
				if (before.name == "QuotedLiteral") return null;
				if (before.name == "Literal") {
					let col = cx.column(before.from, 1);
					if (col == cx.lineIndent(before.from, 1)) return col;
					if (before.to > cx.pos) return null;
				}
			}
			return null;
		},
		FlowMapping: /*@__PURE__*/ delimitedIndent({ closing: "}" }),
		FlowSequence: /*@__PURE__*/ delimitedIndent({ closing: "]" })
	}), /*@__PURE__*/ foldNodeProp.add({
		"FlowMapping FlowSequence": foldInside,
		"Item Pair BlockLiteral": (node, state) => ({
			from: state.doc.lineAt(node.from).to,
			to: node.to
		})
	})] }),
	languageData: {
		commentTokens: { line: "#" },
		indentOnInput: /^\s*[\]\}]$/
	}
});
const frontmatterLanguage = /*@__PURE__*/ LRLanguage.define({
	name: "yaml-frontmatter",
	parser: /*@__PURE__*/ parser$2.configure({ props: [/*@__PURE__*/ styleTags({ DashLine: tags$1.meta })] })
});
/**
Returns language support for a document parsed as `config.content`
with an optional YAML "frontmatter" delimited by lines that
contain three dashes.
*/
function yamlFrontmatter(config) {
	let { language, support } = config.content instanceof LanguageSupport ? config.content : {
		language: config.content,
		support: []
	};
	return new LanguageSupport(frontmatterLanguage.configure({ wrap: parseMixed((node) => {
		return node.name == "FrontmatterContent" ? { parser: yamlLanguage.parser } : node.name == "Body" ? { parser: language.parser } : null;
	}) }), support);
}

// ../../../../../../..node_modules/@codemirror/autocomplete/dist/index.js
function toSet(chars) {
	let flat = Object.keys(chars).join("");
	let words = /\w/.test(flat);
	if (words) flat = flat.replace(/\w/g, "");
	return `[${words ? "\\w" : ""}${flat.replace(/[^\w\s]/g, "\\$&")}]`;
}
function prefixMatch(options) {
	let first = Object.create(null), rest = Object.create(null);
	for (let { label } of options) {
		first[label[0]] = true;
		for (let i = 1; i < label.length; i++) rest[label[i]] = true;
	}
	let source = toSet(first) + toSet(rest) + "*$";
	return [new RegExp("^" + source), new RegExp(source)];
}
/**
Given a a fixed array of options, return an autocompleter that
completes them.
*/
function completeFromList(list) {
	let options = list.map((o) => typeof o == "string" ? { label: o } : o);
	let [validFor, match] = options.every((o) => /^\w+$/.test(o.label)) ? [/\w*$/, /\w+$/] : prefixMatch(options);
	return (context) => {
		let token = context.matchBefore(match);
		return token || context.explicit ? {
			from: token ? token.from : context.pos,
			options,
			validFor
		} : null;
	};
}
function cur(state) {
	return state.selection.main.from;
}
function ensureAnchor(expr, start) {
	var _a;
	let { source } = expr;
	let addStart = start && source[0] != "^", addEnd = source[source.length - 1] != "$";
	if (!addStart && !addEnd) return expr;
	return new RegExp(`${addStart ? "^" : ""}(?:${source})${addEnd ? "$" : ""}`, (_a = expr.flags) !== null && _a !== void 0 ? _a : expr.ignoreCase ? "i" : "");
}
/**
Helper function that returns a transaction spec which inserts a
completion's text in the main selection range, and any other
selection range that has the same text in front of it.
*/
function insertCompletionText(state, text, from, to) {
	let { main } = state.selection, fromOff = from - main.from, toOff = to - main.from;
	return {
		...state.changeByRange((range) => {
			if (range != main && from != to && state.sliceDoc(range.from + fromOff, range.from + toOff) != state.sliceDoc(from, to)) return { range };
			let lines = state.toText(text);
			return {
				changes: {
					from: range.from + fromOff,
					to: to == main.from ? range.to : range.from + toOff,
					insert: lines
				},
				range: EditorSelection.cursor(range.from + fromOff + lines.length)
			};
		}),
		scrollIntoView: true,
		userEvent: "input.complete"
	};
}
function asSource(source) {
	if (!Array.isArray(source)) return source;
	let known = SourceCache.get(source);
	if (!known) SourceCache.set(source, known = completeFromList(source));
	return known;
}
function joinClass(a, b) {
	return a ? b ? a + " " + b : a : b;
}
function defaultPositionInfo(view, list, option, info, space, tooltip) {
	let rtl = view.textDirection == Direction.RTL, left = rtl, narrow = false;
	let side = "top", offset, maxWidth;
	let spaceLeft = list.left - space.left, spaceRight = space.right - list.right;
	let infoWidth = info.right - info.left, infoHeight = info.bottom - info.top;
	if (left && spaceLeft < Math.min(infoWidth, spaceRight)) left = false;
	else if (!left && spaceRight < Math.min(infoWidth, spaceLeft)) left = true;
	if (infoWidth <= (left ? spaceLeft : spaceRight)) {
		offset = Math.max(space.top, Math.min(option.top, space.bottom - infoHeight)) - list.top;
		maxWidth = Math.min(400, left ? spaceLeft : spaceRight);
	} else {
		narrow = true;
		maxWidth = Math.min(400, (rtl ? list.right : space.right - list.left) - 30);
		let spaceBelow = space.bottom - list.bottom;
		if (spaceBelow >= infoHeight || spaceBelow > list.top) offset = option.bottom - list.top;
		else {
			side = "bottom";
			offset = list.bottom - option.top;
		}
	}
	let scaleY = (list.bottom - list.top) / tooltip.offsetHeight;
	let scaleX = (list.right - list.left) / tooltip.offsetWidth;
	return {
		style: `${side}: ${offset / scaleY}px; max-width: ${maxWidth / scaleX}px`,
		class: "cm-completionInfo-" + (narrow ? rtl ? "left-narrow" : "right-narrow" : left ? "left" : "right")
	};
}
function optionContent(config) {
	let content = config.addToOptions.slice();
	if (config.icons) content.push({
		render(completion) {
			let icon = document.createElement("div");
			icon.classList.add("cm-completionIcon");
			if (completion.type) icon.classList.add(...completion.type.split(/\s+/g).map((cls) => "cm-completionIcon-" + cls));
			icon.setAttribute("aria-hidden", "true");
			return icon;
		},
		position: 20
	});
	content.push({
		render(completion, _s, _v, match) {
			let labelElt = document.createElement("span");
			labelElt.className = "cm-completionLabel";
			let label = completion.displayLabel || completion.label, off = 0;
			for (let j = 0; j < match.length;) {
				let from = match[j++], to = match[j++];
				if (from > off) labelElt.appendChild(document.createTextNode(label.slice(off, from)));
				let span = labelElt.appendChild(document.createElement("span"));
				span.appendChild(document.createTextNode(label.slice(from, to)));
				span.className = "cm-completionMatchedText";
				off = to;
			}
			if (off < label.length) labelElt.appendChild(document.createTextNode(label.slice(off)));
			return labelElt;
		},
		position: 50
	}, {
		render(completion) {
			if (!completion.detail) return null;
			let detailElt = document.createElement("span");
			detailElt.className = "cm-completionDetail";
			detailElt.textContent = completion.detail;
			return detailElt;
		},
		position: 80
	});
	return content.sort((a, b) => a.position - b.position).map((a) => a.render);
}
function rangeAroundSelected(total, selected, max) {
	if (total <= max) return {
		from: 0,
		to: total
	};
	if (selected < 0) selected = 0;
	if (selected <= total >> 1) {
		let off = Math.floor(selected / max);
		return {
			from: off * max,
			to: (off + 1) * max
		};
	}
	let off = Math.ceil((total - selected) / max);
	return {
		from: total - off * max,
		to: total - (off - 1) * max
	};
}
function completionTooltip(stateField, applyCompletion) {
	return (view) => new CompletionTooltip(view, stateField, applyCompletion);
}
function scrollIntoView(container, element) {
	let parent = container.getBoundingClientRect();
	let self = element.getBoundingClientRect();
	let scaleY = parent.height / container.offsetHeight;
	if (self.top < parent.top) container.scrollTop -= (parent.top - self.top) / scaleY;
	else if (self.bottom > parent.bottom) container.scrollTop += (self.bottom - parent.bottom) / scaleY;
}
function score(option) {
	return (option.boost || 0) * 100 + (option.apply ? 10 : 0) + (option.info ? 5 : 0) + (option.type ? 1 : 0);
}
function sortOptions(active, state) {
	let options = [];
	let sections = null, dynamicSectionScore = null;
	let addOption = (option) => {
		options.push(option);
		let { section } = option.completion;
		if (section) {
			if (!sections) sections = [];
			let name = typeof section == "string" ? section : section.name;
			if (!sections.some((s) => s.name == name)) sections.push(typeof section == "string" ? { name } : section);
		}
	};
	let conf = state.facet(completionConfig);
	for (let a of active) if (a.hasResult()) {
		let getMatch = a.result.getMatch;
		if (a.result.filter === false) for (let option of a.result.options) addOption(new Option(option, a.source, getMatch ? getMatch(option) : [], 1e9 - options.length));
		else {
			let pattern = state.sliceDoc(a.from, a.to), match;
			let matcher = conf.filterStrict ? new StrictMatcher(pattern) : new FuzzyMatcher(pattern);
			for (let option of a.result.options) if (match = matcher.match(option.label)) {
				let matched = !option.displayLabel ? match.matched : getMatch ? getMatch(option, match.matched) : [];
				let score = match.score + (option.boost || 0);
				addOption(new Option(option, a.source, matched, score));
				if (typeof option.section == "object" && option.section.rank === "dynamic") {
					let { name } = option.section;
					if (!dynamicSectionScore) dynamicSectionScore = Object.create(null);
					dynamicSectionScore[name] = Math.max(score, dynamicSectionScore[name] || -1e9);
				}
			}
		}
	}
	if (sections) {
		let sectionOrder = Object.create(null), pos = 0;
		let cmp = (a, b) => {
			return (a.rank === "dynamic" && b.rank === "dynamic" ? dynamicSectionScore[b.name] - dynamicSectionScore[a.name] : 0) || (typeof a.rank == "number" ? a.rank : 1e9) - (typeof b.rank == "number" ? b.rank : 1e9) || (a.name < b.name ? -1 : 1);
		};
		for (let s of sections.sort(cmp)) {
			pos -= 1e5;
			sectionOrder[s.name] = pos;
		}
		for (let option of options) {
			let { section } = option.completion;
			if (section) option.score += sectionOrder[typeof section == "string" ? section : section.name];
		}
	}
	let result = [], prev = null;
	let compare = conf.compareCompletions;
	for (let opt of options.sort((a, b) => b.score - a.score || compare(a.completion, b.completion))) {
		let cur = opt.completion;
		if (!prev || prev.label != cur.label || prev.detail != cur.detail || prev.type != null && cur.type != null && prev.type != cur.type || prev.apply != cur.apply || prev.boost != cur.boost) result.push(opt);
		else if (score(opt.completion) > score(prev)) result[result.length - 1] = opt;
		prev = opt.completion;
	}
	return result;
}
function sameResults(a, b) {
	if (a == b) return true;
	for (let iA = 0, iB = 0;;) {
		while (iA < a.length && !a[iA].hasResult()) iA++;
		while (iB < b.length && !b[iB].hasResult()) iB++;
		let endA = iA == a.length, endB = iB == b.length;
		if (endA || endB) return endA == endB;
		if (a[iA++].result != b[iB++].result) return false;
	}
}
function makeAttrs(id, selected) {
	let result = {
		"aria-autocomplete": "list",
		"aria-haspopup": "listbox",
		"aria-controls": id
	};
	if (selected > -1) result["aria-activedescendant"] = id + "-" + selected;
	return result;
}
function getUpdateType(tr, conf) {
	if (tr.isUserEvent("input.complete")) {
		let completion = tr.annotation(pickedCompletion);
		if (completion && conf.activateOnCompletion(completion)) return 12;
	}
	let typing = tr.isUserEvent("input.type");
	return typing && conf.activateOnTyping ? 5 : typing ? 1 : tr.isUserEvent("delete.backward") ? 2 : tr.selection ? 8 : tr.docChanged ? 16 : 0;
}
function checkValid(validFor, state, from, to) {
	if (!validFor) return false;
	let text = state.sliceDoc(from, to);
	return typeof validFor == "function" ? validFor(text, from, to, state) : ensureAnchor(validFor, true).test(text);
}
function applyCompletion(view, option) {
	const apply = option.completion.apply || option.completion.label;
	let result = view.state.field(completionState).active.find((a) => a.source == option.source);
	if (!(result instanceof ActiveResult)) return false;
	if (typeof apply == "string") view.dispatch({
		...insertCompletionText(view.state, apply, result.from, result.to),
		annotations: pickedCompletion.of(option.completion)
	});
	else apply(view, option.completion, result.from, result.to);
	return true;
}
/**
Returns a command that moves the completion selection forward or
backward by the given amount.
*/
function moveCompletionSelection(forward, by = "option") {
	return (view) => {
		let cState = view.state.field(completionState, false);
		if (!cState || !cState.open || cState.open.disabled || Date.now() - cState.open.timestamp < view.state.facet(completionConfig).interactionDelay) return false;
		let step = 1, tooltip;
		if (by == "page" && (tooltip = getTooltip(view, cState.open.tooltip))) step = Math.max(2, Math.floor(tooltip.dom.offsetHeight / tooltip.dom.querySelector("li").offsetHeight) - 1);
		let { length } = cState.open.options;
		let selected = cState.open.selected > -1 ? cState.open.selected + step * (forward ? 1 : -1) : forward ? 0 : length - 1;
		if (selected < 0) selected = by == "page" ? 0 : length - 1;
		else if (selected >= length) selected = by == "page" ? length - 1 : 0;
		view.dispatch({ effects: setSelectedEffect.of(selected) });
		return true;
	};
}
function closing(ch) {
	for (let i = 0; i < 16; i += 2) if (definedClosing.charCodeAt(i) == ch) return definedClosing.charAt(i + 1);
	return fromCodePoint(ch < 128 ? ch : ch + 1);
}
function config$1(state, pos) {
	return state.languageDataAt("closeBrackets", pos)[0] || defaults;
}
/**
Implements the extension's behavior on text insertion. If the
given string counts as a bracket in the language around the
selection, and replacing the selection with it requires custom
behavior (inserting a closing version or skipping past a
previously-closed bracket), this function returns a transaction
representing that custom behavior. (You only need this if you want
to programmatically insert brackets—the
[`closeBrackets`](https://codemirror.net/6/docs/ref/#autocomplete.closeBrackets) extension will
take care of running this for user input.)
*/
function insertBracket(state, bracket) {
	let conf = config$1(state, state.selection.main.head);
	let tokens = conf.brackets || defaults.brackets;
	for (let tok of tokens) {
		let closed = closing(codePointAt(tok, 0));
		if (bracket == tok) return closed == tok ? handleSame(state, tok, tokens.indexOf(tok + tok + tok) > -1, conf) : handleOpen(state, tok, closed, conf.before || defaults.before);
		if (bracket == closed && closedBracketAt(state, state.selection.main.from)) return handleClose(state, tok, closed);
	}
	return null;
}
function closedBracketAt(state, pos) {
	let found = false;
	state.field(bracketState).between(0, state.doc.length, (from) => {
		if (from == pos) found = true;
	});
	return found;
}
function nextChar(doc, pos) {
	let next = doc.sliceString(pos, pos + 2);
	return next.slice(0, codePointSize(codePointAt(next, 0)));
}
function handleOpen(state, open, close, closeBefore) {
	let dont = null, changes = state.changeByRange((range) => {
		if (!range.empty) return {
			changes: [{
				insert: open,
				from: range.from
			}, {
				insert: close,
				from: range.to
			}],
			effects: closeBracketEffect.of(range.to + open.length),
			range: EditorSelection.range(range.anchor + open.length, range.head + open.length)
		};
		let next = nextChar(state.doc, range.head);
		if (!next || /\s/.test(next) || closeBefore.indexOf(next) > -1) return {
			changes: {
				insert: open + close,
				from: range.head
			},
			effects: closeBracketEffect.of(range.head + open.length),
			range: EditorSelection.cursor(range.head + open.length)
		};
		return { range: dont = range };
	});
	return dont ? null : state.update(changes, {
		scrollIntoView: true,
		userEvent: "input.type"
	});
}
function handleClose(state, _open, close) {
	let dont = null, changes = state.changeByRange((range) => {
		if (range.empty && nextChar(state.doc, range.head) == close) return {
			changes: {
				from: range.head,
				to: range.head + close.length,
				insert: close
			},
			range: EditorSelection.cursor(range.head + close.length)
		};
		return dont = { range };
	});
	return dont ? null : state.update(changes, {
		scrollIntoView: true,
		userEvent: "input.type"
	});
}
function handleSame(state, token, allowTriple, config) {
	let stringPrefixes = config.stringPrefixes || defaults.stringPrefixes;
	let dont = null, changes = state.changeByRange((range) => {
		if (!range.empty) return {
			changes: [{
				insert: token,
				from: range.from
			}, {
				insert: token,
				from: range.to
			}],
			effects: closeBracketEffect.of(range.to + token.length),
			range: EditorSelection.range(range.anchor + token.length, range.head + token.length)
		};
		let pos = range.head, next = nextChar(state.doc, pos), start;
		if (next == token) {
			if (nodeStart(state, pos)) return {
				changes: {
					insert: token + token,
					from: pos
				},
				effects: closeBracketEffect.of(pos + token.length),
				range: EditorSelection.cursor(pos + token.length)
			};
			else if (closedBracketAt(state, pos)) {
				let content = allowTriple && state.sliceDoc(pos, pos + token.length * 3) == token + token + token ? token + token + token : token;
				return {
					changes: {
						from: pos,
						to: pos + content.length,
						insert: content
					},
					range: EditorSelection.cursor(pos + content.length)
				};
			}
		} else if (allowTriple && state.sliceDoc(pos - 2 * token.length, pos) == token + token && (start = canStartStringAt(state, pos - 2 * token.length, stringPrefixes)) > -1 && nodeStart(state, start)) return {
			changes: {
				insert: token + token + token + token,
				from: pos
			},
			effects: closeBracketEffect.of(pos + token.length),
			range: EditorSelection.cursor(pos + token.length)
		};
		else if (state.charCategorizer(pos)(next) != CharCategory.Word) {
			if (canStartStringAt(state, pos, stringPrefixes) > -1 && !probablyInString(state, pos, token, stringPrefixes)) return {
				changes: {
					insert: token + token,
					from: pos
				},
				effects: closeBracketEffect.of(pos + token.length),
				range: EditorSelection.cursor(pos + token.length)
			};
		}
		return { range: dont = range };
	});
	return dont ? null : state.update(changes, {
		scrollIntoView: true,
		userEvent: "input.type"
	});
}
function nodeStart(state, pos) {
	let tree = syntaxTree(state).resolveInner(pos + 1);
	return tree.parent && tree.from == pos;
}
function probablyInString(state, pos, quoteToken, prefixes) {
	let node = syntaxTree(state).resolveInner(pos, -1);
	let maxPrefix = prefixes.reduce((m, p) => Math.max(m, p.length), 0);
	for (let i = 0; i < 5; i++) {
		let start = state.sliceDoc(node.from, Math.min(node.to, node.from + quoteToken.length + maxPrefix));
		let quotePos = start.indexOf(quoteToken);
		if (!quotePos || quotePos > -1 && prefixes.indexOf(start.slice(0, quotePos)) > -1) {
			let first = node.firstChild;
			while (first && first.from == node.from && first.to - first.from > quoteToken.length + quotePos) {
				if (state.sliceDoc(first.to - quoteToken.length, first.to) == quoteToken) return false;
				first = first.firstChild;
			}
			return true;
		}
		let parent = node.to == pos && node.parent;
		if (!parent) break;
		node = parent;
	}
	return false;
}
function canStartStringAt(state, pos, prefixes) {
	let charCat = state.charCategorizer(pos);
	if (charCat(state.sliceDoc(pos - 1, pos)) != CharCategory.Word) return pos;
	for (let prefix of prefixes) {
		let start = pos - prefix.length;
		if (state.sliceDoc(start, pos) == prefix && charCat(state.sliceDoc(start - 1, start)) != CharCategory.Word) return start;
	}
	return -1;
}
/**
Returns an extension that enables autocompletion.
*/
function autocompletion(config = {}) {
	return [
		commitCharacters,
		completionState,
		completionConfig.of(config),
		completionPlugin,
		completionKeymapExt,
		baseTheme
	];
}
/**
Get the current completion status. When completions are available,
this will return `"active"`. When completions are pending (in the
process of being queried), this returns `"pending"`. Otherwise, it
returns `null`.
*/
function completionStatus(state) {
	let cState = state.field(completionState, false);
	return cState && cState.active.some((a) => a.isPending) ? "pending" : cState && cState.active.some((a) => a.state != 0) ? "active" : null;
}
var CompletionContext, Option, pickedCompletion, SourceCache, startCompletionEffect, closeCompletionEffect, FuzzyMatcher, StrictMatcher, completionConfig, setSelectedEffect, CompletionTooltip, CompletionDialog, CompletionState, baseAttrs, noAttrs, none$1, ActiveSource, ActiveResult, setActiveEffect, completionState, createTooltip, acceptCompletion, startCompletion, closeCompletion, RunningQuery, MaxUpdateCount, MinAbortTime, completionPlugin, windows, commitCharacters, baseTheme, defaults, closeBracketEffect, closedBracket, bracketState, definedClosing, android, completionKeymap, completionKeymapExt;
var init_dist$1 = __esmMin((() => {
	init_dist$9();
	init_dist$7();
	init_dist$4();
	CompletionContext = class {
		/**
		Create a new completion context. (Mostly useful for testing
		completion sources—in the editor, the extension will create
		these for you.)
		*/
		constructor(state, pos, explicit, view) {
			this.state = state;
			this.pos = pos;
			this.explicit = explicit;
			this.view = view;
			/**
			@internal
			*/
			this.abortListeners = [];
			/**
			@internal
			*/
			this.abortOnDocChange = false;
		}
		/**
		Get the extent, content, and (if there is a token) type of the
		token before `this.pos`.
		*/
		tokenBefore(types) {
			let token = syntaxTree(this.state).resolveInner(this.pos, -1);
			while (token && types.indexOf(token.name) < 0) token = token.parent;
			return token ? {
				from: token.from,
				to: this.pos,
				text: this.state.sliceDoc(token.from, this.pos),
				type: token.type
			} : null;
		}
		/**
		Get the match of the given expression directly before the
		cursor.
		*/
		matchBefore(expr) {
			let line = this.state.doc.lineAt(this.pos);
			let start = Math.max(line.from, this.pos - 250);
			let str = line.text.slice(start - line.from, this.pos - line.from);
			let found = str.search(ensureAnchor(expr, false));
			return found < 0 ? null : {
				from: start + found,
				to: this.pos,
				text: str.slice(found)
			};
		}
		/**
		Yields true when the query has been aborted. Can be useful in
		asynchronous queries to avoid doing work that will be ignored.
		*/
		get aborted() {
			return this.abortListeners == null;
		}
		/**
		Allows you to register abort handlers, which will be called when
		the query is
		[aborted](https://codemirror.net/6/docs/ref/#autocomplete.CompletionContext.aborted).
		
		By default, running queries will not be aborted for regular
		typing or backspacing, on the assumption that they are likely to
		return a result with a
		[`validFor`](https://codemirror.net/6/docs/ref/#autocomplete.CompletionResult.validFor) field that
		allows the result to be used after all. Passing `onDocChange:
		true` will cause this query to be aborted for any document
		change.
		*/
		addEventListener(type, listener, options) {
			if (type == "abort" && this.abortListeners) {
				this.abortListeners.push(listener);
				if (options && options.onDocChange) this.abortOnDocChange = true;
			}
		}
	};
	Option = class {
		constructor(completion, source, match, score) {
			this.completion = completion;
			this.source = source;
			this.match = match;
			this.score = score;
		}
	};
	pickedCompletion = /*@__PURE__*/ Annotation.define();
	SourceCache = /*@__PURE__*/ new WeakMap();
	startCompletionEffect = /*@__PURE__*/ StateEffect.define();
	closeCompletionEffect = /*@__PURE__*/ StateEffect.define();
	FuzzyMatcher = class {
		constructor(pattern) {
			this.pattern = pattern;
			this.chars = [];
			this.folded = [];
			this.any = [];
			this.precise = [];
			this.byWord = [];
			this.score = 0;
			this.matched = [];
			for (let p = 0; p < pattern.length;) {
				let char = codePointAt(pattern, p), size = codePointSize(char);
				this.chars.push(char);
				let part = pattern.slice(p, p + size), upper = part.toUpperCase();
				this.folded.push(codePointAt(upper == part ? part.toLowerCase() : upper, 0));
				p += size;
			}
			this.astral = pattern.length != this.chars.length;
		}
		ret(score, matched) {
			this.score = score;
			this.matched = matched;
			return this;
		}
		match(word) {
			if (this.pattern.length == 0) return this.ret(-100, []);
			if (word.length < this.pattern.length) return null;
			let { chars, folded, any, precise, byWord } = this;
			if (chars.length == 1) {
				let first = codePointAt(word, 0), firstSize = codePointSize(first);
				let score = firstSize == word.length ? 0 : -100;
				if (first == chars[0]);
				else if (first == folded[0]) score += -200;
				else return null;
				return this.ret(score, [0, firstSize]);
			}
			let direct = word.indexOf(this.pattern);
			if (direct == 0) return this.ret(word.length == this.pattern.length ? 0 : -100, [0, this.pattern.length]);
			let len = chars.length, anyTo = 0;
			if (direct < 0) {
				for (let i = 0, e = Math.min(word.length, 200); i < e && anyTo < len;) {
					let next = codePointAt(word, i);
					if (next == chars[anyTo] || next == folded[anyTo]) any[anyTo++] = i;
					i += codePointSize(next);
				}
				if (anyTo < len) return null;
			}
			let preciseTo = 0;
			let byWordTo = 0, byWordFolded = false;
			let adjacentTo = 0, adjacentStart = -1, adjacentEnd = -1;
			let hasLower = /[a-z]/.test(word), wordAdjacent = true;
			for (let i = 0, e = Math.min(word.length, 200), prevType = 0; i < e && byWordTo < len;) {
				let next = codePointAt(word, i);
				if (direct < 0) {
					if (preciseTo < len && next == chars[preciseTo]) precise[preciseTo++] = i;
					if (adjacentTo < len) {
						if (next == chars[adjacentTo] || next == folded[adjacentTo]) {
							if (adjacentTo == 0) adjacentStart = i;
							adjacentEnd = i + 1;
							adjacentTo++;
						} else adjacentTo = 0;
					}
				}
				let ch, type = next < 255 ? next >= 48 && next <= 57 || next >= 97 && next <= 122 ? 2 : next >= 65 && next <= 90 ? 1 : 0 : (ch = fromCodePoint(next)) != ch.toLowerCase() ? 1 : ch != ch.toUpperCase() ? 2 : 0;
				if (!i || type == 1 && hasLower || prevType == 0 && type != 0) {
					if (chars[byWordTo] == next || folded[byWordTo] == next && (byWordFolded = true)) byWord[byWordTo++] = i;
					else if (byWord.length) wordAdjacent = false;
				}
				prevType = type;
				i += codePointSize(next);
			}
			if (byWordTo == len && byWord[0] == 0 && wordAdjacent) return this.result(-100 + (byWordFolded ? -200 : 0), byWord, word);
			if (adjacentTo == len && adjacentStart == 0) return this.ret(-200 - word.length + (adjacentEnd == word.length ? 0 : -100), [0, adjacentEnd]);
			if (direct > -1) return this.ret(-700 - word.length, [direct, direct + this.pattern.length]);
			if (adjacentTo == len) return this.ret(-900 - word.length, [adjacentStart, adjacentEnd]);
			if (byWordTo == len) return this.result(-100 + (byWordFolded ? -200 : 0) + -700 + (wordAdjacent ? 0 : -1100), byWord, word);
			return chars.length == 2 ? null : this.result((any[0] ? -700 : 0) - 1300, any, word);
		}
		result(score, positions, word) {
			let result = [], i = 0;
			for (let pos of positions) {
				let to = pos + (this.astral ? codePointSize(codePointAt(word, pos)) : 1);
				if (i && result[i - 1] == pos) result[i - 1] = to;
				else {
					result[i++] = pos;
					result[i++] = to;
				}
			}
			return this.ret(score - word.length, result);
		}
	};
	StrictMatcher = class {
		constructor(pattern) {
			this.pattern = pattern;
			this.matched = [];
			this.score = 0;
			this.folded = pattern.toLowerCase();
		}
		match(word) {
			if (word.length < this.pattern.length) return null;
			let start = word.slice(0, this.pattern.length);
			let match = start == this.pattern ? 0 : start.toLowerCase() == this.folded ? -200 : null;
			if (match == null) return null;
			this.matched = [0, start.length];
			this.score = match + (word.length == this.pattern.length ? 0 : -100);
			return this;
		}
	};
	completionConfig = /*@__PURE__*/ Facet.define({ combine(configs) {
		return combineConfig(configs, {
			activateOnTyping: true,
			activateOnCompletion: () => false,
			activateOnTypingDelay: 100,
			selectOnOpen: true,
			override: null,
			closeOnBlur: true,
			maxRenderedOptions: 100,
			defaultKeymap: true,
			tooltipClass: () => "",
			optionClass: () => "",
			aboveCursor: false,
			icons: true,
			addToOptions: [],
			positionInfo: defaultPositionInfo,
			filterStrict: false,
			compareCompletions: (a, b) => (a.sortText || a.label).localeCompare(b.sortText || b.label),
			interactionDelay: 75,
			updateSyncTime: 100
		}, {
			defaultKeymap: (a, b) => a && b,
			closeOnBlur: (a, b) => a && b,
			icons: (a, b) => a && b,
			tooltipClass: (a, b) => (c) => joinClass(a(c), b(c)),
			optionClass: (a, b) => (c) => joinClass(a(c), b(c)),
			addToOptions: (a, b) => a.concat(b),
			filterStrict: (a, b) => a || b
		});
	} });
	setSelectedEffect = /*@__PURE__*/ StateEffect.define();
	CompletionTooltip = class {
		constructor(view, stateField, applyCompletion) {
			this.view = view;
			this.stateField = stateField;
			this.applyCompletion = applyCompletion;
			this.info = null;
			this.infoDestroy = null;
			this.placeInfoReq = {
				read: () => this.measureInfo(),
				write: (pos) => this.placeInfo(pos),
				key: this
			};
			this.space = null;
			this.currentClass = "";
			let cState = view.state.field(stateField);
			let { options, selected } = cState.open;
			let config = view.state.facet(completionConfig);
			this.optionContent = optionContent(config);
			this.optionClass = config.optionClass;
			this.tooltipClass = config.tooltipClass;
			this.range = rangeAroundSelected(options.length, selected, config.maxRenderedOptions);
			this.dom = document.createElement("div");
			this.dom.className = "cm-tooltip-autocomplete";
			this.updateTooltipClass(view.state);
			this.dom.addEventListener("mousedown", (e) => {
				let { options } = view.state.field(stateField).open;
				for (let dom = e.target, match; dom && dom != this.dom; dom = dom.parentNode) if (dom.nodeName == "LI" && (match = /-(\d+)$/.exec(dom.id)) && +match[1] < options.length) {
					this.applyCompletion(view, options[+match[1]]);
					e.preventDefault();
					return;
				}
				if (e.target == this.list) {
					let move = this.list.classList.contains("cm-completionListIncompleteTop") && e.clientY < this.list.firstChild.getBoundingClientRect().top ? this.range.from - 1 : this.list.classList.contains("cm-completionListIncompleteBottom") && e.clientY > this.list.lastChild.getBoundingClientRect().bottom ? this.range.to : null;
					if (move != null) {
						view.dispatch({ effects: setSelectedEffect.of(move) });
						e.preventDefault();
					}
				}
			});
			this.dom.addEventListener("focusout", (e) => {
				let state = view.state.field(this.stateField, false);
				if (state && state.tooltip && view.state.facet(completionConfig).closeOnBlur && e.relatedTarget != view.contentDOM) view.dispatch({ effects: closeCompletionEffect.of(null) });
			});
			this.showOptions(options, cState.id);
		}
		mount() {
			this.updateSel();
		}
		showOptions(options, id) {
			if (this.list) this.list.remove();
			this.list = this.dom.appendChild(this.createListBox(options, id, this.range));
			this.list.addEventListener("scroll", () => {
				if (this.info) this.view.requestMeasure(this.placeInfoReq);
			});
		}
		update(update) {
			var _a;
			let cState = update.state.field(this.stateField);
			let prevState = update.startState.field(this.stateField);
			this.updateTooltipClass(update.state);
			if (cState != prevState) {
				let { options, selected, disabled } = cState.open;
				if (!prevState.open || prevState.open.options != options) {
					this.range = rangeAroundSelected(options.length, selected, update.state.facet(completionConfig).maxRenderedOptions);
					this.showOptions(options, cState.id);
				}
				this.updateSel();
				if (disabled != ((_a = prevState.open) === null || _a === void 0 ? void 0 : _a.disabled)) this.dom.classList.toggle("cm-tooltip-autocomplete-disabled", !!disabled);
			}
		}
		updateTooltipClass(state) {
			let cls = this.tooltipClass(state);
			if (cls != this.currentClass) {
				for (let c of this.currentClass.split(" ")) if (c) this.dom.classList.remove(c);
				for (let c of cls.split(" ")) if (c) this.dom.classList.add(c);
				this.currentClass = cls;
			}
		}
		positioned(space) {
			this.space = space;
			if (this.info) this.view.requestMeasure(this.placeInfoReq);
		}
		updateSel() {
			let cState = this.view.state.field(this.stateField), open = cState.open;
			if (open.selected > -1 && open.selected < this.range.from || open.selected >= this.range.to) {
				this.range = rangeAroundSelected(open.options.length, open.selected, this.view.state.facet(completionConfig).maxRenderedOptions);
				this.showOptions(open.options, cState.id);
			}
			let newSel = this.updateSelectedOption(open.selected);
			if (newSel) {
				this.destroyInfo();
				let { completion } = open.options[open.selected];
				let { info } = completion;
				if (!info) return;
				let infoResult = typeof info === "string" ? document.createTextNode(info) : info(completion);
				if (!infoResult) return;
				if ("then" in infoResult) infoResult.then((obj) => {
					if (obj && this.view.state.field(this.stateField, false) == cState) this.addInfoPane(obj, completion);
				}).catch((e) => logException(this.view.state, e, "completion info"));
				else {
					this.addInfoPane(infoResult, completion);
					newSel.setAttribute("aria-describedby", this.info.id);
				}
			}
		}
		addInfoPane(content, completion) {
			this.destroyInfo();
			let wrap = this.info = document.createElement("div");
			wrap.className = "cm-tooltip cm-completionInfo";
			wrap.id = "cm-completionInfo-" + Math.floor(Math.random() * 65535).toString(16);
			if (content.nodeType != null) {
				wrap.appendChild(content);
				this.infoDestroy = null;
			} else {
				let { dom, destroy } = content;
				wrap.appendChild(dom);
				this.infoDestroy = destroy || null;
			}
			this.dom.appendChild(wrap);
			this.view.requestMeasure(this.placeInfoReq);
		}
		updateSelectedOption(selected) {
			let set = null;
			for (let opt = this.list.firstChild, i = this.range.from; opt; opt = opt.nextSibling, i++) if (opt.nodeName != "LI" || !opt.id) i--;
			else if (i == selected) {
				if (!opt.hasAttribute("aria-selected")) {
					opt.setAttribute("aria-selected", "true");
					set = opt;
				}
			} else if (opt.hasAttribute("aria-selected")) {
				opt.removeAttribute("aria-selected");
				opt.removeAttribute("aria-describedby");
			}
			if (set) scrollIntoView(this.list, set);
			return set;
		}
		measureInfo() {
			let sel = this.dom.querySelector("[aria-selected]");
			if (!sel || !this.info) return null;
			let listRect = this.dom.getBoundingClientRect();
			let infoRect = this.info.getBoundingClientRect();
			let selRect = sel.getBoundingClientRect();
			let space = this.space;
			if (!space) {
				let docElt = this.dom.ownerDocument.documentElement;
				space = {
					left: 0,
					top: 0,
					right: docElt.clientWidth,
					bottom: docElt.clientHeight
				};
			}
			if (selRect.top > Math.min(space.bottom, listRect.bottom) - 10 || selRect.bottom < Math.max(space.top, listRect.top) + 10) return null;
			return this.view.state.facet(completionConfig).positionInfo(this.view, listRect, selRect, infoRect, space, this.dom);
		}
		placeInfo(pos) {
			if (this.info) {
				if (pos) {
					if (pos.style) this.info.style.cssText = pos.style;
					this.info.className = "cm-tooltip cm-completionInfo " + (pos.class || "");
				} else this.info.style.cssText = "top: -1e6px";
			}
		}
		createListBox(options, id, range) {
			const ul = document.createElement("ul");
			ul.id = id;
			ul.setAttribute("role", "listbox");
			ul.setAttribute("aria-expanded", "true");
			ul.setAttribute("aria-label", this.view.state.phrase("Completions"));
			ul.addEventListener("mousedown", (e) => {
				if (e.target == ul) e.preventDefault();
			});
			let curSection = null;
			for (let i = range.from; i < range.to; i++) {
				let { completion, match } = options[i], { section } = completion;
				if (section) {
					let name = typeof section == "string" ? section : section.name;
					if (name != curSection && (i > range.from || range.from == 0)) {
						curSection = name;
						if (typeof section != "string" && section.header) ul.appendChild(section.header(section));
						else {
							let header = ul.appendChild(document.createElement("completion-section"));
							header.textContent = name;
						}
					}
				}
				const li = ul.appendChild(document.createElement("li"));
				li.id = id + "-" + i;
				li.setAttribute("role", "option");
				let cls = this.optionClass(completion);
				if (cls) li.className = cls;
				for (let source of this.optionContent) {
					let node = source(completion, this.view.state, this.view, match);
					if (node) li.appendChild(node);
				}
			}
			if (range.from) ul.classList.add("cm-completionListIncompleteTop");
			if (range.to < options.length) ul.classList.add("cm-completionListIncompleteBottom");
			return ul;
		}
		destroyInfo() {
			if (this.info) {
				if (this.infoDestroy) this.infoDestroy();
				this.info.remove();
				this.info = null;
			}
		}
		destroy() {
			this.destroyInfo();
		}
	};
	CompletionDialog = class CompletionDialog {
		constructor(options, attrs, tooltip, timestamp, selected, disabled) {
			this.options = options;
			this.attrs = attrs;
			this.tooltip = tooltip;
			this.timestamp = timestamp;
			this.selected = selected;
			this.disabled = disabled;
		}
		setSelected(selected, id) {
			return selected == this.selected || selected >= this.options.length ? this : new CompletionDialog(this.options, makeAttrs(id, selected), this.tooltip, this.timestamp, selected, this.disabled);
		}
		static build(active, state, id, prev, conf, didSetActive) {
			if (prev && !didSetActive && active.some((s) => s.isPending)) return prev.setDisabled();
			let options = sortOptions(active, state);
			if (!options.length) return prev && active.some((a) => a.isPending) ? prev.setDisabled() : null;
			let selected = state.facet(completionConfig).selectOnOpen ? 0 : -1;
			if (prev && prev.selected != selected && prev.selected != -1) {
				let selectedValue = prev.options[prev.selected].completion;
				for (let i = 0; i < options.length; i++) if (options[i].completion == selectedValue) {
					selected = i;
					break;
				}
			}
			return new CompletionDialog(options, makeAttrs(id, selected), {
				pos: active.reduce((a, b) => b.hasResult() ? Math.min(a, b.from) : a, 1e8),
				create: createTooltip,
				above: conf.aboveCursor
			}, prev ? prev.timestamp : Date.now(), selected, false);
		}
		map(changes) {
			return new CompletionDialog(this.options, this.attrs, {
				...this.tooltip,
				pos: changes.mapPos(this.tooltip.pos)
			}, this.timestamp, this.selected, this.disabled);
		}
		setDisabled() {
			return new CompletionDialog(this.options, this.attrs, this.tooltip, this.timestamp, this.selected, true);
		}
	};
	CompletionState = class CompletionState {
		constructor(active, id, open) {
			this.active = active;
			this.id = id;
			this.open = open;
		}
		static start() {
			return new CompletionState(none$1, "cm-ac-" + Math.floor(Math.random() * 2e6).toString(36), null);
		}
		update(tr) {
			let { state } = tr, conf = state.facet(completionConfig);
			let active = (conf.override || state.languageDataAt("autocomplete", cur(state)).map(asSource)).map((source) => {
				return (this.active.find((s) => s.source == source) || new ActiveSource(source, this.active.some((a) => a.state != 0) ? 1 : 0)).update(tr, conf);
			});
			if (active.length == this.active.length && active.every((a, i) => a == this.active[i])) active = this.active;
			let open = this.open, didSet = tr.effects.some((e) => e.is(setActiveEffect));
			if (open && tr.docChanged) open = open.map(tr.changes);
			if (tr.selection || active.some((a) => a.hasResult() && tr.changes.touchesRange(a.from, a.to)) || !sameResults(active, this.active) || didSet) open = CompletionDialog.build(active, state, this.id, open, conf, didSet);
			else if (open && open.disabled && !active.some((a) => a.isPending)) open = null;
			if (!open && active.every((a) => !a.isPending) && active.some((a) => a.hasResult())) active = active.map((a) => a.hasResult() ? new ActiveSource(a.source, 0) : a);
			for (let effect of tr.effects) if (effect.is(setSelectedEffect)) open = open && open.setSelected(effect.value, this.id);
			return active == this.active && open == this.open ? this : new CompletionState(active, this.id, open);
		}
		get tooltip() {
			return this.open ? this.open.tooltip : null;
		}
		get attrs() {
			return this.open ? this.open.attrs : this.active.length ? baseAttrs : noAttrs;
		}
	};
	baseAttrs = { "aria-autocomplete": "list" };
	noAttrs = {};
	none$1 = [];
	ActiveSource = class ActiveSource {
		constructor(source, state, explicit = false) {
			this.source = source;
			this.state = state;
			this.explicit = explicit;
		}
		hasResult() {
			return false;
		}
		get isPending() {
			return this.state == 1;
		}
		update(tr, conf) {
			let type = getUpdateType(tr, conf), value = this;
			if (type & 8 || type & 16 && this.touches(tr)) value = new ActiveSource(value.source, 0);
			if (type & 4 && value.state == 0) value = new ActiveSource(this.source, 1);
			value = value.updateFor(tr, type);
			for (let effect of tr.effects) if (effect.is(startCompletionEffect)) value = new ActiveSource(value.source, 1, effect.value);
			else if (effect.is(closeCompletionEffect)) value = new ActiveSource(value.source, 0);
			else if (effect.is(setActiveEffect)) {
				for (let active of effect.value) if (active.source == value.source) value = active;
			}
			return value;
		}
		updateFor(tr, type) {
			return this.map(tr.changes);
		}
		map(changes) {
			return this;
		}
		touches(tr) {
			return tr.changes.touchesRange(cur(tr.state));
		}
	};
	ActiveResult = class ActiveResult extends ActiveSource {
		constructor(source, explicit, limit, result, from, to) {
			super(source, 3, explicit);
			this.limit = limit;
			this.result = result;
			this.from = from;
			this.to = to;
		}
		hasResult() {
			return true;
		}
		updateFor(tr, type) {
			var _a;
			if (!(type & 3)) return this.map(tr.changes);
			let result = this.result;
			if (result.map && !tr.changes.empty) result = result.map(result, tr.changes);
			let from = tr.changes.mapPos(this.from), to = tr.changes.mapPos(this.to, 1);
			let pos = cur(tr.state);
			if (pos > to || !result || type & 2 && (cur(tr.startState) == this.from || pos < this.limit)) return new ActiveSource(this.source, type & 4 ? 1 : 0);
			let limit = tr.changes.mapPos(this.limit);
			if (checkValid(result.validFor, tr.state, from, to)) return new ActiveResult(this.source, this.explicit, limit, result, from, to);
			if (result.update && (result = result.update(result, from, to, new CompletionContext(tr.state, pos, false)))) return new ActiveResult(this.source, this.explicit, limit, result, result.from, (_a = result.to) !== null && _a !== void 0 ? _a : cur(tr.state));
			return new ActiveSource(this.source, 1, this.explicit);
		}
		map(mapping) {
			if (mapping.empty) return this;
			let result = this.result.map ? this.result.map(this.result, mapping) : this.result;
			if (!result) return new ActiveSource(this.source, 0);
			return new ActiveResult(this.source, this.explicit, mapping.mapPos(this.limit), result, mapping.mapPos(this.from), mapping.mapPos(this.to, 1));
		}
		touches(tr) {
			return tr.changes.touchesRange(this.from, this.to);
		}
	};
	setActiveEffect = /*@__PURE__*/ StateEffect.define({ map(sources, mapping) {
		return sources.map((s) => s.map(mapping));
	} });
	completionState = /*@__PURE__*/ StateField.define({
		create() {
			return CompletionState.start();
		},
		update(value, tr) {
			return value.update(tr);
		},
		provide: (f) => [showTooltip.from(f, (val) => val.tooltip), EditorView.contentAttributes.from(f, (state) => state.attrs)]
	});
	createTooltip = /*@__PURE__*/ completionTooltip(completionState, applyCompletion);
	acceptCompletion = (view) => {
		let cState = view.state.field(completionState, false);
		if (view.state.readOnly || !cState || !cState.open || cState.open.selected < 0 || cState.open.disabled || Date.now() - cState.open.timestamp < view.state.facet(completionConfig).interactionDelay) return false;
		return applyCompletion(view, cState.open.options[cState.open.selected]);
	};
	startCompletion = (view) => {
		if (!view.state.field(completionState, false)) return false;
		view.dispatch({ effects: startCompletionEffect.of(true) });
		return true;
	};
	closeCompletion = (view) => {
		let cState = view.state.field(completionState, false);
		if (!cState || !cState.active.some((a) => a.state != 0)) return false;
		view.dispatch({ effects: closeCompletionEffect.of(null) });
		return true;
	};
	RunningQuery = class {
		constructor(active, context) {
			this.active = active;
			this.context = context;
			this.time = Date.now();
			this.updates = [];
			this.done = void 0;
		}
	};
	MaxUpdateCount = 50;
	MinAbortTime = 1e3;
	completionPlugin = /*@__PURE__*/ ViewPlugin.fromClass(class {
		constructor(view) {
			this.view = view;
			this.debounceUpdate = -1;
			this.running = [];
			this.debounceAccept = -1;
			this.pendingStart = false;
			this.composing = 0;
			for (let active of view.state.field(completionState).active) if (active.isPending) this.startQuery(active);
		}
		update(update) {
			let cState = update.state.field(completionState);
			let conf = update.state.facet(completionConfig);
			if (!update.selectionSet && !update.docChanged && update.startState.field(completionState) == cState) return;
			let doesReset = update.transactions.some((tr) => {
				let type = getUpdateType(tr, conf);
				return type & 8 || (tr.selection || tr.docChanged) && !(type & 3);
			});
			for (let i = 0; i < this.running.length; i++) {
				let query = this.running[i];
				if (doesReset || query.context.abortOnDocChange && update.docChanged || query.updates.length + update.transactions.length > MaxUpdateCount && Date.now() - query.time > MinAbortTime) {
					for (let handler of query.context.abortListeners) try {
						handler();
					} catch (e) {
						logException(this.view.state, e);
					}
					query.context.abortListeners = null;
					this.running.splice(i--, 1);
				} else query.updates.push(...update.transactions);
			}
			if (this.debounceUpdate > -1) clearTimeout(this.debounceUpdate);
			if (update.transactions.some((tr) => tr.effects.some((e) => e.is(startCompletionEffect)))) this.pendingStart = true;
			let delay = this.pendingStart ? 50 : conf.activateOnTypingDelay;
			this.debounceUpdate = cState.active.some((a) => a.isPending && !this.running.some((q) => q.active.source == a.source)) ? setTimeout(() => this.startUpdate(), delay) : -1;
			if (this.composing != 0) {
				for (let tr of update.transactions) if (tr.isUserEvent("input.type")) this.composing = 2;
				else if (this.composing == 2 && tr.selection) this.composing = 3;
			}
		}
		startUpdate() {
			this.debounceUpdate = -1;
			this.pendingStart = false;
			let { state } = this.view, cState = state.field(completionState);
			for (let active of cState.active) if (active.isPending && !this.running.some((r) => r.active.source == active.source)) this.startQuery(active);
			if (this.running.length && cState.open && cState.open.disabled) this.debounceAccept = setTimeout(() => this.accept(), this.view.state.facet(completionConfig).updateSyncTime);
		}
		startQuery(active) {
			let { state } = this.view, pos = cur(state);
			let context = new CompletionContext(state, pos, active.explicit, this.view);
			let pending = new RunningQuery(active, context);
			this.running.push(pending);
			Promise.resolve(active.source(context)).then((result) => {
				if (!pending.context.aborted) {
					pending.done = result || null;
					this.scheduleAccept();
				}
			}, (err) => {
				this.view.dispatch({ effects: closeCompletionEffect.of(null) });
				logException(this.view.state, err);
			});
		}
		scheduleAccept() {
			if (this.running.every((q) => q.done !== void 0)) this.accept();
			else if (this.debounceAccept < 0) this.debounceAccept = setTimeout(() => this.accept(), this.view.state.facet(completionConfig).updateSyncTime);
		}
		accept() {
			var _a;
			if (this.debounceAccept > -1) clearTimeout(this.debounceAccept);
			this.debounceAccept = -1;
			let updated = [];
			let conf = this.view.state.facet(completionConfig), cState = this.view.state.field(completionState);
			for (let i = 0; i < this.running.length; i++) {
				let query = this.running[i];
				if (query.done === void 0) continue;
				this.running.splice(i--, 1);
				if (query.done) {
					let pos = cur(query.updates.length ? query.updates[0].startState : this.view.state);
					let limit = Math.min(pos, query.done.from + (query.active.explicit ? 0 : 1));
					let active = new ActiveResult(query.active.source, query.active.explicit, limit, query.done, query.done.from, (_a = query.done.to) !== null && _a !== void 0 ? _a : pos);
					for (let tr of query.updates) active = active.update(tr, conf);
					if (active.hasResult()) {
						updated.push(active);
						continue;
					}
				}
				let current = cState.active.find((a) => a.source == query.active.source);
				if (current && current.isPending) {
					if (query.done == null) {
						let active = new ActiveSource(query.active.source, 0);
						for (let tr of query.updates) active = active.update(tr, conf);
						if (!active.isPending) updated.push(active);
					} else this.startQuery(current);
				}
			}
			if (updated.length || cState.open && cState.open.disabled) this.view.dispatch({ effects: setActiveEffect.of(updated) });
		}
	}, { eventHandlers: {
		blur(event) {
			let state = this.view.state.field(completionState, false);
			if (state && state.tooltip && this.view.state.facet(completionConfig).closeOnBlur) {
				let dialog = state.open && getTooltip(this.view, state.open.tooltip);
				if (!dialog || !dialog.dom.contains(event.relatedTarget)) setTimeout(() => this.view.dispatch({ effects: closeCompletionEffect.of(null) }), 10);
			}
		},
		compositionstart() {
			this.composing = 1;
		},
		compositionend() {
			if (this.composing == 3) setTimeout(() => this.view.dispatch({ effects: startCompletionEffect.of(false) }), 20);
			this.composing = 0;
		}
	} });
	windows = typeof navigator == "object" && /*@__PURE__*/ /Win/.test(navigator.platform);
	commitCharacters = /*@__PURE__*/ Prec.highest(/*@__PURE__*/ EditorView.domEventHandlers({ keydown(event, view) {
		let field = view.state.field(completionState, false);
		if (!field || !field.open || field.open.disabled || field.open.selected < 0 || !event.key || event.key.length > 1 || event.ctrlKey && !(windows && event.altKey) || event.metaKey) return false;
		let option = field.open.options[field.open.selected];
		let result = field.active.find((a) => a.source == option.source);
		let commitChars = option.completion.commitCharacters || result.result.commitCharacters;
		if (commitChars && commitChars.indexOf(event.key) > -1) applyCompletion(view, option);
		return false;
	} }));
	baseTheme = /*@__PURE__*/ EditorView.baseTheme({
		".cm-tooltip.cm-tooltip-autocomplete": { "& > ul": {
			fontFamily: "monospace",
			whiteSpace: "nowrap",
			overflow: "hidden auto",
			maxWidth_fallback: "700px",
			maxWidth: "min(700px, 95vw)",
			minWidth: "250px",
			maxHeight: "10em",
			height: "100%",
			listStyle: "none",
			margin: 0,
			padding: 0,
			"& > li, & > completion-section": {
				padding: "1px 3px",
				lineHeight: 1.2
			},
			"& > li": {
				overflowX: "hidden",
				textOverflow: "ellipsis",
				cursor: "pointer"
			},
			"& > completion-section": {
				display: "list-item",
				borderBottom: "1px solid silver",
				paddingLeft: "0.5em",
				opacity: .7
			}
		} },
		"&light .cm-tooltip-autocomplete ul li[aria-selected]": {
			background: "#17c",
			color: "white"
		},
		"&light .cm-tooltip-autocomplete-disabled ul li[aria-selected]": { background: "#777" },
		"&dark .cm-tooltip-autocomplete ul li[aria-selected]": {
			background: "#347",
			color: "white"
		},
		"&dark .cm-tooltip-autocomplete-disabled ul li[aria-selected]": { background: "#444" },
		".cm-completionListIncompleteTop:before, .cm-completionListIncompleteBottom:after": {
			content: "\"···\"",
			opacity: .5,
			display: "block",
			textAlign: "center",
			cursor: "pointer"
		},
		".cm-tooltip.cm-completionInfo": {
			position: "absolute",
			padding: "3px 9px",
			width: "max-content",
			maxWidth: `400px`,
			boxSizing: "border-box",
			whiteSpace: "pre-line"
		},
		".cm-completionInfo.cm-completionInfo-left": { right: "100%" },
		".cm-completionInfo.cm-completionInfo-right": { left: "100%" },
		".cm-completionInfo.cm-completionInfo-left-narrow": { right: `30px` },
		".cm-completionInfo.cm-completionInfo-right-narrow": { left: `30px` },
		"&light .cm-snippetField": { backgroundColor: "#00000022" },
		"&dark .cm-snippetField": { backgroundColor: "#ffffff22" },
		".cm-snippetFieldPosition": {
			verticalAlign: "text-top",
			width: 0,
			height: "1.15em",
			display: "inline-block",
			margin: "0 -0.7px -.7em",
			borderLeft: "1.4px dotted #888"
		},
		".cm-completionMatchedText": { textDecoration: "underline" },
		".cm-completionDetail": {
			marginLeft: "0.5em",
			fontStyle: "italic"
		},
		".cm-completionIcon": {
			fontSize: "90%",
			width: ".8em",
			display: "inline-block",
			textAlign: "center",
			paddingRight: ".6em",
			opacity: "0.6",
			boxSizing: "content-box"
		},
		".cm-completionIcon-function, .cm-completionIcon-method": { "&:after": { content: "'ƒ'" } },
		".cm-completionIcon-class": { "&:after": { content: "'○'" } },
		".cm-completionIcon-interface": { "&:after": { content: "'◌'" } },
		".cm-completionIcon-variable": { "&:after": { content: "'𝑥'" } },
		".cm-completionIcon-constant": { "&:after": { content: "'𝐶'" } },
		".cm-completionIcon-type": { "&:after": { content: "'𝑡'" } },
		".cm-completionIcon-enum": { "&:after": { content: "'∪'" } },
		".cm-completionIcon-property": { "&:after": { content: "'□'" } },
		".cm-completionIcon-keyword": { "&:after": { content: "'🔑︎'" } },
		".cm-completionIcon-namespace": { "&:after": { content: "'▢'" } },
		".cm-completionIcon-text": { "&:after": {
			content: "'abc'",
			fontSize: "50%",
			verticalAlign: "middle"
		} }
	});
	defaults = {
		brackets: [
			"(",
			"[",
			"{",
			"'",
			"\""
		],
		before: ")]}:;>",
		stringPrefixes: []
	};
	closeBracketEffect = /*@__PURE__*/ StateEffect.define({ map(value, mapping) {
		let mapped = mapping.mapPos(value, -1, MapMode.TrackAfter);
		return mapped == null ? void 0 : mapped;
	} });
	closedBracket = /*@__PURE__*/ new class extends RangeValue {}();
	closedBracket.startSide = 1;
	closedBracket.endSide = -1;
	bracketState = /*@__PURE__*/ StateField.define({
		create() {
			return RangeSet.empty;
		},
		update(value, tr) {
			value = value.map(tr.changes);
			if (tr.selection) {
				let line = tr.state.doc.lineAt(tr.selection.main.head);
				value = value.update({ filter: (from) => from >= line.from && from <= line.to });
			}
			for (let effect of tr.effects) if (effect.is(closeBracketEffect)) value = value.update({ add: [closedBracket.range(effect.value, effect.value + 1)] });
			return value;
		}
	});
	definedClosing = "()[]{}<>«»»«［］｛｝";
	android = typeof navigator == "object" && /*@__PURE__*/ /Android\b/.test(navigator.userAgent);
	completionKeymap = [
		{
			key: "Ctrl-Space",
			run: startCompletion
		},
		{
			mac: "Alt-`",
			run: startCompletion
		},
		{
			mac: "Alt-i",
			run: startCompletion
		},
		{
			key: "Escape",
			run: closeCompletion
		},
		{
			key: "ArrowDown",
			run: /*@__PURE__*/ moveCompletionSelection(true)
		},
		{
			key: "ArrowUp",
			run: /*@__PURE__*/ moveCompletionSelection(false)
		},
		{
			key: "PageDown",
			run: /*@__PURE__*/ moveCompletionSelection(true, "page")
		},
		{
			key: "PageUp",
			run: /*@__PURE__*/ moveCompletionSelection(false, "page")
		},
		{
			key: "Enter",
			run: acceptCompletion
		}
	];
	completionKeymapExt = /*@__PURE__*/ Prec.highest(/*@__PURE__*/ keymap.computeN([completionConfig], (state) => state.facet(completionConfig).defaultKeymap ? [completionKeymap] : []));
}));

// ../../../../../../..node_modules/@lezer/html/dist/index.js
function nameChar(ch) {
	return ch == 45 || ch == 46 || ch == 58 || ch >= 65 && ch <= 90 || ch == 95 || ch >= 97 && ch <= 122 || ch >= 161;
}
function tagNameAfter(input, offset) {
	let pos = input.pos + offset;
	if (cachedPos == pos && cachedInput == input) return cachedName;
	let next = input.peek(offset), name = "";
	for (;;) {
		if (!nameChar(next)) break;
		name += String.fromCharCode(next);
		next = input.peek(++offset);
	}
	cachedInput = input;
	cachedPos = pos;
	return cachedName = name ? name.toLowerCase() : next == question || next == bang ? void 0 : null;
}
function ElementContext(name, parent) {
	this.name = name;
	this.parent = parent;
}
function inForeignElement(context) {
	for (; context; context = context.parent) if (context.name == "svg" || context.name == "math") return true;
	return false;
}
function contentTokenizer(tag, textToken, endToken) {
	let lastState = 2 + tag.length;
	return new ExternalTokenizer((input) => {
		for (let state = 0, matchedLen = 0, i = 0;; i++) {
			if (input.next < 0) {
				if (i) input.acceptToken(textToken);
				break;
			}
			if (state == 0 && input.next == lessThan || state == 1 && input.next == slash || state >= 2 && state < lastState && input.next == tag.charCodeAt(state - 2)) {
				state++;
				matchedLen++;
			} else if (state == lastState && input.next == greaterThan) {
				if (i > matchedLen) input.acceptToken(textToken, -matchedLen);
				else input.acceptToken(endToken, -(matchedLen - 2));
				break;
			} else if ((input.next == 10 || input.next == 13) && i) {
				input.acceptToken(textToken, 1);
				break;
			} else state = matchedLen = 0;
			input.advance();
		}
	});
}
var scriptText, StartCloseScriptTag, styleText, StartCloseStyleTag, textareaText, StartCloseTextareaTag, EndTag, SelfClosingEndTag, StartTag, StartScriptTag, StartStyleTag, StartTextareaTag, StartSelfClosingTag, StartCloseTag, NoMatchStartCloseTag, MismatchedStartCloseTag, missingCloseTag, IncompleteTag, IncompleteCloseTag, commentContent$1, Element, OpenTag, Dialect_noMatch, Dialect_selfClosing, selfClosers$1, implicitlyClosed, closeOnOpen, cachedName, cachedInput, cachedPos, lessThan, greaterThan, slash, question, bang, dash, startTagTerms, elementContext, tagStart, commentContent, endTag, scriptTokens, styleTokens, textareaTokens, htmlHighlighting, parser$1;
var init_dist = __esmMin((() => {
	init_dist$2();
	init_dist$6();
	init_dist$8();
	scriptText = 55;
	StartCloseScriptTag = 1;
	styleText = 56;
	StartCloseStyleTag = 2;
	textareaText = 57;
	StartCloseTextareaTag = 3;
	EndTag = 4;
	SelfClosingEndTag = 5;
	StartTag = 6;
	StartScriptTag = 7;
	StartStyleTag = 8;
	StartTextareaTag = 9;
	StartSelfClosingTag = 10;
	StartCloseTag = 11;
	NoMatchStartCloseTag = 12;
	MismatchedStartCloseTag = 13;
	missingCloseTag = 58;
	IncompleteTag = 14;
	IncompleteCloseTag = 15;
	commentContent$1 = 59;
	Element = 21;
	OpenTag = 37;
	Dialect_noMatch = 0;
	Dialect_selfClosing = 1;
	selfClosers$1 = {
		area: true,
		base: true,
		br: true,
		col: true,
		command: true,
		embed: true,
		frame: true,
		hr: true,
		img: true,
		input: true,
		keygen: true,
		link: true,
		meta: true,
		param: true,
		source: true,
		track: true,
		wbr: true,
		menuitem: true
	};
	implicitlyClosed = {
		dd: true,
		li: true,
		optgroup: true,
		option: true,
		p: true,
		rp: true,
		rt: true,
		tbody: true,
		td: true,
		tfoot: true,
		th: true,
		tr: true
	};
	closeOnOpen = {
		dd: {
			dd: true,
			dt: true
		},
		dt: {
			dd: true,
			dt: true
		},
		li: { li: true },
		option: {
			option: true,
			optgroup: true
		},
		optgroup: { optgroup: true },
		p: {
			address: true,
			article: true,
			aside: true,
			blockquote: true,
			dir: true,
			div: true,
			dl: true,
			fieldset: true,
			footer: true,
			form: true,
			h1: true,
			h2: true,
			h3: true,
			h4: true,
			h5: true,
			h6: true,
			header: true,
			hgroup: true,
			hr: true,
			menu: true,
			nav: true,
			ol: true,
			p: true,
			pre: true,
			section: true,
			table: true,
			ul: true
		},
		rp: {
			rp: true,
			rt: true
		},
		rt: {
			rp: true,
			rt: true
		},
		tbody: {
			tbody: true,
			tfoot: true
		},
		td: {
			td: true,
			th: true
		},
		tfoot: { tbody: true },
		th: {
			td: true,
			th: true
		},
		thead: {
			tbody: true,
			tfoot: true
		},
		tr: { tr: true }
	};
	cachedName = null;
	cachedInput = null;
	cachedPos = 0;
	lessThan = 60;
	greaterThan = 62;
	slash = 47;
	question = 63;
	bang = 33;
	dash = 45;
	startTagTerms = [
		StartTag,
		StartSelfClosingTag,
		StartScriptTag,
		StartStyleTag,
		StartTextareaTag
	];
	elementContext = new ContextTracker({
		start: null,
		shift(context, term, stack, input) {
			return startTagTerms.indexOf(term) > -1 ? new ElementContext(tagNameAfter(input, 1) || "", context) : context;
		},
		reduce(context, term) {
			return term == Element && context ? context.parent : context;
		},
		reuse(context, node, stack, input) {
			let type = node.type.id;
			return type == StartTag || type == OpenTag ? new ElementContext(tagNameAfter(input, 1) || "", context) : context;
		},
		strict: false
	});
	tagStart = new ExternalTokenizer((input, stack) => {
		if (input.next != lessThan) {
			if (input.next < 0 && stack.context) input.acceptToken(missingCloseTag);
			return;
		}
		input.advance();
		let close = input.next == slash;
		if (close) input.advance();
		let name = tagNameAfter(input, 0);
		if (name === void 0) return;
		if (!name) return input.acceptToken(close ? IncompleteCloseTag : IncompleteTag);
		let parent = stack.context ? stack.context.name : null;
		if (close) {
			if (name == parent) return input.acceptToken(StartCloseTag);
			if (parent && implicitlyClosed[parent]) return input.acceptToken(missingCloseTag, -2);
			if (stack.dialectEnabled(Dialect_noMatch)) return input.acceptToken(NoMatchStartCloseTag);
			for (let cx = stack.context; cx; cx = cx.parent) if (cx.name == name) return;
			input.acceptToken(MismatchedStartCloseTag);
		} else {
			if (name == "script") return input.acceptToken(StartScriptTag);
			if (name == "style") return input.acceptToken(StartStyleTag);
			if (name == "textarea") return input.acceptToken(StartTextareaTag);
			if (selfClosers$1.hasOwnProperty(name)) return input.acceptToken(StartSelfClosingTag);
			if (parent && closeOnOpen[parent] && closeOnOpen[parent][name]) input.acceptToken(missingCloseTag, -1);
			else input.acceptToken(StartTag);
		}
	}, { contextual: true });
	commentContent = new ExternalTokenizer((input) => {
		for (let dashes = 0, i = 0;; i++) {
			if (input.next < 0) {
				if (i) input.acceptToken(commentContent$1);
				break;
			}
			if (input.next == dash) dashes++;
			else if (input.next == greaterThan && dashes >= 2) {
				if (i >= 3) input.acceptToken(commentContent$1, -2);
				break;
			} else dashes = 0;
			input.advance();
		}
	});
	endTag = new ExternalTokenizer((input, stack) => {
		if (input.next == slash && input.peek(1) == greaterThan) {
			let selfClosing = stack.dialectEnabled(Dialect_selfClosing) || inForeignElement(stack.context);
			input.acceptToken(selfClosing ? SelfClosingEndTag : EndTag, 2);
		} else if (input.next == greaterThan) input.acceptToken(EndTag, 1);
	});
	scriptTokens = contentTokenizer("script", scriptText, StartCloseScriptTag);
	styleTokens = contentTokenizer("style", styleText, StartCloseStyleTag);
	textareaTokens = contentTokenizer("textarea", textareaText, StartCloseTextareaTag);
	htmlHighlighting = styleTags({
		"Text RawText IncompleteTag IncompleteCloseTag": tags$1.content,
		"StartTag StartCloseTag SelfClosingEndTag EndTag": tags$1.angleBracket,
		TagName: tags$1.tagName,
		"MismatchedCloseTag/TagName": [tags$1.tagName, tags$1.invalid],
		AttributeName: tags$1.attributeName,
		"AttributeValue UnquotedAttributeValue": tags$1.attributeValue,
		Is: tags$1.definitionOperator,
		"EntityReference CharacterReference": tags$1.character,
		Comment: tags$1.blockComment,
		ProcessingInst: tags$1.processingInstruction,
		DoctypeDecl: tags$1.documentMeta
	});
	parser$1 = LRParser.deserialize({
		version: 14,
		states: ",xOVO!rOOO!ZQ#tO'#CrO!`Q#tO'#C{O!eQ#tO'#DOO!jQ#tO'#DRO!oQ#tO'#DTO!tOaO'#CqO#PObO'#CqO#[OdO'#CqO$kO!rO'#CqOOO`'#Cq'#CqO$rO$fO'#DUO$zQ#tO'#DWO%PQ#tO'#DXOOO`'#Dl'#DlOOO`'#DZ'#DZQVO!rOOO%UQ&rO,59^O%aQ&rO,59gO%lQ&rO,59jO%wQ&rO,59mO&SQ&rO,59oOOOa'#D_'#D_O&_OaO'#CyO&jOaO,59]OOOb'#D`'#D`O&rObO'#C|O&}ObO,59]OOOd'#Da'#DaO'VOdO'#DPO'bOdO,59]OOO`'#Db'#DbO'jO!rO,59]O'qQ#tO'#DSOOO`,59],59]OOOp'#Dc'#DcO'vO$fO,59pOOO`,59p,59pO(OQ#|O,59rO(TQ#|O,59sOOO`-E7X-E7XO(YQ&rO'#CtOOQW'#D['#D[O(hQ&rO1G.xOOOa1G.x1G.xOOO`1G/Z1G/ZO(sQ&rO1G/ROOOb1G/R1G/RO)OQ&rO1G/UOOOd1G/U1G/UO)ZQ&rO1G/XOOO`1G/X1G/XO)fQ&rO1G/ZOOOa-E7]-E7]O)qQ#tO'#CzOOO`1G.w1G.wOOOb-E7^-E7^O)vQ#tO'#C}OOOd-E7_-E7_O){Q#tO'#DQOOO`-E7`-E7`O*QQ#|O,59nOOOp-E7a-E7aOOO`1G/[1G/[OOO`1G/^1G/^OOO`1G/_1G/_O*VQ,UO,59`OOQW-E7Y-E7YOOOa7+$d7+$dOOO`7+$u7+$uOOOb7+$m7+$mOOOd7+$p7+$pOOO`7+$s7+$sO*bQ#|O,59fO*gQ#|O,59iO*lQ#|O,59lOOO`1G/Y1G/YO*qO7[O'#CwO+SOMhO'#CwOOQW1G.z1G.zOOO`1G/Q1G/QOOO`1G/T1G/TOOO`1G/W1G/WOOOO'#D]'#D]O+eO7[O,59cOOQW,59c,59cOOOO'#D^'#D^O+vOMhO,59cOOOO-E7Z-E7ZOOQW1G.}1G.}OOOO-E7[-E7[",
		stateData: ",c~O!_OS~OUSOVPOWQOXROYTO[]O][O^^O_^Oa^Ob^Oc^Od^Oy^O|_O!eZO~OgaO~OgbO~OgcO~OgdO~OgeO~O!XfOPmP![mP~O!YiOQpP![pP~O!ZlORsP![sP~OUSOVPOWQOXROYTOZqO[]O][O^^O_^Oa^Ob^Oc^Od^Oy^O!eZO~O![rO~P#gO!]sO!fuO~OgvO~OgwO~OS|OT}OiyO~OS!POT}OiyO~OS!ROT}OiyO~OS!TOT}OiyO~OS}OT}OiyO~O!XfOPmX![mX~OP!WO![!XO~O!YiOQpX![pX~OQ!ZO![!XO~O!ZlORsX![sX~OR!]O![!XO~O![!XO~P#gOg!_O~O!]sO!f!aO~OS!bO~OS!cO~Oj!dOShXThXihX~OS!fOT!gOiyO~OS!hOT!gOiyO~OS!iOT!gOiyO~OS!jOT!gOiyO~OS!gOT!gOiyO~Og!kO~Og!lO~Og!mO~OS!nO~Ol!qO!a!oO!c!pO~OS!rO~OS!sO~OS!tO~Ob!uOc!uOd!uO!a!wO!b!uO~Ob!xOc!xOd!xO!c!wO!d!xO~Ob!uOc!uOd!uO!a!{O!b!uO~Ob!xOc!xOd!xO!c!{O!d!xO~OT~cbd!ey|!e~",
		goto: "%q!aPPPPPPPPPPPPPPPPPPPPP!b!hP!nPP!zP!}#Q#T#Z#^#a#g#j#m#s#y!bP!b!bP$P$V$m$s$y%P%V%]%cPPPPPPPP%iX^OX`pXUOX`pezabcde{!O!Q!S!UR!q!dRhUR!XhXVOX`pRkVR!XkXWOX`pRnWR!XnXXOX`pQrXR!XpXYOX`pQ`ORx`Q{aQ!ObQ!QcQ!SdQ!UeZ!e{!O!Q!S!UQ!v!oR!z!vQ!y!pR!|!yQgUR!VgQjVR!YjQmWR![mQpXR!^pQtZR!`tS_O`ToXp",
		nodeNames: "⚠ StartCloseTag StartCloseTag StartCloseTag EndTag SelfClosingEndTag StartTag StartTag StartTag StartTag StartTag StartCloseTag StartCloseTag StartCloseTag IncompleteTag IncompleteCloseTag Document Text EntityReference CharacterReference InvalidEntity Element OpenTag TagName Attribute AttributeName Is AttributeValue UnquotedAttributeValue ScriptText CloseTag OpenTag StyleText CloseTag OpenTag TextareaText CloseTag OpenTag CloseTag SelfClosingTag Comment ProcessingInst MismatchedCloseTag CloseTag DoctypeDecl",
		maxTerm: 68,
		context: elementContext,
		nodeProps: [
			[
				"closedBy",
				-10,
				1,
				2,
				3,
				7,
				8,
				9,
				10,
				11,
				12,
				13,
				"EndTag",
				6,
				"EndTag SelfClosingEndTag",
				-4,
				22,
				31,
				34,
				37,
				"CloseTag"
			],
			[
				"openedBy",
				4,
				"StartTag StartCloseTag",
				5,
				"StartTag",
				-4,
				30,
				33,
				36,
				38,
				"OpenTag"
			],
			[
				"group",
				-10,
				14,
				15,
				18,
				19,
				20,
				21,
				40,
				41,
				42,
				43,
				"Entity",
				17,
				"Entity TextContent",
				-3,
				29,
				32,
				35,
				"TextContent Entity"
			],
			[
				"isolate",
				-11,
				22,
				30,
				31,
				33,
				34,
				36,
				37,
				38,
				39,
				42,
				43,
				"ltr",
				-3,
				27,
				28,
				40,
				""
			]
		],
		propSources: [htmlHighlighting],
		skippedNodes: [0],
		repeatNodeCount: 9,
		tokenData: "!<p!aR!YOX$qXY,QYZ,QZ[$q[]&X]^,Q^p$qpq,Qqr-_rs3_sv-_vw3}wxHYx}-_}!OH{!O!P-_!P!Q$q!Q![-_![!]Mz!]!^-_!^!_!$S!_!`!;x!`!a&X!a!c-_!c!}Mz!}#R-_#R#SMz#S#T1k#T#oMz#o#s-_#s$f$q$f%W-_%W%oMz%o%p-_%p&aMz&a&b-_&b1pMz1p4U-_4U4dMz4d4e-_4e$ISMz$IS$I`-_$I`$IbMz$Ib$Kh-_$Kh%#tMz%#t&/x-_&/x&EtMz&Et&FV-_&FV;'SMz;'S;:j!#|;:j;=`3X<%l?&r-_?&r?AhMz?Ah?BY$q?BY?MnMz?MnO$q!Z$|caPlW!b`!dpOX$qXZ&XZ[$q[^&X^p$qpq&Xqr$qrs&}sv$qvw+Pwx(tx!^$q!^!_*V!_!a&X!a#S$q#S#T&X#T;'S$q;'S;=`+z<%lO$q!R&bXaP!b`!dpOr&Xrs&}sv&Xwx(tx!^&X!^!_*V!_;'S&X;'S;=`*y<%lO&Xq'UVaP!dpOv&}wx'kx!^&}!^!_(V!_;'S&};'S;=`(n<%lO&}P'pTaPOv'kw!^'k!_;'S'k;'S;=`(P<%lO'kP(SP;=`<%l'kp([S!dpOv(Vx;'S(V;'S;=`(h<%lO(Vp(kP;=`<%l(Vq(qP;=`<%l&}a({WaP!b`Or(trs'ksv(tw!^(t!^!_)e!_;'S(t;'S;=`*P<%lO(t`)jT!b`Or)esv)ew;'S)e;'S;=`)y<%lO)e`)|P;=`<%l)ea*SP;=`<%l(t!Q*^V!b`!dpOr*Vrs(Vsv*Vwx)ex;'S*V;'S;=`*s<%lO*V!Q*vP;=`<%l*V!R*|P;=`<%l&XW+UYlWOX+PZ[+P^p+Pqr+Psw+Px!^+P!a#S+P#T;'S+P;'S;=`+t<%lO+PW+wP;=`<%l+P!Z+}P;=`<%l$q!a,]`aP!b`!dp!_^OX&XXY,QYZ,QZ]&X]^,Q^p&Xpq,Qqr&Xrs&}sv&Xwx(tx!^&X!^!_*V!_;'S&X;'S;=`*y<%lO&X!_-ljiSaPlW!b`!dpOX$qXZ&XZ[$q[^&X^p$qpq&Xqr-_rs&}sv-_vw/^wx(tx!P-_!P!Q$q!Q!^-_!^!_*V!_!a&X!a#S-_#S#T1k#T#s-_#s$f$q$f;'S-_;'S;=`3X<%l?Ah-_?Ah?BY$q?BY?Mn-_?MnO$q[/ebiSlWOX+PZ[+P^p+Pqr/^sw/^x!P/^!P!Q+P!Q!^/^!a#S/^#S#T0m#T#s/^#s$f+P$f;'S/^;'S;=`1e<%l?Ah/^?Ah?BY+P?BY?Mn/^?MnO+PS0rXiSqr0msw0mx!P0m!Q!^0m!a#s0m$f;'S0m;'S;=`1_<%l?Ah0m?BY?Mn0mS1bP;=`<%l0m[1hP;=`<%l/^!V1vciSaP!b`!dpOq&Xqr1krs&}sv1kvw0mwx(tx!P1k!P!Q&X!Q!^1k!^!_*V!_!a&X!a#s1k#s$f&X$f;'S1k;'S;=`3R<%l?Ah1k?Ah?BY&X?BY?Mn1k?MnO&X!V3UP;=`<%l1k!_3[P;=`<%l-_!Z3hV!ahaP!dpOv&}wx'kx!^&}!^!_(V!_;'S&};'S;=`(n<%lO&}!_4WiiSlWd!ROX5uXZ7SZ[5u[^7S^p5uqr8trs7Sst>]tw8twx7Sx!P8t!P!Q5u!Q!]8t!]!^/^!^!a7S!a#S8t#S#T;{#T#s8t#s$f5u$f;'S8t;'S;=`>V<%l?Ah8t?Ah?BY5u?BY?Mn8t?MnO5u!Z5zblWOX5uXZ7SZ[5u[^7S^p5uqr5urs7Sst+Ptw5uwx7Sx!]5u!]!^7w!^!a7S!a#S5u#S#T7S#T;'S5u;'S;=`8n<%lO5u!R7VVOp7Sqs7St!]7S!]!^7l!^;'S7S;'S;=`7q<%lO7S!R7qOb!R!R7tP;=`<%l7S!Z8OYlWb!ROX+PZ[+P^p+Pqr+Psw+Px!^+P!a#S+P#T;'S+P;'S;=`+t<%lO+P!Z8qP;=`<%l5u!_8{iiSlWOX5uXZ7SZ[5u[^7S^p5uqr8trs7Sst/^tw8twx7Sx!P8t!P!Q5u!Q!]8t!]!^:j!^!a7S!a#S8t#S#T;{#T#s8t#s$f5u$f;'S8t;'S;=`>V<%l?Ah8t?Ah?BY5u?BY?Mn8t?MnO5u!_:sbiSlWb!ROX+PZ[+P^p+Pqr/^sw/^x!P/^!P!Q+P!Q!^/^!a#S/^#S#T0m#T#s/^#s$f+P$f;'S/^;'S;=`1e<%l?Ah/^?Ah?BY+P?BY?Mn/^?MnO+P!V<QciSOp7Sqr;{rs7Sst0mtw;{wx7Sx!P;{!P!Q7S!Q!];{!]!^=]!^!a7S!a#s;{#s$f7S$f;'S;{;'S;=`>P<%l?Ah;{?Ah?BY7S?BY?Mn;{?MnO7S!V=dXiSb!Rqr0msw0mx!P0m!Q!^0m!a#s0m$f;'S0m;'S;=`1_<%l?Ah0m?BY?Mn0m!V>SP;=`<%l;{!_>YP;=`<%l8t!_>dhiSlWOX@OXZAYZ[@O[^AY^p@OqrBwrsAYswBwwxAYx!PBw!P!Q@O!Q!]Bw!]!^/^!^!aAY!a#SBw#S#TE{#T#sBw#s$f@O$f;'SBw;'S;=`HS<%l?AhBw?Ah?BY@O?BY?MnBw?MnO@O!Z@TalWOX@OXZAYZ[@O[^AY^p@Oqr@OrsAYsw@OwxAYx!]@O!]!^Az!^!aAY!a#S@O#S#TAY#T;'S@O;'S;=`Bq<%lO@O!RA]UOpAYq!]AY!]!^Ao!^;'SAY;'S;=`At<%lOAY!RAtOc!R!RAwP;=`<%lAY!ZBRYlWc!ROX+PZ[+P^p+Pqr+Psw+Px!^+P!a#S+P#T;'S+P;'S;=`+t<%lO+P!ZBtP;=`<%l@O!_COhiSlWOX@OXZAYZ[@O[^AY^p@OqrBwrsAYswBwwxAYx!PBw!P!Q@O!Q!]Bw!]!^Dj!^!aAY!a#SBw#S#TE{#T#sBw#s$f@O$f;'SBw;'S;=`HS<%l?AhBw?Ah?BY@O?BY?MnBw?MnO@O!_DsbiSlWc!ROX+PZ[+P^p+Pqr/^sw/^x!P/^!P!Q+P!Q!^/^!a#S/^#S#T0m#T#s/^#s$f+P$f;'S/^;'S;=`1e<%l?Ah/^?Ah?BY+P?BY?Mn/^?MnO+P!VFQbiSOpAYqrE{rsAYswE{wxAYx!PE{!P!QAY!Q!]E{!]!^GY!^!aAY!a#sE{#s$fAY$f;'SE{;'S;=`G|<%l?AhE{?Ah?BYAY?BY?MnE{?MnOAY!VGaXiSc!Rqr0msw0mx!P0m!Q!^0m!a#s0m$f;'S0m;'S;=`1_<%l?Ah0m?BY?Mn0m!VHPP;=`<%lE{!_HVP;=`<%lBw!ZHcW!cxaP!b`Or(trs'ksv(tw!^(t!^!_)e!_;'S(t;'S;=`*P<%lO(t!aIYliSaPlW!b`!dpOX$qXZ&XZ[$q[^&X^p$qpq&Xqr-_rs&}sv-_vw/^wx(tx}-_}!OKQ!O!P-_!P!Q$q!Q!^-_!^!_*V!_!a&X!a#S-_#S#T1k#T#s-_#s$f$q$f;'S-_;'S;=`3X<%l?Ah-_?Ah?BY$q?BY?Mn-_?MnO$q!aK_kiSaPlW!b`!dpOX$qXZ&XZ[$q[^&X^p$qpq&Xqr-_rs&}sv-_vw/^wx(tx!P-_!P!Q$q!Q!^-_!^!_*V!_!`&X!`!aMS!a#S-_#S#T1k#T#s-_#s$f$q$f;'S-_;'S;=`3X<%l?Ah-_?Ah?BY$q?BY?Mn-_?MnO$q!TM_XaP!b`!dp!fQOr&Xrs&}sv&Xwx(tx!^&X!^!_*V!_;'S&X;'S;=`*y<%lO&X!aNZ!ZiSgQaPlW!b`!dpOX$qXZ&XZ[$q[^&X^p$qpq&Xqr-_rs&}sv-_vw/^wx(tx}-_}!OMz!O!PMz!P!Q$q!Q![Mz![!]Mz!]!^-_!^!_*V!_!a&X!a!c-_!c!}Mz!}#R-_#R#SMz#S#T1k#T#oMz#o#s-_#s$f$q$f$}-_$}%OMz%O%W-_%W%oMz%o%p-_%p&aMz&a&b-_&b1pMz1p4UMz4U4dMz4d4e-_4e$ISMz$IS$I`-_$I`$IbMz$Ib$Je-_$Je$JgMz$Jg$Kh-_$Kh%#tMz%#t&/x-_&/x&EtMz&Et&FV-_&FV;'SMz;'S;:j!#|;:j;=`3X<%l?&r-_?&r?AhMz?Ah?BY$q?BY?MnMz?MnO$q!a!$PP;=`<%lMz!R!$ZY!b`!dpOq*Vqr!$yrs(Vsv*Vwx)ex!a*V!a!b!4t!b;'S*V;'S;=`*s<%lO*V!R!%Q]!b`!dpOr*Vrs(Vsv*Vwx)ex}*V}!O!%y!O!f*V!f!g!']!g#W*V#W#X!0`#X;'S*V;'S;=`*s<%lO*V!R!&QX!b`!dpOr*Vrs(Vsv*Vwx)ex}*V}!O!&m!O;'S*V;'S;=`*s<%lO*V!R!&vV!b`!dp!ePOr*Vrs(Vsv*Vwx)ex;'S*V;'S;=`*s<%lO*V!R!'dX!b`!dpOr*Vrs(Vsv*Vwx)ex!q*V!q!r!(P!r;'S*V;'S;=`*s<%lO*V!R!(WX!b`!dpOr*Vrs(Vsv*Vwx)ex!e*V!e!f!(s!f;'S*V;'S;=`*s<%lO*V!R!(zX!b`!dpOr*Vrs(Vsv*Vwx)ex!v*V!v!w!)g!w;'S*V;'S;=`*s<%lO*V!R!)nX!b`!dpOr*Vrs(Vsv*Vwx)ex!{*V!{!|!*Z!|;'S*V;'S;=`*s<%lO*V!R!*bX!b`!dpOr*Vrs(Vsv*Vwx)ex!r*V!r!s!*}!s;'S*V;'S;=`*s<%lO*V!R!+UX!b`!dpOr*Vrs(Vsv*Vwx)ex!g*V!g!h!+q!h;'S*V;'S;=`*s<%lO*V!R!+xY!b`!dpOr!+qrs!,hsv!+qvw!-Swx!.[x!`!+q!`!a!/j!a;'S!+q;'S;=`!0Y<%lO!+qq!,mV!dpOv!,hvx!-Sx!`!,h!`!a!-q!a;'S!,h;'S;=`!.U<%lO!,hP!-VTO!`!-S!`!a!-f!a;'S!-S;'S;=`!-k<%lO!-SP!-kO|PP!-nP;=`<%l!-Sq!-xS!dp|POv(Vx;'S(V;'S;=`(h<%lO(Vq!.XP;=`<%l!,ha!.aX!b`Or!.[rs!-Ssv!.[vw!-Sw!`!.[!`!a!.|!a;'S!.[;'S;=`!/d<%lO!.[a!/TT!b`|POr)esv)ew;'S)e;'S;=`)y<%lO)ea!/gP;=`<%l!.[!R!/sV!b`!dp|POr*Vrs(Vsv*Vwx)ex;'S*V;'S;=`*s<%lO*V!R!0]P;=`<%l!+q!R!0gX!b`!dpOr*Vrs(Vsv*Vwx)ex#c*V#c#d!1S#d;'S*V;'S;=`*s<%lO*V!R!1ZX!b`!dpOr*Vrs(Vsv*Vwx)ex#V*V#V#W!1v#W;'S*V;'S;=`*s<%lO*V!R!1}X!b`!dpOr*Vrs(Vsv*Vwx)ex#h*V#h#i!2j#i;'S*V;'S;=`*s<%lO*V!R!2qX!b`!dpOr*Vrs(Vsv*Vwx)ex#m*V#m#n!3^#n;'S*V;'S;=`*s<%lO*V!R!3eX!b`!dpOr*Vrs(Vsv*Vwx)ex#d*V#d#e!4Q#e;'S*V;'S;=`*s<%lO*V!R!4XX!b`!dpOr*Vrs(Vsv*Vwx)ex#X*V#X#Y!+q#Y;'S*V;'S;=`*s<%lO*V!R!4{Y!b`!dpOr!4trs!5ksv!4tvw!6Vwx!8]x!a!4t!a!b!:]!b;'S!4t;'S;=`!;r<%lO!4tq!5pV!dpOv!5kvx!6Vx!a!5k!a!b!7W!b;'S!5k;'S;=`!8V<%lO!5kP!6YTO!a!6V!a!b!6i!b;'S!6V;'S;=`!7Q<%lO!6VP!6lTO!`!6V!`!a!6{!a;'S!6V;'S;=`!7Q<%lO!6VP!7QOyPP!7TP;=`<%l!6Vq!7]V!dpOv!5kvx!6Vx!`!5k!`!a!7r!a;'S!5k;'S;=`!8V<%lO!5kq!7yS!dpyPOv(Vx;'S(V;'S;=`(h<%lO(Vq!8YP;=`<%l!5ka!8bX!b`Or!8]rs!6Vsv!8]vw!6Vw!a!8]!a!b!8}!b;'S!8];'S;=`!:V<%lO!8]a!9SX!b`Or!8]rs!6Vsv!8]vw!6Vw!`!8]!`!a!9o!a;'S!8];'S;=`!:V<%lO!8]a!9vT!b`yPOr)esv)ew;'S)e;'S;=`)y<%lO)ea!:YP;=`<%l!8]!R!:dY!b`!dpOr!4trs!5ksv!4tvw!6Vwx!8]x!`!4t!`!a!;S!a;'S!4t;'S;=`!;r<%lO!4t!R!;]V!b`!dpyPOr*Vrs(Vsv*Vwx)ex;'S*V;'S;=`*s<%lO*V!R!;uP;=`<%l!4t!V!<TXjSaP!b`!dpOr&Xrs&}sv&Xwx(tx!^&X!^!_*V!_;'S&X;'S;=`*y<%lO&X",
		tokenizers: [
			scriptTokens,
			styleTokens,
			textareaTokens,
			endTag,
			tagStart,
			commentContent,
			0,
			1,
			2,
			3,
			4,
			5
		],
		topRules: { "Document": [0, 16] },
		dialects: {
			noMatch: 0,
			selfClosing: 515
		},
		tokenPrec: 517
	});
}));

// ../../../CoreEditor/src/@vendor/lang-html/complete.ts
function elementName(doc, tree, max = doc.length) {
	if (!tree) return "";
	let tag = tree.firstChild;
	let name = tag && tag.getChild("TagName");
	return name ? doc.sliceString(name.from, Math.min(name.to, max)) : "";
}
function findParentElement(tree, skip = false) {
	for (; tree; tree = tree.parent) if (tree.name == "Element") {
		if (skip) skip = false;
		else return tree;
	}
	return null;
}
function allowedChildren(doc, tree, schema) {
	return schema.tags[elementName(doc, findParentElement(tree))]?.children || schema.allTags;
}
function openTags(doc, tree) {
	let open = [];
	for (let parent = findParentElement(tree); parent && !parent.type.isTop; parent = findParentElement(parent.parent)) {
		let tagName = elementName(doc, parent);
		if (tagName && parent.lastChild.name == "CloseTag") break;
		if (tagName && open.indexOf(tagName) < 0 && (tree.name == "EndTag" || tree.from >= parent.firstChild.to)) open.push(tagName);
	}
	return open;
}
function completeTag(state, schema, tree, from, to) {
	let end = /\s*>/.test(state.sliceDoc(to, to + 5)) ? "" : ">";
	let parent = findParentElement(tree, tree.name == "StartTag" || tree.name == "TagName");
	return {
		from,
		to,
		options: allowedChildren(state.doc, parent, schema).map((tagName) => ({
			label: tagName,
			type: "type"
		})).concat(openTags(state.doc, tree).map((tag, i) => ({
			label: "/" + tag,
			apply: "/" + tag + end,
			type: "type",
			boost: 99 - i
		}))),
		validFor: /^\/?[:\-\.\w\u00b7-\uffff]*$/
	};
}
function completeCloseTag(state, tree, from, to) {
	let end = /\s*>/.test(state.sliceDoc(to, to + 5)) ? "" : ">";
	return {
		from,
		to,
		options: openTags(state.doc, tree).map((tag, i) => ({
			label: tag,
			apply: tag + end,
			type: "type",
			boost: 99 - i
		})),
		validFor: identifier
	};
}
function completeStartTag(state, schema, tree, pos) {
	let options = [], level = 0;
	for (let tagName of allowedChildren(state.doc, tree, schema)) options.push({
		label: "<" + tagName,
		type: "type"
	});
	for (let open of openTags(state.doc, tree)) options.push({
		label: "</" + open + ">",
		type: "type",
		boost: 99 - level++
	});
	return {
		from: pos,
		to: pos,
		options,
		validFor: /^<\/?[:\-\.\w\u00b7-\uffff]*$/
	};
}
function completeAttrName(state, schema, tree, from, to) {
	let elt = findParentElement(tree), info = elt ? schema.tags[elementName(state.doc, elt)] : null;
	let localAttrs = info && info.attrs ? Object.keys(info.attrs) : [];
	return {
		from,
		to,
		options: (info && info.globalAttrs === false ? localAttrs : localAttrs.length ? localAttrs.concat(schema.globalAttrNames) : schema.globalAttrNames).map((attrName) => ({
			label: attrName,
			type: "property"
		})),
		validFor: identifier
	};
}
function completeAttrValue(state, schema, tree, from, to) {
	let nameNode = tree.parent?.getChild("AttributeName");
	let options = [], token = void 0;
	if (nameNode) {
		let attrName = state.sliceDoc(nameNode.from, nameNode.to);
		let attrs = schema.globalAttrs[attrName];
		if (!attrs) {
			let elt = findParentElement(tree), info = elt ? schema.tags[elementName(state.doc, elt)] : null;
			attrs = info?.attrs && info.attrs[attrName];
		}
		if (attrs) {
			let base = state.sliceDoc(from, to).toLowerCase(), quoteStart = "\"", quoteEnd = "\"";
			if (/^['"]/.test(base)) {
				token = base[0] == "\"" ? /^[^"]*$/ : /^[^']*$/;
				quoteStart = "";
				quoteEnd = state.sliceDoc(to, to + 1) == base[0] ? "" : base[0];
				base = base.slice(1);
				from++;
			} else token = /^[^\s<>='"]*$/;
			for (let value of attrs) options.push({
				label: value,
				apply: quoteStart + value + quoteEnd,
				type: "constant"
			});
		}
	}
	return {
		from,
		to,
		options,
		validFor: token
	};
}
function htmlCompletionFor(schema, context) {
	let { state, pos } = context, tree = syntaxTree(state).resolveInner(pos, -1), around = tree.resolve(pos);
	for (let scan = pos, before; around == tree && (before = tree.childBefore(scan));) {
		let last = before.lastChild;
		if (!last || !last.type.isError || last.from < last.to) break;
		around = tree = before;
		scan = last.from;
	}
	if (tree.name == "TagName") return tree.parent && /CloseTag$/.test(tree.parent.name) ? completeCloseTag(state, tree, tree.from, pos) : completeTag(state, schema, tree, tree.from, pos);
	else if (tree.name == "StartTag" || tree.name == "IncompleteTag") return completeTag(state, schema, tree, pos, pos);
	else if (tree.name == "StartCloseTag" || tree.name == "IncompleteCloseTag") return completeCloseTag(state, tree, pos, pos);
	else if (tree.name == "OpenTag" || tree.name == "SelfClosingTag" || tree.name == "AttributeName") return completeAttrName(state, schema, tree, tree.name == "AttributeName" ? tree.from : pos, pos);
	else if (tree.name == "Is" || tree.name == "AttributeValue" || tree.name == "UnquotedAttributeValue") return completeAttrValue(state, schema, tree, tree.name == "Is" ? pos : tree.from, pos);
	else if (context.explicit && (around.name == "Element" || around.name == "Text" || around.name == "Document")) return completeStartTag(state, schema, tree, pos);
	else return null;
}
function htmlCompletionSource(context) {
	return htmlCompletionFor(Schema.default, context);
}
function htmlCompletionSourceWith(config) {
	let { extraTags, extraGlobalAttributes: extraAttrs } = config;
	let schema = extraAttrs || extraTags ? new Schema(extraTags, extraAttrs) : Schema.default;
	return (context) => htmlCompletionFor(schema, context);
}
var Targets, Charsets, Methods, Encs, Bool, S, Tags, GlobalAttrs, eventAttributes, Schema, identifier;
var init_complete = __esmMin((() => {
	init_dist$4();
	Targets = [
		"_blank",
		"_self",
		"_top",
		"_parent"
	];
	Charsets = [
		"ascii",
		"utf-8",
		"utf-16",
		"latin1",
		"latin1"
	];
	Methods = [
		"get",
		"post",
		"put",
		"delete"
	];
	Encs = [
		"application/x-www-form-urlencoded",
		"multipart/form-data",
		"text/plain"
	];
	Bool = ["true", "false"];
	S = {};
	Tags = {
		a: { attrs: {
			href: null,
			ping: null,
			type: null,
			media: null,
			target: Targets,
			hreflang: null
		} },
		abbr: S,
		address: S,
		area: { attrs: {
			alt: null,
			coords: null,
			href: null,
			target: null,
			ping: null,
			media: null,
			hreflang: null,
			type: null,
			shape: [
				"default",
				"rect",
				"circle",
				"poly"
			]
		} },
		article: S,
		aside: S,
		audio: { attrs: {
			src: null,
			mediagroup: null,
			crossorigin: ["anonymous", "use-credentials"],
			preload: [
				"none",
				"metadata",
				"auto"
			],
			autoplay: ["autoplay"],
			loop: ["loop"],
			controls: ["controls"]
		} },
		b: S,
		base: { attrs: {
			href: null,
			target: Targets
		} },
		bdi: S,
		bdo: S,
		blockquote: { attrs: { cite: null } },
		body: S,
		br: S,
		button: { attrs: {
			form: null,
			formaction: null,
			name: null,
			value: null,
			autofocus: ["autofocus"],
			disabled: ["autofocus"],
			formenctype: Encs,
			formmethod: Methods,
			formnovalidate: ["novalidate"],
			formtarget: Targets,
			type: [
				"submit",
				"reset",
				"button"
			]
		} },
		canvas: { attrs: {
			width: null,
			height: null
		} },
		caption: S,
		center: S,
		cite: S,
		code: S,
		col: { attrs: { span: null } },
		colgroup: { attrs: { span: null } },
		command: { attrs: {
			type: [
				"command",
				"checkbox",
				"radio"
			],
			label: null,
			icon: null,
			radiogroup: null,
			command: null,
			title: null,
			disabled: ["disabled"],
			checked: ["checked"]
		} },
		data: { attrs: { value: null } },
		datagrid: { attrs: {
			disabled: ["disabled"],
			multiple: ["multiple"]
		} },
		datalist: { attrs: { data: null } },
		dd: S,
		del: { attrs: {
			cite: null,
			datetime: null
		} },
		details: { attrs: { open: ["open"] } },
		dfn: S,
		div: S,
		dl: S,
		dt: S,
		em: S,
		embed: { attrs: {
			src: null,
			type: null,
			width: null,
			height: null
		} },
		eventsource: { attrs: { src: null } },
		fieldset: { attrs: {
			disabled: ["disabled"],
			form: null,
			name: null
		} },
		figcaption: S,
		figure: S,
		footer: S,
		form: { attrs: {
			action: null,
			name: null,
			"accept-charset": Charsets,
			autocomplete: ["on", "off"],
			enctype: Encs,
			method: Methods,
			novalidate: ["novalidate"],
			target: Targets
		} },
		h1: S,
		h2: S,
		h3: S,
		h4: S,
		h5: S,
		h6: S,
		head: { children: [
			"title",
			"base",
			"link",
			"style",
			"meta",
			"script",
			"noscript",
			"command"
		] },
		header: S,
		hgroup: S,
		hr: S,
		html: { attrs: { manifest: null } },
		i: S,
		iframe: { attrs: {
			src: null,
			srcdoc: null,
			name: null,
			width: null,
			height: null,
			sandbox: [
				"allow-top-navigation",
				"allow-same-origin",
				"allow-forms",
				"allow-scripts"
			],
			seamless: ["seamless"]
		} },
		img: { attrs: {
			alt: null,
			src: null,
			ismap: null,
			usemap: null,
			width: null,
			height: null,
			crossorigin: ["anonymous", "use-credentials"]
		} },
		input: { attrs: {
			alt: null,
			dirname: null,
			form: null,
			formaction: null,
			height: null,
			list: null,
			max: null,
			maxlength: null,
			min: null,
			name: null,
			pattern: null,
			placeholder: null,
			size: null,
			src: null,
			step: null,
			value: null,
			width: null,
			accept: [
				"audio/*",
				"video/*",
				"image/*"
			],
			autocomplete: ["on", "off"],
			autofocus: ["autofocus"],
			checked: ["checked"],
			disabled: ["disabled"],
			formenctype: Encs,
			formmethod: Methods,
			formnovalidate: ["novalidate"],
			formtarget: Targets,
			multiple: ["multiple"],
			readonly: ["readonly"],
			required: ["required"],
			type: [
				"hidden",
				"text",
				"search",
				"tel",
				"url",
				"email",
				"password",
				"datetime",
				"date",
				"month",
				"week",
				"time",
				"datetime-local",
				"number",
				"range",
				"color",
				"checkbox",
				"radio",
				"file",
				"submit",
				"image",
				"reset",
				"button"
			]
		} },
		ins: { attrs: {
			cite: null,
			datetime: null
		} },
		kbd: S,
		keygen: { attrs: {
			challenge: null,
			form: null,
			name: null,
			autofocus: ["autofocus"],
			disabled: ["disabled"],
			keytype: ["RSA"]
		} },
		label: { attrs: {
			for: null,
			form: null
		} },
		legend: S,
		li: { attrs: { value: null } },
		link: { attrs: {
			href: null,
			type: null,
			hreflang: null,
			media: null,
			sizes: [
				"all",
				"16x16",
				"16x16 32x32",
				"16x16 32x32 64x64"
			]
		} },
		map: { attrs: { name: null } },
		mark: S,
		menu: { attrs: {
			label: null,
			type: [
				"list",
				"context",
				"toolbar"
			]
		} },
		meta: { attrs: {
			content: null,
			charset: Charsets,
			name: [
				"viewport",
				"application-name",
				"author",
				"description",
				"generator",
				"keywords"
			],
			"http-equiv": [
				"content-language",
				"content-type",
				"default-style",
				"refresh"
			]
		} },
		meter: { attrs: {
			value: null,
			min: null,
			low: null,
			high: null,
			max: null,
			optimum: null
		} },
		nav: S,
		noscript: S,
		object: { attrs: {
			data: null,
			type: null,
			name: null,
			usemap: null,
			form: null,
			width: null,
			height: null,
			typemustmatch: ["typemustmatch"]
		} },
		ol: {
			attrs: {
				reversed: ["reversed"],
				start: null,
				type: [
					"1",
					"a",
					"A",
					"i",
					"I"
				]
			},
			children: [
				"li",
				"script",
				"template",
				"ul",
				"ol"
			]
		},
		optgroup: { attrs: {
			disabled: ["disabled"],
			label: null
		} },
		option: { attrs: {
			disabled: ["disabled"],
			label: null,
			selected: ["selected"],
			value: null
		} },
		output: { attrs: {
			for: null,
			form: null,
			name: null
		} },
		p: S,
		param: { attrs: {
			name: null,
			value: null
		} },
		pre: S,
		progress: { attrs: {
			value: null,
			max: null
		} },
		q: { attrs: { cite: null } },
		rp: S,
		rt: S,
		ruby: S,
		samp: S,
		script: { attrs: {
			type: ["text/javascript"],
			src: null,
			async: ["async"],
			defer: ["defer"],
			charset: Charsets
		} },
		section: S,
		select: { attrs: {
			form: null,
			name: null,
			size: null,
			autofocus: ["autofocus"],
			disabled: ["disabled"],
			multiple: ["multiple"]
		} },
		slot: { attrs: { name: null } },
		small: S,
		source: { attrs: {
			src: null,
			type: null,
			media: null
		} },
		span: S,
		strong: S,
		style: { attrs: {
			type: ["text/css"],
			media: null,
			scoped: null
		} },
		sub: S,
		summary: S,
		sup: S,
		table: S,
		tbody: S,
		td: { attrs: {
			colspan: null,
			rowspan: null,
			headers: null
		} },
		template: S,
		textarea: { attrs: {
			dirname: null,
			form: null,
			maxlength: null,
			name: null,
			placeholder: null,
			rows: null,
			cols: null,
			autofocus: ["autofocus"],
			disabled: ["disabled"],
			readonly: ["readonly"],
			required: ["required"],
			wrap: ["soft", "hard"]
		} },
		tfoot: S,
		th: { attrs: {
			colspan: null,
			rowspan: null,
			headers: null,
			scope: [
				"row",
				"col",
				"rowgroup",
				"colgroup"
			]
		} },
		thead: S,
		time: { attrs: { datetime: null } },
		title: S,
		tr: S,
		track: { attrs: {
			src: null,
			label: null,
			default: null,
			kind: [
				"subtitles",
				"captions",
				"descriptions",
				"chapters",
				"metadata"
			],
			srclang: null
		} },
		ul: { children: [
			"li",
			"script",
			"template",
			"ul",
			"ol"
		] },
		var: S,
		video: { attrs: {
			src: null,
			poster: null,
			width: null,
			height: null,
			crossorigin: ["anonymous", "use-credentials"],
			preload: [
				"auto",
				"metadata",
				"none"
			],
			autoplay: ["autoplay"],
			mediagroup: ["movie"],
			muted: ["muted"],
			controls: ["controls"]
		} },
		wbr: S
	};
	GlobalAttrs = {
		accesskey: null,
		class: null,
		contenteditable: Bool,
		contextmenu: null,
		dir: [
			"ltr",
			"rtl",
			"auto"
		],
		draggable: [
			"true",
			"false",
			"auto"
		],
		dropzone: [
			"copy",
			"move",
			"link",
			"string:",
			"file:"
		],
		hidden: ["hidden"],
		id: null,
		inert: ["inert"],
		itemid: null,
		itemprop: null,
		itemref: null,
		itemscope: ["itemscope"],
		itemtype: null,
		lang: [
			"ar",
			"bn",
			"de",
			"en-GB",
			"en-US",
			"es",
			"fr",
			"hi",
			"id",
			"ja",
			"pa",
			"pt",
			"ru",
			"tr",
			"zh"
		],
		spellcheck: Bool,
		autocorrect: Bool,
		autocapitalize: Bool,
		style: null,
		tabindex: null,
		title: null,
		translate: ["yes", "no"],
		rel: [
			"stylesheet",
			"alternate",
			"author",
			"bookmark",
			"help",
			"license",
			"next",
			"nofollow",
			"noreferrer",
			"prefetch",
			"prev",
			"search",
			"tag"
		],
		role: "alert application article banner button cell checkbox complementary contentinfo dialog document feed figure form grid gridcell heading img list listbox listitem main navigation region row rowgroup search switch tab table tabpanel textbox timer".split(" "),
		"aria-activedescendant": null,
		"aria-atomic": Bool,
		"aria-autocomplete": [
			"inline",
			"list",
			"both",
			"none"
		],
		"aria-busy": Bool,
		"aria-checked": [
			"true",
			"false",
			"mixed",
			"undefined"
		],
		"aria-controls": null,
		"aria-describedby": null,
		"aria-disabled": Bool,
		"aria-dropeffect": null,
		"aria-expanded": [
			"true",
			"false",
			"undefined"
		],
		"aria-flowto": null,
		"aria-grabbed": [
			"true",
			"false",
			"undefined"
		],
		"aria-haspopup": Bool,
		"aria-hidden": Bool,
		"aria-invalid": [
			"true",
			"false",
			"grammar",
			"spelling"
		],
		"aria-label": null,
		"aria-labelledby": null,
		"aria-level": null,
		"aria-live": [
			"off",
			"polite",
			"assertive"
		],
		"aria-multiline": Bool,
		"aria-multiselectable": Bool,
		"aria-owns": null,
		"aria-posinset": null,
		"aria-pressed": [
			"true",
			"false",
			"mixed",
			"undefined"
		],
		"aria-readonly": Bool,
		"aria-relevant": null,
		"aria-required": Bool,
		"aria-selected": [
			"true",
			"false",
			"undefined"
		],
		"aria-setsize": null,
		"aria-sort": [
			"ascending",
			"descending",
			"none",
			"other"
		],
		"aria-valuemax": null,
		"aria-valuemin": null,
		"aria-valuenow": null,
		"aria-valuetext": null
	};
	eventAttributes = "beforeunload copy cut dragstart dragover dragleave dragenter dragend drag paste focus blur change click load mousedown mouseenter mouseleave mouseup keydown keyup resize scroll unload".split(" ").map((n) => "on" + n);
	for (let a of eventAttributes) GlobalAttrs[a] = null;
	Schema = class Schema {
		tags;
		globalAttrs;
		allTags;
		globalAttrNames;
		constructor(extraTags, extraAttrs) {
			this.tags = {
				...Tags,
				...extraTags
			};
			this.globalAttrs = {
				...GlobalAttrs,
				...extraAttrs
			};
			this.allTags = Object.keys(this.tags);
			this.globalAttrNames = Object.keys(this.globalAttrs);
		}
		static default = new Schema();
	};
	identifier = /^[:\-\.\w\u00b7-\uffff]*$/;
}));

// ../../../CoreEditor/src/@vendor/lang-html/html.ts
function html(config = {}) {
	let dialect = "";
	if (config.matchClosingTags === false) dialect = "noMatch";
	if (config.selfClosingTags === true) dialect = (dialect ? dialect + " " : "") + "selfClosing";
	let lang = dialect ? htmlLanguage.configure({ dialect }) : htmlLanguage;
	return new LanguageSupport(lang, [htmlLanguage.data.of({ autocomplete: htmlCompletionSourceWith(config) }), config.autoCloseTags !== false ? autoCloseTags : []]);
}
function isClosed(doc, elt, name) {
	for (;;) {
		if (elt.lastChild?.name != "CloseTag") return false;
		let next = elt.parent;
		if (!next || elementName(doc, next) != name) return true;
		elt = next;
	}
}
var htmlPlain, htmlLanguage, selfClosers, autoCloseTags;
var init_html = __esmMin((() => {
	init_dist();
	init_dist$7();
	init_dist$9();
	init_dist$4();
	init_complete();
	htmlPlain = LRLanguage.define({
		name: "html",
		parser: parser$1.configure({ props: [
			indentNodeProp.add({
				Element(context) {
					let after = /^(\s*)(<\/)?/.exec(context.textAfter);
					if (context.node.to <= context.pos + after[0].length) return context.continue();
					return context.lineIndent(context.node.from) + (after[2] ? 0 : context.unit);
				},
				"OpenTag CloseTag SelfClosingTag"(context) {
					return context.column(context.node.from) + context.unit;
				},
				Document(context) {
					if (context.pos + /\s*/.exec(context.textAfter)[0].length < context.node.to) return context.continue();
					let endElt = null, close;
					for (let cur = context.node;;) {
						let last = cur.lastChild;
						if (!last || last.name != "Element" || last.to != cur.to) break;
						endElt = cur = last;
					}
					if (endElt && !((close = endElt.lastChild) && (close.name == "CloseTag" || close.name == "SelfClosingTag"))) return context.lineIndent(endElt.from) + context.unit;
					return null;
				}
			}),
			foldNodeProp.add({ Element(node) {
				let first = node.firstChild, last = node.lastChild;
				if (!first || first.name != "OpenTag") return null;
				return {
					from: first.to,
					to: last.name == "CloseTag" ? last.from : node.to
				};
			} }),
			bracketMatchingHandle.add({ "OpenTag CloseTag": (node) => node.getChild("TagName") })
		] }),
		languageData: {
			commentTokens: { block: {
				open: "<!--",
				close: "-->"
			} },
			indentOnInput: /^\s*<\/\w+\W$/,
			wordChars: "-_"
		}
	});
	htmlLanguage = htmlPlain;
	selfClosers = new Set("area base br col command embed frame hr img input keygen link meta param source track wbr menuitem".split(" "));
	autoCloseTags = EditorView.inputHandler.of((view, from, to, text, insertTransaction) => {
		if (view.composing || view.state.readOnly || from != to || text != ">" && text != "/" || !htmlLanguage.isActiveAt(view.state, from, -1)) return false;
		let base = insertTransaction(), { state } = base;
		let closeTags = state.changeByRange((range) => {
			let didType = state.doc.sliceString(range.from - 1, range.to) == text;
			let { head } = range, after = syntaxTree(state).resolveInner(head, -1), name;
			if (didType && text == ">" && after.name == "EndTag") {
				let tag = after.parent;
				if ((name = elementName(state.doc, tag.parent, head)) && !selfClosers.has(name) && !isClosed(state.doc, tag.parent, name)) return {
					range,
					changes: {
						from: head,
						to: head + (state.doc.sliceString(head, head + 1) === ">" ? 1 : 0),
						insert: `</${name}>`
					}
				};
			} else if (didType && text == "/" && after.name == "IncompleteCloseTag") {
				let tag = after.parent;
				if (after.from == head - 2 && tag.lastChild?.name != "CloseTag" && (name = elementName(state.doc, tag, head)) && !selfClosers.has(name)) {
					let to = head + (state.doc.sliceString(head, head + 1) === ">" ? 1 : 0);
					let insert = `${name}>`;
					return {
						range: EditorSelection.cursor(head + insert.length, -1),
						changes: {
							from: head,
							to,
							insert
						}
					};
				}
			}
			return { range };
		});
		if (closeTags.changes.empty) return false;
		view.dispatch([base, state.update(closeTags, {
			userEvent: "input.complete",
			scrollIntoView: true
		})]);
		return true;
	});
}));

// ../../../CoreEditor/src/@vendor/lang-html/index.ts
var init_lang_html = __esmMin((() => {
	init_html();
}));

// ../../../CoreEditor/src/@vendor/lang-markdown/markdown.ts
function isHeading(type) {
	let match = /^(?:ATX|Setext)Heading(\d)$/.exec(type.name);
	return match ? +match[1] : void 0;
}
function isList(type) {
	return type.name == "OrderedList" || type.name == "BulletList";
}
function findSectionEnd(headerNode, level) {
	if (headerNode.type.name.startsWith("SetextHeading")) return headerNode.from;
	let last = headerNode;
	for (;;) {
		let next = last.nextSibling, heading;
		if (!next) {
			if (last.parent?.to) return last.parent.to;
			break;
		}
		if ((heading = isHeading(next.type)) != null && heading <= level) {
			if (next.from) return next.from - 1;
			break;
		}
		last = next;
	}
	return last.to;
}
function mkLang(parser) {
	return new Language(data$1, parser, [], "markdown");
}
function getCodeParser(languages, defaultLanguage) {
	return (info) => {
		if (info && languages) {
			let found = null;
			info = /\S*/.exec(info)[0];
			if (typeof languages == "function") found = languages(info);
			else found = LanguageDescription.matchLanguageName(languages, info, true);
			if (found instanceof LanguageDescription) return found.support ? found.support.language.parser : ParseContext.getSkippingParser(found.load());
			else if (found) return found.parser;
		}
		return defaultLanguage ? defaultLanguage.parser : null;
	};
}
var data$1, headingProp, commonmark, headerIndent, commonmarkLanguage, extended, markdownLanguage;
var init_markdown = __esmMin((() => {
	init_dist$4();
	init_dist$8();
	data$1 = defineLanguageFacet({ commentTokens: { block: {
		open: "<!--",
		close: "-->"
	} } });
	headingProp = new NodeProp();
	commonmark = parser$4.configure({ props: [
		foldNodeProp.add((type) => {
			return !type.is("Block") || type.is("Document") || isHeading(type) != null || isList(type) ? void 0 : (tree, state) => ({
				from: state.doc.lineAt(tree.from).to,
				to: tree.to
			});
		}),
		headingProp.add(isHeading),
		indentNodeProp.add({ Document: () => null }),
		languageDataProp.add({ Document: data$1 })
	] });
	headerIndent = foldService.of((state, start, end) => {
		for (let node = syntaxTree(state).resolveInner(end, -1); node; node = node.parent) {
			if (node.from < start) break;
			let heading = node.type.prop(headingProp);
			if (heading == null) continue;
			let upto = findSectionEnd(node, heading);
			if (upto > end) return {
				from: end,
				to: upto
			};
		}
		return null;
	});
	commonmarkLanguage = mkLang(commonmark);
	extended = commonmark.configure([
		GFM,
		Subscript,
		Superscript,
		Emoji,
		{ props: [foldNodeProp.add({ Table: (tree, state) => ({
			from: state.doc.lineAt(tree.from).to,
			to: tree.to
		}) })] }
	]);
	markdownLanguage = mkLang(extended);
}));

// ../../../CoreEditor/src/@vendor/lang-markdown/commands.ts
function getContext(node, doc) {
	let nodes = [], context = [];
	for (let cur = node; cur; cur = cur.parent) {
		if (cur.name == "FencedCode") return context;
		if (cur.name == "ListItem" || cur.name == "Blockquote") nodes.push(cur);
	}
	for (let i = nodes.length - 1; i >= 0; i--) {
		let node = nodes[i], match;
		let line = doc.lineAt(node.from), startPos = node.from - line.from;
		if (node.name == "Blockquote" && (match = /^ *>( ?)/.exec(line.text.slice(startPos)))) context.push(new Context(node, startPos, startPos + match[0].length, "", match[1], ">", null));
		else if (node.name == "ListItem" && node.parent.name == "OrderedList" && (match = /^( *)\d+([.)])( *)/.exec(line.text.slice(startPos)))) {
			let after = match[3], len = match[0].length;
			if (after.length >= 4) {
				after = after.slice(0, after.length - 4);
				len -= 4;
			}
			context.push(new Context(node.parent, startPos, startPos + len, match[1], after, match[2], node));
		} else if (node.name == "ListItem" && node.parent.name == "BulletList" && (match = /^( *)([-+*])( {1,4}\[[ xX]\])?( +)/.exec(line.text.slice(startPos)))) {
			let after = match[4], len = match[0].length;
			if (after.length > 4) {
				after = after.slice(0, after.length - 4);
				len -= 4;
			}
			let type = match[2];
			if (match[3]) type += match[3].replace(/[xX]/, " ");
			context.push(new Context(node.parent, startPos, startPos + len, match[1], after, type, node));
		}
	}
	return context;
}
function itemNumber(item, doc) {
	return /^(\s*)(\d+)(?=[.)])/.exec(doc.sliceString(item.from, item.from + 10));
}
function renumberList(after, doc, changes, offset = 0) {
	for (let prev = -1, node = after;;) {
		if (node.name == "ListItem") {
			let m = itemNumber(node, doc);
			let number = +m[2];
			if (prev >= 0) {
				if (number != prev + 1) return;
				changes.push({
					from: node.from + m[1].length,
					to: node.from + m[0].length,
					insert: String(prev + 2 + offset)
				});
			}
			prev = number;
		}
		let next = node.nextSibling;
		if (!next) break;
		node = next;
	}
}
function normalizeIndent(content, state) {
	let blank = /^[ \t]*/.exec(content)[0].length;
	if (!blank || state.facet(indentUnit$1) != "	") return content;
	let col = countColumn(content, 4, blank);
	let space = "";
	for (let i = col; i > 0;) if (i >= 4) {
		space += "	";
		i -= 4;
	} else {
		space += " ";
		i--;
	}
	return space + content.slice(blank);
}
function isMark(node) {
	return node.name == "QuoteMark" || node.name == "ListMark";
}
function nonTightList(node, doc) {
	if (node.name != "OrderedList" && node.name != "BulletList") return false;
	let first = node.firstChild, second = node.getChild("ListItem", "ListItem");
	if (!second) return false;
	let line1 = doc.lineAt(first.to), line2 = doc.lineAt(second.from);
	let empty = /^[\s>]*$/.test(line1.text);
	return line1.number + (empty ? 0 : 1) < line2.number;
}
function blankLine(context, state, line) {
	let insert = "";
	for (let i = 0, e = context.length - 2; i <= e; i++) insert += context[i].blank(i < e ? countColumn(line.text, 4, context[i + 1].from) - insert.length : null, i < e);
	return normalizeIndent(insert, state);
}
function contextNodeForDelete(tree, pos) {
	let node = tree.resolveInner(pos, -1), scan = pos;
	if (isMark(node)) {
		scan = node.from;
		node = node.parent;
	}
	for (let prev; prev = node.childBefore(scan);) if (isMark(prev)) scan = prev.from;
	else if (prev.name == "OrderedList" || prev.name == "BulletList") {
		node = prev.lastChild;
		scan = node.to;
	} else break;
	return node;
}
var Context, insertNewlineContinueMarkupCommand, insertNewlineContinueMarkup, deleteMarkupBackward;
var init_commands = __esmMin((() => {
	init_dist$9();
	init_dist$4();
	init_markdown();
	Context = class {
		node;
		from;
		to;
		spaceBefore;
		spaceAfter;
		type;
		item;
		constructor(node, from, to, spaceBefore, spaceAfter, type, item) {
			this.node = node;
			this.from = from;
			this.to = to;
			this.spaceBefore = spaceBefore;
			this.spaceAfter = spaceAfter;
			this.type = type;
			this.item = item;
		}
		blank(maxWidth, trailing = true) {
			let result = this.spaceBefore + (this.node.name == "Blockquote" ? ">" : "");
			if (maxWidth != null) {
				while (result.length < maxWidth) result += " ";
				return result;
			} else {
				for (let i = this.to - this.from - result.length - this.spaceAfter.length; i > 0; i--) result += " ";
				return result + (trailing ? this.spaceAfter : "");
			}
		}
		marker(doc, add) {
			let number = this.node.name == "OrderedList" ? String(+itemNumber(this.item, doc)[2] + add) : "";
			return this.spaceBefore + number + this.type + this.spaceAfter;
		}
	};
	insertNewlineContinueMarkupCommand = (config = {}) => ({ state, dispatch }) => {
		let tree = syntaxTree(state), { doc } = state;
		let dont = null, changes = state.changeByRange((range) => {
			if (!range.empty || !markdownLanguage.isActiveAt(state, range.from, -1) && !markdownLanguage.isActiveAt(state, range.from, 1)) return dont = { range };
			let pos = range.from, line = doc.lineAt(pos);
			let context = getContext(tree.resolveInner(pos, -1), doc);
			while (context.length && context[context.length - 1].from > pos - line.from) context.pop();
			if (!context.length) return dont = { range };
			let inner = context[context.length - 1];
			if (inner.to - inner.spaceAfter.length > pos - line.from) return dont = { range };
			let emptyLine = pos >= inner.to - inner.spaceAfter.length && !/\S/.test(line.text.slice(inner.to));
			if (inner.item && emptyLine) {
				if (inner.item.from < line.from && !/^[\s>]*$/.test(line.text.slice(0, inner.to))) return dont = { range };
				let first = inner.node.firstChild, second = inner.node.getChild("ListItem", "ListItem");
				if (first.to >= pos || second && second.to < pos || line.from > 0 && !/[^\s>]/.test(doc.lineAt(line.from - 1).text) || config.nonTightLists === false) {
					let next = context.length > 1 ? context[context.length - 2] : null;
					let delTo, insert = "";
					if (next && next.item) {
						delTo = line.from + next.from;
						insert = next.marker(doc, 1);
					} else delTo = line.from + (next ? next.to : 0);
					let changes = [{
						from: delTo,
						to: pos,
						insert
					}];
					if (inner.node.name == "OrderedList") renumberList(inner.item, doc, changes, -2);
					if (next && next.node.name == "OrderedList") renumberList(next.item, doc, changes);
					return {
						range: EditorSelection.cursor(delTo + insert.length),
						changes
					};
				} else {
					let insert = blankLine(context, state, line);
					return {
						range: EditorSelection.cursor(pos + insert.length + 1),
						changes: {
							from: line.from,
							insert: insert + state.lineBreak
						}
					};
				}
			}
			if (inner.node.name == "Blockquote" && emptyLine && line.from) {
				let prevLine = doc.lineAt(line.from - 1), quoted = />\s*$/.exec(prevLine.text);
				if (quoted && quoted.index == inner.from) {
					let changes = state.changes([{
						from: prevLine.from + quoted.index,
						to: prevLine.to
					}, {
						from: line.from + inner.from,
						to: line.to
					}]);
					return {
						range: range.map(changes),
						changes
					};
				}
			}
			let changes = [];
			if (inner.node.name == "OrderedList") renumberList(inner.item, doc, changes);
			let continued = inner.item && inner.item.from < line.from;
			let insert = "";
			if (!continued || /^[\s\d.)\-+*>]*/.exec(line.text)[0].length >= inner.to) for (let i = 0, e = context.length - 1; i <= e; i++) insert += i == e && !continued ? context[i].marker(doc, 1) : context[i].blank(i < e ? countColumn(line.text, 4, context[i + 1].from) - insert.length : null);
			let from = pos;
			while (from > line.from && /\s/.test(line.text.charAt(from - line.from - 1))) from--;
			insert = normalizeIndent(insert, state);
			if (config.nonTightLists !== false && nonTightList(inner.node, state.doc)) insert = blankLine(context, state, line) + state.lineBreak + insert;
			changes.push({
				from,
				to: pos,
				insert: state.lineBreak + insert
			});
			return {
				range: EditorSelection.cursor(from + insert.length + 1),
				changes
			};
		});
		if (dont) return false;
		dispatch(state.update(changes, {
			scrollIntoView: true,
			userEvent: "input"
		}));
		return true;
	};
	insertNewlineContinueMarkup = insertNewlineContinueMarkupCommand({ nonTightLists: false });
	deleteMarkupBackward = ({ state, dispatch }) => {
		let tree = syntaxTree(state);
		let dont = null, changes = state.changeByRange((range) => {
			let pos = range.from, { doc } = state;
			if (range.empty && markdownLanguage.isActiveAt(state, range.from)) {
				let line = doc.lineAt(pos);
				let context = getContext(contextNodeForDelete(tree, pos), doc);
				if (context.length) {
					let inner = context[context.length - 1];
					let spaceEnd = inner.to - inner.spaceAfter.length + (inner.spaceAfter ? 1 : 0);
					if (pos - line.from > spaceEnd && !/\S/.test(line.text.slice(spaceEnd, pos - line.from))) return {
						range: EditorSelection.cursor(line.from + spaceEnd),
						changes: {
							from: line.from + spaceEnd,
							to: pos
						}
					};
					if (pos - line.from == spaceEnd && (inner.item && line.from <= inner.item.from || /^[\s>]*$/.test(line.text.slice(0, inner.to)))) {
						let start = line.from + inner.from;
						if (inner.item && inner.node.from < inner.item.from && /\S/.test(line.text.slice(inner.from, inner.to))) {
							let insert = inner.blank(countColumn(line.text, 4, inner.to) - countColumn(line.text, 4, inner.from));
							if (start == line.from) insert = normalizeIndent(insert, state);
							return {
								range: EditorSelection.cursor(start + insert.length),
								changes: {
									from: start,
									to: line.from + inner.to,
									insert
								}
							};
						}
						if (start < pos) return {
							range: EditorSelection.cursor(start),
							changes: {
								from: start,
								to: pos
							}
						};
					}
				}
			}
			return dont = { range };
		});
		if (dont) return false;
		dispatch(state.update(changes, {
			scrollIntoView: true,
			userEvent: "delete"
		}));
		return true;
	};
}));

// ../../../CoreEditor/src/@vendor/lang-markdown/index.ts
function markdown(config = {}) {
	let { codeLanguages, defaultCodeLanguage, addKeymap = true, base: { parser } = commonmarkLanguage, completeHTMLTags = true, pasteURLAsLink: pasteURL = true, htmlTagLanguage = htmlNoMatch } = config;
	if (!(parser instanceof MarkdownParser)) throw new RangeError("Base parser provided to `markdown` should be a Markdown parser");
	let extensions = config.extensions ? [config.extensions] : [];
	let support = [htmlTagLanguage.support, headerIndent], defaultCode;
	if (pasteURL) support.push(pasteURLAsLink);
	if (defaultCodeLanguage instanceof LanguageSupport) {
		support.push(defaultCodeLanguage.support);
		defaultCode = defaultCodeLanguage.language;
	} else if (defaultCodeLanguage) defaultCode = defaultCodeLanguage;
	let codeParser = codeLanguages || defaultCode ? getCodeParser(codeLanguages, defaultCode) : void 0;
	extensions.push(parseCode({
		codeParser,
		htmlParser: htmlTagLanguage.language.parser
	}));
	if (addKeymap) support.push(Prec.high(keymap.of(markdownKeymap)));
	let lang = mkLang(parser.configure(extensions));
	if (completeHTMLTags) support.push(lang.data.of({ autocomplete: htmlTagCompletion }));
	return new LanguageSupport(lang, support);
}
function htmlTagCompletion(context) {
	let { state, pos } = context, m = /<[:\-\.\w\u00b7-\uffff]*$/.exec(state.sliceDoc(pos - 25, pos));
	if (!m) return null;
	let tree = syntaxTree(state).resolveInner(pos, -1);
	while (tree && !tree.type.isTop) {
		if (tree.name == "CodeBlock" || tree.name == "FencedCode" || tree.name == "ProcessingInstructionBlock" || tree.name == "CommentBlock" || tree.name == "Link" || tree.name == "Image") return null;
		tree = tree.parent;
	}
	return {
		from: pos - m[0].length,
		to: pos,
		options: htmlTagCompletions(),
		validFor: /^<[:\-\.\w\u00b7-\uffff]*$/
	};
}
function htmlTagCompletions() {
	if (_tagCompletions) return _tagCompletions;
	let result = htmlCompletionSource(new CompletionContext(EditorState.create({ extensions: htmlNoMatch }), 0, true));
	return _tagCompletions = result ? result.options : [];
}
function crossesSide(node, range) {
	let { from, to } = node;
	if (to <= range.from || from >= range.to || from < range.from && to > range.to) return false;
	let sNode = node.node, first = sNode.firstChild, last = sNode.lastChild;
	if (first && last && first.from == from && last.to == to && /Mark/.test(first.name) && last.name == first.name) {
		from = first.to;
		to = last.from;
	}
	return (range.from < from || range.to > to) && (from < range.from || to > range.to);
}
var markdownKeymap, htmlNoMatch, _tagCompletions, nonLinkContent, pasteURLAsLink;
var init_lang_markdown = __esmMin((() => {
	init_dist$9();
	init_dist$7();
	init_dist$4();
	init_dist$1();
	init_dist$3();
	init_lang_html();
	init_markdown();
	init_commands();
	markdownKeymap = [{
		key: "Enter",
		run: insertNewlineContinueMarkup
	}, {
		key: "Backspace",
		run: deleteMarkupBackward
	}];
	htmlNoMatch = html({ matchClosingTags: false });
	_tagCompletions = null;
	nonLinkContent = /link|processing|image|url/i;
	pasteURLAsLink = EditorView.domEventHandlers({ paste: (event, view) => {
		let { main } = view.state.selection;
		if (main.empty) return false;
		let link = event.clipboardData?.getData("text/plain");
		if (!link || !/^(https?:\/\/|mailto:|xmpp:|www\.)/.test(link)) return false;
		if (/^www\./.test(link)) link = "https://" + link;
		if (!markdownLanguage.isActiveAt(view.state, main.from, 1)) return false;
		let tree = syntaxTree(view.state), crossesNode = false;
		tree.iterate({
			from: main.from,
			to: main.to,
			enter: (node) => {
				if (nonLinkContent.test(node.name) || crossesSide(node, main)) crossesNode = true;
			},
			leave: (node) => {
				if (nonLinkContent.test(node.name) || crossesSide(node, main)) crossesNode = true;
			}
		});
		if (crossesNode) return false;
		view.dispatch({
			changes: [{
				from: main.from,
				insert: "["
			}, {
				from: main.to,
				insert: `](${link})`
			}],
			userEvent: "input.paste",
			scrollIntoView: true
		});
		return true;
	} });
}));

// ../../../CoreEditor/src/@vendor/commands/history.ts
init_lang_markdown();
init_dist$9();
const fromHistory = Annotation.define();
const isolateHistory = Annotation.define();
const invertedEffects = Facet.define();
const historyConfig = Facet.define({ combine(configs) {
	return combineConfig(configs, {
		minDepth: 100,
		newGroupDelay: 500,
		joinToEvent: (_t, isAdjacent) => isAdjacent,
		onCommandFailed: void 0
	}, {
		minDepth: Math.max,
		newGroupDelay: Math.min,
		joinToEvent: (a, b) => (tr, adj) => a(tr, adj) || b(tr, adj)
	});
} });
const historyField_ = StateField.define({
	create() {
		return HistoryState.empty;
	},
	update(state, tr) {
		let config = tr.state.facet(historyConfig);
		let fromHist = tr.annotation(fromHistory);
		if (fromHist) {
			let item = HistEvent.fromTransaction(tr, fromHist.selection), from = fromHist.side;
			let other = from == 0 ? state.undone : state.done;
			if (item) other = updateBranch(other, other.length, config.minDepth, item);
			else other = addSelection(other, tr.startState.selection);
			return new HistoryState(from == 0 ? fromHist.rest : other, from == 0 ? other : fromHist.rest);
		}
		let isolate = tr.annotation(isolateHistory);
		if (isolate == "full" || isolate == "before") state = state.isolate();
		if (tr.annotation(Transaction.addToHistory) === false) return !tr.changes.empty ? state.addMapping(tr.changes.desc) : state;
		let event = HistEvent.fromTransaction(tr);
		let time = tr.annotation(Transaction.time), userEvent = tr.annotation(Transaction.userEvent);
		if (event) state = state.addChanges(event, time, userEvent, config, tr);
		else if (tr.selection) state = state.addSelection(tr.startState.selection, time, userEvent, config.newGroupDelay);
		if (isolate == "full" || isolate == "after") state = state.isolate();
		return state;
	},
	toJSON(value) {
		return {
			done: value.done.map((e) => e.toJSON()),
			undone: value.undone.map((e) => e.toJSON())
		};
	},
	fromJSON(json) {
		return new HistoryState(json.done.map(HistEvent.fromJSON), json.undone.map(HistEvent.fromJSON));
	}
});
function cmd(side, selection) {
	return function({ state, dispatch }) {
		let tr = !selection && state.readOnly ? null : state.field(historyField_, false)?.pop(side, state, selection);
		if (!tr) {
			state.facet(historyConfig).onCommandFailed?.();
			return false;
		}
		dispatch(tr);
		return true;
	};
}
const undo = cmd(0, false);
const redo = cmd(1, false);
const undoSelection = cmd(0, true);
const redoSelection = cmd(1, true);
function depth(side) {
	return function(state) {
		let histState = state.field(historyField_, false);
		if (!histState) return 0;
		let branch = side == 0 ? histState.done : histState.undone;
		return branch.length - (branch.length && !branch[0].changes ? 1 : 0);
	};
}
const undoDepth = depth(0);
const redoDepth = depth(1);
function hasSelection(side) {
	return function(state) {
		let histState = state.field(historyField_, false);
		if (!histState) return false;
		let branch = side == 0 ? histState.done : histState.undone;
		return branch.length > 0 && branch[branch.length - 1].selectionsAfter.length > 0;
	};
}
const canUndoSelection = hasSelection(0);
const canRedoSelection = hasSelection(1);
var HistEvent = class HistEvent {
	changes;
	effects;
	mapped;
	startSelection;
	selectionsAfter;
	constructor(changes, effects, mapped, startSelection, selectionsAfter) {
		this.changes = changes;
		this.effects = effects;
		this.mapped = mapped;
		this.startSelection = startSelection;
		this.selectionsAfter = selectionsAfter;
	}
	setSelAfter(after) {
		return new HistEvent(this.changes, this.effects, this.mapped, this.startSelection, after);
	}
	toJSON() {
		return {
			changes: this.changes?.toJSON(),
			mapped: this.mapped?.toJSON(),
			startSelection: this.startSelection?.toJSON(),
			selectionsAfter: this.selectionsAfter.map((s) => s.toJSON())
		};
	}
	static fromJSON(json) {
		return new HistEvent(json.changes && ChangeSet.fromJSON(json.changes), [], json.mapped && ChangeDesc.fromJSON(json.mapped), json.startSelection && EditorSelection.fromJSON(json.startSelection), json.selectionsAfter.map(EditorSelection.fromJSON));
	}
	static fromTransaction(tr, selection) {
		let effects = none;
		for (let invert of tr.startState.facet(invertedEffects)) {
			let result = invert(tr);
			if (result.length) effects = effects.concat(result);
		}
		if (!effects.length && tr.changes.empty) return null;
		return new HistEvent(tr.changes.invert(tr.startState.doc), effects, void 0, selection || tr.startState.selection, none);
	}
	static selection(selections) {
		return new HistEvent(void 0, none, void 0, void 0, selections);
	}
};
function updateBranch(branch, to, maxLen, newEvent) {
	let start = to + 1 > maxLen + 20 ? to - maxLen - 1 : 0;
	let newBranch = branch.slice(start, to);
	newBranch.push(newEvent);
	return newBranch;
}
function isAdjacent(a, b) {
	let ranges = [], isAdjacent = false;
	a.iterChangedRanges((f, t) => ranges.push(f, t));
	b.iterChangedRanges((_f, _t, f, t) => {
		for (let i = 0; i < ranges.length;) {
			let from = ranges[i++], to = ranges[i++];
			if (t >= from && f <= to) isAdjacent = true;
		}
	});
	return isAdjacent;
}
function eqSelectionShape(a, b) {
	return a.ranges.length == b.ranges.length && a.ranges.filter((r, i) => r.empty != b.ranges[i].empty).length === 0;
}
function conc(a, b) {
	return !a.length ? b : !b.length ? a : a.concat(b);
}
const none = [];
const MaxSelectionsPerEvent = 200;
function addSelection(branch, selection) {
	if (!branch.length) return [HistEvent.selection([selection])];
	else {
		let lastEvent = branch[branch.length - 1];
		let sels = lastEvent.selectionsAfter.slice(Math.max(0, lastEvent.selectionsAfter.length - MaxSelectionsPerEvent));
		if (sels.length && sels[sels.length - 1].eq(selection)) return branch;
		sels.push(selection);
		return updateBranch(branch, branch.length - 1, 1e9, lastEvent.setSelAfter(sels));
	}
}
function popSelection(branch) {
	let last = branch[branch.length - 1];
	let newBranch = branch.slice();
	newBranch[branch.length - 1] = last.setSelAfter(last.selectionsAfter.slice(0, last.selectionsAfter.length - 1));
	return newBranch;
}
function addMappingToBranch(branch, mapping) {
	if (!branch.length) return branch;
	let length = branch.length, selections = none;
	while (length) {
		let event = mapEvent(branch[length - 1], mapping, selections);
		if (event.changes && !event.changes.empty || event.effects.length) {
			let result = branch.slice(0, length);
			result[length - 1] = event;
			return result;
		} else {
			mapping = event.mapped;
			length--;
			selections = event.selectionsAfter;
		}
	}
	return selections.length ? [HistEvent.selection(selections)] : none;
}
function mapEvent(event, mapping, extraSelections) {
	let selections = conc(event.selectionsAfter.length ? event.selectionsAfter.map((s) => s.map(mapping)) : none, extraSelections);
	if (!event.changes) return HistEvent.selection(selections);
	let mappedChanges = event.changes.map(mapping), before = mapping.mapDesc(event.changes, true);
	let fullMapping = event.mapped ? event.mapped.composeDesc(before) : before;
	return new HistEvent(mappedChanges, StateEffect.mapEffects(event.effects, mapping), fullMapping, event.startSelection.map(before), selections);
}
const joinableUserEvent = /^(input\.type|delete)($|\.)/;
var HistoryState = class HistoryState {
	done;
	undone;
	prevTime;
	prevUserEvent;
	constructor(done, undone, prevTime = 0, prevUserEvent = void 0) {
		this.done = done;
		this.undone = undone;
		this.prevTime = prevTime;
		this.prevUserEvent = prevUserEvent;
	}
	isolate() {
		return this.prevTime ? new HistoryState(this.done, this.undone) : this;
	}
	addChanges(event, time, userEvent, config, tr) {
		let done = this.done, lastEvent = done[done.length - 1];
		if (lastEvent && lastEvent.changes && !lastEvent.changes.empty && event.changes && (!userEvent || joinableUserEvent.test(userEvent)) && (!lastEvent.selectionsAfter.length && time - this.prevTime < config.newGroupDelay && config.joinToEvent(tr, isAdjacent(lastEvent.changes, event.changes)) || userEvent == "input.type.compose")) done = updateBranch(done, done.length - 1, config.minDepth, new HistEvent(event.changes.compose(lastEvent.changes), conc(StateEffect.mapEffects(event.effects, lastEvent.changes), lastEvent.effects), lastEvent.mapped, lastEvent.startSelection, none));
		else done = updateBranch(done, done.length, config.minDepth, event);
		return new HistoryState(done, none, time, userEvent);
	}
	addSelection(selection, time, userEvent, newGroupDelay) {
		let last = this.done.length ? this.done[this.done.length - 1].selectionsAfter : none;
		if (last.length > 0 && time - this.prevTime < newGroupDelay && userEvent == this.prevUserEvent && userEvent && /^select($|\.)/.test(userEvent) && eqSelectionShape(last[last.length - 1], selection)) return this;
		return new HistoryState(addSelection(this.done, selection), this.undone, time, userEvent);
	}
	addMapping(mapping) {
		return new HistoryState(addMappingToBranch(this.done, mapping), addMappingToBranch(this.undone, mapping), this.prevTime, this.prevUserEvent);
	}
	pop(side, state, onlySelection) {
		let branch = side == 0 ? this.done : this.undone;
		if (branch.length == 0) return null;
		let event = branch[branch.length - 1], selection = event.selectionsAfter[0] || (event.startSelection ? event.startSelection.map(event.changes.invertedDesc, 1) : state.selection);
		if (onlySelection && event.selectionsAfter.length) return state.update({
			selection: event.selectionsAfter[event.selectionsAfter.length - 1],
			annotations: fromHistory.of({
				side,
				rest: popSelection(branch),
				selection
			}),
			userEvent: side == 0 ? "select.undo" : "select.redo",
			scrollIntoView: true
		});
		else if (!event.changes) return null;
		else {
			let rest = branch.length == 1 ? none : branch.slice(0, branch.length - 1);
			if (event.mapped) rest = addMappingToBranch(rest, event.mapped);
			return state.update({
				changes: event.changes,
				selection: event.startSelection,
				effects: event.effects,
				annotations: fromHistory.of({
					side,
					rest,
					selection
				}),
				filter: false,
				userEvent: side == 0 ? "undo" : "redo",
				scrollIntoView: true
			});
		}
	}
	static empty = new HistoryState(none, none);
};

// ../../../../../../..node_modules/@codemirror/legacy-modes/mode/stex.js
function mkStex(mathMode) {
	function pushCommand(state, command) {
		state.cmdState.push(command);
	}
	function peekCommand(state) {
		if (state.cmdState.length > 0) return state.cmdState[state.cmdState.length - 1];
		else return null;
	}
	function popCommand(state) {
		var plug = state.cmdState.pop();
		if (plug) plug.closeBracket();
	}
	function getMostPowerful(state) {
		var context = state.cmdState;
		for (var i = context.length - 1; i >= 0; i--) {
			var plug = context[i];
			if (plug.name == "DEFAULT") continue;
			return plug;
		}
		return { styleIdentifier: function() {
			return null;
		} };
	}
	function addPluginPattern(pluginName, cmdStyle, styles) {
		return function() {
			this.name = pluginName;
			this.bracketNo = 0;
			this.style = cmdStyle;
			this.styles = styles;
			this.argument = null;
			this.styleIdentifier = function() {
				return this.styles[this.bracketNo - 1] || null;
			};
			this.openBracket = function() {
				this.bracketNo++;
				return "bracket";
			};
			this.closeBracket = function() {};
		};
	}
	var plugins = {};
	plugins["importmodule"] = addPluginPattern("importmodule", "tag", ["string", "builtin"]);
	plugins["documentclass"] = addPluginPattern("documentclass", "tag", ["", "atom"]);
	plugins["usepackage"] = addPluginPattern("usepackage", "tag", ["atom"]);
	plugins["begin"] = addPluginPattern("begin", "tag", ["atom"]);
	plugins["end"] = addPluginPattern("end", "tag", ["atom"]);
	plugins["label"] = addPluginPattern("label", "tag", ["atom"]);
	plugins["ref"] = addPluginPattern("ref", "tag", ["atom"]);
	plugins["eqref"] = addPluginPattern("eqref", "tag", ["atom"]);
	plugins["cite"] = addPluginPattern("cite", "tag", ["atom"]);
	plugins["bibitem"] = addPluginPattern("bibitem", "tag", ["atom"]);
	plugins["Bibitem"] = addPluginPattern("Bibitem", "tag", ["atom"]);
	plugins["RBibitem"] = addPluginPattern("RBibitem", "tag", ["atom"]);
	plugins["DEFAULT"] = function() {
		this.name = "DEFAULT";
		this.style = "tag";
		this.styleIdentifier = this.openBracket = this.closeBracket = function() {};
	};
	function setState(state, f) {
		state.f = f;
	}
	function normal(source, state) {
		var plug;
		if (source.match(/^\\[a-zA-Z@\xc0-\u1fff\u2060-\uffff]+/)) {
			var cmdName = source.current().slice(1);
			plug = plugins.hasOwnProperty(cmdName) ? plugins[cmdName] : plugins["DEFAULT"];
			plug = new plug();
			pushCommand(state, plug);
			setState(state, beginParams);
			return plug.style;
		}
		if (source.match(/^\\[$&%#{}_]/)) return "tag";
		if (source.match(/^\\[,;!\/\\]/)) return "tag";
		if (source.match("\\[")) {
			setState(state, function(source, state) {
				return inMathMode(source, state, "\\]");
			});
			return "keyword";
		}
		if (source.match("\\(")) {
			setState(state, function(source, state) {
				return inMathMode(source, state, "\\)");
			});
			return "keyword";
		}
		if (source.match("$$")) {
			setState(state, function(source, state) {
				return inMathMode(source, state, "$$");
			});
			return "keyword";
		}
		if (source.match("$")) {
			setState(state, function(source, state) {
				return inMathMode(source, state, "$");
			});
			return "keyword";
		}
		var ch = source.next();
		if (ch == "%") {
			source.skipToEnd();
			return "comment";
		} else if (ch == "}" || ch == "]") {
			plug = peekCommand(state);
			if (plug) {
				plug.closeBracket(ch);
				setState(state, beginParams);
			} else return "error";
			return "bracket";
		} else if (ch == "{" || ch == "[") {
			plug = plugins["DEFAULT"];
			plug = new plug();
			pushCommand(state, plug);
			return "bracket";
		} else if (/\d/.test(ch)) {
			source.eatWhile(/[\w.%]/);
			return "atom";
		} else {
			source.eatWhile(/[\w\-_]/);
			plug = getMostPowerful(state);
			if (plug.name == "begin") plug.argument = source.current();
			return plug.styleIdentifier();
		}
	}
	function inMathMode(source, state, endModeSeq) {
		if (source.eatSpace()) return null;
		if (endModeSeq && source.match(endModeSeq)) {
			setState(state, normal);
			return "keyword";
		}
		if (source.match(/^\\[a-zA-Z@]+/)) return "tag";
		if (source.match(/^[a-zA-Z]+/)) return "variableName.special";
		if (source.match(/^\\[$&%#{}_]/)) return "tag";
		if (source.match(/^\\[,;!\/]/)) return "tag";
		if (source.match(/^[\^_&]/)) return "tag";
		if (source.match(/^[+\-<>|=,\/@!*:;'"`~#?]/)) return null;
		if (source.match(/^(\d+\.\d*|\d*\.\d+|\d+)/)) return "number";
		var ch = source.next();
		if (ch == "{" || ch == "}" || ch == "[" || ch == "]" || ch == "(" || ch == ")") return "bracket";
		if (ch == "%") {
			source.skipToEnd();
			return "comment";
		}
		return "error";
	}
	function beginParams(source, state) {
		var ch = source.peek(), lastPlug;
		if (ch == "{" || ch == "[") {
			lastPlug = peekCommand(state);
			lastPlug.openBracket(ch);
			source.eat(ch);
			setState(state, normal);
			return "bracket";
		}
		if (/[ \t\r]/.test(ch)) {
			source.eat(ch);
			return null;
		}
		setState(state, normal);
		popCommand(state);
		return normal(source, state);
	}
	return {
		name: "stex",
		startState: function() {
			return {
				cmdState: [],
				f: mathMode ? function(source, state) {
					return inMathMode(source, state);
				} : normal
			};
		},
		copyState: function(s) {
			return {
				cmdState: s.cmdState.slice(),
				f: s.f
			};
		},
		token: function(stream, state) {
			return state.f(stream, state);
		},
		blankLine: function(state) {
			state.f = normal;
			state.cmdState.length = 0;
		},
		languageData: { commentTokens: { line: "%" } }
	};
}
const stex = mkStex(false);
const stexMath = mkStex(true);

// ../../../CoreEditor/src/modules/math/index.ts
init_dist$4();
init_dist$8();
init_dist$6();
const texLanguage = StreamLanguage.define(stexMath);
const blockMathTagName = "BlockMath";
const blockMathContentTagName = "BlockMathContent";
const mathTag = Tag$1.define(tags$1.monospace);
const firstMathStart = new NodeProp({ perNode: true });
let activeParse;
var MathInput = class {
	input;
	ranges;
	constructor(input, ranges) {
		this.input = input;
		this.ranges = ranges;
	}
	get length() {
		return this.input.length;
	}
	get lineChunks() {
		return this.input.lineChunks;
	}
	chunk(from) {
		return this.input.chunk(from);
	}
	read(from, to) {
		return this.input.read(from, to);
	}
};
const parseTeX = parseMixed((node) => {
	if (node.name !== "BlockMath") return null;
	const overlay = node.node.getChildren(blockMathContentTagName).map(({ from, to }) => ({
		from,
		to
	}));
	return overlay.length ? {
		parser: texLanguage.parser,
		overlay
	} : null;
});
const wrapMath = (inner, input, fragments, ranges) => {
	if (input instanceof MathInput && input.ranges === ranges) return inner;
	const state = {
		rejected: /* @__PURE__ */ new Set(),
		firstStart: 1e400,
		restart: void 0
	};
	const retryInput = new MathInput(input, ranges);
	let parse = inner;
	let initialized = false;
	return parseTeX({
		advance() {
			const previous = activeParse;
			activeParse = state;
			try {
				if (!initialized) {
					initialized = true;
					const reusable = fragments.flatMap((fragment) => {
						const dependency = fragment.tree.prop(firstMathStart);
						if (dependency === void 0) return [fragment];
						const to = Math.min(fragment.to, dependency.start - fragment.offset);
						return to > fragment.from ? [new TreeFragment(fragment.from, to, fragment.tree, fragment.offset, fragment.openStart, true)] : [];
					});
					const dependency = fragments.map((fragment) => fragment.tree.prop(firstMathStart)).find((value) => value !== void 0);
					if (dependency) {
						const stoppedAt = parse.stoppedAt;
						parse = dependency.parser.createParse(retryInput, reusable, ranges);
						if (stoppedAt !== null) parse.stopAt(stoppedAt);
					}
				}
				const tree = parse.advance();
				if (tree && state.restart) {
					const stoppedAt = parse.stoppedAt;
					parse = state.restart.createParse(retryInput, [], ranges);
					state.restart = void 0;
					if (stoppedAt !== null) parse.stopAt(stoppedAt);
					return null;
				}
				return tree && state.parser && Number.isFinite(state.firstStart) ? new Tree(tree.type, tree.children, tree.positions, tree.length, [...tree.propValues, [firstMathStart, {
					start: state.firstStart - ranges[0].from,
					parser: state.parser
				}]]) : tree;
			} finally {
				activeParse = previous;
			}
		},
		get parsedPos() {
			return parse.parsedPos;
		},
		get stoppedAt() {
			return parse.stoppedAt;
		},
		stopAt(pos) {
			parse.stopAt(pos);
		}
	}, input, fragments, ranges);
};
function startsMath(cx, line) {
	if (!line.text.startsWith("$$", line.pos)) return false;
	const start = cx.lineStart + line.pos;
	if (activeParse) activeParse.parser = cx.parser;
	return activeParse?.rejected.has(start) !== true;
}
function closingDelimiter(text, from) {
	const match = /\$\$[ \t\r]*$/.exec(text);
	if (!match || match.index < from) return -1;
	let backslashes = 0;
	for (let pos = match.index - 1; pos >= from && text[pos] === "\\"; pos--) backslashes++;
	return backslashes % 2 ? -1 : match.index;
}
/**
* Markdown block math with required closing delimiters.
*/
const markdownMathExtension = {
	defineNodes: [{
		name: blockMathTagName,
		block: true,
		style: mathTag
	}, { name: blockMathContentTagName }],
	parseBlock: [{
		name: blockMathTagName,
		after: "Blockquote",
		parse(cx, line) {
			if (!startsMath(cx, line)) return false;
			const start = cx.lineStart + line.pos;
			const depth = cx.depth;
			const content = [];
			const markers = [];
			const candidates = [start];
			let contentFrom = line.pos + 2;
			for (;;) {
				const end = closingDelimiter(line.text, contentFrom);
				const from = cx.lineStart + contentFrom;
				const to = cx.lineStart + (end < 0 ? line.text.length + 1 : end);
				if (to > from) {
					const last = content[content.length - 1];
					if (last?.to === from) last.to = to;
					else content.push({
						from,
						to
					});
				}
				if (end >= 0) {
					const children = [...markers, ...content.map((range) => cx.elt(blockMathContentTagName, range.from, range.to))];
					children.sort((left, right) => left.from - right.from);
					cx.addElement(cx.elt(blockMathTagName, start, cx.lineStart + end + 2, children));
					cx.nextLine();
					return true;
				}
				if (!cx.nextLine() || line.depth < depth) break;
				markers.push(...line.markers);
				contentFrom = line.basePos;
				if (line.text.startsWith("$$", line.pos)) candidates.push(cx.lineStart + line.pos);
			}
			if (activeParse) {
				activeParse.firstStart = Math.min(activeParse.firstStart, start);
				for (const candidate of candidates) activeParse.rejected.add(candidate);
				activeParse.restart = cx.parser;
			}
			return true;
		},
		endLeaf: startsMath
	}],
	wrap: wrapMath
};

// ../../../CoreEditor/src/styling/markdownTags.ts
init_dist$6();
const nestedListMark = Tag$1.define(tags$1.processingInstruction);
const nestedMarkdownTags = {
	InlineCode: Tag$1.define(tags$1.monospace),
	CodeInfo: Tag$1.define(tags$1.labelName),
	CodeMark: Tag$1.define(tags$1.processingInstruction),
	ListMark: nestedListMark,
	TableDelimiter: Tag$1.define(nestedListMark),
	QuoteMark: Tag$1.define(tags$1.processingInstruction),
	LinkMark: Tag$1.define(tags$1.processingInstruction)
};
const nestedMarkdownTagConfig = { props: [styleTags(nestedMarkdownTags)] };

// ../../../CoreEditor/src/styling/semanticHighlighting.ts
init_dist$7();
init_dist$4();
init_dist$6();
const colorProperties = ["color", "text-shadow"];
const fontProperties = ["font-weight", "font-style"];
const baseProperties = [...colorProperties, ...fontProperties];
const syntaxRoles = [
	{
		name: "syntax-name",
		tags: [tags.name]
	},
	{
		name: "syntax-name-definition",
		tags: [tags.definition(tags.name)]
	},
	{
		name: "syntax-literal",
		tags: [tags.literal]
	},
	{
		name: "syntax-meta",
		tags: [tags.meta]
	},
	{
		name: "syntax-processing-instruction",
		tags: [tags.processingInstruction]
	},
	{
		name: "syntax-comment",
		tags: [tags.comment]
	},
	{
		name: "syntax-keyword",
		tags: [tags.keyword, tags.modifier]
	},
	{
		name: "syntax-keyword-definition",
		tags: [tags.definitionKeyword]
	},
	{
		name: "syntax-keyword-modifier",
		tags: [tags.modifier]
	},
	{
		name: "syntax-keyword-control",
		tags: [tags.controlKeyword]
	},
	{
		name: "syntax-keyword-module",
		tags: [tags.moduleKeyword]
	},
	{
		name: "syntax-self",
		tags: [tags.self]
	},
	{
		name: "syntax-null",
		tags: [tags.null]
	},
	{
		name: "syntax-unit",
		tags: [tags.unit]
	},
	{
		name: "syntax-operator",
		tags: [tags.operator, tags.operatorKeyword]
	},
	{
		name: "syntax-keyword-operator",
		tags: [tags.operatorKeyword]
	},
	{
		name: "syntax-punctuation",
		tags: [tags.punctuation]
	},
	{
		name: "syntax-separator",
		tags: [tags.separator]
	},
	{
		name: "syntax-bracket",
		tags: [tags.bracket]
	},
	{
		name: "syntax-bracket-curly",
		tags: [tags.brace]
	},
	{
		name: "syntax-bracket-curly-special",
		tags: [tags.special(tags.brace)]
	},
	{
		name: "syntax-bracket-square",
		tags: [tags.squareBracket]
	},
	{
		name: "syntax-bracket-angle",
		tags: [tags.angleBracket]
	},
	{
		name: "syntax-string",
		tags: [tags.string]
	},
	{
		name: "syntax-string-special",
		tags: [tags.special(tags.string)]
	},
	{
		name: "syntax-character",
		tags: [tags.character]
	},
	{
		name: "syntax-regular-expression",
		tags: [tags.regexp]
	},
	{
		name: "syntax-escape",
		tags: [tags.escape]
	},
	{
		name: "syntax-url",
		tags: [tags.url]
	},
	{
		name: "syntax-atom",
		tags: [tags.atom]
	},
	{
		name: "syntax-boolean",
		tags: [tags.bool]
	},
	{
		name: "syntax-number",
		tags: [tags.number]
	},
	{
		name: "syntax-variable",
		tags: [tags.variableName]
	},
	{
		name: "syntax-variable-local",
		tags: [tags.local(tags.variableName)]
	},
	{
		name: "syntax-variable-definition",
		tags: [tags.definition(tags.variableName)]
	},
	{
		name: "syntax-property",
		tags: [tags.propertyName]
	},
	{
		name: "syntax-type",
		tags: [tags.typeName, tags.namespace]
	},
	{
		name: "syntax-namespace",
		tags: [tags.namespace]
	},
	{
		name: "syntax-class",
		tags: [tags.className]
	},
	{
		name: "syntax-attribute",
		tags: [tags.attributeName, tags.annotation]
	},
	{
		name: "syntax-annotation",
		tags: [tags.annotation]
	},
	{
		name: "syntax-tag",
		tags: [tags.tagName]
	},
	{
		name: "syntax-label",
		tags: [tags.labelName]
	},
	{
		name: "syntax-constant",
		tags: [
			tags.color,
			tags.constant(tags.name),
			tags.standard(tags.name)
		]
	},
	{
		name: "syntax-function",
		tags: [tags.function(tags.variableName), tags.function(tags.propertyName)]
	},
	{
		name: "syntax-function-property",
		tags: [tags.function(tags.propertyName)]
	},
	{
		name: "syntax-property-definition",
		tags: [tags.definition(tags.propertyName)]
	},
	{
		name: "syntax-type-definition",
		tags: [tags.definition(tags.typeName)]
	},
	{
		name: "syntax-macro",
		tags: [tags.macroName, tags.special(tags.variableName)]
	},
	{
		name: "syntax-variable-special",
		tags: [tags.special(tags.variableName)]
	},
	{
		name: "syntax-inserted",
		tags: [tags.inserted],
		properties: [...baseProperties, "background-color"]
	},
	{
		name: "syntax-deleted",
		tags: [tags.deleted],
		properties: [...baseProperties, "background-color"]
	},
	{
		name: "syntax-changed",
		tags: [tags.changed]
	},
	{
		name: "syntax-invalid",
		tags: [tags.invalid],
		properties: [...baseProperties, "border-bottom"]
	}
];
const markdownRoles = [
	{
		name: "markdown-heading",
		tags: [
			tags.heading,
			tags.setextHeading1,
			tags.setextHeading2
		],
		properties: fontProperties
	},
	{
		name: "markdown-heading1",
		tags: [tags.heading1, tags.setextHeading1]
	},
	{
		name: "markdown-heading2",
		tags: [tags.heading2, tags.setextHeading2]
	},
	{
		name: "markdown-heading3",
		tags: [tags.heading3]
	},
	{
		name: "markdown-heading4",
		tags: [tags.heading4]
	},
	{
		name: "markdown-heading5",
		tags: [tags.heading5]
	},
	{
		name: "markdown-heading6",
		tags: [tags.heading6]
	},
	{
		name: "markdown-quote",
		tags: [tags.quote]
	},
	{
		name: "markdown-bold",
		tags: [tags.strong]
	},
	{
		name: "markdown-italic",
		tags: [tags.emphasis]
	},
	{
		name: "markdown-strikethrough",
		tags: [tags.strikethrough]
	},
	{
		name: "markdown-link",
		tags: [tags.link, tags.url],
		properties: [...baseProperties, "text-underline-position"]
	},
	{
		name: "markdown-link-destination",
		tags: [tags.url]
	},
	{
		name: "markdown-inline-code",
		tags: [tags.inlineCode, nestedMarkdownTags.InlineCode]
	},
	{
		name: "markdown-divider",
		tags: [tags.contentSeparator]
	},
	{
		name: "markdown-code-info",
		tags: [tags.codeInfo, nestedMarkdownTags.CodeInfo]
	},
	{
		name: "markdown-marker",
		tags: [
			tags.processingInstruction,
			tags.listMark,
			tags.quoteMark,
			tags.linkMark,
			tags.codeMark
		]
	},
	{
		name: "markdown-list-marker",
		tags: [tags.listMark, nestedMarkdownTags.ListMark]
	},
	{
		name: "markdown-table-marker",
		tags: [tags.tableMark, nestedMarkdownTags.TableDelimiter]
	},
	{
		name: "markdown-quote-marker",
		tags: [tags.quoteMark, nestedMarkdownTags.QuoteMark]
	},
	{
		name: "markdown-link-marker",
		tags: [tags.linkMark, nestedMarkdownTags.LinkMark]
	},
	{
		name: "markdown-code-marker",
		tags: [tags.codeMark, nestedMarkdownTags.CodeMark]
	},
	{
		name: "markdown-heading-uniform",
		tags: [
			tags.heading,
			tags.setextHeading1,
			tags.setextHeading2
		],
		properties: colorProperties
	},
	{
		name: "markdown-quote-uniform",
		tags: [tags.quote],
		properties: colorProperties
	}
];
function highlighter(roles, scope) {
	const matchers = roles.map((role) => tagHighlighter([{
		tag: role.tags,
		class: `cm-markedit-${role.name}`
	}]));
	const cache = /* @__PURE__ */ new WeakMap();
	return syntaxHighlighting({
		scope: scope === void 0 ? void 0 : (node) => node.prop(languageDataProp) === scope.data,
		style(inputTags) {
			return inputTags.map((tag) => {
				let classes = cache.get(tag);
				if (classes === void 0) {
					classes = matchers.map((matcher) => matcher.style([tag])).filter(Boolean).join(" ");
					cache.set(tag, classes);
				}
				return classes;
			}).filter(Boolean).join(" ") || null;
		}
	});
}
const variables = {};
for (const role of [...syntaxRoles, ...markdownRoles]) {
	const headingLevel = /^markdown-heading[1-6]$/.test(role.name);
	const fontContainer = headingLevel || role.name === "markdown-heading" || role.name === "markdown-quote";
	for (const property of role.properties ?? baseProperties) {
		let exclusion = role.name === "markdown-heading-uniform" ? ":not(.cm-markedit-markdown-quote)" : "";
		if (headingLevel && (property === "color" || property === "text-shadow")) exclusion = ":where(:not(.cm-markedit-markdown-quote))";
		if (fontContainer && property === "font-weight") exclusion = ":where(:not(.cm-markedit-markdown-bold))";
		else if (fontContainer && property === "font-style") exclusion = ":where(:not(.cm-markedit-markdown-italic))";
		const selector = `.cm-content .cm-markedit-${role.name}${exclusion}`;
		const properties = variables[selector] ??= {};
		properties[property] = `--markedit-${role.name}-${property}`;
	}
}
const semanticHighlighting = [
	highlighter(syntaxRoles),
	highlighter(markdownRoles, markdownLanguage),
	EditorView.theme(optionalVariableStyles(variables))
];

// ../../../CoreEditor/src/styling/nodes/def.ts
/**
* This extension adds node types to both `[link]:` and `[^id]:` definitions.
*/
const linkDefinitionConfig = {
	defineNodes: [
		"LinkDefinition",
		"LinkDefinitionID",
		"LinkDefinitionMark"
	],
	parseBlock: [{
		name: "LinkDefinition",
		leaf(_, leaf) {
			const match = /^\[([^\]]+)\]:/.exec(leaf.content);
			if (match === null) return null;
			const startPos = leaf.start;
			const endPos = startPos + match[0].length - 1;
			const finish = (cx, leaf) => {
				cx.addLeafElement(leaf, cx.elt("LinkDefinition", startPos, endPos, [
					cx.elt("LinkDefinitionMark", startPos, startPos + 1),
					cx.elt("LinkDefinitionID", startPos + 1, endPos - 1),
					cx.elt("LinkDefinitionMark", endPos - 1, endPos)
				]));
				return true;
			};
			return {
				finish,
				nextLine: (cx, _, leaf) => finish(cx, leaf)
			};
		},
		before: "LinkReference"
	}]
};

// ../../../CoreEditor/src/styling/matchers/lezer.ts
init_dist$7();
init_dist$4();
/**
* Build block wrappers by leveraging language lexers.
*
* @param nodeName Node name(s), such as "CodeBlock" for code blocks
* @param className Class to decorate the node
*/
function createBlockWrappers(nodeName, className, attributes) {
	return BlockWrapper.set(createNodeRanges(nodeName, (node) => BlockWrapper.create({
		tagName: "div",
		attributes: {
			"class": className,
			...attributes
		}
	}).range(node.from, node.to)));
}
/**
* Create widget decorations.
*
* @param nodeName Node name(s), such as "ATXHeading1" for headings
* @param builder Closure to create a widget decoration
*/
function createWidgetDeco(nodeName, builder) {
	return createDecos(nodeName, (node) => {
		const widget = builder(node);
		if (widget === null) return null;
		else return Decoration.widget({
			widget,
			side: 1
		}).range(widget.pos);
	});
}
/**
* Create line decorations.
*
* @param nodeName Node name(s), such as "FencedCode" for ``` code blocks
* @param className Class to decorate the node
*/
function createLineDeco(nodeName, className, attributes) {
	return createDecos(nodeName, (node) => lineDecoRanges(node.from, node.to, className, attributes));
}
/**
* Build decorations by leveraging language lexers.
*
* https://code.haverbeke.berlin/lezer/markdown/src/branch/main/src/markdown.ts
*
* @param nodeName Node name(s), such as "ATXHeading1" for headings
* @param builder Closure to create the Decoration(s)
*/
function createDecos(nodeName, builder) {
	return Decoration.set(createNodeRanges(nodeName, builder));
}
/**
* Build generic node ranges by leveraging language lexers.
*
* @param nodeName Node name(s), such as "ATXHeading1" for headings
* @param builder Closure to create the range(s)
*/
function createNodeRanges(nodeName, builder) {
	const editor = window.editor;
	const docLength = editor.state.doc.length;
	const ranges = [];
	const nodeNames = Array.isArray(nodeName) ? nodeName : [nodeName];
	for (const { from, to } of editor.visibleRanges) syntaxTree(editor.state).iterate({
		from,
		to,
		enter: (node) => {
			if (!nodeNames.includes(node.name)) return;
			if (node.from < 0 || node.from > node.to || node.to > docLength) return;
			try {
				const range = builder(node) ?? [];
				ranges.push(...Array.isArray(range) ? range : [range]);
			} catch (error) {
				console.error(error);
			}
		}
	});
	return ranges.sort((lhs, rhs) => lhs.from - rhs.from);
}

// ../../../CoreEditor/src/styling/nodes/indent.ts
init_dist$7();
const canvas = document.createElement("canvas");
const className$1 = "cm-md-contentIndent";
/**
* Content indentation for lists and blockquotes, content is always aligned to marks for soft breaks.
*/
const listIndentStyle = createDecoPlugin(() => {
	return createDecos(["ListMark", "QuoteMark"], (markNode) => {
		const line = window.editor.state.doc.lineAt(markNode.from);
		return createLineIndentDeco(line, markNode.to - line.from);
	});
});
/**
* Content indentation for paragraphs and code blocks (with 4 spaces), content is aligned to the first non-white character.
*/
const paragraphIndentStyle = createDecoPlugin(() => {
	return createDecos(["Paragraph", "CodeBlock"], (node) => {
		return createLineIndentDeco(window.editor.state.doc.lineAt(node.from), 0);
	});
});
/**
* Content indentation for all lines, content is aligned to the first non-white character.
*/
const lineIndentStyle = createDecoPlugin(() => {
	const decos = getVisibleLines().map((line) => createLineIndentDeco(line, 0)).filter((deco) => deco !== null);
	return Decoration.set(decos);
});
function createLineIndentDeco(line, from) {
	if (!window.config.lineWrapping) return null;
	const text = line.text;
	for (let index = from; index < text.length; ++index) {
		const ch = text.charAt(index);
		if (ch === " " || ch === "	") continue;
		if (index === from) return null;
		const indent = getTextIndent(text.substring(0, index));
		return Decoration.line({
			class: className$1,
			attributes: { style: `text-indent: -${indent}; margin-inline-start: ${indent};` }
		}).range(line.from, line.from);
	}
	return null;
}
function getTextIndent(text) {
	const font = `${window.config.fontSize}px ${window.config.fontFace.family}`;
	const key = text + font;
	const cachedValue = storage$4.cachedIndents[key];
	if (cachedValue) return cachedValue;
	const width = (() => {
		if (useCanvas(text, window.config.fontFace.family)) return measureTextCanvas(text, font);
		else return measureTextDOM(text, font);
	})();
	storage$4.cachedIndents[key] = width;
	return width;
}
function measureTextCanvas(text, font) {
	const context = canvas.getContext("2d");
	context.font = font;
	return `${context.measureText(text).width}px`;
}
function measureTextDOM(text, font) {
	const element = document.createElement("pre");
	element.style.tabSize = `${window.editor.state.tabSize}`;
	element.style.position = "absolute";
	element.style.visibility = "hidden";
	element.style.left = "-9999px";
	element.style.font = font;
	element.textContent = text;
	document.body.appendChild(element);
	const width = getComputedStyle(element).width;
	document.body.removeChild(element);
	return width;
}
function useCanvas(text, font) {
	return [
		"monospace",
		"system-ui",
		"ui-monospace",
		"ui-rounded",
		"ui-serif"
	].includes(font) && !text.includes("	");
}
const storage$4 = { cachedIndents: {} };

// ../../../CoreEditor/src/styling/views/types.ts
init_dist$7();
/**
* Extend WidgetType with a pos to indicate where to draw.
*/
var WidgetView = class extends WidgetType {
	pos;
	constructor(pos) {
		super();
		this.pos = pos;
	}
};

// ../../../CoreEditor/src/styling/views/index.ts
const colorObservers = /* @__PURE__ */ new WeakMap();
/**
* Widget used to show a [preview] button after some contents, such as mermaid diagrams.
*/
var PreviewWidget = class extends WidgetView {
	toDOM(view) {
		const span = document.createElement("span");
		span.className = "cm-md-previewWrapper";
		const button = span.appendChild(document.createElement("span"));
		button.title = window.config.localizable?.previewButtonTitle ?? "";
		button.className = "cm-md-previewButton";
		let hovered = false;
		let lastColor = "";
		const updateColors = () => {
			if (!span.isConnected) return;
			const style = getComputedStyle(button);
			const color = (() => {
				return (style.getPropertyValue("--markedit-preview-button-color").trim() || style.getPropertyValue("--markedit-syntax-comment-color").trim() || style.getPropertyValue("--markedit-editor-color").trim()).replace(/\bcurrentcolor\b/gi, style.color);
			})();
			if (color !== lastColor) {
				if (color !== "") button.style.backgroundImage = createPreviewButtonImage(color);
				else button.style.removeProperty("background-image");
				lastColor = color;
			}
			if (hovered) {
				const custom = style.getPropertyValue("--markedit-preview-button-hover-background-color").trim();
				const text = getComputedStyle(view.dom).getPropertyValue("--markedit-editor-color").trim() !== "" ? getComputedStyle(view.contentDOM).color : globalState.colors?.text ?? "#666666";
				span.style.background = custom || adjustAlpha(text, .125);
			}
		};
		span.addEventListener("mouseenter", () => {
			hovered = true;
			updateColors();
		});
		const cancelHover = () => {
			hovered = false;
			span.style.background = "";
		};
		span.addEventListener("mouseleave", cancelHover);
		span.addEventListener("click", cancelHover);
		const initialUpdate = setTimeout(updateColors, 0);
		const appearance = matchMedia("(prefers-color-scheme: dark)");
		window.addEventListener("editor-colors-changed", updateColors);
		appearance.addEventListener("change", updateColors);
		colorObservers.set(span, { stopObserving() {
			clearTimeout(initialUpdate);
			window.removeEventListener("editor-colors-changed", updateColors);
			appearance.removeEventListener("change", updateColors);
		} });
		return span;
	}
	destroy(dom) {
		colorObservers.get(dom)?.stopObserving();
		colorObservers.delete(dom);
	}
	eq(other) {
		return other.pos === this.pos;
	}
	ignoreEvent() {
		return false;
	}
};
/**
* Widget used to render line breaks as visible characters.
*/
var LineBreakWidget = class extends WidgetView {
	constructor(pos) {
		super(pos);
	}
	toDOM() {
		const span = document.createElement("span");
		span.className = "cm-visibleLineBreak";
		span.setAttribute("content", window.config.visibleLineBreakCharacter ?? "¬");
		return span;
	}
	eq(other) {
		return other.pos === this.pos;
	}
};

// ../../../CoreEditor/src/modules/preview/index.ts
function showPreview(event) {
	if (!isPreviewButton(event)) return false;
	cancelDefaultEvent(event);
	window.nativeModules.core.notifyPreviewClicked();
	return true;
}
function cancelDefaultEvent(event) {
	if (isPreviewButton(event)) {
		event.preventDefault();
		event.stopPropagation();
	}
}
function isPreviewButton(event) {
	return event.target instanceof HTMLElement && event.target.classList.contains("cm-md-previewButton");
}

// ../../../CoreEditor/src/styling/nodes/code.ts
init_dist$7();
/**
* Decorations for InlineCode.
*/
const inlineCodeStyle = createDecoPlugin(() => {
	return createDecos("InlineCode", (node) => {
		const { from, to } = node;
		if (to - from < 2) return null;
		const base = "cm-md-monospace cm-md-inlineCode";
		const ranges = [Decoration.mark({ class: `${base} cm-md-inlineCodeStart` }).range(from, from + 1), Decoration.mark({ class: `${base} cm-md-inlineCodeEnd` }).range(to - 1, to)];
		if (from + 1 < to - 1) ranges.push(Decoration.mark({ class: base }).range(from + 1, to - 1));
		return ranges;
	});
});
/**
* Always use monospace font for FencedCode and CodeBlock.
*/
const codeBlockStyle = (() => {
	const nodeNames = ["FencedCode", "CodeBlock"];
	return [createBlockPlugin(() => createBlockWrappers(nodeNames, "cm-md-codeBlockWrapper", {
		"spellcheck": "false",
		"autocorrect": "off",
		"autocomplete": "off",
		"autocapitalize": "off"
	})), createDecoPlugin(() => createLineDeco(nodeNames, "cm-md-monospace cm-md-codeBlock"))];
})();
/**
* Enable [preview] button for https://mermaid.js.org/.
*/
const previewMermaid = createDecoPlugin(() => {
	if (!window.config.showPreviewButton) return Decoration.none;
	return createWidgetDeco("CodeInfo", (node) => {
		const state = window.editor.state;
		if (state.sliceDoc(node.from, node.to) !== "mermaid") return null;
		const container = node.node.parent;
		if (container?.name !== "FencedCode") return null;
		const boundary = container.lastChild;
		if (boundary?.name !== "CodeMark") return null;
		if (state.sliceDoc(node.to + 1, boundary.from).trim().length === 0) return null;
		return new PreviewWidget(node.to);
	});
}, {
	click: showPreview,
	mousedown: cancelDefaultEvent
});

// ../../../CoreEditor/src/styling/nodes/math.ts
init_dist$7();
/**
* Enable [preview] button for https://katex.org/.
*/
const previewMath = createDecoPlugin(() => {
	if (!window.config.showPreviewButton) return Decoration.none;
	return createWidgetDeco("BlockMath", (node) => {
		const state = window.editor.state;
		if (node.node.getChildren("BlockMathContent").map((content) => state.sliceDoc(content.from, content.to)).join("").trim().length === 0) return null;
		return new PreviewWidget(node.from + 2);
	});
}, {
	click: showPreview,
	mousedown: cancelDefaultEvent
});

// ../../../CoreEditor/src/styling/nodes/table.ts
init_dist$7();
/**
* Always use monospace font for Table.
*/
const tableStyle = [createBlockPlugin(() => createBlockWrappers("Table", "cm-md-tableWrapper")), createDecoPlugin(() => createLineDeco("Table", "cm-md-monospace cm-md-table"))];
/**
* Enable [preview] button for GFM tables.
*/
const previewTable = createDecoPlugin(() => {
	if (!window.config.showPreviewButton) return Decoration.none;
	return createWidgetDeco("Table", (node) => {
		const header = node.node.getChild("TableHeader");
		if (header === null) return null;
		return new PreviewWidget(header.to);
	});
}, {
	click: showPreview,
	mousedown: cancelDefaultEvent
});

// ../../../CoreEditor/src/styling/nodes/frontMatter.ts
const nodeName = "Frontmatter";
/**
* Front Matter: https://jekyllrb.com/docs/front-matter/.
*/
const frontMatterStyle = [createBlockPlugin(() => createBlockWrappers(nodeName, "cm-md-frontMatterWrapper")), createDecoPlugin(() => createLineDeco(nodeName, "cm-md-frontMatter"))];

// ../../../CoreEditor/src/styling/nodes/gutter.ts
init_dist$7();
init_dist$4();
const gutterExtensions = [
	lineNumbers(),
	codeFolding({ placeholderText: "•••" }),
	foldGutter({
		openText: "▼",
		closedText: "▶︎"
	})
];
function isPositionFolded(pos) {
	let rangeSet = Decoration.none;
	let isFolded = false;
	try {
		rangeSet = window.editor.state.field(foldState);
	} catch (error) {
		console.error(error);
		return false;
	}
	rangeSet.between(pos, pos, (from, to) => {
		if (pos >= from && pos < to) {
			isFolded = true;
			return false;
		}
	});
	return isFolded;
}

// ../../../CoreEditor/src/styling/nodes/heading.ts
/**
* Calculate the font size, take headers into account.
*
* For example, if the regular font size is 15, "# Heading 1" goes with 20 (15 + 5) by default.
*
* @param level Heading level
* @returns Font size for a *possible* header
*/
function calculateFontSize(fontSize, level) {
	return fontSize + ([0, ...window.config.headerFontSizeDiffs ?? [
		5,
		3,
		1
	]][level] || 0);
}

// ../../../CoreEditor/src/styling/nodes/selection.ts
init_dist$7();
/**
* We only decorate active lines with a cm-md-activeIndicator layer,
* use this extension to decorate all selected ranges.
*
* This is useful for implementing features like showing whitespaces for selections.
*/
const selectedVisiblesDecoration = createViewPlugin("cm-selectedVisible");
/**
* We only decorate active lines with a cm-md-activeIndicator layer,
* use this extension to decorate all selected ranges.
*
* This is useful for implementing features like focus mode.
*/
const selectedLinesDecoration = createViewPlugin("cm-selectedLineRange");
function createViewPlugin(className) {
	return ViewPlugin.fromClass(class {
		decorations;
		constructor(editor) {
			window.editor = editor;
			this.decorations = createLineDecos(editor.state, className);
		}
		update(update) {
			if (!update.selectionSet && !update.docChanged) return;
			this.decorations = createLineDecos(update.state, className);
		}
	}, { decorations: (value) => value.decorations });
}
function createLineDecos(state, className) {
	const lineDecos = state.selection.ranges.flatMap((range) => lineDecoRanges(range.from, range.to, className));
	return Decoration.set(lineDecos.sort((lhs, rhs) => lhs.from - rhs.from));
}

// ../../../CoreEditor/src/styling/nodes/invisible.ts
init_dist$7();
init_dist$4();
const typingInterval = 300;
const renderInvisiblesAlways = renderInvisibles(/\t| +/g, false);
const renderInvisiblesSelection = renderInvisibles(/\t| /g, true);
const renderLineBreaksAlways = renderLineBreaks(false);
const renderLineBreaksSelection = renderLineBreaks(true);
function alwaysRenderInvisibles() {
	return window.config.invisiblesBehavior === "always";
}
function renderInvisibles(regexp, selectionOnly) {
	const matcher = new MatchDecorator({
		regexp,
		boundary: /\S/,
		decoration: (match, _view, pos) => {
			if (shouldIgnorePosition(pos, selectionOnly)) return null;
			const invisible = match[0];
			if (alwaysRenderInvisibles() && invisible === " " && Date.now() - storage$3.spaceInsertedTime < typingInterval && pos === caretTextPosition() - 1) return null;
			if (invisible === " " && window.config.visibleWhitespaceCharacter === "") return null;
			return getOrCreateDeco(invisible, pos);
		}
	});
	return createDecoPlugin(() => matcher.createDeco(window.editor));
}
function renderLineBreaks(selectionOnly) {
	return createDecoPlugin(() => {
		if (window.config.visibleLineBreakCharacter === "") return Decoration.none;
		const decos = getVisibleLines().map(({ to: pos }) => {
			if (shouldIgnorePosition(pos, selectionOnly)) return null;
			if (window.config.showLineNumbers && isPositionFolded(pos)) return null;
			const widget = new LineBreakWidget(pos);
			return Decoration.widget({
				widget,
				side: 1
			}).range(pos);
		}).filter((deco) => deco !== null);
		return Decoration.set(decos);
	});
}
function caretTextPosition() {
	return window.editor.state.selection.main.anchor;
}
function shouldIgnorePosition(pos, selectionOnly) {
	if (selectionOnly) return !window.editor.state.selection.ranges.some((range) => range.from <= pos && range.to > pos);
	return false;
}
/**
* Get or create a deco for given invisible character at a position.
*/
function getOrCreateDeco(invisible, pos) {
	const level = headingLevel(syntaxTree(window.editor.state).resolve(pos).type);
	const fontSize = calculateFontSize(window.config.fontSize, level);
	const key = `${invisible}:${level}:${fontSize}`;
	const cachedDeco = storage$3.cachedDecos.get(key);
	if (cachedDeco !== void 0) return cachedDeco;
	const fontStyle = (() => {
		if (fontSize <= window.config.fontSize) return "";
		return `font-size: var(--markedit-markdown-heading${level}-font-size, ${fontSize}px)`;
	})();
	const newDeco = Decoration.mark({ attributes: invisible === "	" ? { "class": "cm-visibleTab" } : {
		"class": "cm-visibleSpace",
		"style": fontStyle,
		"content": (window.config.visibleWhitespaceCharacter ?? "·‌").repeat(invisible.length)
	} });
	storage$3.cachedDecos.set(key, newDeco);
	return newDeco;
}
function headingLevel(type) {
	const match = /^(?:ATX|Setext)Heading(\d)$/.exec(type.name);
	return match ? +match[1] : 0;
}
const storage$3 = {
	cachedDecos: /* @__PURE__ */ new Map(),
	focusUpdater: void 0,
	spaceInsertedTime: 0
};

// ../../../CoreEditor/src/styling/nodes/line.ts
init_dist$7();
init_dist$9();
const rectPadding = 2;
const layerClass = "cm-md-activeIndicator";
/**
* Line level indentations make the background of active lines partially drawn,
* use this home-made version to have full-width indicators.
*
* It just finds all active lines and creates wider layers to "replace" them.
*/
const lineIndicatorLayer = layer({
	class: "cm-md-activeLine",
	above: false,
	markers: (editor) => {
		if (window.config.readOnlyMode) return [];
		const content = editor.contentDOM;
		const lineBlocks = [];
		const ranges = editor.state.selection.ranges;
		let lastBlockPos = -1;
		for (const range of ranges) {
			const lineBlock = editor.lineBlockAt(range.head);
			if (lineBlock.from > lastBlockPos) {
				lineBlocks.push(lineBlock);
				lastBlockPos = lineBlock.from;
			}
		}
		return lineBlocks.map((lineBock) => new Layer(content, lineBock));
	},
	update: (update) => {
		return update.selectionSet || update.docChanged || update.viewportChanged || update.geometryChanged;
	}
});
var Layer = class extends RectangleMarker {
	rect;
	constructor(content, lineBlock) {
		const contentRect = content.getBoundingClientRect();
		const lineRect = getLineElement(lineBlock.from)?.getBoundingClientRect();
		const rectToDraw = (() => {
			const scale = getViewportScale();
			const width = contentRect.width * scale;
			const left = (() => {
				if (window.config.lineWrapping) return contentRect.left;
				const gutter = document.querySelector(".cm-gutters");
				if (gutter === null) return 0;
				const style = getComputedStyle(gutter);
				return gutter.getBoundingClientRect().width + parseFloat(style.marginLeft) + parseFloat(style.marginRight);
			})();
			if (lineRect !== void 0) {
				const scroller = window.editor.scrollDOM;
				const offset = scroller.scrollTop - scroller.getBoundingClientRect().top;
				return new DOMRect(left, lineRect.top + offset, width, lineRect.height);
			}
			const range = EditorSelection.range(lineBlock.from, lineBlock.to);
			const rects = RectangleMarker.forRange(window.editor, "cm-md-rectMerger", range);
			if (rects.length === 0) return new DOMRect(0, 0, 0, 0);
			const top = rects.reduce((acc, cur) => Math.min(acc, cur.top), 1e9);
			const height = rects.reduce((acc, cur) => Math.max(acc, cur.top + cur.height), -1e9) - top;
			return new DOMRect(left, top - rectPadding, width, height + 4);
		})();
		super(layerClass, rectToDraw.left, rectToDraw.top, rectToDraw.width, rectToDraw.height);
		this.rect = rectToDraw;
	}
	eq(other) {
		return almostEqual(this.rect.x, other.rect.x) && almostEqual(this.rect.y, other.rect.y) && almostEqual(this.rect.width, other.rect.width) && almostEqual(this.rect.height, other.rect.height);
	}
};

// ../../../CoreEditor/src/styling/nodes/task.ts
init_dist$7();
const baseClass = "cm-md-taskMarker";
const checkedClass = `${baseClass}-checked`;
const uncheckedClass = `${baseClass}-unchecked`;
const taskMarkerStyle = createDecoPlugin(() => {
	return createDecos("TaskMarker", ({ from, to }) => {
		const stateClass = window.editor.state.doc.sliceString(from, to) === "[ ]" ? uncheckedClass : checkedClass;
		return Decoration.mark({ attributes: {
			class: `${baseClass} ${stateClass}`,
			title: window.config.localizable?.cmdClickToToggleTodo ?? ""
		} }).range(lineAt(from).from, to);
	});
});
function lineAt(pos) {
	return window.editor.state.doc.lineAt(pos);
}

// ../../../CoreEditor/src/styling/nodes/background.ts
init_dist$7();
init_dist$9();
const blocks = [
	["cm-md-codeBlockWrapper", "cm-md-codeBlockBackground"],
	["cm-md-frontMatterWrapper", "cm-md-frontMatterBackground"],
	["cm-md-tableWrapper", "cm-md-tableBackground"]
];
const selector = blocks.map(([wrapper]) => `.${wrapper}`).join(", ");
/**
* Paint below selection without changing the wrappers' stacking or positioning.
*/
const blockBackgroundLayer = [EditorView.baseTheme({ ".cm-md-blockBackgroundLayer": { pointerEvents: "none" } }), Prec.lowest(layer({
	class: "cm-md-blockBackgroundLayer",
	above: false,
	markers: (view) => {
		const scroller = view.scrollDOM;
		const bounds = scroller.getBoundingClientRect();
		const origin = {
			left: (view.textDirection === Direction.LTR ? bounds.left : bounds.right - scroller.clientWidth * view.scaleX) - scroller.scrollLeft * view.scaleX,
			top: bounds.top - scroller.scrollTop * view.scaleY
		};
		const markers = [];
		for (const wrapper of view.contentDOM.querySelectorAll(selector)) {
			if (wrapper.closest(".cm-content") !== view.contentDOM) continue;
			const rect = wrapper.getBoundingClientRect();
			if (rect.width === 0 || rect.height === 0) continue;
			for (const [wrapperClass, backgroundClass] of blocks) if (wrapper.classList.contains(wrapperClass)) markers.push(new BackgroundMarker(backgroundClass, rect, origin, view.scaleX, view.scaleY, getComputedStyle(wrapper).borderRadius));
		}
		return markers;
	},
	update: (update) => update.docChanged || update.viewportChanged || update.geometryChanged || update.transactions.some((transaction) => transaction.reconfigured)
}))];
var BackgroundMarker = class extends RectangleMarker {
	scaleX;
	scaleY;
	radius;
	constructor(className, rect, origin, scaleX, scaleY, radius) {
		super(className, rect.left - origin.left, rect.top - origin.top, rect.width / scaleX, rect.height / scaleY);
		this.scaleX = scaleX;
		this.scaleY = scaleY;
		this.radius = radius;
	}
	eq(other) {
		return super.eq(other) && this.scaleX === other.scaleX && this.scaleY === other.scaleY && this.radius === other.radius;
	}
	draw() {
		const dom = super.draw();
		this.style(dom);
		return dom;
	}
	update(dom, previous) {
		if (!super.update(dom, previous)) return false;
		this.style(dom);
		return true;
	}
	style(dom) {
		dom.style.borderRadius = this.radius;
		dom.style.transformOrigin = "top left";
		dom.style.transform = `scale(${this.scaleX}, ${this.scaleY})`;
	}
};

// ../../../CoreEditor/src/styling/markdown.ts
init_dist$4();
init_dist$6();
const classHighlighters = [
	semanticHighlighting,
	syntaxHighlighting(classHighlighter),
	syntaxHighlighting(tagHighlighter([
		{
			tag: tags.heading1,
			class: "cm-md-header cm-md-heading1"
		},
		{
			tag: tags.heading2,
			class: "cm-md-header cm-md-heading2"
		},
		{
			tag: tags.heading3,
			class: "cm-md-header cm-md-heading3"
		},
		{
			tag: tags.heading4,
			class: "cm-md-header cm-md-heading4"
		},
		{
			tag: tags.heading5,
			class: "cm-md-header cm-md-heading5"
		},
		{
			tag: tags.heading6,
			class: "cm-md-header cm-md-heading6"
		},
		{
			tag: tags.setextHeading1,
			class: "cm-md-header cm-md-heading1 cm-md-setext-heading1"
		},
		{
			tag: tags.setextHeading2,
			class: "cm-md-header cm-md-heading2 cm-md-setext-heading2"
		},
		{
			tag: tags.strong,
			class: "cm-md-bold"
		},
		{
			tag: tags.emphasis,
			class: "cm-md-italic"
		},
		{
			tag: tags.strikethrough,
			class: "cm-md-strikethrough"
		},
		{
			tag: tags.url,
			class: "cm-md-url"
		},
		{
			tag: tags.codeInfo,
			class: "cm-md-codeInfo"
		},
		{
			tag: tags.codeMark,
			class: "cm-md-codeMark"
		},
		{
			tag: tags.linkMark,
			class: "cm-md-linkMark"
		},
		{
			tag: tags.listMark,
			class: "cm-md-listMark"
		},
		{
			tag: tags.tableMark,
			class: "cm-md-tableMark"
		},
		{
			tag: tags.quote,
			class: "cm-md-quote"
		},
		{
			tag: tags.quoteMark,
			class: "cm-md-quoteMark"
		},
		{
			tag: tags.contentSeparator,
			class: "cm-md-horizontalRule"
		}
	]))
];
const markdownExtensions = [
	{ props: [styleTags({
		InlineCode: tags.inlineCode,
		CodeInfo: tags.codeInfo,
		CodeMark: tags.codeMark,
		ListMark: tags.listMark,
		TableDelimiter: tags.tableMark,
		QuoteMark: tags.quoteMark,
		LinkMark: tags.linkMark,
		LinkDefinition: tags.linkDefinition,
		LinkDefinitionID: tags.link,
		LinkDefinitionMark: tags.linkMark,
		"SetextHeading1/...": tags.setextHeading1,
		"SetextHeading2/...": tags.setextHeading2
	})] },
	linkDefinitionConfig,
	markdownMathExtension
];

// ../../../CoreEditor/src/modules/lezer/index.ts
init_dist();
init_dist$3();

// ../../../CoreEditor/src/modules/selection/selectWithRanges.ts
init_dist$9();
function selectWithRanges(ranges) {
	window.editor.dispatch({ selection: EditorSelection.create(ranges) });
}

// ../../../CoreEditor/src/modules/completion/index.ts
init_dist$7();
init_dist$9();
init_dist$1();
const autocompleteExtensions = [autocompletion({
	icons: false,
	defaultKeymap: false,
	activateOnTypingDelay: 200,
	compareCompletions: () => 0
}), Prec.highest(keymap.of(completionKeymap.filter((binding) => binding.mac !== "Alt-`").map((binding) => [
	"ArrowDown",
	"ArrowUp",
	"PageDown",
	"PageUp"
].includes(binding.key ?? "") ? {
	...binding,
	run: (editor) => {
		const handled = binding.run?.(editor) ?? false;
		if (handled) requestAnimationFrame(ensureVisibleRect);
		return handled;
	}
} : binding)))];
function ensureVisibleRect() {
	const list = document.querySelector(".cm-tooltip-autocomplete ul");
	const selected = list?.querySelector("li[aria-selected]");
	if (list === null || selected === null) return;
	const listRect = list.getBoundingClientRect();
	const selectedRect = selected.getBoundingClientRect();
	const scaleY = list.offsetHeight === 0 ? 0 : listRect.height / list.offsetHeight;
	if (!Number.isFinite(scaleY) || scaleY <= 0) return;
	const style = getComputedStyle(list);
	const paddingTop = parseFloat(style.paddingTop) || 0;
	const paddingBottom = parseFloat(style.paddingBottom) || 0;
	const top = listRect.top + paddingTop * scaleY;
	const bottom = listRect.bottom - paddingBottom * scaleY;
	if (selectedRect.top < top) list.scrollTop -= (top - selectedRect.top) / scaleY;
	else if (selectedRect.bottom > bottom) list.scrollTop += (selectedRect.bottom - bottom) / scaleY;
}

// ../../../CoreEditor/src/modules/events/index.ts
function isMetaKeyDown() {
	return storage$2.isMetaKeyDown;
}
const storage$2 = {
	scrollTimer: void 0,
	isMouseDown: false,
	isMetaKeyDown: false,
	mouseDownTime: 0,
	keyPressTime: 0,
	selectedTextBeforeCompose: false
};

// ../../../CoreEditor/src/styling/nodes/link.ts
init_dist$7();
const regexp = {
	standard: /[a-zA-Z][a-zA-Z0-9+.-]*:\/\/\/?([a-zA-Z0-9-]+\.)?[-a-zA-Z0-9@:%._+~#=]+(\.[a-z]+)?\b([-a-zA-Z0-9@:%._+~#=?&/]*)|(\[(?:\\.|[^\]\\])*\]\()(<(?:\\.|[^<>\n])*>|[^()\s]+(?:\([^()]*\)[^()\s]*)*)(?:\s+["'][^"'\n]*["'])?\)|(<[^>]*\b(?:src|srcset|href|poster)\s*=\s*["'])([^"']*)["']/gi,
	footnote: /^\[\^[^\]]+\]$/,
	reference: /^\[(?:\\.|[^\]\\])+\]\s*\[((?:\\.|[^\]\\])+)\]$/
};
const className = "cm-md-link";
window._startLinkClickable = (event) => startClickable(event.target, event.metaKey);
window._stopLinkClickable = (event) => stopClickable(event.target);
const standardMatcher = new MatchDecorator({
	regexp: regexp.standard,
	boundary: /\S/,
	decorate: (add, from, to, match) => {
		const createDeco = (attributes) => {
			return Decoration.mark(createSpec(attributes));
		};
		if (match[6]) return add(from + match[6].length, to - 1, createDeco());
		if (match[4]) {
			if (match[5]) {
				const destination = match[5];
				return add(from, to, createDeco({ "data-link-url": destination.startsWith("<") && destination.endsWith(">") ? destination.slice(1, -1) : destination }));
			}
			return add(from + match[4].length, to - 1, createDeco());
		}
		add(from, to, createDeco());
	}
});
/**
* For standard links like `https://github.com` and `[markdown][link]`.
*/
const standardStyle = createDecoPlugin(() => standardMatcher.createDeco(window.editor));
/**
* For `[^footnote]` and `[reference][link]`.
*/
const referenceStyle = createDecoPlugin(() => {
	return createDecos(["Link", "LinkDefinition"], ({ from, to }) => {
		const content = window.editor.state.sliceDoc(from, to);
		const newDeco = (type, label) => Decoration.mark(createSpec({
			"data-link-type": type,
			"data-link-from": `${from}`,
			"data-link-to": `${to}`,
			"data-link-label": label
		})).range(from, to);
		const footnote = content.match(regexp.footnote);
		if (footnote !== null) return newDeco("Link", footnote[0]);
		const reference = content.match(regexp.reference);
		if (reference !== null) return newDeco("LinkLabel", `[${reference[1]}]`);
		return null;
	});
});
function startClickable(inputElement, metaKeyPressed = isMetaKeyDown()) {
	const linkElement = inputElement ?? storage$1.focusedElement;
	storage$1.focusedElement = linkElement;
	if (linkElement === void 0 || !metaKeyPressed) return;
	clearActivationTimer();
	storage$1.activationTimer = setTimeout(() => {
		if (storage$1.focusedElement !== linkElement || !isMetaKeyDown()) return;
		linkElement.title = "";
		linkElement.style.cursor = "pointer";
		linkElement.style.textDecoration = "underline";
		const text = [...linkElement.children].find((node) => node.textContent !== null);
		if (text !== void 0) linkElement.style.textDecorationColor = getComputedStyle(text).color;
	}, 150);
}
function stopClickable(inputElement) {
	const linkElement = inputElement ?? storage$1.focusedElement;
	storage$1.focusedElement = inputElement ? void 0 : storage$1.focusedElement;
	clearActivationTimer();
	if (linkElement === void 0) return;
	linkElement.title = window.config.localizable?.cmdClickToFollow ?? "";
	linkElement.style.cursor = "";
	linkElement.style.textDecoration = "";
	linkElement.style.textDecorationColor = "";
}
function clearActivationTimer() {
	if (storage$1.activationTimer !== void 0) {
		clearTimeout(storage$1.activationTimer);
		storage$1.activationTimer = void 0;
	}
}
function createSpec(attributes) {
	return {
		class: className,
		attributes: {
			title: window.config.localizable?.cmdClickToFollow ?? "",
			onmouseenter: "_startLinkClickable(event)",
			onmouseleave: "_stopLinkClickable(event)",
			...attributes
		}
	};
}
const storage$1 = {
	focusedElement: void 0,
	activationTimer: void 0
};

// ../../../CoreEditor/src/styling/typewriter.ts
init_dist$7();
const typewriterPadding = ViewPlugin.fromClass(class {
	view;
	constructor(view) {
		this.view = view;
		this.update();
	}
	update() {
		if (!window.config.typewriterMode) {
			this.view.contentDOM.style.removeProperty("--typewriter-bottom-padding");
			return;
		}
		this.view.requestMeasure({
			key: this,
			read: (view) => {
				const caret = view.coordsAtPos(view.state.doc.length);
				if (caret === null) return;
				const content = view.contentDOM;
				const padding = parseFloat(getComputedStyle(content).paddingBottom);
				const caretCenter = (caret.top + caret.bottom) / 2;
				const scroller = view.scrollDOM;
				const belowCaret = (content.getBoundingClientRect().bottom - caretCenter) / view.scaleY - padding;
				const targetOffset = scroller.scrollTop + (caretCenter - scroller.getBoundingClientRect().top) / view.scaleY - scroller.clientHeight / 2;
				const rounding = targetOffset - Math.floor(targetOffset);
				return Math.max(0, scroller.clientHeight / 2 - belowCaret - rounding);
			},
			write: (padding) => {
				if (padding === void 0 || !window.config.typewriterMode) return;
				const style = this.view.contentDOM.style;
				const previous = parseFloat(style.getPropertyValue("--typewriter-bottom-padding"));
				if (Math.abs(previous - padding) < .01) return;
				style.setProperty("--typewriter-bottom-padding", `${padding}px`);
			}
		});
	}
});

// ../../../CoreEditor/src/modules/selection/selectedRanges.ts
function selectedRanges() {
	return window.editor.state.selection.ranges;
}

// ../../../CoreEditor/src/modules/input/insertCodeBlock.ts
const mark = "`";
const pair = mark.repeat(2);
const fence = mark.repeat(3);

// ../../../CoreEditor/src/modules/input/contentUpdates.ts
init_dist$7();
init_dist$1();
const deferredFormatting = /* @__PURE__ */ new WeakSet();
const contentUpdates = ViewPlugin.define((view) => {
	let timer;
	let contentUpdatePending = false;
	return {
		update(update) {
			const retryAfterCompletion = deferredFormatting.has(view) && completionStatus(update.startState) !== null && completionStatus(update.state) === null;
			if (!update.docChanged && !retryAfterCompletion) return;
			contentUpdatePending ||= update.docChanged;
			clearTimeout(timer);
			timer = setTimeout(() => {
				timer = void 0;
				const retryFormatting = deferredFormatting.has(view) && completionStatus(view.state) === null;
				const shouldNotify = contentUpdatePending || retryFormatting;
				contentUpdatePending = false;
				if (shouldNotify && window.editor === view) window.nativeModules.core.notifyEditorDidBecomeIdle();
			}, 1500);
		},
		destroy() {
			clearTimeout(timer);
			deferredFormatting.delete(view);
		}
	};
});

// ../../../CoreEditor/src/modules/smartQuotes/index.ts
init_dist$9();
init_dist$1();
const setConvertedClosingQuote = StateEffect.define({ map: (value, changes) => ({
	...value,
	pos: changes.mapPos(value.pos, 1)
}) });
const convertedClosingQuotes = StateField.define({
	create: () => [],
	update(positions, transaction) {
		let updated = positions.map((pos) => transaction.changes.mapPos(pos, 1)).filter((pos) => transaction.state.sliceDoc(pos, pos + 1) === "”");
		for (const effect of transaction.effects) if (effect.is(setConvertedClosingQuote)) updated = effect.value.active ? [...updated.filter((pos) => pos !== effect.value.pos), effect.value.pos] : updated.filter((pos) => pos !== effect.value.pos);
		return updated;
	}
});
const smartQuotesHandler = [
	convertedClosingQuotes,
	invertedEffects.of((transaction) => transaction.effects.filter((effect) => effect.is(setConvertedClosingQuote)).map((effect) => setConvertedClosingQuote.of({
		...effect.value,
		active: !effect.value.active
	}))),
	EditorState.transactionFilter.of((transaction) => convertAutoClosingQuote(transaction) ?? transaction)
];
function convertAutoClosingQuote(transaction) {
	if (!window.config.autoCharacterPairs || !window.config.smartQuotesEnabled) return;
	const skipPos = autoClosingQuoteSkipPosition(transaction);
	if (skipPos !== void 0) return [transaction, {
		changes: {
			from: skipPos,
			to: skipPos + 1
		},
		selection: EditorSelection.cursor(skipPos + 1),
		sequential: true
	}];
	const closingPos = autoClosingQuotePosition(transaction);
	if (closingPos === void 0) return;
	return [transaction, {
		changes: {
			from: closingPos,
			to: closingPos + 1,
			insert: "”"
		},
		effects: setConvertedClosingQuote.of({
			pos: closingPos,
			active: true
		}),
		selection: transaction.newSelection,
		sequential: true
	}];
}
function autoClosingQuotePosition(transaction) {
	const state = transaction.startState;
	const selection = state.selection;
	if (transaction.annotation(Transaction.userEvent) !== void 0 && !transaction.isUserEvent("input.type") || selection.ranges.length !== 1 || !selection.main.empty) return;
	const caretPos = selection.main.head;
	const changes = [];
	transaction.changes.iterChanges((from, to, _fn, _tn, inserted) => {
		changes.push({
			from,
			to,
			insert: inserted
		});
	});
	if (changes.length !== 1) return;
	const change = changes[0];
	if (change.from >= caretPos || change.to > caretPos || state.sliceDoc(change.from, change.to) !== "\"" || change.insert.toString() !== "“") return;
	const pos = trackedClosingQuotePosition(state, change.to, caretPos);
	return pos === void 0 ? void 0 : transaction.changes.mapPos(pos);
}
function autoClosingQuoteSkipPosition(transaction) {
	const state = transaction.startState;
	const selection = state.selection;
	if (!transaction.isUserEvent("input.type") || selection.ranges.length !== 1 || !selection.main.empty) return;
	const pos = selection.main.head;
	if (state.sliceDoc(pos, pos + 1) !== "”") return;
	if (!state.field(convertedClosingQuotes).includes(pos)) return;
	const changes = [];
	transaction.changes.iterChanges((from, to, _fromNew, _toNew, inserted) => {
		changes.push({
			from,
			to,
			insert: inserted
		});
	});
	if (changes.length !== 1) return;
	const change = changes[0];
	if (change.from !== pos || change.to !== pos || change.insert.toString() !== "\"") return;
	return isTrackedClosingQuote(state.update({ changes: {
		from: pos,
		to: pos + 1,
		insert: "\""
	} }).state, pos) ? pos : void 0;
}
function trackedClosingQuotePosition(state, from, to) {
	const text = state.sliceDoc(from, to + 1);
	for (let index = text.indexOf("\""); index !== -1; index = text.indexOf("\"", index + 1)) {
		const pos = from + index;
		if (isTrackedClosingQuote(state, pos)) return pos;
	}
}
function isTrackedClosingQuote(state, pos) {
	const probeState = pos === state.selection.main.head ? state : state.update({ selection: EditorSelection.cursor(pos) }).state;
	const probe = insertBracket(probeState, "\"");
	return probe !== null && isClosingQuoteSkip(probe, pos);
}
function isClosingQuoteSkip(transaction, pos) {
	const changes = [];
	transaction.changes.iterChanges((from, to, _fromNew, _toNew, inserted) => {
		changes.push({
			from,
			to,
			insert: inserted
		});
	});
	if (changes.length !== 1) return false;
	const change = changes[0];
	return change.from === pos && change.to === pos + 1 && change.insert.toString() === "\"" && transaction.newSelection.main.head === pos + 1;
}

// ../../../CoreEditor/src/extensions.ts
init_dist$9();
init_lang_markdown();
init_lang_html();
const theme = new Compartment();
const readOnly = new Compartment();
const gutters = new Compartment();
const invisibles = new Compartment();
const activeLine = new Compartment();
const selectedLines = new Compartment();
const lineWrapping = new Compartment();
const lineEndings = new Compartment();
const indentUnit = new Compartment();
const selectionHighlight = new Compartment();
const extensionConfigurator = new Compartment();
const markdownConfigurator = new Compartment();
window.dynamics = {
	theme,
	readOnly,
	gutters,
	invisibles,
	activeLine,
	selectedLines,
	lineWrapping,
	lineEndings,
	indentUnit,
	selectionHighlight,
	extensionConfigurator,
	markdownConfigurator
};

// ../../../CoreEditor/src/modules/selection/index.ts
/**
* Reverse ranges for multi-selection to keep indices correct when updating.
*/
function reversedRanges() {
	return selectedRanges().toReversed();
}
/**
* Reverse ranges for multi-selection to keep indices correct when updating.
*/
function reversedLines() {
	const lines = [];
	const ranges = selectedRanges();
	for (const { from, to } of ranges) lines.push(...linesWithRange(from, to));
	return lines.reverse();
}

// ../../../CoreEditor/src/modules/frontMatter/index.ts
init_lang_markdown();
const config = { content: markdown() };
const parser = yamlFrontmatter(config).language.parser;

// ../../../CoreEditor/src/core.ts
window.addEventListener("resize", () => tryGetEditor()?.requestMeasure());
window.visualViewport?.addEventListener("resize", () => {
	const viewportScale = getViewportScale();
	if (!almostEqual(viewportScale, storage.viewportScale)) {
		window.nativeModules.core.notifyViewportScaleDidChange();
		storage.viewportScale = viewportScale;
	}
});
const storage = {
	deferredFocus: false,
	scrollTimer: void 0,
	viewportScale: 1,
	bottomPanelHeight: 0
};

// ../../../CoreEditor/src/modules/commands/toggleBlockWithMarks.ts
init_dist$9();
init_dist$4();
/**
* Toggle selection with mark pairs, such as **bold**, _italic_.
*
* @param leftMark Mark on the left side
* @param rightMark Mark on the right side
* @param mainNodeName The name of the main node around caret
* @param markNodeName The name of the mark node around caret
*/
function toggleBlockWithMarks(leftMark, rightMark, mainNodeName, markNodeName) {
	const editor = window.editor;
	const state = editor.state;
	const hasNodeNames = mainNodeName !== void 0 && markNodeName !== void 0;
	if (hasNodeNames) {
		const nodeRanges = [];
		const rangesToKeep = [];
		for (const range of selectedRanges()) {
			const node = syntaxTree(state).resolve(range.from);
			if (node.name === mainNodeName && node.getChildren(markNodeName).length === 2) {
				if (nodeRanges.some(({ from, to }) => node.from >= from && node.from <= to || node.to >= from && node.to <= to)) continue;
				nodeRanges.push(EditorSelection.range(node.from, node.to));
			}
			rangesToKeep.push(range);
		}
		selectWithRanges(rangesToKeep);
	}
	const updates = editor.state.changeByRange(({ from, to }) => {
		if (hasNodeNames) {
			const node = syntaxTree(state).resolve(from);
			if (node.name === mainNodeName) {
				const markNodes = node.getChildren(markNodeName);
				if (markNodes.length === 2) {
					const markBegin = markNodes[0];
					const markEnd = markNodes[1];
					const removedLength = markBegin.to - markBegin.from;
					return {
						range: EditorSelection.range(from - removedLength, to - removedLength),
						changes: {
							from: node.from,
							to: node.to,
							insert: state.sliceDoc(markBegin.to, markEnd.from)
						}
					};
				} else console.error(`Invalid length of marks: ${markNodes.length}`);
			}
		}
		const startPos = from;
		const endPos = to;
		const selectedText = state.sliceDoc(from, to);
		const startTestPos = startPos - leftMark.length;
		const endTestPos = endPos + rightMark.length;
		let matched = false;
		let newPos = 0;
		if (startTestPos >= 0 && endTestPos <= state.doc.length) {
			const leftTest = state.sliceDoc(startTestPos, startTestPos + leftMark.length);
			const rightTest = state.sliceDoc(endTestPos - rightMark.length, endTestPos);
			matched = leftTest === leftMark && rightTest === rightMark;
		}
		if (matched) {
			newPos = startTestPos;
			return {
				range: EditorSelection.range(newPos, newPos + selectedText.length),
				changes: {
					from: startTestPos,
					to: endTestPos,
					insert: selectedText
				}
			};
		} else {
			newPos = startPos + leftMark.length;
			return {
				range: EditorSelection.range(newPos, newPos + selectedText.length),
				changes: {
					from: startPos,
					to: endPos,
					insert: `${leftMark}${selectedText}${rightMark}`
				}
			};
		}
	});
	editor.dispatch(updates);
}

// ../../../CoreEditor/src/modules/commands/toggleLineLeadingMark.ts
init_dist$9();
/**
* Toggle the level of given leading mark, e.g., headings with "#".
*
* @param mark The character, such as "#"
* @param level The length of leading marks
*/
function toggleLineLeadingMark(mark, level) {
	const editor = window.editor;
	const lines = reversedLines();
	const regex = new RegExp(`^( *)(${mark}+)( +)`);
	const removeMarks = !lines.some((line) => {
		return line.text.match(regex)?.[2].length !== level;
	});
	for (const line of lines) {
		const replace = (from, to, insert) => {
			editor.dispatch({ changes: {
				from,
				to,
				insert
			} });
		};
		const text = line.text;
		const match = text.match(regex);
		const repeatedMarks = mark.repeat(level);
		if (match) {
			const from = line.from + match[1].length;
			const markerLen = match[2].length;
			if (markerLen === level) {
				if (removeMarks) replace(from, from + markerLen + match[3].length, "");
			} else replace(from, from + markerLen, repeatedMarks);
		} else if (text.length > 0 || lines.length === 1) {
			replace(line.from, line.from, repeatedMarks + " ");
			if (text.length === 0) editor.dispatch({ selection: EditorSelection.cursor(line.to + repeatedMarks.length + 1) });
		}
	}
}

// ../../../CoreEditor/src/modules/commands/removeListMarkers.ts
/**
* Remove existing list marker from text, e.g., changing "- Item" to "Item".
*/
function removeListMarkers(text) {
	return text.replace(/^([-*+] +\[[ xX]\] )|^([-*+] )|^(\d+\. )/, "");
}

// ../../../CoreEditor/src/modules/selection/reverseRange.ts
init_dist$9();
function invertRange(range, needsInvert) {
	if (needsInvert) return EditorSelection.range(range.to, range.from);
	return range;
}

// ../../../CoreEditor/src/modules/commands/toggleListStyle.ts
init_dist$9();
/**
* Toggle list style by providing pattern and customizable callbacks.
*
* @param matches RegExp that matches a given line
* @param createMark Function to create the mark
* @param toggleMark Function to toggle the mark
*/
function toggleListStyle(matches, createMark, toggleMark) {
	const editor = window.editor;
	const selectedRanges = reversedRanges();
	for (const { from, to, anchor: _anchor, head: _head } of selectedRanges) {
		const lines = linesWithRange(from, to);
		const literate = (callback) => {
			let skipped = 0;
			let index = 0;
			for (; index < lines.length; ++index) {
				const line = lines[index];
				const regex = matches(index - skipped);
				const empty = lines.length > 1 && line.text.length === 0;
				callback(line.text.match(regex), empty, line, index - skipped);
				if (empty) ++skipped;
			}
		};
		let removeMarks = true;
		let suggestedMark = void 0;
		literate((match, empty) => {
			if (match) suggestedMark = match[0].substring(0, 1);
			else if (!empty) removeMarks = false;
		});
		const updates = [];
		const movedBy = [];
		literate((match, _, line, index) => {
			const text = line.text;
			if (match) {
				if (removeMarks) {
					const toggled = toggleMark ? toggleMark(text) : void 0;
					if (toggled !== void 0) {
						updates.push(toggled);
						movedBy.push(toggled.length - text.length);
					} else {
						const markerLen = match[0].length;
						updates.push(text.substring(markerLen));
						movedBy.push(-markerLen);
					}
				} else updates.push(text);
			} else if (text.length > 0 || lines.length === 1) {
				const markedText = `${createMark(index, suggestedMark)} ${removeListMarkers(text)}`;
				updates.push(markedText);
				movedBy.push(markedText.length - text.length);
			} else updates.push(text);
		});
		const startIndex = lines[0].from;
		const endIndex = lines.reverse()[0].to;
		const movedTotal = movedBy.reduce((a, b) => a + b);
		editor.dispatch({ changes: {
			from: startIndex,
			to: endIndex,
			insert: updates.join(editor.state.lineBreak)
		} });
		if (lines.length > 1) editor.dispatch({ selection: invertRange(EditorSelection.range(startIndex, endIndex + movedTotal), _anchor > _head) });
		else {
			const anchor = Math.max(lines[0].from, from + (movedBy.length > 0 ? movedBy[0] : 0));
			const head = Math.min(editor.state.doc.length, Math.max(0, to + movedTotal));
			editor.dispatch({ selection: invertRange(EditorSelection.range(anchor, head), _anchor > _head) });
		}
	}
}

// ../../../CoreEditor/src/modules/commands/index.ts
function toggleBold() {
	toggleBlockWithMarks("**", "**", "StrongEmphasis", "EmphasisMark");
}
function toggleItalic() {
	toggleBlockWithMarks("*", "*", "Emphasis", "EmphasisMark");
}
function toggleStrikethrough() {
	toggleBlockWithMarks("~~", "~~", "Strikethrough", "StrikethroughMark");
}
function toggleInlineCode() {
	toggleBlockWithMarks("`", "`", "InlineCode", "CodeMark");
}
function toggleHeading(level) {
	toggleLineLeadingMark("#", level);
}
function toggleBlockquote() {
	toggleLineLeadingMark(">", 1);
}
/**
* Toggle list markers like "- Item", "* Item", or "+ Item".
*/
function toggleBullet() {
	toggleListStyle(() => /^([ \t]*[-*+] )(?! *\[[ xX]\]) */, (_, suggested) => suggested ?? "-");
}
/**
* Toggle list markers like "1. Item".
*/
function toggleNumbering() {
	toggleListStyle((index) => new RegExp(`^([ \t]*${index + 1}\\. )`), (index) => `${index + 1}.`);
}
/**
* Toggle list markers like "- [ ] Todo" or "- [x] Done".
*/
function toggleTodo() {
	toggleListStyle(() => /^([ \t]*[-*+] +\[[ xX]\] +)/, () => "- [ ]", (line) => {
		if (!/[-*+] +\[ \]/.test(line)) return;
		return line.replace(/([-*+] +\[) (\].*)/, "$1x$2");
	});
}

// entry.ts
init_dist$9();
init_dist$4();
init_dist$8();
init_dist$3();
const md = parser$4.configure([
	GFM,
	Subscript,
	Superscript,
	Emoji
]);
let original = "";
var WholeParser = class extends Parser {
	createParse(input) {
		return {
			parsedPos: 0,
			stoppedAt: null,
			stopAt() {},
			advance() {
				const text = input.read(0, input.length);
				return text === original ? md.parse(text) : new Tree(md.nodeSet.types[1], [], [], text.length);
			}
		};
	}
};
const data = defineLanguageFacet();
const language = new Language(data, Object.assign(new WholeParser(), { nodeSet: md.nodeSet }), [], "markdown");
const toggles = {
	bold: toggleBold,
	italic: toggleItalic,
	strike: toggleStrikethrough,
	code: toggleInlineCode,
	quote: toggleBlockquote,
	bullet: toggleBullet,
	number: toggleNumbering,
	todo: toggleTodo
};
for (let level = 1; level <= 6; ++level) toggles[`h${level}`] = () => toggleHeading(level);
const kinds = Object.keys(toggles);
/** UTF-16 offsets in and out. `threw` holds the error message when MarkEdit's toggle throws; the state is then what the user keeps. */
function toggle(kind, doc, from, to) {
	original = doc;
	const editor = {
		state: EditorState.create({
			doc,
			selection: EditorSelection.range(from, to),
			extensions: [language]
		}),
		dispatch(...specs) {
			this.state = this.state.update(...specs).state;
		}
	};
	globalThis.editor = editor;
	let threw;
	try {
		toggles[kind]();
	} catch (error) {
		threw = String(error?.message ?? error);
	}
	const { anchor, head } = editor.state.selection.main;
	return {
		anchor,
		head,
		text: editor.state.sliceDoc(),
		threw
	};
}

export { kinds, toggle };