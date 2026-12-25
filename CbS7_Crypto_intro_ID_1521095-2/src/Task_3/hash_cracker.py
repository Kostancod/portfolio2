import hashlib

target_hash = (
    "e239f67756bba3af660e4226c340183a9ca4bdc40038c0cf"
    "dea2fbaa59605be32548df2535e5a9f9ceedb12d9666c6fb"
    "153ada99830ed5cd84eb0c2c4d00260a"
)

try:
    with open("rockyou.txt", "r", encoding="utf-8",
              errors="ignore") as file:

        for password in file:
            password = password.rstrip("\r\n")

            hashed = hashlib.sha512(
                password.encode("utf-8")
            ).hexdigest()

            if hashed == target_hash:
                print("Пароль найден:", password)
                break
        else:
            print("Пароль не найден в словаре.")

except FileNotFoundError:
    print("Файл rockyou.txt не найден.")