#!/usr/bin/env fish

function kshell --description='throwaway debug pod in the current kube context'
    kubectl run -it --rm --restart=Never kube-shell --image ghcr.io/example-org/k8s-debug:latest -- sh
end
