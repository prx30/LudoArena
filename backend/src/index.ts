import { DurableObject } from "cloudflare:workers";

interface Env {
  GAME_ROOMS: DurableObjectNamespace<GameRoom>;
}

type Player = { id: string; name: string; joinedAt: number; connected: boolean };
type RoomState = { code: string; players: Player[]; createdAt: number; status: "waiting" | "playing" };

const json = (data: unknown, status = 200) =>
  new Response(JSON.stringify(data), { status, headers: { "content-type": "application/json; charset=utf-8", "access-control-allow-origin": "*", "access-control-allow-methods": "GET,POST,OPTIONS", "access-control-allow-headers": "content-type" } });

function randomCode() {
  const alphabet = "ABCDEFGHJKLMNPQRSTUVWXYZ23456789";
  const bytes = crypto.getRandomValues(new Uint8Array(6));
  return Array.from(bytes, b => alphabet[b % alphabet.length]).join("");
}
function randomId() { return crypto.randomUUID(); }
function cleanName(value: unknown) {
  if (typeof value !== "string") return "";
  return value.trim().replace(/[^\p{L}\p{N} _-]/gu, "").slice(0, 18);
}

export default {
  async fetch(request: Request, env: Env): Promise<Response> {
    if (request.method === "OPTIONS") return new Response(null, { status: 204, headers: { "access-control-allow-origin": "*", "access-control-allow-methods": "GET,POST,OPTIONS", "access-control-allow-headers": "content-type" } });
    const url = new URL(request.url);
    if (url.pathname === "/health") return json({ ok: true, service: "ludoarena-backend", version: 1, time: new Date().toISOString() });
    if (url.pathname === "/api/rooms" && request.method === "POST") {
      let body: { name?: unknown };
      try { body = await request.json(); } catch { return json({ error: "Send valid JSON." }, 400); }
      const name = cleanName(body.name);
      if (!name) return json({ error: "Enter a player name (1–18 characters)." }, 400);
      for (let attempt = 0; attempt < 5; attempt++) {
        const code = randomCode();
        const room = env.GAME_ROOMS.getByName(code);
        const response = await room.fetch("https://room.internal/create", { method: "POST", body: JSON.stringify({ code, name, playerId: randomId() }) });
        if (response.status === 201) return response;
      }
      return json({ error: "Could not create a room. Please try again." }, 503);
    }
    const match = url.pathname.match(/^\/api\/rooms\/([A-HJ-NP-Z2-9]{6})(?:\/(join|ws|state))?$/);
    if (match) {
      const code = match[1];
      const action = match[2] ?? "state";
      const room = env.GAME_ROOMS.getByName(code);
      if (action === "join" && request.method === "POST") {
        let body: { name?: unknown };
        try { body = await request.json(); } catch { return json({ error: "Send valid JSON." }, 400); }
        const name = cleanName(body.name);
        if (!name) return json({ error: "Enter a player name (1–18 characters)." }, 400);
        return room.fetch("https://room.internal/join", { method: "POST", body: JSON.stringify({ name, playerId: randomId() }) });
      }
      if (action === "state" && request.method === "GET") return room.fetch("https://room.internal/state");
      if (action === "ws" && request.headers.get("Upgrade")?.toLowerCase() === "websocket") return room.fetch(new Request("https://room.internal/ws" + url.search, request));
    }
    return json({ error: "Not found." }, 404);
  }
};

export class GameRoom extends DurableObject<Env> {
  private state: RoomState | null = null;
  constructor(ctx: DurableObjectState, env: Env) {
    super(ctx, env);
    ctx.blockConcurrencyWhile(async () => {
      this.state = await ctx.storage.get<RoomState>("room") ?? null;
    });
  }
  private async save() {
    if (this.state) await this.ctx.storage.put("room", this.state);
  }
  private broadcast() {
    if (!this.state) return;
    const message = JSON.stringify({ type: "room_state", room: this.publicState() });
    for (const socket of this.ctx.getWebSockets()) {
      try { socket.send(message); } catch { /* closed socket */ }
    }
  }
  private publicState() {
    if (!this.state) return null;
    return { code: this.state.code, players: this.state.players.map(p => ({ id: p.id, name: p.name, connected: p.connected })), status: this.state.status, maxPlayers: 4 };
  }
  async fetch(request: Request): Promise<Response> {
    const url = new URL(request.url);
    if (url.pathname === "/create" && request.method === "POST") {
      if (this.state) return json({ error: "Room code collision." }, 409);
      const body = await request.json<{ code: string; name: string; playerId: string }>();
      this.state = { code: body.code, players: [{ id: body.playerId, name: body.name, joinedAt: Date.now(), connected: false }], createdAt: Date.now(), status: "waiting" };
      await this.save();
      return json({ room: this.publicState(), playerId: body.playerId }, 201);
    }
    if (url.pathname === "/join" && request.method === "POST") {
      if (!this.state) return json({ error: "Room not found. Check the code." }, 404);
      if (this.state.status !== "waiting") return json({ error: "This game has already started." }, 409);
      if (this.state.players.length >= 4) return json({ error: "This room is full." }, 409);
      const body = await request.json<{ name: string; playerId: string }>();
      const player = { id: body.playerId, name: body.name, joinedAt: Date.now(), connected: false };
      this.state.players.push(player);
      await this.save();
      this.broadcast();
      return json({ room: this.publicState(), playerId: player.id }, 200);
    }
    if (url.pathname === "/state" && request.method === "GET") {
      if (!this.state) return json({ error: "Room not found." }, 404);
      return json({ room: this.publicState() });
    }
    if (url.pathname === "/ws" && request.headers.get("Upgrade")?.toLowerCase() === "websocket") {
      if (!this.state) return json({ error: "Room not found." }, 404);
      const playerId = url.searchParams.get("playerId");
      const player = this.state.players.find(p => p.id === playerId);
      if (!player) return json({ error: "Invalid player session." }, 403);
      const pair = new WebSocketPair();
      const [client, server] = Object.values(pair);
      this.ctx.acceptWebSocket(server);
      server.serializeAttachment({ playerId: player.id });
      player.connected = true;
      await this.save();
      server.send(JSON.stringify({ type: "room_state", room: this.publicState() }));
      this.broadcast();
      return new Response(null, { status: 101, webSocket: client });
    }
    return json({ error: "Not found." }, 404);
  }
  async webSocketMessage(socket: WebSocket, message: string | ArrayBuffer) {
    if (typeof message !== "string" || message.length > 1024) return;
    let data: { type?: string };
    try { data = JSON.parse(message); } catch { socket.send(JSON.stringify({ type: "error", error: "Invalid message." })); return; }
    if (data.type === "ping") socket.send(JSON.stringify({ type: "pong", time: Date.now() }));
    else socket.send(JSON.stringify({ type: "error", error: "Unsupported action. Room sync is available; gameplay actions are not enabled yet." }));
  }
  async webSocketClose(socket: WebSocket) {
    const attachment = socket.deserializeAttachment() as { playerId?: string } | null;
    if (this.state && attachment?.playerId) {
      const player = this.state.players.find(p => p.id === attachment.playerId);
      if (player) { player.connected = false; await this.save(); this.broadcast(); }
    }
  }
  async webSocketError(socket: WebSocket) { await this.webSocketClose(socket); }
}
