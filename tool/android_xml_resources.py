"""Resolve optimized APK XML file paths through compiled resource IDs."""
import re


def resolve_xml_resources(manifest, table, attribute, name):
    match = re.search(
        rf"android:{re.escape(attribute)}[^\n]*?=@(0x[0-9a-fA-F]+)\b", manifest
    )
    if match is None:
        raise ValueError(f"Missing compiled XML reference: {attribute}")
    expected = int(match.group(1), 16)
    resource = re.compile(r"^\s*resource\s+(0x[0-9a-fA-F]+)\s+(\S+)")
    file_path = re.compile(r'\(file\)\s+"?(res/[^\s"]+)')
    paths = set()
    active = False
    found = False
    for line in table.splitlines():
        entry = resource.match(line)
        if entry:
            active = int(entry.group(1), 16) == expected
            if active:
                resource_name = entry.group(2).rsplit(":", 1)[-1]
                if resource_name != f"xml/{name}":
                    raise ValueError(f"Unexpected resource name: {resource_name}")
                found = True
        elif active:
            path = file_path.search(line)
            if path:
                paths.add(path.group(1))
    if not found or not paths:
        raise ValueError(f"No file resource found for {attribute}")
    return sorted(paths)
