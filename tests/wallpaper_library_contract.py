#!/usr/bin/env python3
"""Test wallpaper directory scanning with temporary filesystem fixtures only."""
from pathlib import Path
import re
import subprocess
import tempfile
root=Path(__file__).resolve().parents[1]
config=(root/"services/Wallpaper/WallpaperConfig.qml").read_text()
assert 'homeDirectory + "/Pictures/Wallpapers"' in config
assert 'dataHome + "/iml-shell/wallpapers"' in config
src=(root/"services/Wallpaper/WallpaperLibrary.qml").read_text()
assert 'if (!config.libraryDirectory)' in src
expr=src.split('const command = ["sh", "-c",',1)[1].split('"iml-wallpaper-scan"',1)[0]
program="".join(re.findall(r"'([^']*)'",expr))
assert program
with tempfile.TemporaryDirectory() as tmp:
    p=Path(tmp)
    primary=p/"Pictures"/"Wallpapers"; primary.mkdir(parents=True)
    old=p/"legacy with spaces"
    (primary/"first.png").touch()
    (primary/"nested").mkdir(); (primary/"nested"/"second.jpg").touch()
    def scan(*opts):
        r=subprocess.run(["sh","-c",program,"iml-wallpaper-scan",str(primary),str(old),*opts],
                         capture_output=True,text=True,check=True)
        return set(r.stdout.splitlines())
    assert scan()=={str(primary/"first.png"),str(primary/"nested"/"second.jpg")}
    assert not old.exists()
    old.mkdir();(old/"saved.png").touch()
    assert scan()=={str(primary/"first.png"),str(primary/"nested"/"second.jpg"),str(old/"saved.png")}
    assert scan("-maxdepth","1")=={str(primary/"first.png"),str(old/"saved.png")}
print("PASS: new wallpaper path, legacy restore scan, spaces, recursive/nonrecursive and no legacy creation")
