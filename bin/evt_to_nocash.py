#!/usr/bin/env python3
"""Convert ZAX event files to no$sns symbol files."""

from __future__ import annotations

import argparse
import re
from pathlib import Path
from typing import Sequence


HEADER = ";no$sns symbolic information file"
SYMBOL_LINE = re.compile(r"([^\s]+)\s+([0-9a-fA-F]+)[hH]\Z")


def convert(evt_paths: Sequence[Path], output_path: Path) -> None:
    """Merge EVT files into an address-sorted No$SNS symbol file."""
    if not evt_paths:
        raise ValueError("at least one input EVT file is required")

    symbols: list[tuple[int, str]] = []
    output_resolved = output_path.resolve()
    for evt_path in evt_paths:
        if evt_path.resolve() == output_resolved:
            raise ValueError("input and output paths must be different")

        for line_number, line in enumerate(
            evt_path.read_text(encoding="ascii").splitlines(), start=1
        ):
            if not line.strip():
                continue
            match = SYMBOL_LINE.fullmatch(line.strip())
            if match is None:
                raise ValueError(f"{evt_path}:{line_number}: invalid ZAX event record")

            name, address_text = match.groups()
            address = int(address_text, 16)
            if address > 0xFFFFFFFF:
                raise ValueError(
                    f"{evt_path}:{line_number}: address exceeds 32-bit No$SNS format"
                )
            symbols.append((address, name))

    symbols.sort(key=lambda symbol: (symbol[0], symbol[1].casefold(), symbol[1]))
    output = [HEADER, ""]
    output.extend(f"{address:08x} {name}" for address, name in symbols)
    output_path.write_text("\n".join(output) + "\n", encoding="ascii")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument(
        "evt_files",
        type=Path,
        nargs="+",
        help="one or more input ZAX event files",
    )
    parser.add_argument(
        "-o",
        "--output",
        type=Path,
        required=True,
        help="output no$sns symbol file",
    )
    args = parser.parse_args()

    try:
        convert(args.evt_files, args.output)
    except (OSError, ValueError) as exc:
        parser.error(str(exc))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
