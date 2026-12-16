"""Builds report.json from the real pytest JUnit XML (test-results.xml)."""
import json, os, datetime
import xml.etree.ElementTree as ET

tests, passed, failed = [], 0, 0
if os.path.exists("test-results.xml"):
    for tc in ET.parse("test-results.xml").getroot().iter("testcase"):
        bad = tc.find("failure") is not None or tc.find("error") is not None
        tests.append({"name": tc.get("name"), "status": "FAILED" if bad else "PASSED"})
        failed += bad
        passed += not bad
rc = os.environ.get("TEST_RC", "")
report = {
    "student": os.environ.get("REG_NO", "unknown"),
    "job_name": os.environ.get("JOB_NAME", ""),
    "build_number": os.environ.get("BUILD_NUMBER", ""),
    "agent": os.environ.get("NODE_NAME", ""),
    "git_commit": os.environ.get("GIT_COMMIT", ""),
    "total_tests": passed + failed,
    "passed": passed,
    "failed": failed,
    "status": "SUCCESS" if rc == "0" and failed == 0 and tests else "FAILED",
    "tests": tests,
    "generated_at": datetime.datetime.now().isoformat(timespec="seconds"),
}
json.dump(report, open("report.json", "w"), indent=2)
print(json.dumps(report, indent=2))
