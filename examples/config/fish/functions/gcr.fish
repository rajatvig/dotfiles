#!/usr/bin/env fish

function gcr --description='check out the branch for a ticket'
    set -l git_branch 'PROJ-'$argv
    git checkout $git_branch
    git fetch --all
    git remote prune origin
    git pull --rebase origin $git_branch
end
