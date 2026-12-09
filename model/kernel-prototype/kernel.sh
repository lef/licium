#!/bin/sh

set -eu

root=$(CDPATH= cd "$(dirname "$0")" && pwd)

die()
{
    echo "kernel: $*" >&2
    exit 2
}

token()
{
    case ${1-} in
        ''|*[!A-Za-z0-9._:-]*) die "unsafe or empty token: ${1-}" ;;
    esac
}

require_db()
{
    test -f "$1" || die "repository not found: $1"
}

run_sql()
{
    db=$1
    sql=$2
    {
        echo '.timeout 5000'
        echo 'PRAGMA foreign_keys=ON;'
        echo "$sql"
    } | sqlite3 -batch -bail -noheader -tabs "$db"
}

layout_of()
{
    run_sql "$1" "SELECT value FROM repository_meta WHERE key='layout';"
}

test $# -ge 1 || die 'operation required'
operation=$1
shift

case $operation in
    init)
        test $# -eq 2 || die 'usage: init DB normalized|packed'
        db=$1
        layout=$2
        test ! -e "$db" || die "repository already exists: $db"
        case $layout in
            normalized|packed) ;;
            *) die "unsupported layout: $layout" ;;
        esac
        sqlite3 -batch -bail "$db" <"$root/schema-$layout.sql" >/dev/null
        ;;

    put-bare)
        test $# -eq 5 || die 'usage: put-bare DB OBJECT REPRESENTATION ID VALUE'
        db=$1; object=$2; representation=$3; id=$4; value=$5
        require_db "$db"; token "$object"; token "$representation"; token "$id"; token "$value"
        layout=$(layout_of "$db")
        if test "$layout" = packed
        then
            run_sql "$db" "BEGIN IMMEDIATE;
INSERT INTO loose_object VALUES ('$object','$representation','bare','-','$id','$value');
COMMIT;"
        else
            run_sql "$db" "BEGIN IMMEDIATE;
INSERT INTO object VALUES ('$object','$representation','bare');
INSERT INTO bare_payload VALUES ('$object','$id','$value');
COMMIT;"
        fi
        ;;

    put-occurrence)
        test $# -eq 6 || die 'usage: put-occurrence DB OBJECT REPRESENTATION OCCURRENCE ID VALUE'
        db=$1; object=$2; representation=$3; occurrence=$4; id=$5; value=$6
        require_db "$db"; token "$object"; token "$representation"; token "$occurrence"; token "$id"; token "$value"
        layout=$(layout_of "$db")
        if test "$layout" = packed
        then
            run_sql "$db" "BEGIN IMMEDIATE;
INSERT INTO loose_object VALUES ('$object','$representation','occurrence','$occurrence','$id','$value');
COMMIT;"
        else
            run_sql "$db" "BEGIN IMMEDIATE;
INSERT INTO object VALUES ('$object','$representation','occurrence');
INSERT INTO occurrence_payload VALUES ('$object','$occurrence','$id','$value');
COMMIT;"
        fi
        ;;

    create-root)
        test $# -ge 3 || die 'usage: create-root DB ROOT OBJECT...'
        db=$1; root_id=$2
        shift 2
        require_db "$db"; token "$root_id"
        layout=$(layout_of "$db")
        sql="BEGIN IMMEDIATE;
INSERT INTO root VALUES ('$root_id');"
        if test "${LICIUM_FAIL_AFTER_ROOT:-0}" = 1
        then
            sql="$sql
SELECT * FROM licium_injected_failure;"
        fi
        if test "$layout" = packed
        then
            pack_id=pack-$root_id
            sql="$sql
INSERT INTO pack VALUES ('$pack_id');"
        fi
        ordinal=0
        for object
        do
            token "$object"
            ordinal=$((ordinal + 1))
            if test "$layout" = packed
            then
                sql="$sql
