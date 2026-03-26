Authentik Identity Provider
===========================

This `docker-compose.yml` file runs an Authentik server.

## Installation

[Authentik Installation Instructions](https://docs.goauthentik.io/install-config/install/docker-compose/) using docker-compose.

### Environment Variables (`.env` File)

The [make-env.sh](./make-env.sh) script creates a `.env` file and explains some of the variables.  The Authentik documentation provides more detail.


### Ports

Default Authentik internal listening ports are 9000 and 9443.
Optionally specify ports in `.env`:

```
COMPOSE_PORT_HTTP=80
COMPOSE_PORT_HTTPS=443
```

[Email Configuration](https://docs.goauthentik.io/install-config/email/) 
and [Google SMTP Relay Configuration][#google-smtp-relay].

[google-smtp-relay]: https://docs.goauthentik.io/install-config/email/#google-workspace-smtp-relay-configuration

```
# SMTP Host Emails are sent to
AUTHENTIK_EMAIL__HOST=smtp-relay.gmail.com
AUTHENTIK_EMAIL__PORT=587
# Optionally authenticate (don't add quotation marks to your password)
#AUTHENTIK_EMAIL__USERNAME=
#AUTHENTIK_EMAIL__PASSWORD=
# Use StartTLS or SSL
AUTHENTIK_EMAIL__USE_TLS=tls
AUTHENTIK_EMAIL__USE_SSL=false
AUTHENTIK_EMAIL__TIMEOUT=30
# Email address authentik will send from, should have a correct @domain
AUTHENTIK_EMAIL__FROM=authentik@localhost
```

## Configuration

After starting the docker container (`docker compose up`)
you need to login to the Authentik UI and configure these:

1. Select an **Authorization Flow** for logins.
2. Set the **External Host** - a URL or IP address of your reverse proxy or Gateway, e.g. Nginx.
   - **Important:** The External Host must match the host name that Nginx (proxy) passes to Authentik, **including port number**.  
   - The External Host name should be the name and port that users enter to access your app.
3. Select mode "**Forward auth** (single application)".

## First-time Login to Authentik Console

To set credentials, navigate to a specific hidden path:

```
http://<your-host-ip>:9000/if/flow/initial-setup/
```

- Username: `akadmin` is the default superuser name (not used)
- Password: you will be prompted to create a password (authentik@$host)
- Email: you will be asked to provide an email for the admin account

## Other ways to set an Admin Password

1.  Change password using `ak` command inside container:
    ```
    docker compose exec server ak changepassword akadmin
    ```

2.  Automatically set admin password when container starts using `.env` variables:

    ```
    AUTHENTIK_BOOTSTRAP_PASSWORD=YourSecurePassword
    AUTHENTIK_BOOTSTRAP_EMAIL=admin@example.com
    ```

## Configuration Notes

Create a "**Proxy Provider**" for the Todo application.

In the Proxy Provider settings, choose:

- Authorization flow: `default-provider-authorization-implicit-consent`
- Provder Type: `Forward Auth (single application)`
- External Host: `http://todo.localhost` (the URL that Nginx proxies)`. 
  - **Include the port number** if client specifies it.

To enable username-password authentication: 

- expand the "**Advanced Protocol Settings**" 
- select **`default-authentication-flow`** (add to right side)
- add local users under Directory -> Users

### Linking a Provider to an Application

In current version of Authentik you create a Provider and an Application together, but you can also create or modify the Application and Provider settings separately.

* Select "Applications -> Applications"

### Link an Application to an Outpost

Authentik needs to know what application(s) an "Outpost" should authenticate for.

* Select "Applications -> Outpost"
* Edit the default embedded outpost (don't create a new one)
* Add your Application to the outpost

Do not create a new outpost.

### Test

```shell
http://127.0.0.1:9000/outpost.goauthentik.io/ping
```

Should return 200 or 204. If authentik is running on a different host, enter that host name.

## Authentication Flow

1. User enters into browser the URL of your application. This URL is handled by Nginx acting as a proxy provider.
2. An Nginx "Location" configuration (e.g. 'location /api/todo/') sees that authentication is required and asks Authentik if user is authenticated.  The request includes a session cookie (from the user's request) for this.
3. If Authentik returns 401 then Nginx will redirect user to Authentik to login, with a callback URL. (This callback may be configured in Authentik for this application.)
4. After authenticating, user is redirected back to application (Nginx proxy) with a session cookie.
5. **Acquire JWT Token**: Nginx contacts Authentik with the session cookie. Authentik returns a JWT in a header `X-Authentik-Jwt`.
6. Nginx forwards request to backend server, with JWT in the `Authorization` header.

In this flow, the JWT is never given to the user's browser.
That is considered a more secure configuration (don't trust JWT from the user) but means the Auth server must store JWT's for client sessions.

## How to Configure Authentik to provide a JWT

In the Authentik admin UI:

1. Navigate to Applications -> Providers
2. Edit your Proxy Provider.
3. Under "Advanced Protocol Settings" (lower part of page), 
   - find **Token Validity** and ensure that it is set, e.g. `days=1` or `hours=12`.
   - verify that a **Certificate** is enabled for sigining the JWT.
   - the default cert is "Authentik Self-signed Cert" (does this work?)

## To Do

1. Add our own cert to Authentik

2. Customize the "sub" in the JWT to be user's identity in the application.

3. Add OAuth backend provider(s)
