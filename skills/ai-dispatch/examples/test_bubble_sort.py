import unittest

from examples.bubble_sort import bubble_sort


class TestBubbleSort(unittest.TestCase):
    def test_empty_list(self) -> None:
        self.assertEqual(bubble_sort([]), [])

    def test_single_element(self) -> None:
        self.assertEqual(bubble_sort([1]), [1])

    def test_unsorted_list(self) -> None:
        self.assertEqual(bubble_sort([5, 1, 4, 2, 8]), [1, 2, 4, 5, 8])

    def test_with_duplicates(self) -> None:
        self.assertEqual(bubble_sort([3, 2, 3, 1, 2]), [1, 2, 2, 3, 3])

    def test_with_negative_numbers(self) -> None:
        self.assertEqual(bubble_sort([-1, -3, 2, 0]), [-3, -1, 0, 2])

    def test_already_sorted(self) -> None:
        self.assertEqual(bubble_sort([1, 2, 3, 4]), [1, 2, 3, 4])

    def test_does_not_modify_input(self) -> None:
        data = [4, 3, 2, 1]
        result = bubble_sort(data)
        self.assertEqual(result, [1, 2, 3, 4])
        self.assertEqual(data, [4, 3, 2, 1])


if __name__ == "__main__":
    unittest.main()
