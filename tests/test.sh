#!/usr/bin/env bash
set -euo pipefail
cd -- "$(dirname -- "$0")/.."
tool=$PWD/check-lists
tmp=$(mktemp -d)
trap 'rm -rf -- "$tmp"' EXIT
cd -- "$tmp"

expect_status() {
    local expected=$1 actual=0
    shift
    "$@" >stdout 2>stderr || actual=$?
    [[ $actual == "$expected" ]] || {
        cat stderr >&2
        printf 'Expected status %s, got %s\n' "$expected" "$actual" >&2
        exit 1
    }
}

cat > 'work plan.md' <<'FIXTURE'
## Now (this week)
| Work | Owner |
| :--- | ---: |
| First | Team |
| Second | Team |

### Next up
| Work | Owner |
| ---- | ----- |
| Third | Team |

## Later
| Work | Owner |
| ---- | ----- |
| Fourth | Team |
FIXTURE
printf '%s\n' 'Notes' '- first' '  2. second' '+ third' > backlog.md
expect_status 0 "$tool" --max 3 -- 'work plan.md'
expect_status 1 "$tool" --max 2 -- 'work plan.md'
grep -Fxq 'work plan.md has 3 items (maximum 2).' stderr
expect_status 0 "$tool" --mode bullets --max 3 -- backlog.md
expect_status 1 "$tool" --mode bullets --max 2 -- backlog.md missing.md
grep -Fxq 'backlog.md has 3 items (maximum 2).' stderr
grep -Fq 'missing.md' stderr
expect_status 2 "$tool" --max -1 -- backlog.md

git init -q --template=
git add -- 'work plan.md'
git -c user.name=Fixture -c user.email=fixture commit -qm fixture
printf '# Empty\n' > 'work plan.md'
expect_status 0 "$tool" --max 2 -- 'work plan.md'
expect_status 1 "$tool" --max 2 --rev HEAD -- 'work plan.md'
grep -Fxq 'work plan.md has 3 items (maximum 2).' stderr
expect_status 1 "$tool" --rev HEAD -- missing.md
expect_status 2 "$tool" --rev invalid -- 'work plan.md'
echo 'check-lists CLI tests passed'
