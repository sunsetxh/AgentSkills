"""归并排序实现 - 递归版与迭代版

归并排序是一种基于分治思想的稳定排序算法，时间复杂度 O(n log n)，空间复杂度 O(n)。
"""

from typing import List, Any


def merge_sort_recursive(arr: List[Any]) -> List[Any]:
    """递归版本的归并排序
    
    Args:
        arr: 待排序的列表
    
    Returns:
        排序后的新列表
    """
    if len(arr) <= 1:
        return list(arr)
    
    mid = len(arr) // 2
    left = merge_sort_recursive(arr[:mid])
    right = merge_sort_recursive(arr[mid:])
    
    return _merge(left, right)


def merge_sort_iterative(arr: List[Any]) -> List[Any]:
    """迭代版本的归并排序（自底向上）
    
    Args:
        arr: 待排序的列表
    
    Returns:
        排序后的新列表
    """
    if len(arr) <= 1:
        return list(arr)
    
    result = list(arr)
    n = len(result)
    
    size = 1
    while size < n:
        for left in range(0, n, 2 * size):
            mid = left + size
            right = min(left + 2 * size, n)
            
            if mid < n:
                result[left:right] = _merge_inplace(result[left:mid], result[mid:right])
        size *= 2
    
    return result


def _merge(left: List[Any], right: List[Any]) -> List[Any]:
    """合并两个有序列表
    
    Args:
        left: 左侧有序列表
        right: 右侧有序列表
    
    Returns:
        合并后的有序列表
    """
    merged = []
    i = j = 0
    
    while i < len(left) and j < len(right):
        if left[i] <= right[j]:
            merged.append(left[i])
            i += 1
        else:
            merged.append(right[j])
            j += 1
    
    merged.extend(left[i:])
    merged.extend(right[j:])
    return merged


def _merge_inplace(left: List[Any], right: List[Any]) -> List[Any]:
    """合并两个有序列表（用于迭代版本）"""
    merged = []
    i = j = 0
    
    while i < len(left) and j < len(right):
        if left[i] <= right[j]:
            merged.append(left[i])
            i += 1
        else:
            merged.append(right[j])
            j += 1
    
    merged.extend(left[i:])
    merged.extend(right[j:])
    return merged


def test_edge_cases():
    """边界情况测试"""
    print("=== 边界情况测试 ===")
    
    arr = []
    assert merge_sort_recursive(arr) == []
    assert merge_sort_iterative(arr) == []
    print("空数组: PASS")
    
    arr = [42]
    assert merge_sort_recursive(arr) == [42]
    assert merge_sort_iterative(arr) == [42]
    print("单元素: PASS")
    
    arr = [1, 2]
    assert merge_sort_recursive(arr) == [1, 2]
    assert merge_sort_iterative(arr) == [1, 2]
    print("双元素(正序): PASS")
    
    arr = [2, 1]
    assert merge_sort_recursive(arr) == [1, 2]
    assert merge_sort_iterative(arr) == [1, 2]
    print("双元素(逆序): PASS")
    
    arr = [1, 1, 1]
    assert merge_sort_recursive(arr) == [1, 1, 1]
    assert merge_sort_iterative(arr) == [1, 1, 1]
    print("重复元素: PASS")


def test_normal_cases():
    """正常情况测试"""
    print("\n=== 正常情况测试 ===")
    
    import random
    random.seed(42)
    arr = [random.randint(0, 1000) for _ in range(100)]
    sorted_arr = sorted(arr)
    assert merge_sort_recursive(arr) == sorted_arr
    assert merge_sort_iterative(arr) == sorted_arr
    print("随机数组: PASS")
    
    arr = list(range(50))
    assert merge_sort_recursive(arr) == arr
    assert merge_sort_iterative(arr) == arr
    print("已排序数组: PASS")
    
    arr = list(range(50, 0, -1))
    sorted_arr = list(range(1, 51))
    assert merge_sort_recursive(arr) == sorted_arr
    assert merge_sort_iterative(arr) == sorted_arr
    print("逆序数组: PASS")
    
    arr = list(range(1000, 0, -1))
    sorted_arr = list(range(1, 1001))
    assert merge_sort_recursive(arr) == sorted_arr
    assert merge_sort_iterative(arr) == sorted_arr
    print("较大数组: PASS")


def test_stability():
    """稳定性测试
    
    归并排序是稳定排序，相等元素的相对顺序保持不变
    """
    print("\n=== 稳定性测试 ===")
    
    arr = [(1, 5), (2, 3), (1, 2), (3, 1), (2, 4)]
    sorted_arr = merge_sort_recursive(arr)
    assert sorted_arr == [(1, 2), (1, 5), (2, 3), (2, 4), (3, 1)]
    
    ones = [x for x in sorted_arr if x[0] == 1]
    assert ones == [(1, 2), (1, 5)], f"稳定性失败: {ones}"
    print("递归版稳定性: PASS")
    
    sorted_arr = merge_sort_iterative(arr)
    assert sorted_arr == [(1, 2), (1, 5), (2, 3), (2, 4), (3, 1)]
    ones = [x for x in sorted_arr if x[0] == 1]
    assert ones == [(1, 2), (1, 5)], f"稳定性失败: {ones}"
    print("迭代版稳定性: PASS")


def test_consistency():
    """两种实现结果一致性测试"""
    print("\n=== 一致性测试 ===")
    
    import random
    random.seed(123)
    for _ in range(10):
        arr = [random.randint(-100, 100) for _ in range(random.randint(1, 50))]
        assert merge_sort_recursive(arr) == merge_sort_iterative(arr)
    print("递归版与迭代版结果一致: PASS")


if __name__ == "__main__":
    test_edge_cases()
    test_normal_cases()
    test_stability()
    test_consistency()
    print("\n所有测试通过!")