INSERT INTO pack_member
SELECT '$pack_id',$ordinal,object_id,exact_representation,kind,occurrence_id,id,value
FROM loose_object WHERE object_id='$object';"
            else
                sql="$sql
INSERT INTO root_object VALUES ('$root_id','$object',$ordinal);"
            fi
        done
        if test "$layout" = packed
        then
            sql="$sql
CREATE TEMP TABLE root_complete(ok INTEGER CHECK (ok=1));
INSERT INTO root_complete
SELECT CASE COUNT(*) WHEN $ordinal THEN 1 ELSE 0 END
FROM pack_member WHERE pack_id='$pack_id';
INSERT INTO root_pack VALUES ('$root_id','$pack_id');"
        fi
        sql="$sql
COMMIT;"
        run_sql "$db" "$sql"
        ;;

    bootstrap-current)
        test $# -eq 3 || die 'usage: bootstrap-current DB SCOPE ROOT'
        db=$1; scope=$2; root_id=$3
        require_db "$db"; token "$scope"; token "$root_id"
        run_sql "$db" "BEGIN IMMEDIATE;
INSERT INTO current_root VALUES ('$scope','$root_id');
COMMIT;"
        ;;

    link-root)
        test $# -eq 4 || die 'usage: link-root DB CHILD PARENT dependency|provenance'
        db=$1; child=$2; parent=$3; edge_kind=$4
        require_db "$db"; token "$child"; token "$parent"; token "$edge_kind"
        case $edge_kind in dependency|provenance) ;; *) die "unsupported edge kind: $edge_kind" ;; esac
        run_sql "$db" "INSERT INTO root_edge VALUES ('$child','$parent','$edge_kind');"
        ;;

    publish-attempt)
        test $# -eq 5 || die 'usage: publish-attempt DB SCOPE EXPECTED NEW ATTEMPT'
        db=$1; scope=$2; expected=$3; new=$4; attempt=$5
        require_db "$db"; token "$scope"; token "$expected"; token "$new"; token "$attempt"
        sql="BEGIN IMMEDIATE;
CREATE TEMP TABLE publication_result(result TEXT,actual_root TEXT);
UPDATE current_root SET root_id='$new' WHERE scope='$scope' AND root_id='$expected';"
        if test "${LICIUM_FAIL_AFTER_PUBLISH_UPDATE:-0}" = 1
        then
            sql="$sql
SELECT * FROM licium_injected_failure;"
        fi
        sql="$sql
INSERT INTO publication_result
SELECT CASE changes() WHEN 1 THEN 'published' ELSE 'stale-expected' END,
       (SELECT root_id FROM current_root WHERE scope='$scope');
INSERT INTO publication_event
SELECT '$attempt','$scope','$expected','$new',result,actual_root FROM publication_result;
SELECT result,actual_root FROM publication_result ORDER BY result,actual_root;
COMMIT;"
        run_sql "$db" "$sql"
        ;;

    pin)
        test $# -eq 3 || die 'usage: pin DB PIN ROOT'
        db=$1; pin_name=$2; root_id=$3
        require_db "$db"; token "$pin_name"; token "$root_id"
        run_sql "$db" "BEGIN IMMEDIATE;
INSERT INTO retention_pin VALUES ('$pin_name','$root_id');
INSERT INTO retention_event(action,pin_name,root_id) VALUES ('pin','$pin_name','$root_id');
COMMIT;"
        ;;

    forget)
        test $# -eq 2 || die 'usage: forget DB PIN'
        db=$1; pin_name=$2
        require_db "$db"; token "$pin_name"
        run_sql "$db" "BEGIN IMMEDIATE;
