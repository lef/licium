#!/bin/sh

set -eu

validate_name()
{
    case $1 in
        ''|*[!A-Za-z0-9._-]*)
            echo "invalid backend name" >&2
            exit 2
            ;;
    esac
}

initialize()
{
    store=$1
    initial=$2
    mkdir -p "$store/objects" "$store/refs"
    if ! test -f "$store/refs/current"
    then
        temporary=$store/refs/.current-$$
        printf '%s' "$initial" > "$temporary"
        if ! ln "$temporary" "$store/refs/current" 2>/dev/null
        then
            test -f "$store/refs/current"
        fi
        rm -f "$temporary"
    fi
}

put_if_absent()
{
    store=$1
    key=$2
    bytes=$3
    validate_name "$key"
    temporary=$store/objects/.object-$$
    target=$store/objects/$key
    printf '%s' "$bytes" > "$temporary"
    if ln "$temporary" "$target" 2>/dev/null
    then
        result=inserted
        detail=$bytes
    else
        detail=$(sed -n '1p' "$target")
        if cmp -s "$temporary" "$target"
        then
            result=existing-same
        else
            result=collision
        fi
    fi
    rm -f "$temporary"
    printf '%s\t%s\n' "$result" "$detail"
}

get_object()
{
    store=$1
    key=$2
    validate_name "$key"
    target=$store/objects/$key
    if test -f "$target"
    then
        printf 'found\t'
        sed -n '1p' "$target"
    else
        printf 'missing\t-\n'
    fi
}

scan_prefix()
{
    store=$1
    prefix=$2
    validate_name "$prefix"
    count=0
    for candidate in "$store/objects"/"$prefix"*
    do
        if test -f "$candidate"
        then
            count=$((count + 1))
        fi
    done
    printf 'found\t%s\n' "$count"
}

compare_exchange()
{
    store=$1
    ref_name=$2
    expected=$3
    new=$4
    validate_name "$ref_name"
    ref=$store/refs/$ref_name
    lock=$store/refs/.$ref_name.lock
    if ! mkdir "$lock" 2>/dev/null
    then
        echo "reference busy" >&2
        exit 3
    fi
    trap 'rm -rf "$lock"' 0 1 2 3 15

    if test -f "$ref"
    then
        current=$(sed -n '1p' "$ref")
    else
        current=-
    fi

    if test "$current" = "$new"
    then
        result=already-current
    elif test "$current" != "$expected"
    then
        result=stale-current
    else
        temporary=$store/refs/.$ref_name-$$
        printf '%s' "$new" > "$temporary"
        mv "$temporary" "$ref"
        current=$new
        result=published
    fi

    rm -rf "$lock"
    trap - 0 1 2 3 15
    printf '%s\t%s\n' "$result" "$current"
}

if test "$#" -lt 1
then
    echo "operation required" >&2
    exit 2
fi

operation=$1
shift
case $operation in
    init)
        test "$#" -eq 2
        initialize "$1" "$2"
        ;;
    put)
        test "$#" -eq 3
        put_if_absent "$1" "$2" "$3"
        ;;
    get)
        test "$#" -eq 2
        get_object "$1" "$2"
        ;;
    scan-prefix)
        test "$#" -eq 2
        scan_prefix "$1" "$2"
        ;;
    compare-exchange)
        test "$#" -eq 4
        compare_exchange "$1" "$2" "$3" "$4"
        ;;
    *)
        echo "unknown operation" >&2
        exit 2
        ;;
esac
