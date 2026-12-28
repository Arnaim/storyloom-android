#!/usr/bin/env python3
"""Install the reviewed Arcanum pack; validate every byte before copying."""
import hashlib
import pathlib
import sys
import zipfile

ROOT = pathlib.Path(__file__).resolve().parents[1]
DEST = "assets/storyloom_v2/arcanum/"
HASHES = {
    "bg_alchemy.webp": "9419db510cf0e5bfc72c207f27267d8f7263d2d7abce372b0a012087ea0e88f2",
    "bg_archive_desk.webp": "34c18dff86a2d5e9d45c770a469a6d3d3dba45843bffd11f9a78fa9c18924645",
    "bg_arena.webp": "95247c11d7ef85323c769007ff82e42e6931170d4c9a15a634c386c6fca49459",
    "bg_arrival.webp": "847289560c2122836c94c824c1fa85cb39a18db5612cde03b931a3206192d251",
    "bg_courtyard.webp": "7cf0b3a3fca4d987661c5b5f973c4098b349ec44fba5a0cd2dc83df0fcf4d66e",
    "bg_dorms.webp": "13cb9326024ca5a08551c1469967767aab7327064326bbedadcf694c3688b7e8",
    "bg_garden.webp": "c1b992cceebeda507a859e026c727cb952a5d4131ef7413dddd377acb48c8c76",
    "bg_library.webp": "45c98f93c94370b72a017cf38a008c4aba8909c81f2fb674c733e231cd346c24",
    "bg_threshold.webp": "95ecc586bcc8fc98492cfce48e45cd2571e42a302caef6641ab157892cc05734",
    "cover.webp": "2ee7fa9f32961a03075e655653d8a5f9018b67d9bb7af4bf26f70ffa820cff2b",
    "portrait_cassius.webp": "faecea1de73afc725eb798ae81dec988a573b7b0a41b1b2c4af2194c638217bc",
    "portrait_elena.webp": "f53b306cc079fe28738177552a23c94c47095765859858a39c15f86409205ece",
    "portrait_kira.webp": "28e771586125029a99e71e10302ddd532dbb59dce3dea640d2c440d3d067401e",
    "portrait_lune.webp": "264f34687dafa6e6e24e9f3c137aa79a38e4756ed18fd2d260b163ef0d656050",
    "portrait_mira.webp": "1453665a447e30297a1054d531ab6d359417b539e56b72dc1329338b20c78b4a",
    "portrait_rhea.webp": "043375908bdf8de21516989a37c90804d35daec14ce969016732a0ae9cf5a052",
    "portrait_sera.webp": "640a8a679cffb37bb1d9b8151fe88dfdc2beb23cd759e7fa54318a6408a4fcd2",
    "portrait_terra.webp": "6025d008d08e7b5597ac00da58d8a0c4a4e81e3c153236c47dc9c309d1fbfc69",
    "portrait_vale.webp": "ca45aad23ce9629451785346fb4d35d856eab0d6559fba11831cdcc4d7aa327a",
}


def main():
    if len(sys.argv) != 2:
        raise SystemExit("Usage: install_arcanum_art.py PACK.zip")
    if not (ROOT / "pubspec.yaml").is_file():
        raise SystemExit("Run this script from a Storyloom checkout.")
    target = ROOT / DEST
    data = {}
    with zipfile.ZipFile(sys.argv[1]) as archive:
        for filename, expected in HASHES.items():
            member = DEST + filename
            if archive.namelist().count(member) != 1:
                raise SystemExit("Missing or duplicate: " + member)
            if archive.getinfo(member).file_size > 2_000_000:
                raise SystemExit("Oversized: " + member)
            raw = archive.read(member)
            if hashlib.sha256(raw).hexdigest() != expected:
                raise SystemExit("Checksum mismatch: " + member)
            data[filename] = raw
    for filename, raw in data.items():
        path = target / filename
        if path.exists() and path.read_bytes() != raw:
            raise SystemExit("Refusing to overwrite changed asset: " + str(path))
    target.mkdir(parents=True, exist_ok=True)
    for filename, raw in data.items():
        (target / filename).write_bytes(raw)
    print(f"Installed {len(data)} verified Arcanum WebP files.")


if __name__ == "__main__":
    main()
