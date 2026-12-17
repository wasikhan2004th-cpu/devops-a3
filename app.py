import json, os
from urllib.parse import urlparse
from flask import Flask, request, jsonify, render_template_string

# Required fields (validation)
REQUIRED_FIELDS = ["student_name", "reg_no", "assignment_title", "submission_url"]

PAGE = """<!doctype html><title>Assignment Submission Portal</title>
<h1>Assignment Submission Portal</h1>
<form method="post" action="/submit">
<p><input name="student_name" placeholder="Student name"></p>
<p><input name="reg_no" placeholder="Registration number"></p>
<p><input name="assignment_title" placeholder="Assignment title"></p>
<p><input name="submission_url" placeholder="https://..."></p>
<button>Submit</button></form>
{% if message %}<p><b>{{ message }}</b></p>{% endif %}
<h2>Saved submissions</h2><ul>
{% for s in subs %}<li>{{ s.student_name }} ({{ s.reg_no }}) - {{ s.assignment_title }} - {{ s.submission_url }}</li>{% endfor %}
</ul>"""

def is_valid_url(url):
    p = urlparse((url or "").strip())
    return p.scheme in ("http", "https") and bool(p.netloc)

def validate_submission(data):
    errors = []
    for f in REQUIRED_FIELDS:
        if not (data.get(f) or "").strip():
            errors.append(f"{f} is required")
    if (data.get("submission_url") or "").strip() and not is_valid_url(data["submission_url"]):
        errors.append("submission_url is invalid")
    return errors

def create_app(data_file=None):
    app = Flask(__name__)
    path = data_file or os.environ.get("SUBMISSIONS_FILE", "submissions.json")

    def load():
        if not os.path.exists(path):
            return []
        with open(path) as fh:
            return json.load(fh)

    @app.get("/")
    def index():
        return render_template_string(PAGE, subs=load(), message=None)

    @app.post("/submit")
    def submit():
        data = request.get_json(silent=True) or request.form.to_dict()
        errors = validate_submission(data)
        if errors:
            return jsonify({"saved": False, "errors": errors}), 400
        subs = load()
        subs.append({k: data[k].strip() for k in REQUIRED_FIELDS})
        with open(path, "w") as fh:
            json.dump(subs, fh, indent=2)
        return jsonify({"saved": True}), 201

    @app.get("/submissions")
    def submissions():
        return jsonify(load())

    return app

if __name__ == "__main__":
    create_app().run(host="0.0.0.0", port=5000)
