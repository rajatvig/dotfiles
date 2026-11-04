function git-list-merged --description "List local branches with merged PRs on GitHub"
    set -l branches (git branch --format='%(refname:short)' | grep -v '^main$')
    set -l count 0

    for branch in $branches
        set -l result (gh pr list --head "$branch" --state merged --json number --limit 1 2>/dev/null)
        if test "$result" != "[]" -a -n "$result"
            set count (math $count + 1)
            echo "MERGED: $branch"
        end
    end

    echo ""
    echo "$count merged branches out of "(count $branches)" total"
end
