from __future__ import annotations

from typing import TypeVar

T = TypeVar("T")


def bubble_sort(items: list[T]) -> list[T]:
    """Return a new list sorted in ascending order using bubble sort."""
    arr = items.copy()
    n = len(arr)

    for i in range(n):
        swapped = False
        for j in range(0, n - i - 1):
            if arr[j] > arr[j + 1]:
                arr[j], arr[j + 1] = arr[j + 1], arr[j]
                swapped = True
        if not swapped:
            break

    return arr
