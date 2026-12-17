"""Every stack config must name all four blocks and point at packages that exist."""

from pathlib import Path

import pytest
import yaml

ROOT = Path(__file__).resolve().parents[1]
STACKS = sorted((ROOT / "configs" / "stacks").glob("*.yaml"))
BLOCKS = {"localization", "mapping", "planning", "tracking"}
VERSIONS = {"classical", "learned", "ground_truth"}


def test_stacks_exist():
    assert STACKS


@pytest.mark.parametrize("path", STACKS, ids=lambda p: p.stem)
def test_stack(path):
    blocks = yaml.safe_load(path.read_text())["blocks"]
    assert set(blocks) == BLOCKS

    for block, version in blocks.items():
        assert version in VERSIONS, f"{block}: unknown version {version!r}"
        package = version if version == "ground_truth" else f"{block}_{version}"
        assert (ROOT / "ros2_ws" / "src" / package / "package.xml").is_file()
