"""src から 1 ファイルの HTML を作る。
写真なし: python build.py → skadis-simulator.html（物は輪郭の形で表示）
写真あり: uv run --with pillow python build.py 補正済みの写真.png → skadis-simulator.local.html（コミットしない）"""
import base64,io,re,sys
from pathlib import Path
r=Path(__file__).parent;photo="";out="skadis-simulator.html"
if len(sys.argv)>1:
    from PIL import Image
    b=io.BytesIO();Image.open(sys.argv[1]).convert("RGB").save(b,"JPEG",quality=80)
    photo="data:image/jpeg;base64,"+base64.b64encode(b.getvalue()).decode();out="skadis-simulator.local.html"
rd=lambda n:(r/"src"/n).read_text()
js=re.sub(r"^export ","",rd("core.mjs")+rd("data.mjs"),flags=re.M)
js="(()=>{'use strict';const PHOTO='"+photo+"';\n"+js+rd("app.mjs")+"})();"
(r/out).write_text(rd("page.html").replace("/*CSS*/",rd("app.css")).replace("/*JS*/",js))
