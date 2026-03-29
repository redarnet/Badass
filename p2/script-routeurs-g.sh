#!/bin/bash
# Apply multicast/group VXLAN config from _sachouam-*_g to redarnet-router-1 and redarnet-router-2.

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

ROUTER1_NAME="redarnet-router-1"
ROUTER2_NAME="redarnet-router-2"

FILE1="${SCRIPT_DIR}/_sachouam-1_g"
FILE2="${SCRIPT_DIR}/_sachouam-2_g"

run_config() {
	local container_name=$1
	local config_file=$2
	local cid

	cid=$(docker ps --filter "name=${container_name}" --format "{{.ID}}")
	if [[ -z "${cid}" ]]; then
		echo "error: no running container matching name filter '${container_name}'" >&2
		exit 1
	fi
	if [[ ! -f "${config_file}" ]]; then
		echo "error: missing config file: ${config_file}" >&2
		exit 1
	fi

	echo "Applying ${config_file} to ${container_name} (${cid})..."
	{
		echo "set -e"
		grep -E '^[[:space:]]*ip[[:space:]]' "${config_file}"
	} | docker exec -i "${cid}" bash -s
}

run_config "${ROUTER1_NAME}" "${FILE1}"
run_config "${ROUTER2_NAME}" "${FILE2}"

echo "Done."
