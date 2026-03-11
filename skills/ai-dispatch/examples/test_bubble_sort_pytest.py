"""Complete pytest test suite for bubble_sort.py.

Tests include:
- Normal cases: various input sizes and types
- Boundary cases: empty, single element, already sorted
- Edge cases: duplicates, negative numbers, mixed types (if applicable)
- Property preservation: original list unchanged
"""
from __future__ import annotations

import pytest

from bubble_sort import bubble_sort


# Normal Tests
class TestNormalCases:
    """Test typical sorting scenarios."""

    def test_sort_small_list_integers(self):
        """Test sorting a small list of integers."""
        assert bubble_sort([64, 34, 25, 12, 22, 11, 90]) == [11, 12, 22, 25, 34, 64, 90]

    def test_sort_small_list_strings(self):
        """Test sorting a small list of strings (lexicographic)."""
        assert bubble_sort(["banana", "apple", "cherry"]) == ["apple", "banana", "cherry"]

    def test_sort_negative_numbers(self):
        """Test sorting list with negative numbers."""
        assert bubble_sort([5, -3, 0, -8, 12]) == [-8, -3, 0, 5, 12]

    def test_sort_floats(self):
        """Test sorting list of floats."""
        result = bubble_sort([3.14, 2.71, 1.41, 1.73])
        expected = [1.41, 1.73, 2.71, 3.14]
        assert result == expected


# Boundary Tests
class TestBoundaryCases:
    """Test edge and boundary conditions."""

    def test_empty_list(self):
        """Test sorting an empty list."""
        assert bubble_sort([]) == []

    def test_single_element(self):
        """Test sorting a single-element list."""
        assert bubble_sort([42]) == [42]

    def test_two_elements_sorted(self):
        """Test sorting a two-element list that's already sorted."""
        assert bubble_sort([1, 2]) == [1, 2]

    def test_two_elements_unsorted(self):
        """Test sorting a two-element list that's unsorted."""
        assert bubble_sort([2, 1]) == [1, 2]


# Edge Cases
class TestEdgeCases:
    """Test special cases that might cause issues."""

    def test_all_same_elements(self):
        """Test sorting list where all elements are identical."""
        assert bubble_sort([5, 5, 5, 5]) == [5, 5, 5, 5]

    def test_many_duplicates(self):
        """Test sorting list with many duplicate values."""
        assert bubble_sort([3, 1, 4, 1, 5, 9, 2, 6, 5, 3, 5]) == [1, 1, 2, 3, 3, 4, 5, 5, 5, 6, 9]

    def test_already_sorted(self):
        """Test sorting a list that's already sorted."""
        assert bubble_sort([1, 2, 3, 4, 5]) == [1, 2, 3, 4, 5]

    def test_reverse_sorted(self):
        """Test sorting a list in reverse order (worst case for bubble sort)."""
        assert bubble_sort([5, 4, 3, 2, 1]) == [1, 2, 3, 4, 5]

    def test_large_list(self):
        """Test sorting a larger list to verify algorithm correctness."""
        input_list = list(range(100, 0, -1))  # [100, 99, ..., 1]
        expected = list(range(1, 101))  # [1, 2, ..., 100]
        assert bubble_sort(input_list) == expected


# Property Preservation Tests
class TestPropertyPreservation:
    """Test that important properties are preserved."""

    def test_original_list_unchanged(self):
        """Test that the original list is not modified (immutability)."""
        original = [3, 1, 4, 1, 5]
        original_copy = original.copy()
        bubble_sort(original)
        assert original == original_copy

    def test_return_new_list(self):
        """Test that a new list object is returned."""
        original = [3, 1, 2]
        result = bubble_sort(original)
        assert result is not original

    def test_length_preserved(self):
        """Test that output has same length as input."""
        test_cases = [
            [],
            [1],
            [5, 2, 8, 1, 9],
            [1] * 100,
        ]
        for items in test_cases:
            assert len(bubble_sort(items)) == len(items)

    def test_elements_preserved(self):
        """Test that all original elements are present in output (multiset equality)."""
        import collections
        test_cases = [
            [3, 1, 4, 1, 5],
            ["a", "b", "a", "c"],
            [10, -5, 0, 10, -5],
        ]
        for items in test_cases:
            assert collections.Counter(bubble_sort(items)) == collections.Counter(items)


# Type-Specific Tests
class TestTypeSpecific:
    """Test with different comparable types."""

    def test_tuples_comparable(self):
        """Test sorting list of comparable tuples."""
        assert bubble_sort([(2, "b"), (1, "a"), (3, "c")]) == [(1, "a"), (2, "b"), (3, "c")]

    def test_booleans(self):
        """Test sorting list of booleans (False < True)."""
        assert bubble_sort([True, False, True, False]) == [False, False, True, True]


# Performance/Complexity Awareness
class TestLargeInput:
    """Test with larger inputs to ensure algorithm handles them (correctness only)."""

    def test_medium_random_list(self):
        """Test sorting a medium-sized random list."""
        import random
        random.seed(42)
        input_list = [random.randint(-1000, 1000) for _ in range(200)]
        result = bubble_sort(input_list)
        assert result == sorted(input_list)

    def test_stability_consistent(self):
        """Verify bubble sort behavior is consistent across runs."""
        data = [5, 2, 8, 1, 9, 3]
        assert bubble_sort(data) == bubble_sort(data.copy())
