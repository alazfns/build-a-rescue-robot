"""src/ klasöründen Roblox Studio'nun açabileceği tek bir .rbxlx dosyası üretir.
Rojo kurulu olmadan çalışır. Kullanım: python tools/build_rbxlx.py
"""
import json
import os
import sys
from xml.sax.saxutils import escape

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT = os.path.join(ROOT, "Build_a_Rescue_Robot.rbxlx")

ref_counter = [0]


def ref():
    ref_counter[0] += 1
    return "RBX%08X" % ref_counter[0]


def cdata(src):
    # "]]>" CDATA'yı kapatır; bölerek güvenli hale getir
    return "<![CDATA[" + src.replace("]]>", "]]]]><![CDATA[>") + "]]>"


def item(cls, name, children="", source=None, *, properties=""):
    props = '<string name="Name">%s</string>' % escape(name) + properties
    if source is not None:
        props += '<ProtectedString name="Source">%s</ProtectedString>' % cdata(source)
    return '<Item class="%s" referent="%s"><Properties>%s</Properties>%s</Item>' % (cls, ref(), props, children)


def script_item(path):
    fname = os.path.basename(path)
    with open(path, "r", encoding="utf-8") as f:
        src = f.read()
    if fname.endswith(".server.lua"):
        return item("Script", fname[: -len(".server.lua")], source=src)
    if fname.endswith(".client.lua"):
        return item("LocalScript", fname[: -len(".client.lua")], source=src)
    return item("ModuleScript", fname[: -len(".lua")], source=src)


def folder_item(path, name):
    children = []
    for entry in sorted(os.listdir(path)):
        full = os.path.join(path, entry)
        if os.path.isdir(full):
            children.append(folder_item(full, entry))
        elif entry.endswith(".lua") and entry != "init.lua":
            children.append(script_item(full))
    # Rojo kuralı: içinde init.lua olan klasör, o kaynağı taşıyan bir ModuleScript olur
    # (diğer dosyalar onun çocukları). Vendor kütüphaneleri böyle gelir.
    init = os.path.join(path, "init.lua")
    if os.path.isfile(init):
        with open(init, "r", encoding="utf-8") as f:
            return item("ModuleScript", name, "".join(children), source=f.read())
    return item("Folder", name, "".join(children))


def lighting_item():
    # Rojo ve tek dosyalık derleme için aynı ışık profili.
    with open(os.path.join(ROOT, "default.project.json"), encoding="utf-8") as file:
        lighting = json.load(file)["tree"]["Lighting"]
    enums = {"LightingStyle": {"Soft": 1}, "TonemapperPreset": {"Default": 0}}

    def prop(name, value):
        if name in enums:
            tag, value = "token", enums[name][value]
        elif isinstance(value, list):
            r, g, b = value
            tag, value = "Color3", f"<R>{r}</R><G>{g}</G><B>{b}</B>"
        elif isinstance(value, bool):
            tag, value = "bool", str(value).lower()
        elif isinstance(value, str):
            tag, value = "string", escape(value)
        else:
            tag = "float"
        return f'<{tag} name="{name}">{value}</{tag}>'

    def build(name, node):
        props = "".join(prop(k, v) for k, v in node["$properties"].items())
        # Studio, eksik Technology alanını eski uyumluluk modu sayıp her açılışta
        # dönüştürme penceresi gösteriyor. Soft profilini Studio gibi Voxel ile kaydet.
        if node["$className"] == "Lighting" and node["$properties"].get("LightingStyle") == "Soft":
            props += '<token name="Technology">1</token>'
        children = "".join(build(k, v) for k, v in node.items() if not k.startswith("$"))
        return item(node["$className"], name, children, properties=props)

    return build("Lighting", lighting)


def main():
    src = os.path.join(ROOT, "src")
    shared = folder_item(os.path.join(src, "shared"), "Shared")
    server = folder_item(os.path.join(src, "server"), "Server")
    client = folder_item(os.path.join(src, "client"), "Client")
    # Birim testleri (yalnız ServerStorage: oyuncuya kopyalanmaz). Çalıştırma: TEST.md "Birim testleri"
    tests = folder_item(os.path.join(src, "tests"), "UnitTest")

    body = "".join([
        item("ReplicatedStorage", "ReplicatedStorage", shared),
        item("ServerScriptService", "ServerScriptService", server),
        item("StarterPlayer", "StarterPlayer", item("StarterPlayerScripts", "StarterPlayerScripts", client),
             properties='<float name="CameraMinZoomDistance">8</float><float name="CameraMaxZoomDistance">14</float>'),
        item("ServerStorage", "ServerStorage", tests),
        # Enable the chat system used by TextChatService.OnIncomingMessage.
        item("TextChatService", "TextChatService", properties='<token name="ChatVersion">1</token>'),
        lighting_item(),
    ])
    xml = (
        '<roblox xmlns:xmime="http://www.w3.org/2005/05/xmlmime" '
        'xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" '
        'xsi:noNamespaceSchemaLocation="http://www.roblox.com/roblox.xsd" version="4">'
        + body + "</roblox>"
    )
    with open(OUT, "w", encoding="utf-8") as f:
        f.write(xml)
    print("yazildi:", OUT, len(xml), "bayt")


if __name__ == "__main__":
    sys.exit(main())
