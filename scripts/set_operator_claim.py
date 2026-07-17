"""Grant (or revoke) the operator custom claim on a Firebase account.

The operator dashboard authenticates as a real account whose ID token carries
`operator === true`. The security rules grant the privileged reads (all trips,
all KYC, all alerts) ONLY to that claim — there is no anonymous access. This
script is how an administrator mints an operator.

Usage:
    cd scripts
    # grant, creating the account if it does not exist yet:
    python set_operator_claim.py operator@janyatra.gov.np --password 'a-strong-pw'
    # grant to an existing account:
    python set_operator_claim.py operator@janyatra.gov.np
    # revoke:
    python set_operator_claim.py operator@janyatra.gov.np --revoke

The account then signs in on the dashboard with email + password. A user must
sign out and back in (or the dashboard force-refreshes the token) for a newly
granted claim to take effect.

Requires scripts/serviceAccountKey.json (same admin key the other scripts use).
"""

import argparse
import os
import sys

import firebase_admin
from firebase_admin import auth, credentials

SCRIPT_DIR = os.path.dirname(os.path.abspath(__file__))


def init():
    cred_path = os.path.join(SCRIPT_DIR, "serviceAccountKey.json")
    if not os.path.exists(cred_path):
        sys.exit(f"Missing {cred_path} - download it from the Firebase console.")
    firebase_admin.initialize_app(credentials.Certificate(cred_path))


def main():
    parser = argparse.ArgumentParser(description="Manage the operator claim.")
    parser.add_argument("email", help="operator account email")
    parser.add_argument(
        "--password",
        help="create the account with this password if it does not exist",
    )
    parser.add_argument(
        "--revoke",
        action="store_true",
        help="remove the operator claim instead of granting it",
    )
    args = parser.parse_args()

    init()

    try:
        user = auth.get_user_by_email(args.email)
    except auth.UserNotFoundError:
        if args.revoke:
            sys.exit(f"No such account: {args.email}")
        if not args.password:
            sys.exit(
                f"No account for {args.email}. Re-run with "
                f"--password '<pw>' to create it."
            )
        user = auth.create_user(email=args.email, password=args.password)
        print(f"Created account {args.email} (uid {user.uid})")

    claims = dict(user.custom_claims or {})
    if args.revoke:
        claims.pop("operator", None)
    else:
        claims["operator"] = True

    auth.set_custom_user_claims(user.uid, claims)
    # Invalidate existing sessions so the change is enforced immediately.
    auth.revoke_refresh_tokens(user.uid)

    verb = "revoked from" if args.revoke else "granted to"
    print(f"operator claim {verb} {args.email} (uid {user.uid})")
    print("Sessions revoked — sign in again on the dashboard to pick it up.")


if __name__ == "__main__":
    main()
