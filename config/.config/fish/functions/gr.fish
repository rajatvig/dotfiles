#!/usr/bin/env fish

function gr -d "add unstaged and ammend existing commit"
  git add .
  git commit --ammend --no-edit -s
end
