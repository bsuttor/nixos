# Update every flake project (a .envrc with `use flake`) and warm its
# nix-direnv cache, so the next `cd` into it is instant.
#
# Usage: nix-repos-update [root]   (default root: ~/projects)
#
# For each project:
#   1. git pull --ff-only, only if the work tree has no tracked changes
#      and the branch has an upstream;
#   2. load the direnv environment once (nix-direnv builds or reuses
#      its cache). A blocked .envrc is reported, never auto-allowed.

root="${1:-$HOME/projects}"
log_dir="${XDG_CACHE_HOME:-$HOME/.cache}/nix-repos-update"
mkdir -p "$log_dir"

declare -a ok=() blocked=() failed=() not_pulled=()

while IFS= read -r envrc; do
	dir="$(dirname "$envrc")"
	name="${dir#"$root"/}"
	log="$log_dir/${name//\//_}.log"
	printf '\n== %s\n' "$name"

	branch="$(git -C "$dir" symbolic-ref --quiet --short HEAD)"
	if [ -z "$branch" ]; then
		echo "   git: detached HEAD, pull skipped"
		not_pulled+=("$name (detached HEAD)")
	elif ! git -C "$dir" config "branch.$branch.remote" >/dev/null; then
		echo "   git: no upstream, pull skipped"
	elif [ -n "$(git -C "$dir" status --porcelain --untracked-files=no)" ]; then
		echo "   git: local changes, pull skipped"
		not_pulled+=("$name (local changes)")
	elif ! git -C "$dir" fetch --prune --quiet; then
		echo "   git: fetch failed"
		not_pulled+=("$name (fetch failed)")
	elif ! git -C "$dir" rev-parse --verify --quiet '@{u}' >/dev/null; then
		echo "   git: branch '$branch' no longer exists on the remote"
		not_pulled+=("$name (branch '$branch' gone from remote)")
	elif ! git -C "$dir" merge --ff-only --quiet '@{u}' >/dev/null 2>&1; then
		echo "   git: diverged from upstream, not fast-forward"
		not_pulled+=("$name (diverged from upstream)")
	else
		echo "   git: up to date ($(git -C "$dir" rev-parse --short HEAD))"
	fi

	start=$SECONDS
	direnv exec "$dir" true >"$log" 2>&1
	rc=$?
	status="$(grep -o 'nix-direnv: [A-Za-z ]*' "$log" | tail -1)"
	# On a failed evaluation nix-direnv falls back to the old cache and
	# exits 0, so check its message too.
	if [ "$rc" -eq 0 ] && [[ "$status" != *failed* ]]; then
		echo "   direnv: ${status:-loaded} ($((SECONDS - start))s)"
		ok+=("$name")
	elif grep -q 'is blocked' "$log"; then
		echo "   direnv: .envrc blocked, run: direnv allow $dir"
		blocked+=("$dir")
	else
		echo "   direnv: failed ($((SECONDS - start))s), see $log"
		failed+=("$name")
	fi
done < <(find "$root" -maxdepth 3 -name .envrc -not -path '*/node_modules/*' \
	-exec grep -lE '^[[:space:]]*use[ _]flake' {} + | sort)

printf '\n== Summary: %d cache(s) warm, %d blocked, %d failed\n' \
	"${#ok[@]}" "${#blocked[@]}" "${#failed[@]}"
for n in "${not_pulled[@]}"; do echo "   not pulled: $n"; done
for d in "${blocked[@]}"; do echo "   blocked:    direnv allow $d"; done
for n in "${failed[@]}"; do echo "   failed:     $n"; done

[ "${#failed[@]}" -eq 0 ]
