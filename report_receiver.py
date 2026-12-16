"""Local report receiver. Run on your host (NOT in Docker): python report_receiver.py"""
import json, os, datetime
from flask import Flask, request, jsonify

app = Flask(__name__)
OUT = "received_reports"
os.makedirs(OUT, exist_ok=True)

@app.post("/report")
def receive():
    data = request.get_json(force=True)
    ts = datetime.datetime.now().strftime("%Y%m%d-%H%M%S")
    name = f"report_build{data.get('build_number','x')}_{ts}.json"
    for n in (name, "latest_report.json"):
        with open(os.path.join(OUT, n), "w") as fh:
            json.dump(data, fh, indent=2)
    print(f"[RECEIVED] {name} status={data.get('status')} "
          f"passed={data.get('passed')} failed={data.get('failed')}", flush=True)
    return jsonify({"received": True, "file": name}), 200

@app.get("/reports")
def reports():
    return jsonify(sorted(os.listdir(OUT)))

if __name__ == "__main__":
    app.run(host="0.0.0.0", port=5001)
