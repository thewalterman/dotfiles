function fkube
    argparse d -- $argv; or return 1

    if test -z "$argv[1]"
        echo "Use: fkube [-d] <host>"
        return 1
    end

    set -l host $argv[1]
    set -l dir /tmp/kubeconfig
    set -l file $dir/$host

    if not test -f $file
        mkdir -p $dir
        set -l user (ssh -G $host | awk '$1 == "user" { print $2 }')
        set -l sudo
        test "$user" != root; and set sudo sudo -n
        ssh $host $sudo cat /etc/rancher/k3s/k3s.yaml >$file
        or begin
            rm -f $file
            return 1
        end
        chmod 600 $file
        set -l server (ssh -G $host | awk '$1 == "hostname" { print $2 }')
        sed -i -e "s/default/$host/g" -e "s/127\.0\.0\.1/$server/" $file
    end

    set -q _flag_d; and return

    env KUBECONFIG=$file k9s -A
end

# Autocomplete
function __fish_complete_fkube
    awk 'tolower($1) == "host" { for (i = 2; i <= NF; i++) if ($i !~ /[*?!]/) print $i }' $HOME/.ssh/config
end

complete -f -c fkube -a "(__fish_complete_fkube)"
complete -f -c fkube -s d -d "Download kubeconfig only, don't launch k9s"
