from fastapi import FastAPI, HTTPException
from fastapi.middleware.cors import CORSMiddleware
from fastapi.responses import FileResponse
from pathlib import Path
import json

app = FastAPI(title="HapticLab Server")

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_methods=["GET"],
    allow_headers=["*"],
)

CONFIGS_DIR = Path(__file__).parent / "configs"


def _build_index() -> dict:
    entries = []
    for f in sorted(CONFIGS_DIR.glob("*.json")):
        if f.name == "index.json":
            continue
        try:
            data = json.loads(f.read_text(encoding="utf-8"))
            entries.append({
                "slug": f.stem,
                "name": data.get("name", f.stem),
                "description": data.get("description", ""),
                "path": f"configs/{f.name}",
            })
        except Exception:
            pass
    return {"configs": entries}


@app.get("/index.json")
def get_index():
    return _build_index()


@app.get("/configs/{filename}")
def get_config(filename: str):
    if not filename.endswith(".json") or "/" in filename or ".." in filename:
        raise HTTPException(status_code=400, detail="invalid filename")
    path = CONFIGS_DIR / filename
    if not path.exists():
        raise HTTPException(status_code=404, detail="not found")
    return FileResponse(path, media_type="application/json")


@app.get("/")
def root():
    return _build_index()
