"""Сортировка слиянием. Режим demo_bug воспроизводит ошибку условия."""
from itertools import product


def merge(left, right, demo_bug=False):
    i = j = 0
    result = []
    while i < len(left) and j < len(right):
        if left[i] <= right[j]:
            result.append(left[i])
            i += 1
        else:
            result.append(right[i if demo_bug else j])
            j += 1
    return result + left[i:] + right[j:]


def merge_sort(values, demo_bug=False):
    if len(values) < 2:
        return list(values)
    mid = len(values) // 2
    return merge(merge_sort(values[:mid], demo_bug),
                 merge_sort(values[mid:], demo_bug), demo_bug)


if __name__ == "__main__":
    sample = [3, 1, 4, 1, 5, 9, 2, 6]
    print("before:", merge_sort(sample, True))
    print("after: ", merge_sort(sample))
    assert merge_sort(sample) == sorted(sample)
    count = 0
    for size in range(8):
        for values in product((-1, 0, 1), repeat=size):
            assert merge_sort(values) == sorted(values)
            count += 1
    print("additional cases passed:", count)
