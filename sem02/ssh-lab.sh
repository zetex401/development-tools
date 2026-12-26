#!/usr/bin/env bash
# Только в отдельном сетевом пространстве с пустым домашним каталогом.
set -eu
[[ $EUID == 1000 && $HOME == /home/student && ! -e $HOME/.ssh ]]
[[ $(findmnt -n -o FSTYPE -M "$HOME") == tmpfs ]]
cd "$HOME"
export PATH=/opt/usr/bin:/usr/bin:/bin
export LD_LIBRARY_PATH=/opt/usr/lib/x86_64-linux-gnu
export LANG=C.UTF-8
mkdir -m 700 .ssh
mkdir web
echo 'Семинар 2: туннель работает' > web/index.html
for key in host bootstrap id_ed25519; do
    ssh-keygen -q -a 100 -t ed25519 -N '' -f ".ssh/$key"
done
cp .ssh/bootstrap.pub .ssh/authorized_keys
echo "[127.0.0.1]:2222 $(cat .ssh/host.pub)" >.ssh/known_hosts
cat >.ssh/config <<'EOF'
Host vm
    HostName 127.0.0.1
    Port 2222
    User student
    IdentityFile ~/.ssh/id_ed25519
    IdentitiesOnly yes
    LocalForward 9999 localhost:8888
    ExitOnForwardFailure yes
EOF
cat >server.conf <<EOF
ListenAddress 127.0.0.1
Port 2222
HostKey $HOME/.ssh/host
PidFile $HOME/server.pid
AuthorizedKeysFile .ssh/authorized_keys
AllowUsers student
PasswordAuthentication no
PermitRootLogin no
KbdInteractiveAuthentication no
EOF
start() {
    /opt/usr/sbin/sshd -D -f "$HOME/server.conf" -E "$HOME/sshd.log" &
    server=$!
    sleep 0.4
    kill -0 "$server" || { cat sshd.log; exit 1; }
}
start
ssh-copy-id -f -i .ssh/id_ed25519.pub -o IdentityFile="$HOME/.ssh/bootstrap" -o ClearAllForwardings=yes vm
grep -Fxq -f .ssh/id_ed25519.pub .ssh/authorized_keys
tail -n 1 .ssh/authorized_keys >.ssh/new
mv .ssh/new .ssh/authorized_keys
cmp .ssh/id_ed25519.pub .ssh/authorized_keys
kill "$server"
wait "$server" || true
start
grep -E 'PasswordAuthentication|PermitRootLogin' server.conf
ssh -o BatchMode=yes vm 'echo "После перезапуска: $(whoami)"'
python3 -m http.server 8888 --bind 127.0.0.1 --directory web >http.log 2>&1 &
web=$!
sleep 0.4
ssh -M -S "$HOME/control" -fN vm
curl -fsS --max-time 6 http://127.0.0.1:9999/
ssh -S "$HOME/control" -O exit vm
kill "$web"
tmux -L lab -f /dev/null new-session -d -s test "mosh --ssh='ssh -o ClearAllForwardings=yes' --server='env LD_LIBRARY_PATH=/opt/usr/lib/x86_64-linux-gnu /opt/usr/bin/mosh-server' vm -- bash --norc"
sleep 2
tmux -L lab send-keys -t test 'echo BEFORE-$$' Enter
sleep 1
tmux -L lab capture-pane -pt test | sed '/^$/d'
touch ready
until [[ -e restored ]]; do sleep 0.2; done
tmux -L lab send-keys -t test 'echo AFTER-$$' Enter
sleep 3
tmux -L lab capture-pane -pt test | sed '/^$/d'
tmux -L lab kill-server
kill "$server"
