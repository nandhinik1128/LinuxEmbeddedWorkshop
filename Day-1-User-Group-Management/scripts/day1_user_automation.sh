
#!/bin/bash

set -uo pipefail
umask 077

if [[ $EUID -ne 0 ]]; then
    echo "ERROR: Run this script using sudo."
    exit 1
fi

CREDENTIALS="/root/day1_initial_credentials.csv"

DEPARTMENTS=(
    "developers:dev:Development"
    "testers:test:Testing"
    "devops:ops:DevOps"
    "support:sup:Support"
    "hr:hr:Human Resources"
    "finance:fin:Finance"
    "sales:sales:Sales"
    "marketing:mkt:Marketing"
    "designers:des:Design"
    "analysts:ana:Analysis"
)

groups_created=0
groups_skipped=0
users_created=0
users_skipped=0
passwords_set=0
passwords_skipped=0
failed=0

declare -A used_passwords

generate_password() {
    local raw pw attempt

    for attempt in {1..10}; do
        raw=$(openssl rand -base64 48) || return 1
        pw=$(printf '%s' "$raw" | tr -dc 'A-Za-z0-9' | cut -c1-16)

        if [[ ${#pw} -eq 16 &&
              "$pw" =~ [A-Z] &&
              "$pw" =~ [a-z] &&
              "$pw" =~ [0-9] ]] &&
              [[ -z ${used_passwords[$pw]+x} ]]; then
            used_passwords["$pw"]=1
            GENERATED_PASSWORD="$pw"
            return 0
        fi
    done

    return 1
}

if [[ ! -e "$CREDENTIALS" ]]; then
    printf 'username,password\n' > "$CREDENTIALS" || exit 1
fi

chown root:root "$CREDENTIALS" || exit 1
chmod 600 "$CREDENTIALS" || exit 1

echo "=== TASK 1: GROUP MANAGEMENT ==="

for entry in "${DEPARTMENTS[@]}"; do
    IFS=: read -r group prefix department <<< "$entry"

    if getent group "$group" >/dev/null; then
        ((groups_skipped++))
    elif groupadd "$group"; then
        ((groups_created++))
        echo "[OK] Group created: $group"
    else
        ((failed++))
        echo "[FAIL] Group: $group"
    fi
done

echo "=== TASK 2: USER MANAGEMENT ==="

for entry in "${DEPARTMENTS[@]}"; do
    IFS=: read -r group prefix department <<< "$entry"

    if ! getent group "$group" >/dev/null; then
        echo "[FAIL] Missing group: $group"
        ((failed++))
        continue
    fi

    for i in {01..10}; do
        user="${prefix}${i}"

        if getent passwd "$user" >/dev/null; then
            ((users_skipped++))
        elif useradd -m -s /bin/bash -g "$group" -c "$department" "$user"; then
            ((users_created++))
            echo "[OK] User created: $user"
        else
            ((failed++))
            echo "[FAIL] User creation: $user"
            continue
        fi

        status=$(passwd -S "$user" | awk '{print $2}') || status="ERROR"

        if [[ "$status" == "P" ]]; then
            ((passwords_skipped++))
            continue
        elif [[ "$status" != "L" && "$status" != "NP" ]]; then
            ((failed++))
            echo "[FAIL] Password status: $user"
            continue
        fi

        if ! generate_password; then
            ((failed++))
            echo "[FAIL] Password generation: $user"
            continue
        fi

        password="$GENERATED_PASSWORD"

        if printf '%s:%s\n' "$user" "$password" | chpasswd; then
            printf '%s,%s\n' "$user" "$password" >> "$CREDENTIALS"
            unset password GENERATED_PASSWORD
            ((passwords_set++))
        else
            unset password GENERATED_PASSWORD
            ((failed++))
            echo "[FAIL] Password setup: $user"
            continue
        fi

        if ! chage -d 0 "$user"; then
            ((failed++))
            echo "[FAIL] Password expiry: $user"
        else
            echo "[OK] Password configured: $user"
        fi
    done
done

chmod 600 "$CREDENTIALS"
chown root:root "$CREDENTIALS"

echo
echo "========== SUMMARY =========="
echo "Groups created: $groups_created"
echo "Groups skipped: $groups_skipped"
echo "Users created: $users_created"
echo "Users skipped: $users_skipped"
echo "Passwords set: $passwords_set"
echo "Passwords skipped: $passwords_skipped"
echo "Failed: $failed"
echo "Credentials: $CREDENTIALS"
echo "Permissions: 600"
echo "=============================="

if (( failed == 0 )); then
    echo "RESULT: SUCCESS"
    exit 0
else
    echo "RESULT: COMPLETED WITH ERRORS"
    exit 1
fi

