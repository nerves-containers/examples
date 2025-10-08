#!/usr/bin/env python

import re
import json
from subprocess import CalledProcessError, check_output

from pyedid.edid import Edid
from pyedid.helpers.edid_helper import EdidHelper
from pyedid.helpers.registry import Registry

registry = Registry.from_csv("/usr/src/app/edid/manufacturers.csv")

def get_edid_for_output(connector: str) -> bytes:
    try:
        output = check_output(["xrandr", "--verbose"])
    except (CalledProcessError, FileNotFoundError) as err:
        raise RuntimeError("Error retrieving xrandr util data: {}".format(err)) from None

    lines = output.splitlines()
    for i, line in enumerate(lines):
        connector_match = re.match("^{} connected".format(connector), line.decode("utf-8"))
        if connector_match:
            for j in range(i + 1, len(lines)):
                edid_match = re.match(r"\s*EDID:", lines[j].decode("utf-8"))
                if edid_match:
                    selection = lines[j+1:j+9]
                    selection = list(s.decode().strip() for s in selection)
                    selection = "".join(selection)
                    bytes_section = EdidHelper.hex2bytes(selection)
                    return bytes_section

if __name__ == "__main__":
    from sys import argv, stdout, exit

    if len(argv) != 2:
        from os.path import basename
        exit("Usage: {} _OUTPUT_ > output.json".format(basename(argv[0])))
    connector = argv[1]

    edid = get_edid_for_output(connector)
    if edid:
        edid = Edid(edid, registry)
        print(json.dumps({
            "serial": edid.serial,
            "name": edid.name,
            "product": edid.product,
            "manufacturer": edid.manufacturer,
            "manufacturer_id": edid.manufacturer_id,
            "dpms_activeoff": edid.dpms_activeoff,
            "dpms_standby": edid.dpms_standby,
            "dpms_suspend": edid.dpms_suspend,
            "edid_version": edid.edid_version,
            "gamma": edid.gamma,
            "height": edid.height,
            "width": edid.width,
            "resolutions": ["{}x{}x{}".format(resolution[0], resolution[1], resolution[2]) for resolution in edid.resolutions],
            "type": edid.type,
            "year": edid.year
        }))
    else:
        exit("Could not find an EDID for output: {}".format(connector))