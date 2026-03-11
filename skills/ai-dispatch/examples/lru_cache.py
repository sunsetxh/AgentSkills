from __future__ import annotations

from collections import OrderedDict
from typing import Any


class LRUCache:
    """A simple LRU cache implemented with OrderedDict."""

    def __init__(self, capacity: int) -> None:
        if capacity <= 0:
            raise ValueError("capacity must be a positive integer")

        self.capacity = capacity
        self._cache: OrderedDict[Any, Any] = OrderedDict()
        self.hit_count = 0
        self.miss_count = 0

    def get(self, key: Any) -> Any:
        if key not in self._cache:
            self.miss_count += 1
            return None

        self._cache.move_to_end(key)
        self.hit_count += 1
        return self._cache[key]

    def put(self, key: Any, value: Any) -> None:
        if key in self._cache:
            self._cache.move_to_end(key)
        self._cache[key] = value

        if len(self._cache) > self.capacity:
            self._cache.popitem(last=False)

    def delete(self, key: Any) -> bool:
        if key not in self._cache:
            return False
        del self._cache[key]
        return True

    def get_stats(self) -> dict[str, int]:
        return {
            "hits": self.hit_count,
            "misses": self.miss_count,
        }
