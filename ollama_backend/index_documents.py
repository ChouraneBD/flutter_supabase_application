from pathlib import Path
import re
import os
import httpx
import chromadb
from pypdf import PdfReader

BASE_DIR = Path(__file__).resolve().parent
OLLAMA_BASE_URL = os.getenv("OLLAMA_BASE_URL", "http://127.0.0.1:11434").rstrip("/")
EMBED_MODEL = os.getenv("OLLAMA_EMBED_MODEL", "embeddinggemma").strip()
client = chromadb.PersistentClient(
    path=str(BASE_DIR / "chroma_data")
)

collection = client.get_or_create_collection(
    name="smart_documents"
)

def embedding(text):
    response = httpx.post(
        f"{OLLAMA_BASE_URL}/api/embed",
        json={"model": EMBED_MODEL, "input": text},
        timeout=300,
        trust_env=False
    )
    response.raise_for_status()
    return response.json()["embeddings"][0]

for file in (BASE_DIR / "documents").iterdir():

    if file.suffix.lower() == ".pdf":
        reader = PdfReader(file)
        pages = [ (i + 1, page.extract_text() or "")
            for i, page in enumerate(reader.pages)
        ]

    elif file.suffix.lower() == ".txt":
        pages = [(1, file.read_text(encoding="utf-8"))]

    else:
        continue

    for page_num, text in pages:
        text = re.sub(r"\s+", " ", text).strip()

        chunks = [
            text[i:i + 800]
            for i in range(0, len(text), 650)
            if text[i:i + 800].strip()
        ]

        for j, chunk in enumerate(chunks):
            collection.upsert(
                ids=[f"{file.name}_{page_num}_{j}"],
                documents=[chunk],
                embeddings=[embedding(chunk)],
                metadatas=[{
                    "source": file.name,
                    "page": page_num
                }]
            )

    print(f"Indexation terminée : {file.name}")

print("Nombre total de passages :", collection.count())