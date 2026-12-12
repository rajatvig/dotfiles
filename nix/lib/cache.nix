# Numtide's binary cache, which holds the llm-agents builds (claude-code). It
# only hits while the llm-agents input keeps its own nixpkgs, so do not add
# `inputs.nixpkgs.follows` to it.
{
  substituters = [ "https://cache.numtide.com" ];
  trusted-public-keys = [ "niks3.numtide.com-1:DTx8wZduET09hRmMtKdQDxNNthLQETkc/yaX7M4qK0g=" ];
}
