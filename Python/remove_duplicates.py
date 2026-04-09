def remove_duplicates(input_string):
    result = ""

    for char in input_string:
        if char not in result:
            result += char

    return result


# Sample test cases
print("programming ->", remove_duplicates("programming"))
print("hello ->", remove_duplicates("hello"))
print("aabbcc ->", remove_duplicates("aabbcc"))
print("PlatinumRx ->", remove_duplicates("PlatinumRx"))