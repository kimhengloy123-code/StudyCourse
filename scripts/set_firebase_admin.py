import os
import sys

import firebase_admin
from firebase_admin import auth


def main():
    if len(sys.argv) != 2:
        raise SystemExit("Usage: python3 scripts/set_firebase_admin.py ADMIN_EMAIL")
    project_id = os.environ.get("FIREBASE_PROJECT_ID")
    if not project_id:
        raise SystemExit("Set FIREBASE_PROJECT_ID before running this command.")

    app = firebase_admin.initialize_app(options={"projectId": project_id})
    try:
        user = auth.get_user_by_email(sys.argv[1], app=app)
    except auth.UserNotFoundError as error:
        raise SystemExit(f"No Firebase user exists for {sys.argv[1]}.") from error

    claims = dict(user.custom_claims or {})
    claims["admin"] = True
    auth.set_custom_user_claims(user.uid, claims, app=app)
    auth.revoke_refresh_tokens(user.uid, app=app)
    print(f"Granted the admin role to {user.email}. Sign in again to refresh the role.")


if __name__ == "__main__":
    main()
