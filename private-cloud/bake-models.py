"""Load every OCR, layout and routing model the app uses, on a sample scan. Run twice in the image build:
once online to download them, once with the network off to prove a customer server never needs it."""
import os
import sys

from PIL import Image, ImageDraw, ImageFont

img = Image.new("RGB", (1400, 500), "white")
draw = ImageDraw.Draw(img)
font = ImageFont.load_default(size=48)
draw.text((80, 80), "INVOICE INV-7731", fill="black", font=font)
draw.text((80, 220), "Total Amount Due: $4,812.50", fill="black", font=font)
img.save("/tmp/sample.png")
img.save("/tmp/sample.pdf", resolution=150)


def expect(name, text):
    if "7731" not in text:
        sys.exit(f"{name} did not read the sample: {text[:200]!r}")
    print("ok:", name)


from paddleocr import PaddleOCR
result = PaddleOCR(use_angle_cls=True, lang="en", show_log=False).ocr("/tmp/sample.png", cls=True)
expect("paddleocr", " ".join(line[1][0] for line in result[0]))

import easyocr
os.makedirs("/app/models/easyocr", exist_ok=True)
for folder in ("/app/models/easyocr", None):   # the app's own folder, and the library default Docling uses
    reader = easyocr.Reader(["en"], gpu=False, model_storage_directory=folder, verbose=False)
    expect("easyocr", " ".join(reader.readtext("/tmp/sample.png", detail=0)))

from docling.document_converter import DocumentConverter
for path in ("/tmp/sample.png", "/tmp/sample.pdf"):
    expect("docling " + path, DocumentConverter().convert(path).document.export_to_markdown())

from gliclass import GLiClassModel
from transformers import AutoTokenizer
name = os.getenv("ZERO_SHOT_ROUTER_MODEL", "knowledgator/gliclass-base-v3.0")
GLiClassModel.from_pretrained(name)
AutoTokenizer.from_pretrained(name, add_prefix_space=True)
print("ok: router")
