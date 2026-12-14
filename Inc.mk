# 禁用CGO，使用纯Go编译，不依赖C库
CGO := CGO_ENABLED=0

# -v编译包时打印包的名称
# -x打印命令
GO_BUILD_FLAGS := -v -x

# 使用go tool compile查看-gcflags传递给编译器的参数
# -N禁用优化
# -l禁用内联
# 使用go tool compile -d help查看调试设置
# -d=checkptr检查unsafe.Pointer转换
# 0:禁用检查
# 1:检查unsafe.Pointer转换
# 2:转换为unsafe.Pointer的对象分配到堆上
DEBUG_GCFLAGS := all=-N -l -d=checkptr=1

# 使用go tool link查看-ldflags传递给链接器的参数
# -w禁用DWARF生成
# -s禁用符号表
RELEASE_LDFLAGS := -w -s

# -m打印优化策略，编译器优化技术确定变量是否需要在堆上分配内存
ESCAPE_GCFLAGS := -m

GO_INSTALL_DIR = $(or $(shell go env GOBIN),$(shell go env GOPATH)/bin)

# 版本信息通过-ldflags -X注入到main包变量中
VERSION_LDFLAGS := -X 'main.goVersion=$(shell go version)' \
                   -X 'main.gitBranch=$(shell git symbolic-ref -q --short HEAD || git describe --tags --exact-match 2>/dev/null || echo detached)' \
                   -X 'main.gitCommitID=$(shell git rev-parse HEAD)' \
                   -X 'main.gitCommitTime=$(shell git log -1 --pretty=format:"%ci")' \
                   -X 'main.gitCommitAuthor=$(shell git log -1 --pretty=format:"%cn")'
