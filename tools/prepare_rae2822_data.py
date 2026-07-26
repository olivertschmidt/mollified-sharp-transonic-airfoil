#!/usr/bin/env python3
"""Convert the authoritative Catalani NumPy dictionaries to MATLAB files.

This helper deliberately preserves the source keys and raw Vx/Vy arrays.
The physical component mapping is performed later by adaptRAE2822Velocity.m.
"""

from __future__ import annotations

import argparse
import os
from pathlib import Path
from typing import Any

import numpy as np
from scipy.io import savemat


REQUIRED_FIELDS = (
    "Alpha",
    "Vinf",
    "Pressure",
    "Mach",
    "Vx",
    "Vy",
    "Xcoordinate",
    "Ycoordinate",
)


def load_dictionary(path: Path) -> dict[str, Any]:
    loaded = np.load(path, allow_pickle=True)
    if not (loaded.shape == () and loaded.dtype == object):
        raise ValueError(f"{path} is not the expected scalar object dictionary")
    payload = loaded.item()
    if not isinstance(payload, dict):
        raise TypeError(f"{path} does not contain a dictionary")
    missing = [name for name in REQUIRED_FIELDS if name not in payload]
    if missing:
        raise KeyError(f"{path} is missing required fields: {', '.join(missing)}")
    return {str(key): np.asarray(value) for key, value in payload.items()}


def sample_matrix(
    value: np.ndarray, sample_count: int, name: str, source: Path
) -> np.ndarray:
    """Return a sample-by-flattened-node view without changing values."""
    array = np.asarray(value)
    if array.dtype == object and array.ndim == 1 and array.size == sample_count:
        array = np.stack([np.asarray(item) for item in array], axis=0)
    if array.ndim < 2 or array.shape[0] != sample_count:
        raise ValueError(
            f"{source}: {name} has shape {array.shape}; "
            f"expected sample dimension {sample_count} first"
        )
    return array.reshape(sample_count, -1)


def canonicalize_payload(
    payload: dict[str, np.ndarray], source: Path
) -> dict[str, np.ndarray]:
    """Canonicalize grid layout while preserving raw field names and values."""
    alpha = np.asarray(payload["Alpha"]).reshape(-1)
    vinf = np.asarray(payload["Vinf"]).reshape(-1)
    if alpha.size == 0 or vinf.size != alpha.size:
        raise ValueError(f"{source}: Alpha and Vinf sample counts must agree")
    sample_count = alpha.size
    canonical = dict(payload)
    canonical["Alpha"] = alpha
    canonical["Vinf"] = vinf

    canonical["Pressure"] = sample_matrix(
        payload["Pressure"], sample_count, "Pressure", source
    )
    node_count = canonical["Pressure"].shape[1]
    for name in ("Mach", "Vx", "Vy", "Xcoordinate", "Ycoordinate"):
        value = np.asarray(payload[name])
        if name in ("Xcoordinate", "Ycoordinate") and value.size == node_count:
            value = np.broadcast_to(
                value.reshape(1, node_count), (sample_count, node_count)
            )
        else:
            value = sample_matrix(value, sample_count, name, source)
        canonical[name] = value
        if value.shape != (sample_count, node_count):
            raise ValueError(
                f"{source}: {name} has shape {value.shape}, "
                f"expected {(sample_count, node_count)}"
            )

    # Preserve optional per-sample arrays while flattening only their trailing
    # grid dimensions. Scalar metadata and non-sample arrays are unchanged.
    handled = {
        "Alpha",
        "Vinf",
        "Pressure",
        "Mach",
        "Vx",
        "Vy",
        "Xcoordinate",
        "Ycoordinate",
    }
    for name, value in payload.items():
        array = np.asarray(value)
        if name not in handled and array.ndim >= 2 and array.shape[0] == sample_count:
            canonical[name] = array.reshape(sample_count, -1)
    return canonical


def write_atomic_mat(destination: Path, payload: dict[str, np.ndarray]) -> None:
    partial = destination.with_suffix(destination.suffix + ".partial")
    partial.unlink(missing_ok=True)
    try:
        savemat(
            partial,
            payload,
            do_compression=False,
            long_field_names=True,
            appendmat=False,
        )
        os.replace(partial, destination)
    finally:
        partial.unlink(missing_ok=True)


def convert(input_directory: Path, output_directory: Path) -> None:
    random_source = input_directory / "db_random.npy"
    cyclic_source = input_directory / "db_cyc.npy"
    airfoil_source = input_directory / "airfoil.npy"
    for source in (random_source, cyclic_source, airfoil_source):
        if not source.is_file():
            raise FileNotFoundError(source)

    output_directory.mkdir(parents=True, exist_ok=True)
    airfoil = np.asarray(np.load(airfoil_source, allow_pickle=False))
    if airfoil.ndim != 2 or airfoil.shape[1] != 2:
        raise ValueError(f"{airfoil_source}: expected an N-by-2 coordinate array")

    jobs = (
        (cyclic_source, output_directory / "RAE2822_cyc.mat", False),
        (random_source, output_directory / "RAE2822.mat", True),
    )
    for source, destination, include_airfoil in jobs:
        print(f"Loading {source}", flush=True)
        payload = load_dictionary(source)
        payload = canonicalize_payload(payload, source)
        if include_airfoil:
            payload["Airfoil"] = airfoil
        print(f"Writing {destination}", flush=True)
        write_atomic_mat(destination, payload)
        del payload


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("--input", required=True, type=Path)
    parser.add_argument("--output", required=True, type=Path)
    args = parser.parse_args()
    convert(args.input.resolve(), args.output.resolve())


if __name__ == "__main__":
    main()
