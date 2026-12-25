# Побайтовый XOR строк в UTF-8.
# Кириллица не поддерживается ASCII, поэтому используем UTF-8.

def xor_strings(first: str, second: str) -> bytes:
    a = first.encode("utf-8")
    b = second.encode("utf-8")
    if len(a) != len(b):
        raise ValueError("Байтовые длины строк должны совпадать.")
    return bytes(x ^ y for x, y in zip(a, b))


if __name__ == "__main__":
    first = "Привет, мир!"
    second = "Привет, мир!"
    result = xor_strings(first, second)
    print("Первая строка:", first)
    print("Вторая строка:", second)
    print("XOR (HEX):", result.hex(" "))
    print("Количество нулевых байтов:", result.count(0))
