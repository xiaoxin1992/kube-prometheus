#!/usr/bin/env bash

# This script uses arg $1 (name of *.jsonnet file to use) to generate the manifests/*.yaml files.

set -e
set -x
# only exit with zero if all commands of the pipeline exit successfully
set -o pipefail

# Make sure to use project tooling
PATH="$(pwd)/tmp/bin:${PATH}"
REPOSITORY="${REPOSITORY:-}"
# Make sure to start with a clean 'manifests' dir
rm -rf manifests-agent
mkdir -p manifests-agent/setup
[ ! -d vendor ] && echo 'update vendor' && jb update
# Calling gojsontoyaml is optional, but we would like to generate yaml, not json
if [[ -n "${REPOSITORY}" ]];then
    jsonnet -J vendor -m manifests-agent --ext-str repository="${REPOSITORY}" "custom/${1-main-agent.jsonnet}" | xargs -I{} sh -c 'cat {} | gojsontoyaml > {}.yaml' -- {}
else
    jsonnet -J vendor -m manifests-agent "${1-main-agent.jsonnet}" | xargs -I{} sh -c 'cat {} | gojsontoyaml > {}.yaml' -- {}
fi
# Make sure to remove json files
find manifests-agent -type f ! -name '*.yaml' -delete

