## Core Features
* **Python:** Lightning-fast virtual environments and dependency management via `uv`.
* **Node.js:** Provisioned purely to make the binary and package manager available to the user, as the slim Python base image does not include it by default. 
* **Shell Experience:** ZSH out-of-the-box with Powerlevel10k, persistent history, and custom `dotfiles/.shell_utils` aliases.

## Build Package Locally
```bash
tox -m build-all # just build
```
```bash
tox -m ci-all    # build + test
```
