function git-delete-merged --description "Delete local branches with merged PRs on GitHub"
    if test (git branch --show-current) != main
        echo "Switch to main first before cleaning up branches."
        return 1
    end

    set -l branches (git branch --format='%(refname:short)' | grep -v '^main$')
    set -l merged

    for branch in $branches
        set -l result (gh pr list --head "$branch" --state merged --json number --limit 1 2>/dev/null)
        if test "$result" != "[]" -a -n "$result"
            set -a merged $branch
        end
    end

    if test (count $merged) -eq 0
        echo "No merged branches to delete."
        return 0
    end

    echo "Found "(count $merged)" merged branches:"
    for branch in $merged
        echo "  $branch"
    end

    read -l -P "Delete all? [y/N] " confirm
    if test "$confirm" = y -o "$confirm" = Y
        for branch in $merged
            echo "Deleting $branch..."
            git branch -D $branch
        end
        echo "Deleted "(count $merged)" branches."
    else
        echo "Aborted."
    end
end
