FROM capcr.azurecr.io/tryg360-platform/user-interface-codeserver:ecb999ad64f8df300f6f132904a93fe8505597a0

RUN sudo apt-get update && \
    sudo apt-get install software-properties-common -y && \
    sudo add-apt-repository ppa:deadsnakes/ppa && \
    sudo apt-get update && \
    sudo apt-get install python3.10 python3.10-distutils -y && \
    curl -sS https://bootstrap.pypa.io/get-pip.py | python3.10 && \
    sudo rm /usr/bin/python3 && \
    sudo ln -s /usr/bin/python3.10 /usr/bin/python3 && \
    sudo ln -s /usr/bin/python3.10 /usr/bin/python && \
    sudo apt-get install python3.10-venv && \
    sudo apt-get clean

RUN sudo apt-get install libpq-dev -y && \
    python3 -m pip install --user pipx && \
    python3 -m pipx ensurepath && \
    source ~/.bashrc && \
    pipx install poetry==1.8.3 && \
    poetry config virtualenvs.in-project true

RUN code-server --install-extension GitLab.gitlab-workflow \
    --install-extension eamodio.gitlens \
    --install-extension ms-python.python \
    --install-extension GitHub.copilot \
    --install-extension shardulm94.trailing-spaces

ENTRYPOINT ["code-server", "--bind-addr", "0.0.0.0:8443"]
