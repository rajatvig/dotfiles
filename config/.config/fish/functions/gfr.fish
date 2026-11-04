function gfr --description 'rebase the branch off main'
    git fetch --all
    git rebase origin/main
end
