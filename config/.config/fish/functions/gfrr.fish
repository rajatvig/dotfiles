#!/usr/bin/env fish

function gfrr --description 'rebase the branch and force push it'
    function _git_branch_name
        echo (git symbolic-ref head | sed -e 's|^refs/heads/||')
    end

    set -l git_branch (_git_branch_name)

    git fetch --all
    git rebase origin/main
    git push -f origin $git_branch
end
