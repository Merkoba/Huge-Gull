from setuptools import setup
from hugegull.info import info

requirements = []

with open("requirements.txt") as f:
    for line in f:
        clean_line = line.strip()

        if clean_line and not clean_line.startswith("#"):
            requirements.append(clean_line)

setup(
    name=info.name,
    version=info.version,
    description="Grab random sections from video streams and local files and stitch them into highlight videos.",
    license="GPL-3.0-or-later",
    packages=["hugegull"],
    package_data={"hugegull": ["*.toml", "*.txt", "*.png"]},
    install_requires=requirements,
    entry_points={
        "console_scripts": [
            f"{info.name} = hugegull.main:main",
        ],
    },
)
