# Generate a .env file containing credentials
# for Postgres (used by Authentik) and Authentik itself.
# The .env file must not already exist.

if [ -f .env ]; then
	echo ".env file already exists. Rename it to create a new one."
	exit 1
fi

# The Secret Key for Authentik's internal encryption
echo "AUTHENTIK_SECRET_KEY=$(openssl rand -base64 36)" > .env
# Database credentials for Postgres database
echo "# Database credentials for Postgres database" >> .env
echo "PG_USER=authentik" >> .env
echo "PG_DB=authentik" >> .env
echo "PG_PASS=$(openssl rand -base64 36)" >> .env
echo "# This is used internally by Authentik" >> .env
echo "AUTHENTIK_POSTGRESQL__PASSWORD=\$PG_PASS" >> .env
echo "# Enable Error Reporting (optional)" >> .env
echo "AUTHENTIK_ERROR_REPORTING__ENABLED=true" >> .env