INSERT INTO retention_event(action,pin_name,root_id)
SELECT 'forget',pin_name,root_id FROM retention_pin WHERE pin_name='$pin_name';
DELETE FROM retention_pin WHERE pin_name='$pin_name';
COMMIT;"
        ;;

    gc-dry-run)
        test $# -eq 1 || die 'usage: gc-dry-run DB'
        db=$1
        require_db "$db"
        layout=$(layout_of "$db")
        if test "$layout" = packed
        then
            run_sql "$db" "WITH unreachable_root(root_id) AS (
    SELECT root_id FROM root EXCEPT SELECT root_id FROM retained_root
), unreachable_object(object_id) AS (
    SELECT o.object_id FROM loose_object o
    WHERE NOT EXISTS (
        SELECT 1 FROM pack_member m
        JOIN root_pack rp USING(pack_id)
        JOIN retained_root p USING(root_id)
        WHERE m.object_id=o.object_id
    )
)
SELECT 'object',object_id FROM unreachable_object
UNION ALL
SELECT 'root',root_id FROM unreachable_root
ORDER BY 1,2;"
        else
            run_sql "$db" "WITH unreachable_root(root_id) AS (
    SELECT root_id FROM root EXCEPT SELECT root_id FROM retained_root
), unreachable_object(object_id) AS (
    SELECT o.object_id FROM object o
    WHERE NOT EXISTS (
        SELECT 1 FROM root_object ro JOIN retained_root p USING(root_id)
        WHERE ro.object_id=o.object_id
    )
)
SELECT 'object',object_id FROM unreachable_object
UNION ALL
SELECT 'root',root_id FROM unreachable_root
ORDER BY 1,2;"
        fi
        ;;

    gc-apply)
        test $# -eq 2 || die 'usage: gc-apply DB RUN'
        db=$1; run_id=$2
        require_db "$db"; token "$run_id"
        layout=$(layout_of "$db")
        if test "$layout" = packed
        then
            run_sql "$db" "BEGIN IMMEDIATE;
CREATE TEMP TABLE protected_root(root_id TEXT PRIMARY KEY);
INSERT INTO protected_root SELECT root_id FROM retained_root;
CREATE TEMP TABLE unreachable_root(root_id TEXT PRIMARY KEY);
INSERT INTO unreachable_root SELECT root_id FROM root EXCEPT SELECT root_id FROM protected_root;
CREATE TEMP TABLE unreachable_object(object_id TEXT PRIMARY KEY);
INSERT INTO unreachable_object
SELECT o.object_id FROM loose_object o
WHERE NOT EXISTS (
    SELECT 1 FROM pack_member m
    JOIN root_pack rp USING(pack_id)
    JOIN protected_root p USING(root_id)
    WHERE m.object_id=o.object_id
);
CREATE TEMP TABLE unreachable_pack(pack_id TEXT PRIMARY KEY);
INSERT INTO unreachable_pack SELECT pack_id FROM root_pack JOIN unreachable_root USING(root_id);
INSERT INTO gc_run
SELECT '$run_id','$layout',(SELECT COUNT(*) FROM unreachable_root),(SELECT COUNT(*) FROM unreachable_object);
INSERT INTO gc_deletion SELECT '$run_id','root',root_id FROM unreachable_root;
INSERT INTO gc_deletion SELECT '$run_id','object',object_id FROM unreachable_object;
DELETE FROM pack_member WHERE pack_id IN (SELECT pack_id FROM unreachable_pack);
DELETE FROM root_pack WHERE root_id IN (SELECT root_id FROM unreachable_root);
DELETE FROM pack WHERE pack_id IN (SELECT pack_id FROM unreachable_pack);
DELETE FROM root_edge WHERE child_root IN (SELECT root_id FROM unreachable_root) OR parent_root IN (SELECT root_id FROM unreachable_root);
DELETE FROM root WHERE root_id IN (SELECT root_id FROM unreachable_root);
DELETE FROM loose_object WHERE object_id IN (SELECT object_id FROM unreachable_object);
COMMIT;"
        else
            run_sql "$db" "BEGIN IMMEDIATE;
