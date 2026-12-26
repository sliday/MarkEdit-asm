// nodes.inc: the tree of a JSON, XML or HTML text. nodes.s makes it, tree.s shows it.
// Node: 32 bytes, in the order of the text, a parent before its children. Offsets are bytes of the text.
.set D_FROM,  0             // start: the key of a member, "<" of a tag
.set D_VAL,   4             // start of the value; markup: end of the start tag
.set D_TO,    8             // end
.set D_END,  12             // index after the last descendant
.set D_UP,   16             // index of the parent, -1 = none
.set D_ORD,  20             // JSON: end of the key, else place in the array. HTML: hash of the name. XML: nothing
.set D_COUNT,24             // children
.set D_INFO, 28
.set D_SHIFT, 5
// D_INFO: bits 0-3 kind, 4 open, 5 has a key, 6 in an array, 8-23 own bits of an HTML element, 24-31 depth, 255 = 255 or more
.set DK_OBJ,  1
.set DK_ARR,  2
.set DK_VAL,  3
.set DK_ELEM, 4
.set DK_TEXT, 5             // text, CDATA
.set DK_NOTE, 6             // comment, declaration, <? ?>
.set DI_OPEN, 1<<4
.set DI_KEY,  1<<5
.set DI_ITEM, 1<<6
.set NODES_MOST, 1<<24      // half a GB of nodes
