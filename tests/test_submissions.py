import json
from app import create_app

VALID = {"student_name": "Ali Khan", "reg_no": "FA23-BAI-026",
         "assignment_title": "DevOps Assignment 3",
         "submission_url": "https://github.com/ali/devops-assignment"}

def make_client(tmp_path):
    f = tmp_path / "subs.json"
    return create_app(str(f)).test_client(), f

def test_valid_submission_is_saved(tmp_path):
    c, f = make_client(tmp_path)
    r = c.post("/submit", json=VALID)
    assert r.status_code == 201
    assert len(json.loads(f.read_text())) == 1

def test_missing_registration_number_is_rejected(tmp_path):
    c, f = make_client(tmp_path)
    data = dict(VALID, reg_no="")
    r = c.post("/submit", json=data)
    assert r.status_code == 400
    assert not f.exists()

def test_invalid_url_is_rejected_and_not_saved(tmp_path):
    c, f = make_client(tmp_path)
    r = c.post("/submit", json=dict(VALID, submission_url="not-a-url"))
    assert r.status_code == 400
    assert not f.exists()
