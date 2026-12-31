FROM rockylinux:10

RUN dnf -y update && \
    dnf -y install epel-release && \
    dnf -y install vim grep iputils net-tools telnet procps-ng htop lsof curl wget tcpdump strace lrzsz && \
    dnf clean all

COPY ./build/bin/ /app/bin/
COPY ./build/conf/ /app/conf/

RUN chmod +x /app/bin/*

ENTRYPOINT ["/bin/bash", "-c", "ulimit -c unlimited && export GOTRACEBACK=crash && cd /app/bin && ./go-tool -conf /app/conf/go_tool.yaml"]
