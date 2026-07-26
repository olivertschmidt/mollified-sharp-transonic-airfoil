#!/usr/bin/env python3
"""Offline fixture test for prepare_rae2822_data.py."""

from __future__ import annotations

import tempfile
import unittest
from pathlib import Path

import numpy as np
from scipy.io import loadmat

from prepare_rae2822_data import convert


class PreparationTest(unittest.TestCase):
    def test_structured_grid_dictionary_is_flattened_without_field_exchange(self) -> None:
        with tempfile.TemporaryDirectory() as temporary:
            root = Path(temporary)
            source = root / "source"
            output = root / "output"
            source.mkdir()

            sample_count, nx, ny = 3, 4, 5
            base = np.arange(sample_count * nx * ny, dtype=np.float64).reshape(
                sample_count, nx, ny
            )
            x, y = np.meshgrid(
                np.linspace(0, 1, nx), np.linspace(-1, 1, ny), indexing="ij"
            )
            payload = {
                "idx": np.arange(sample_count),
                "Alpha": np.linspace(0, 2, sample_count),
                "Vinf": np.linspace(220, 240, sample_count),
                "Pressure": base + 100,
                "Mach": base / 100,
                "Vx": -(base + 1),
                "Vy": base + 2,
                "Xcoordinate": x,
                "Ycoordinate": y,
            }
            np.save(source / "db_cyc.npy", payload, allow_pickle=True)
            np.save(source / "db_random.npy", payload, allow_pickle=True)
            airfoil = np.array([[0.0, 0.0], [1.0, 0.0], [0.0, 0.0]])
            np.save(source / "airfoil.npy", airfoil, allow_pickle=False)

            convert(source, output)
            cyclic = loadmat(output / "RAE2822_cyc.mat")
            random = loadmat(output / "RAE2822.mat")
            expected_shape = (sample_count, nx * ny)
            self.assertEqual(cyclic["Pressure"].shape, expected_shape)
            self.assertEqual(cyclic["Vx"].shape, expected_shape)
            self.assertEqual(cyclic["Vy"].shape, expected_shape)
            np.testing.assert_array_equal(
                cyclic["Vx"], payload["Vx"].reshape(expected_shape)
            )
            np.testing.assert_array_equal(
                cyclic["Vy"], payload["Vy"].reshape(expected_shape)
            )
            self.assertEqual(cyclic["Xcoordinate"].shape, expected_shape)
            self.assertEqual(random["Airfoil"].shape, airfoil.shape)


if __name__ == "__main__":
    unittest.main()
