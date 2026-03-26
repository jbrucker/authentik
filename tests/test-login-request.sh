# Send a test authentication request to Authentik.
# This is exactly the same as what the proxy (Nginx) would send.
# Authentication:
# Use a "local user" account and send username and password using Basic Auth.

USERNAME_PASSWORD="sally:hackme2"
APPLICATION_URL="http://todo.localhost/"

# send username:password as -u option in curl
curl -i -X GET http://localhost:9000/ \
	-u $USERNAME_PASSWORD \
	-H "X-Original-URL: $APPLICATION_URL"

exit 0

# if any special characters then send as "Basic" auth header

BASIC_CREDENTIALS="$(echo -n $USERNAME_PASSWORD | base64)"


if [ -n "$BASIC_CREDENTIALS" ]; then
	# send Authenticatoin header
	curl -i -X GET http://localhost:9000/ \
		-H "Authorization: Basic $BASIC_CREDENTIALS" \
		-H "X-Original-URL: $APPLICATION_URL"
fi



