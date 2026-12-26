#!/bin/bash

: <<'EOF'
LOG_FILE="deploy.log"
>"${LOG_FILE}"
exec &>>${LOG_FILE}
EOF

set -x
set -e

# ./deploy.sh golang 1.27.3
function golang() {
    mkdir -p tmp
    cd tmp
    FILE=go$1.tar.gz
    wget https://github.com/golang/go/archive/refs/tags/${FILE}
    tar -zvxf ${FILE}
    cd go-go$1/src
    ./make.bash
    cd -
    mv ${FILE} go-go$1/
    GOROOT=$(go env GOROOT)
    rm -rf ${GOROOT}
    cp -rf go-go$1 ${GOROOT}
    cd ..
    rm -rf tmp
}

# ./deploy.sh protoc v35.1
function protoc() {
    mkdir -p tmp
    cd tmp
    wget https://github.com/protocolbuffers/protobuf/releases/download/$1/protoc-${1#v}-linux-x86_64.zip
    unzip protoc-${1#v}-linux-x86_64.zip
    for FILE in ./bin/*; do
        cp -rf ${FILE} /usr/local/bin
    done
    for FILE in ./include/*; do
        cp -rf ${FILE} /usr/local/include
    done
    cd ..
    rm -rf tmp
    go install github.com/golang/protobuf/protoc-gen-go@latest
    go install github.com/envoyproxy/protoc-gen-validate@latest
    go install github.com/golang/mock/mockgen@latest
    go install github.com/pseudomuto/protoc-gen-doc/cmd/protoc-gen-doc@latest
}

# ./deploy.sh kubectl v1.18.4
# kubectl版本和集群版本之间的差异必须在一个小版本号内。例如：v1.30版本的客户端能与v1.29、v1.30和v1.31版本的控制面通信。用最新兼容版的kubectl有助于避免不可预见的问题
function kubectl() {
    mkdir -p tmp
    cd tmp
    curl -LO "https://dl.k8s.io/release/$1/bin/linux/amd64/kubectl"
    curl -LO "https://dl.k8s.io/release/$1/bin/linux/amd64/kubectl.sha256"
    echo "$(cat kubectl.sha256) kubectl" | sha256sum --check
    GOPATH=$(go env GOPATH)
    cp -rf kubectl ${GOPATH}/bin
    git clone https://github.com/ahmetb/kubectx
    cp -rf ./kubectx/kubectx ${GOPATH}/bin
    cp -rf ./kubectx/kubens ${GOPATH}/bin
    go install github.com/derailed/k9s@latest
    cd ..
    rm -rf tmp
}

# ./deploy.sh nvm v0.40.3
function nvm() {
    # Download and install nvm:
    curl -o- https://raw.githubusercontent.com/nvm-sh/nvm/$1/install.sh | bash
    # in lieu of restarting the shell
    \. "$HOME/.nvm/nvm.sh"
    # Download and install Node.js:
    nvm install 24
    nvm alias default 24
    # Verify the Node.js version:
    node -v
    # Verify npm version:
    npm install -g npm@latest
    npm -v
    # Verify pnpm version:
    corepack enable pnpm
    corepack prepare pnpm@latest --activate
    pnpm -v
}

# ./deploy.sh git v2.55.0
function git() {
    mkdir -p tmp
    cd tmp
    FILE=$1.tar.gz
    wget https://github.com/git/git/archive/refs/tags/${FILE}
    tar -zvxf ${FILE}
    cd git-${1#v}
    # yum install -y rust cargo
    make -j32 prefix=/usr all
    make -j32 prefix=/usr install
    cd ../../
    rm -rf tmp
}

# ./deploy.sh chromium
function chromium() {
    mkdir -p tmp
    cd tmp
    wget https://download-chromium.appspot.com/dl/Linux_x64?type=snapshots -O chromium.zip
    unzip chromium.zip
    # chromedp.ExecPath("/usr/local/bin/chrome-linux/chrome")
    rm -rf /usr/local/bin/chrome-linux || true
    mv -f chrome-linux /usr/local/bin/
    # yum install -y alsa-lib atk at-spi2-atk mesa-libgbm
    cd ..
    rm -rf tmp
    # getent group chromium || groupadd -r chromium
    # getent passwd chromium || useradd -r -g chromium -G audio,video -m -d /data/home/chromium chromium
    # chown -R chromium:chromium ./build
}

# ./deploy.sh python
function python() {
    yum install -y python3.12 python3.12-pip
    pip3.12 install --upgrade pip
}

# ./deploy.sh venv /data/home/venv
function venv() {
    python3.12 -m venv $1
    source $1/bin/activate
    python3.12 install -r requirements.txt
}

# ./deploy.sh markitdown v0.1.5
function markitdown() {
    mkdir -p tmp
    cd tmp
    FILE=$1.tar.gz
    wget https://github.com/microsoft/markitdown/archive/refs/tags/${FILE}
    tar -zvxf ${FILE}
    cd markitdown-${1#v}
    pip3.12 install 'packages/markitdown[docx,xls,xlsx,pptx,pdf]'
    cd ../../
    rm -rf tmp
}

# ./deploy.sh shellfmt
function shellfmt() {
    go install mvdan.cc/sh/v3/cmd/shfmt@latest
    ln -sf $(pwd)/shellfmt.sh ${GOPATH}/bin/shellfmt
}

# ./deploy.sh clang 23.1.0
# dnf install clang-tools-extra
function clang() {
    mkdir -p tmp
    cd tmp
    wget https://github.com/clangd/clangd/releases/download/$1/clangd-linux-$1.zip -O clangd.zip
    unzip clangd.zip
    mv -f clangd_$1/bin/clangd /usr/bin/
    wget https://github.com/microsoft/vscode-cpptools/releases/download/v1.34.3/cpptools-linux-x64.vsix -O cpptools.vsix
    unzip cpptools.vsix
    mv -f extension/LLVM/bin/clang-format extension/LLVM/bin/clang-tidy /usr/bin/
    chmod +x /usr/bin/clang-format /usr/bin/clang-tidy
    cd ..
    rm -rf tmp
}

# ./deploy.sh vscode
function vscode() {
    ln -sf $(pwd)/vscode.sh ${GOPATH}/bin/vscode
}

# ./deploy.sh goinit
function goinit() {
    ln -sf $(pwd)/goinit.sh ${GOPATH}/bin/goinit
}

# ./deploy.sh gowork
function gowork() {
    ln -sf $(pwd)/gowork.sh ${GOPATH}/bin/gowork
}

# ./deploy.sh golist
function golist() {
    ln -sf $(pwd)/golist.sh ${GOPATH}/bin/golist
}

# ./deploy.sh gotidy
function gotidy() {
    ln -sf $(pwd)/gotidy.sh ${GOPATH}/bin/gotidy
}

# ./deploy.sh chmodinit
function chmodinit() {
    ln -sf $(pwd)/chmodinit.sh ${GOPATH}/bin/chmodinit
}

# ./deploy.sh githubinit
function githubinit() {
    ln -sf $(pwd)/githubinit.sh ${GOPATH}/bin/githubinit
}

# ./deploy.sh gittag
function gittag() {
    ln -sf $(pwd)/gittag.sh ${GOPATH}/bin/gittag
}

# ./deploy.sh backuproot [verbose]
function backuproot() {
    mkdir -p /data/home/backup/root
    local verbose=(--info=progress2)
    if [ -n "$1" ]; then
        verbose=(-v --progress)
    fi
    rsync -aHAX --numeric-ids --delete --delete-excluded "${verbose[@]}" \
        --exclude="/.cache" \
        --exclude="/.npm" \
        --exclude="/.nvm" \
        --exclude="/.local" \
        --exclude="/polaris" \
        --exclude="/background_agent_cli" \
        --exclude="/.bg-agent" \
        --exclude="/.gongfeng-copilot" \
        --exclude="/.vscode-server" \
        --exclude="/.codebuddy-server-cn" \
        --exclude="/.workbuddy" \
        --exclude="/.codebuddy" \
        --exclude="/.codenexus" \
        /root/ /data/home/backup/root/
}

# ./deploy.sh restoreroot [verbose]
function restoreroot() {
    local verbose=(--info=progress2)
    if [ -n "$1" ]; then
        verbose=(-v --progress)
    fi
    rsync -aHAX --numeric-ids "${verbose[@]}" /data/home/backup/root/ /root/
}

main() {
    case $1 in
        golang)
            golang $2
            ;;
        protoc)
            protoc $2
            ;;
        kubectl)
            kubectl $2
            ;;
        nvm)
            nvm $2
            ;;
        git)
            git $2
            ;;
        chromium)
            chromium
            ;;
        python)
            python
            ;;
        venv)
            venv $2
            ;;
        markitdown)
            markitdown $2
            ;;
        shellfmt)
            shellfmt
            ;;
        clang)
            clang $2
            ;;
        vscode)
            vscode
            ;;
        goinit)
            goinit
            ;;
        gowork)
            gowork
            ;;
        golist)
            golist
            ;;
        gotidy)
            gotidy
            ;;
        chmodinit)
            chmodinit
            ;;
        githubinit)
            githubinit
            ;;
        gittag)
            gittag
            ;;
        backuproot)
            backuproot $2
            ;;
        restoreroot)
            restoreroot $2
            ;;
        *)
            echo "error:argument is invalid"
            ;;
    esac
}

main "$@"
