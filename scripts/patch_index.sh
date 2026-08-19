#!/usr/bin/env bash

index_path=$1
host_prefix="${2:-/data}"
container_prefix="${3:-/home}"

indexes=$(ls --ignore=index.json --ignore=kmindex_data "${index_path}")

for index in ${indexes}
do
    resolved=$(realpath "${index_path}/${index}")
    # Rewrite the absolute host path to the container-visible path
    new_target="${container_prefix}${resolved#${host_prefix}}"
    rm "${index_path}/${index}"
    ln -s "${new_target}" "${index_path}/${index}"
done

current_path=$(jq -r '.path' "${index_path}/index.json")
new_index_path="${container_prefix}${current_path#${host_prefix}}"

jq --arg new_index_path "$new_index_path" '.path = $new_index_path' "${index_path}/index.json" > tmp.json
mv tmp.json "${index_path}/index.json"