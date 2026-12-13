#!/usr/bin/env python3
"""html_eval / css_eval child. argv[1]=html|css, reads /tmp/lyn_{html,css}_kit."""
import json
import re
import sys
from html.parser import HTMLParser

mode = sys.argv[1]
if mode == "html":
    class P(HTMLParser):
        def __init__(self):
            super().__init__()
            self.tags = []
            self.text = []

        def handle_starttag(self, tag, attrs):
            self.tags.append(tag)

        def handle_data(self, data):
            t = data.strip()
            if t:
                self.text.append(t)

    p = P()
    p.feed(open("/tmp/lyn_html_kit.html", encoding="utf-8").read())
    sys.stdout.write(json.dumps({"tags": p.tags, "text": "".join(p.text)}))
elif mode == "css":
    css = open("/tmp/lyn_css_kit.css", encoding="utf-8").read()
    sels = [s.strip() for s in re.findall(r"([^{}]+)\{", css) if s.strip()]
    sys.stdout.write(json.dumps(sels))
else:
    raise SystemExit(2)
