#!/usr/bin/env fish

function gssh --description='ssh to a GCE instance over its internal IP'
    gcloud compute ssh $argv --internal-ip --project=example-prod
end
