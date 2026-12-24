#!/bin/zsh
# The linked program end to end: exact output of each command, exit codes, endless input. Usage: ./test_cli.sh [BIN]
# The other tests link the modules their own way; this one sees faults of the real link (a build once lost the inline half of fmt).
set -u
bin=${1:-${0:A:h}/bin/medit}; bin=${bin:A}; dir=$(mktemp -d); cd "$dir"; fails=0
run() { perl -e 'alarm 30; exec {$ARGV[0]} @ARGV' "$bin" "$@" 2>err; }
is() { local name=$1 want=$2; shift 2; local got; got=$(run "$@"; print -n "rc=$?"); [[ $got == "$want" ]] || { print "FAIL $name: got ${(qqqq)got} want ${(qqqq)want}"; (( fails++ )); }; }
print 'a **b** *c* ~~d~~ `e` f' > m.md; print '# T\n\nx' > t.md; print -n 'a\r\nb\r\n' > c.md; print -n '\xff' > bad.md
is 'bold off'   $'3\t3\na b *c* ~~d~~ `e` f\nrc=0'       fmt bold 5 5 m.md
is 'italic off' $'8\t8\na **b** c ~~d~~ `e` f\nrc=0'     fmt italic 9 9 m.md
is 'strike off' $'12\t12\na **b** *c* d `e` f\nrc=0'     fmt strike 14 14 m.md
is 'code off'   $'18\t18\na **b** *c* ~~d~~ e f\nrc=0'   fmt code 19 19 m.md
is 'bold on'    $'24\t25\na **b** *c* ~~d~~ `e` **f**\nrc=0' fmt bold 22 23 m.md
is 'h2'         $'3\t3\n## T\n\nx\nrc=0'                 fmt h2 2 2 t.md
is 'tokens'     $'0\t7\tDocument\n0\t3\tATXHeading1\n0\t1\tHeaderMark\n5\t6\tParagraph\nrc=0' tokens t.md
is 'toc'        $'1\t0\t3\t1\tT\nrc=0'                   toc t.md
is 'eol detect' $'crlf\nrc=0'                            eol detect c.md
is 'eol lf'     $'a\nb\nrc=0'                            eol lf c.md
is 'find'       $'2\t3\nrc=0'                            find T t.md
for a in "" "nope m.md" "toc bad.md" "toc none.md" "toc ." "fmt bold 9 1 m.md" "eol xx m.md"; do
  is "exit 2: medit $a" 'rc=2' ${=a}; [[ $(wc -l < err) -eq 1 ]] || { print "FAIL stderr lines: medit $a"; (( fails++ )); }
done
is 'endless input' 'rc=2' toc /dev/zero                  # must stop at the limit
peak=$(perl -e 'alarm 30; exec {$ARGV[0]} @ARGV' /usr/bin/time -l "$bin" toc /dev/zero 2>&1 >/dev/null | awk '/maximum resident/ {print int($1 / 1048576)}')
(( ${peak:-99999} < 1200 )) || { print "FAIL endless input: peak ${peak:-?} MB"; (( fails++ )); }
print "$fails failed (endless input: peak ${peak:-?} MB)"
(( fails == 0 ))
