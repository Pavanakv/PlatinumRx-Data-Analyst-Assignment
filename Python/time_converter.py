def convert_minutes(minutes):
    if minutes < 0:
        return "Invalid input"

    hours = minutes // 60
    remaining_minutes = minutes % 60

    if hours == 0:
        return f"{remaining_minutes} minutes"
    elif hours == 1:
        return f"{hours} hr {remaining_minutes} minutes"
    else:
        return f"{hours} hrs {remaining_minutes} minutes"


# Sample test cases
print("130 ->", convert_minutes(130))
print("110 ->", convert_minutes(110))
print("45 ->", convert_minutes(45))
print("60 ->", convert_minutes(60))
print("0 ->", convert_minutes(0))