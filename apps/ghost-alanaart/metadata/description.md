# Ghost for Alana Art

Install Ghost, MySQL 8.4 and the official ghst MCP server together. Runtipi routes web traffic to Ghost. Only clients on the shared Runtipi Docker network can reach the MCP server through its service name.

## First launch

1. Save a unique, random MCP bearer token in your password manager and enter it in the install form. A 64-character hexadecimal string works well. Configure SMTP for staff verification emails, password resets and member sign-in.
2. Keep the site restricted to trusted users until you have claimed the owner account. Open Ghost at `/ghost/` and finish the standard setup. If you change the domain or enable HTTPS later, update the app in Runtipi so both services receive the new URL.
3. The app links the owner's Ghost staff token automatically. On first launch the MCP service downloads ghst 0.23.0 from npm. It waits for the owner account before listening.

## Connect an MCP client

Use Streamable HTTP with the URL `http://ghost-alanaart-mcp:3100/mcp` and the header `Authorization: Bearer <your MCP bearer token>`. The client must share Runtipi's main Docker network. Verify the connection with `ghost_post_list`.

**Treat the bearer token like an owner password.** All tool groups are enabled, including publishing and deletion. The app does not publish a host port or a public route for MCP. Connect only trusted clients. To revoke client access, change the bearer token in Runtipi and recreate the app containers.

## Maintenance

- After rotating the owner staff token in Ghost or transferring ownership, restart the app so the link refreshes. The app reuses the current owner's staff key or creates one if missing.
- Back up the whole app data directory with the app stopped. Protect the backup and Runtipi environment as secrets. Ghost content lives in `content`, MySQL in `data/db`, the private staff credential in `data/link` and the cached CLI in `data/ghst`.
- The automatic link uses Ghost's internal bootstrap and staff key models. Test owner setup and MCP reads and writes on a disposable instance before updating the pinned versions.
