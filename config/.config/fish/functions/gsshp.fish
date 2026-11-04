#!/usr/bin/env fish

function gsshp
    gcloud compute ssh $argv[1] --internal-ip --project=$argv[2]
end
