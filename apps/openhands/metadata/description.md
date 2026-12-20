# OpenHands Agent Canvas

OpenHands Agent Canvas is a self-hosted interface for working with coding agents and project repositories. Its settings, conversations, and credentials are stored persistently, and the agent can access projects under `/projects`.

## Connecting a Forgejo repository

Create a Forgejo account and a repository access token with only the repository permissions needed for your work. Clone the repository into the app's persistent `projects` folder, then open that project in Agent Canvas. Use the HTTPS clone URL at `https://git.rasies.com/<owner>/<repository>.git`; for a private repository, provide the token only through the application's supported credential settings or a secure Git credential helper. Do not put a token in the clone URL or task prompt.

This package keeps the Agent Canvas web app private in Runtipi and does not mount the Docker socket or run the container as privileged. Agents can edit, commit, and push files in the checked-out project, but cannot launch Docker containers from their workspace.

## Model setup

Configure the model provider and API key in Agent Canvas settings before starting a task. The Forgejo repository connection is ordinary Git access; it does not use GitHub OAuth or automatically create pull requests.

Keep the persistent app data and project directory in backups. Treat repositories and model credentials exposed to an agent as accessible to its tools during a task.
