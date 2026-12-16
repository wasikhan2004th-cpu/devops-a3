"""Task 6: breaks validation (registration number no longer required)."""
s = open("app.py").read()
t = s.replace('"student_name", "reg_no", "assignment_title"', '"student_name", "assignment_title"')
assert s != t, "defect already introduced"
open("app.py", "w").write(t); print("Defect introduced")
