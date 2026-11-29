# WhatsApp message-history API contract

This is the API contract expected by the iOS message-history screen. The NAS bridge currently exposes the chat-list endpoint; this endpoint must be implemented in the bridge before message history can load on the phone.

## Request

```http
GET /api/v1/chats/{chatId}/messages?limit=50
Authorization: Bearer <API_TOKEN>
```

- `chatId` is the exact opaque `id` returned by `GET /api/v1/chats`; do not normalize or reconstruct WhatsApp JIDs.
- `limit` is clamped by the client to 1–100 (default 50).
- Return messages oldest-first so the iOS screen can scroll to the latest message.
- Keep the existing bearer-token authentication middleware and timing-safe token comparison.
- Do not expose browser/CDP endpoints or accept arbitrary selectors from the client.

## Success response

```json
{
  "success": true,
  "messages": [
    {
      "id": "stable-message-id",
      "body": "Message text",
      "timestamp": 1795950000,
      "from_me": false,
      "sender_name": "Contact name"
    }
  ]
}
```

- `timestamp` is a Unix timestamp in seconds (JSON number).
- `from_me` identifies messages sent by the account owner.
- `sender_name` may be null for direct chats or unavailable sender metadata.
- `id` must be stable within the chat; use the WhatsApp message key/id where available.
- Return text messages only in this first read-only milestone. For non-text messages, return a short descriptive placeholder in `body` (for example, `[Image]` or `[Document]`) rather than downloading media.

## Errors

Use the existing bridge error response conventions and HTTP status codes. A valid chat with no loaded messages returns HTTP 200 and an empty `messages` array. Unknown chat IDs return HTTP 404. Do not return tokens, raw browser objects, or page HTML in responses.

## Browser extraction requirements

Use the existing Playwright/CDP browser connection and the already-open WhatsApp Web page. Select the chat by the exact ID supplied by the server-side chat mapping, then extract visible message containers from that chat's message pane. Do not rely on guessed CSS selectors without checking the live DOM. Keep extraction read-only; do not click send, interact with the composer, or mark a chat read intentionally. Validate message ordering, IDs, timestamps, sender direction, and group sender names against several known conversations before enabling this endpoint.
