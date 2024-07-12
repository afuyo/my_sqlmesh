


To make a package out of `metadatautils` and install it, follow these steps:

1. **Structure Your Package**: Organize your `metadatautils` directory with an appropriate structure. A simple structure might look like this:

```
metadatautils/
  ├── metadatautils/
  │   ├── __init__.py
  │   └── modelmetadata.py
  └── setup.py
```

2. **Create `__init__.py`**: This file can be empty but it indicates that the directory should be considered a Python package.

3. **Write `setup.py`**: This file contains package information and setup instructions. Here's a basic example:

```python
from setuptools import setup, find_packages

setup(
    name='metadatautils',
    version='0.1',
    packages=find_packages(),
    description='A utility package for model metadata',
    author='Your Name',
    author_email='your.email@example.com',
    keywords=['metadata', 'models'],
    install_requires=[
        # Any dependencies, e.g., 'numpy>=1.18.1',
    ],
)
```

4. **Build Your Package**: Navigate to the root directory of your package (`metadatautils/`) in your terminal and run:

```shell
python setup.py sdist bdist_wheel
```

This command generates distribution archives in the `dist` directory.

5. **Install Your Package Locally**: Still in the root directory of your package, you can install it locally using pip:

```shell
pip install .
```

Or, if you want to install the package using the distribution file:

```shell
pip install dist/metadatautils-0.1-py3-none-any.whl
```

Replace `metadatautils-0.1-py3-none-any.whl` with the actual name of the wheel file generated in the `dist` directory.

6. **Optional - Publish to PyPI**: If you want your package to be installable by anyone via `pip install metadatautils`, you'll need to publish it to the Python Package Index (PyPI). First, register an account on [PyPI](https://pypi.org/), and then use `twine` to upload your package:

```shell
pip install twine
twine upload dist/*
```

You'll be prompted for your PyPI username and password. Once uploaded, your package will be publicly available on PyPI.

Remember to replace placeholders like `Your Name` and `your.email@example.com` with your actual information.


POETRY

To manage a project named `metadatautils` with Poetry, you would define its configuration in the `pyproject.toml` file, rather than using a [`setup.py`](command:_github.copilot.openRelativePath?%5B%7B%22scheme%22%3A%22file%22%2C%22authority%22%3A%22%22%2C%22path%22%3A%22%2FC%3A%2Fgitlab%2F67-integrated-codegen%2Fshared-data-product%2Fsdp_sqlmesh%2Fmetadatautils%2Fsetup.py%22%2C%22query%22%3A%22%22%2C%22fragment%22%3A%22%22%7D%5D "c:\gitlab\67-integrated-codegen\shared-data-product\sdp_sqlmesh\metadatautils\setup.py") file as with setuptools. Here's how the `pyproject.toml` for `metadatautils` might look, including some common metadata fields:

```toml
[tool.poetry]
name = "metadatautils"
version = "0.1.0"
description = "A utility library for handling metadata"
authors = ["Your Name <you@example.com>"]
license = "MIT"

# Define Python version compatibility
[tool.poetry.dependencies]
python = "^3.7"

# Development dependencies can include linters, testing libraries, etc.
[tool.poetry.dev-dependencies]
pytest = "^6.2"

# If your package is intended to be used as a CLI, you can define entry points like so:
[tool.poetry.scripts]
metadata-cli = "metadatautils.cli:main"
```

This `pyproject.toml` file does the following:

- Specifies the package name (`metadatautils`), version, description, authors, and license.
- Sets the Python version compatibility. Here, it's compatible with Python versions 3.7 and above.
- Adds `pytest` as a development dependency for testing.
- Optionally, if `metadatautils` includes a command-line interface (CLI), it defines an entry point for it. This means you can run a command named `metadata-cli` in the terminal to execute the `main` function in the `metadatautils.cli` module.

To work with this configuration, you would use Poetry commands to manage dependencies, package the project, and publish it, among other tasks. For instance, to add a new package dependency:

```shell
poetry add some-dependency
```

Or to install all dependencies as specified in `pyproject.toml`:

```shell
poetry install
```

This approach centralizes project configuration and dependency management in a single file, simplifying the process compared to traditional `setup.py`-based setups.
