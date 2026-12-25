"""Build a frame-accurate cut list and optionally check a CFR master."""
import argparse
import json
import subprocess
from fractions import Fraction
from pathlib import Path

parser = argparse.ArgumentParser(description=__doc__)
parser.add_argument("plan", type=Path)
parser.add_argument("master", nargs="?", type=Path)
args = parser.parse_args()
plan = json.loads(args.plan.read_text())
fps = Fraction(str(plan["fps"]))
total = Fraction(str(plan["seconds"])) * fps
if fps <= 0 or total <= 0 or total.denominator != 1:
    parser.error("Choose a positive target with an integer frame count")
rows, errors = {}, []
start = 0
for cut in plan["cuts"]:
    name, count = cut["id"], cut["frames"]
    if not name.strip() or name in rows or type(count) != int or count < 1:
        parser.error("Duplicate/empty cut ID or invalid frame count")
    rows[name] = [start, start + count]
    start += count
if start != total:
    errors.append(f"planned {start}, expected {total} frames")
if args.master:
    streams = json.loads(subprocess.check_output([
        "ffprobe", "-v", "error", "-count_frames", "-show_streams",
        "-of", "json", str(args.master.resolve())]))["streams"]
    video = next(s for s in streams if s["codec_type"] == "video")
    if int(video["nb_read_frames"]) != total or Fraction(video["avg_frame_rate"]) != fps:
        errors.append("frame count or average fps mismatch")
    if [video["width"], video["height"]] != plan["size"]:
        errors.append("size mismatch")
    if any(s["codec_type"] == "audio" for s in streams) != plan["audio"]:
        errors.append("audio stream mismatch")
print(json.dumps(dict(ranges_end_exclusive=rows, frames=start, errors=errors), indent=2))
raise SystemExit(int(bool(errors)))
