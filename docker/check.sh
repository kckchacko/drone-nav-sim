#!/bin/bash
# Lint, unit tests and a full workspace build. Runs inside the dev container; CI runs the same script.
set -eo pipefail
source /opt/env.sh
cd "$(dirname "$0")/.."

ruff check .
ruff format --check .
python3 -m pytest tests

cd ros2_ws
colcon build
colcon test
colcon test-result --verbose
