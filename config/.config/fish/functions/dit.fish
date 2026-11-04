#!/usr/bin/env fish

function dit
  docker run -it --entrypoint=bash $argv
end
