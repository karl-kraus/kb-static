import os

import lxml.etree as ET
from acdh_tei_pyutils.tei import TeiReader

listplace = os.path.join("data", "indices", "listplace.xml")
listperson = os.path.join("data", "indices", "listperson.xml")


settlements = {}

doc = TeiReader(listperson)

for x in doc.any_xpath(".//tei:settlement[@key]"):
    node_key = x.attrib["key"]
    if node_key.startswith("#kab-place-0"):
        continue
    try:
        settlements[node_key.replace("#", "")]
        continue
    except KeyError:
        x.tag = "{http://www.tei-c.org/ns/1.0}place"
        key = x.get("key")
        x.set("{http://www.w3.org/XML/1998/namespace}id", key.lstrip("#"))
        del x.attrib["key"]
        settlements[node_key.replace("#", "")] = x


doc = TeiReader(listplace)
ids = doc.any_xpath(".//tei:place/@xml:id")
parent_node = doc.any_xpath(".//tei:listPlace")[0]

for key, value in settlements.items():
    if key in ids:
        continue
    parent_node.append(value)

ET.indent(doc.any_xpath(".")[0], space="   ")
doc.tree_to_file(listplace)

doc = TeiReader(listplace)

for x in doc.any_xpath(".//tei:idno[@type='GND']"):
    item_id = x.text
    if "http" in x.text:
        continue
    else:
        x.text = f"https://d-nb.info/gnd/{item_id}"
ET.indent(doc.any_xpath(".")[0], space="   ")
doc.tree_to_file(listplace)
