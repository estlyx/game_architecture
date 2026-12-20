import random
import unittest

from sparse_set import ReversibleSparseSet, SparseSet


class SparseSetTests(unittest.TestCase):
    def test_move_last_and_repair_index(self):
        group = SparseSet(8)
        for entity in (4, 2, 7):
            self.assertTrue(group.add(entity))
        self.assertEqual(group.sparse[2], 1)
        self.assertTrue(group.remove(2))
        self.assertEqual(group.dense, [4, 7])
        self.assertEqual(group.sparse[2], -1)
        self.assertEqual(group.sparse[7], 1)
        self.assertFalse(group.contains(2))
        self.assertTrue(group.contains(7))

    def test_duplicate_missing_bounds_and_empty(self):
        group = SparseSet(1)
        self.assertFalse(group.contains(-1))
        self.assertFalse(group.contains(1))
        self.assertFalse(group.remove(0))
        with self.assertRaises(IndexError):
            group.add(1)
        self.assertTrue(group.add(0))
        self.assertFalse(group.add(0))
        self.assertTrue(group.remove(0))
        self.assertEqual(group.dense, [])
        self.assertTrue(group.add(0))
        self.assertEqual(group.dense, [0])

    def test_seeded_operations_match_builtin_set(self):
        rng = random.Random(6)
        group, expected = SparseSet(24), set()
        for _ in range(250):
            entity = rng.randrange(24)
            if rng.randrange(2):
                self.assertEqual(group.add(entity), entity not in expected)
                expected.add(entity)
            else:
                self.assertEqual(group.remove(entity), entity in expected)
                expected.discard(entity)
            self.assertEqual(set(group.dense), expected)
            self.assertEqual(len(group.dense), len(expected))
            for index, value in enumerate(group.dense):
                self.assertEqual(group.sparse[value], index)
            for value in range(24):
                self.assertEqual(group.contains(value), value in expected)


class ReversibleSparseSetTests(unittest.TestCase):
    def test_nested_restore_changes_only_size(self):
        group = ReversibleSparseSet(5)
        outer = group.mark()
        self.assertTrue(group.remove(1))
        inner = group.mark()
        self.assertTrue(group.remove(3))
        physical, inverse = group.dense[:], group.sparse[:]
        self.assertFalse(group.contains(1))
        self.assertFalse(group.contains(3))
        group.restore(inner)
        self.assertEqual(set(group.dense[:group.size]), {0, 2, 3, 4})
        group.restore(outer)
        self.assertEqual(set(group.dense[:group.size]), set(range(5)))
        self.assertEqual(group.dense, physical)
        self.assertEqual(group.sparse, inverse)
        self.assertNotEqual(group.dense, list(range(5)))

    def test_restore_empty_prefix_and_reject_bad_mark(self):
        group = ReversibleSparseSet(2)
        mark = group.mark()
        self.assertTrue(group.remove(0))
        self.assertFalse(group.remove(0))
        self.assertTrue(group.remove(1))
        self.assertEqual(group.size, 0)
        self.assertFalse(group.contains(0))
        self.assertFalse(group.contains(2))
        with self.assertRaises(ValueError):
            group.restore(3)
        group.restore(mark)
        self.assertTrue(group.contains(0))
        self.assertTrue(group.contains(1))


if __name__ == "__main__":
    unittest.main()
