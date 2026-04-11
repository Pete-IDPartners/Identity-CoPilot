Pre-requisites:
Docker
Ping Identity DevOps Account


Getting started:

1. Get the current Gateway API Key from Pete (until access control is added)
2. Get an Anthropic API Key from https://platform.claude.com/settings/keys
3. Replace the placeholders in .env with the values from 1 and 2
4. docker-compose build (Important note: until access control is added, every container build has a hard coded date check so this grabs latest)
4. docker compose up -d

/workspace contains the working directory that Identity CoPilot will read and write to.

There are 11 samples in /workspace/discovery for demo purposes on how it can extract requirements from existing, adhoc sources in a structured fashion.

To be added:

- Enterprise environment deployments including Proxy configuration and Custom CA Certs
- More detailed descriptions on each of the subagents
- End to end workflow doco.

