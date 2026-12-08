from numbers import Number
def sum_evens(numbers: list) -> int:
    """
    This function takes a list of numbers and returns the sum of all even numbers in the list.
    
    :param numbers: List of integers
    :return: Sum of even integers in the list
    """
    total = 0
    for num in numbers:
        if num % 2 == 0:
            total += num
    return total

def first_negative(numbers: list) -> int | None:
    """
    This function takes a list of numbers and returns the first negative number found in the list.
    If no negative number is found, it returns None.
    
    :param numbers: List of integers
    :return: First negative integer in the list or None if not found
    """
    for num in numbers:
        if num < 0:
            return num
    return None

def safe_divide(a: Number, b: Number) -> float|None:
    """
    This function takes two numbers and returns the result of dividing the first number by the second.
    If the second number is zero, it returns None to avoid division by zero error.
    
    :param a: Dividend
    :param b: Divisor
    :return: Result of division or None if divisor is zero
    """
    try:
        return a / b
    except ZeroDivisionError:
        return None

print(sum_evens([]))
print(sum_evens([1, 2, 3, 4]))
print(first_negative([1, 2]))
print(first_negative([3, -1, -5]))
print(safe_divide(10, 4))
print(safe_divide(1, 0))