CREATE TEMP TABLE protected_root(root_id TEXT PRIMARY KEY);
INSERT INTO protected_root SELECT root_id FROM retained_root;
CREATE TEMP TABLE unreachable_root(root_id TEXT PRIMARY KEY);
INSERT INTO unreachable_root SELECT root_id FROM root EXCEPT SELECT root_id FROM protected_root;
CREATE TEMP TABLE unreachable_object(object_id TEXT PRIMARY KEY);
INSERT INTO unreachable_object
SELECT o.object_id FROM object o
WHERE NOT EXISTS (
    SELECT 1 FROM root_object ro JOIN protected_root p USING(root_id)
    WHERE ro.object_id=o.object_id
);
INSERT INTO gc_run
SELECT '$run_id','$layout',(SELECT COUNT(*) FROM unreachable_root),(SELECT COUNT(*) FROM unreachable_object);
INSERT INTO gc_deletion SELECT '$run_id','root',root_id FROM unreachable_root;
INSERT INTO gc_deletion SELECT '$run_id','object',object_id FROM unreachable_object;
DELETE FROM root_object WHERE root_id IN (SELECT root_id FROM unreachable_root);
DELETE FROM root_edge WHERE child_root IN (SELECT root_id FROM unreachable_root) OR parent_root IN (SELECT root_id FROM unreachable_root);
DELETE FROM root WHERE root_id IN (SELECT root_id FROM unreachable_root);
DELETE FROM bare_payload WHERE object_id IN (SELECT object_id FROM unreachable_object);
DELETE FROM occurrence_payload WHERE object_id IN (SELECT object_id FROM unreachable_object);
DELETE FROM retraction_payload WHERE object_id IN (SELECT object_id FROM unreachable_object);
DELETE FROM object WHERE object_id IN (SELECT object_id FROM unreachable_object);
COMMIT;"
        fi
        ;;

    backup)
        test $# -eq 3 || die 'usage: backup DB DESTINATION BACKUP'
        db=$1; destination=$2; backup_id=$3
        require_db "$db"; token "$backup_id"
        test ! -e "$destination" || die "backup destination exists: $destination"
        case $destination in
            *"'"*) die 'backup destination contains unsupported quote' ;;
        esac
        layout=$(layout_of "$db")
        run_sql "$db" "INSERT INTO backup_event
SELECT '$backup_id','$layout',(SELECT root_id FROM current_root ORDER BY scope LIMIT 1),'pending';"
        set +e
        {
            echo '.timeout 5000'
            printf ".backup '%s'\n" "$destination"
        } | sqlite3 -batch -bail "$db"
        backup_status=$?
        set -e
        if test "$backup_status" -eq 0
        then
            run_sql "$db" "UPDATE backup_event SET status='succeeded' WHERE backup_id='$backup_id';"
        else
            run_sql "$db" "UPDATE backup_event SET status='failed' WHERE backup_id='$backup_id';"
            exit "$backup_status"
        fi
        ;;

    current)
        test $# -eq 2 || die 'usage: current DB SCOPE'
        db=$1; scope=$2
        require_db "$db"; token "$scope"
        run_sql "$db" "SELECT scope,root_id FROM current_root WHERE scope='$scope' ORDER BY scope;"
        ;;

    resolve-current)
        test $# -eq 2 || die 'usage: resolve-current DB SCOPE'
        db=$1; scope=$2
        require_db "$db"; token "$scope"
        run_sql "$db" "SELECT f.kind,f.occurrence_id,f.id,f.value
FROM current_root c
JOIN resolved_root_fact f ON f.root_id=c.root_id
WHERE c.scope='$scope'
ORDER BY f.kind,f.occurrence_id,f.id,f.value;"
        ;;

    resolve-root)
        test $# -eq 2 || die 'usage: resolve-root DB ROOT'
        db=$1; root_id=$2
        require_db "$db"; token "$root_id"
        run_sql "$db" "SELECT kind,occurrence_id,id,value
FROM resolved_root_fact
WHERE root_id='$root_id'
ORDER BY kind,occurrence_id,id,value;"
        ;;

    *) die "unknown operation: $operation" ;;
esac
