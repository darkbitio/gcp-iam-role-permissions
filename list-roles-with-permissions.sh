#!/usr/bin/env bash

show_stage=false
if [ "$1" == "-s" ] || [ "$1" == "--stage" ]
then
  show_stage=true
  shift
fi

if [ "$#" -lt 1 ]
then
  echo "Error: Must specify at least one permission to search for. Specifying multiple permissions will return roles matching ALL of the supplied permissions."
  echo ""
  echo "Usage: $0 [-s|--stage] <permission> [<permission>...]"
  echo "  -s, --stage  append the role's launch stage (GA, BETA, ALPHA, DEPRECATED) to each result"
  echo ""
  echo "e.g: $0 autoscaling.sites.writeMetrics logging.logEntries.create"
  echo ""
  exit 1
fi

source ./lib/helper.sh

# Exact match: every supplied permission must appear verbatim in includedPermissions.
# (jq's `contains` does substring matching on strings, so it is not used here.)
cat roles/* | jq -r --argjson show_stage "$show_stage" '
  select(.includedPermissions != null and (($ARGS.positional - .includedPermissions) == []))
  | if $show_stage then "\(.name) [\(.stage)]" else .name end
' --args -- "${@}"
