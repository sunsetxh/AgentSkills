import unittest

from lru_cache import LRUCache


class TestLRUCache(unittest.TestCase):
    def test_put_get_and_eviction(self) -> None:
        cache = LRUCache(capacity=2)
        cache.put("a", 1)
        cache.put("b", 2)

        self.assertEqual(cache.get("a"), 1)

        cache.put("c", 3)

        # "b" should be evicted because "a" was recently accessed.
        self.assertIsNone(cache.get("b"))
        self.assertEqual(cache.get("c"), 3)

    def test_update_existing_key_keeps_capacity(self) -> None:
        cache = LRUCache(capacity=2)
        cache.put("a", 1)
        cache.put("b", 2)
        cache.put("a", 10)
        cache.put("c", 3)

        # "a" was updated after "b", so "b" should be evicted.
        self.assertEqual(cache.get("a"), 10)
        self.assertIsNone(cache.get("b"))

    def test_delete(self) -> None:
        cache = LRUCache(capacity=2)
        cache.put("x", 100)

        self.assertTrue(cache.delete("x"))
        self.assertFalse(cache.delete("x"))
        self.assertIsNone(cache.get("x"))

    def test_stats_hits_and_misses(self) -> None:
        cache = LRUCache(capacity=2)
        cache.put("a", 1)

        self.assertEqual(cache.get("a"), 1)  # hit
        self.assertIsNone(cache.get("b"))    # miss
        self.assertEqual(cache.get("a"), 1)  # hit
        self.assertIsNone(cache.get("c"))    # miss

        stats = cache.get_stats()
        self.assertEqual(stats["hits"], 2)
        self.assertEqual(stats["misses"], 2)

    def test_invalid_capacity(self) -> None:
        with self.assertRaises(ValueError):
            LRUCache(capacity=0)


if __name__ == "__main__":
    unittest.main()
