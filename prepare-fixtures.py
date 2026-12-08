from pathlib import Path

root = Path(__file__).resolve().parent
inputs = root / "inputs"
inputs.mkdir(exist_ok=True)
sample = (inputs / "sample.md").read_text(encoding="utf-8")
paragraph = sample.splitlines()[2]
topics = [
    "Data collection and quality", "System architecture", "Experiment design",
    "Error analysis", "Deployment and resources", "Reproducibility",
    "Results and limitations", "Maintenance and risk tracking",
]
sections = []
for i, topic in enumerate(topics, 1):
    body = " ".join([paragraph] * 20)
    sections.append(
        f"## {i}. {topic}\n\n{body}\n\n"
        f"- Check: preserve the input and verify the output.\n"
        f"- Record: version, elapsed time, errors, and resolution.\n\n"
        f"```text\ncase_id=LT-{i:02d}\nstatus=review_required\nmetric=94.6%\n```"
    )
long_text = "# Long document chunking test\n\n" + "\n\n".join(sections)
(inputs / "long.md").write_text(long_text, encoding="utf-8")
(inputs / "empty.txt").write_text("", encoding="utf-8")
(inputs / "utf16.txt").write_text("UTF-16 encoding error case", encoding="utf-16")
print(f"Prepared long.md ({len(long_text)} characters), empty.txt, and utf16.txt")
