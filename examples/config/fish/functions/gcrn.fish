#!/usr/bin/env fish

function gcrn --description='create a new branch for a ticket'
    set -l git_branch 'PROJ-'$argv
    git fetch --all
    git remote prune origin
    git pull --rebase
    git checkout -b $git_branch
end
