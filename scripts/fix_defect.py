"""Task 6: restores the correct validation."""
s = open("app.py").read()
t = s.replace('"student_name", "assignment_title"', '"student_name", "reg_no", "assignment_title"')
assert s != t, "nothing to fix"
open("app.py", "w").write(t); print("Defect fixed")
