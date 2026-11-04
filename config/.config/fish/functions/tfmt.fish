#!/usr/bin/env fish

function tfmt
  find . -type d -exec terraform fmt . \;
end
