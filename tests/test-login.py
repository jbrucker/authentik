"""
Test username - password authentication in Authentik.

Requires: requests package
"""
import requests

# Authentik URL
BASE_URL = "https://localhost:9000"

# The 'default-authentication-flow' slug might vary based on your setup
FLOW_URL = f"{BASE_URL}/api/v3/flows/executor/default-authentication-flow/"

session = requests.Session()

# 1. Start the flow to get necessary state/cookies
response1 = session.get(FLOW_URL)

# 2. Post the credentials (JSON body, not Basic Auth header)
auth_data = {
    "component": "ak-stage-user-login",
    "username": "sally"
    "password": "hackme2",
}
response = session.post(FLOW_URL, json=auth_data)

for header in respoonse.headers:

# 3. Your session object now holds the 'authentik_session' cookie.
# To logout:
#logout_res = session.get(f"{BASE_URL}/outpost.goauthentik.io/logout")
