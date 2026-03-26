# Send a test request to "logout" by invalidating the session.
# You need the session cookie to do this.
# Authentication:
# Authenticate using a "local user" account and send username and password using Basic Auth.

AUTH_COOKIE="authentik_proxy_d11ca978=authentik_proxy_session_51b9cd44-4c14-4c3b-8d68-7cba1e1a31d2"

echo "Send logout request"

# Logout returns an HTML page, so redirect it (-o) to a file or /dev/null
curl -s -o logout.html -D - "http://localhost:9000/if/flow/default-invalidation-flow/" \
	 -H "Cookie: $AUTH_COOKIE"


#	 -H "Cookie: authentik_session=$AUTH_COOKIE"

