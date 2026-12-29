from __future__ import annotations

import argparse
import sys
from pathlib import Path
from typing import Iterable


def _parse_ihex_record(line: str, line_number: int) -> tuple[int, int, bytes]:
    if not line.startswith(":"):
        raise ValueError(f"line {line_number}: expected an Intel HEX record")
    try:
        record = bytes.fromhex(line[1:])
    except ValueError as error:
        raise ValueError(f"line {line_number}: invalid hexadecimal data") from error

    if len(record) < 5 or len(record) != record[0] + 5:
        raise ValueError(f"line {line_number}: byte count does not match record length")
    if sum(record) & 0xFF:
        raise ValueError(f"line {line_number}: checksum mismatch")

    address = int.from_bytes(record[1:3], "big")
    record_type = record[3]
    data = record[4:-1]
    if record_type == 0:
        if not data:
            raise ValueError(f"line {line_number}: empty data record")
        return record_type, address, data
    if record_type == 1:
        if address or data:
            raise ValueError(f"line {line_number}: invalid EOF record")
        return record_type, address, data
    raise ValueError(f"line {line_number}: unsupported Intel HEX record type {record_type}")


def _srec_record(record_type: str, address: int, data: bytes) -> str:
    address_bytes = address.to_bytes(3, "big")
    count = len(address_bytes) + len(data) + 1
    payload = bytes((count,)) + address_bytes + data
    checksum = (~sum(payload)) & 0xFF
    return f"S{record_type}{payload.hex().upper()}{checksum:02X}"


def convert_intel_hex(lines: Iterable[str], origin: int) -> str:
    if not 0 <= origin <= 0xFFFFFF:
        raise ValueError("origin must be between 0 and 0xFFFFFF")

    data_records: list[tuple[int, bytes, int]] = []
    saw_eof = False
    for line_number, raw_line in enumerate(lines, 1):
        line = raw_line.strip()
        if not line:
            continue
        if saw_eof:
            raise ValueError(f"line {line_number}: record after EOF")
        record_type, address, data = _parse_ihex_record(line, line_number)
        if record_type == 1:
            saw_eof = True
        else:
            data_records.append((address, data, line_number))

    if not saw_eof:
        raise ValueError("missing Intel HEX EOF record")
    if not data_records:
        raise ValueError("Intel HEX file contains no data records")
    if origin < data_records[0][0]:
        raise ValueError("origin precedes the first Intel HEX data address")

    bank_offset = origin - data_records[0][0]
    previous_input_address: int | None = None
    previous_end: int | None = None
    srec_records = ["S0030000FC"]

    for address, data, line_number in data_records:
        if previous_input_address is not None and address < previous_input_address:
            local_end = previous_end - bank_offset if previous_end is not None else 0
            if previous_input_address < 0x8000 or address >= 0x8000 or local_end < 0x10000:
                raise ValueError(f"line {line_number}: unexpected Intel HEX address decrease")
            bank_offset += 0x10000

        absolute_address = address + bank_offset
        if previous_end is not None and absolute_address < previous_end:
            raise ValueError(f"line {line_number}: data records overlap or are out of order")
        if absolute_address + len(data) > 0x1000000:
            raise ValueError(f"line {line_number}: data exceeds the 24-bit S-Record address range")

        for offset in range(0, len(data), 251):
            chunk = data[offset:offset + 251]
            srec_records.append(_srec_record("2", absolute_address + offset, chunk))

        previous_input_address = address
        previous_end = absolute_address + len(data)

    srec_records.append("S804000000FB")
    return "\n".join(srec_records) + "\n"


def main() -> int:
    parser = argparse.ArgumentParser(
        description="Convert the linker's bank-wrapped Intel HEX output to Motorola S2 records."
    )
    parser.add_argument("input", type=Path)
    parser.add_argument("output", type=Path)
    parser.add_argument("--origin", required=True, type=lambda value: int(value, 0))
    arguments = parser.parse_args()

    try:
        source = arguments.input.read_text(encoding="ascii")
        result = convert_intel_hex(source.splitlines(), arguments.origin)
        arguments.output.write_text(result, encoding="ascii", newline="\n")
    except (OSError, ValueError) as error:
        print(f"intelhex_to_srec: {error}", file=sys.stderr)
        return 1
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
