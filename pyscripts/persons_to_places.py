import os
import sys
from collections import defaultdict

import lxml.etree as ET
from acdh_tei_pyutils.tei import TeiReader
from acdh_xml_pyutils.xml import NSMAP

listplace = os.path.join("data", "indices", "listplace.xml")
listperson = os.path.join("data", "indices", "listperson.xml")

tei_ns = "http://www.tei-c.org/ns/1.0"
xml_id = "{http://www.w3.org/XML/1998/namespace}id"

listplace_doc = TeiReader(listplace)
listperson_doc = TeiReader(listperson)

for note in listplace_doc.any_xpath(".//tei:note[@type='related_entities']"):
    note.getparent().remove(note)

places = {
    place.attrib[xml_id]: place
    for place in listplace_doc.any_xpath(
        "/tei:TEI/tei:text/tei:body/tei:listPlace/tei:place[@xml:id]"
    )
}
relationships = defaultdict(lambda: defaultdict(list))
missing_places = set()

for person in listperson_doc.any_xpath(
    "/tei:TEI/tei:text/tei:body/tei:listPerson/tei:person[@xml:id]"
):
    person_id = person.attrib[xml_id]
    name = person.attrib["n"]
    for event, relation in (("birth", "born_in"), ("death", "died_in")):
        keys = person.xpath(f"./tei:{event}//tei:settlement/@key", namespaces=NSMAP)
        place_ids = dict.fromkeys(
            key.removeprefix("#") for value in keys for key in value.split()
        )
        for place_id in place_ids:
            if place_id not in places:
                missing_places.add(place_id)
                continue
            relationships[place_id][relation].append((person_id, name))

for place_id, relations in relationships.items():
    note = ET.SubElement(places[place_id], f"{{{tei_ns}}}note", type="related_entities")
    for relation, persons in relations.items():
        person_list = ET.SubElement(note, f"{{{tei_ns}}}listPerson", type=relation)
        for person_id, name in persons:
            person = ET.SubElement(
                person_list, f"{{{tei_ns}}}person", corresp=f"#{person_id}", n=name
            )
            ET.SubElement(person, f"{{{tei_ns}}}persName").text = name

if missing_places:
    print(
        f"Warning: place IDs not found in {listplace}: {', '.join(sorted(missing_places))}",
        file=sys.stderr,
    )

ET.indent(listplace_doc.any_xpath(".")[0], space="   ")
listplace_doc.tree_to_file(listplace)
