import { DurableObject } from "cloudflare:workers";

const json = (data, status = 200) => new Response(JSON.stringify(data), {
  status,
  headers: {
    "content-type": "application/json; charset=utf-8",
    "access-control-allow-origin": "*",
    "access-control-allow-methods": "GET,POST,OPTIONS",
    "access-control-allow-headers": "content-type"
  }
});
const randomCode = () => {
  const alphabet = "ABCDEFGHJKLMNPQRSTUVWXYZ23456789";
  const bytes = crypto.getRandomValues(new Uint8Array(6));
  return Array.from(bytes, b => alphabet[b % alphabet.length]).join("");
};
const cleanName = value => typeof value === "string"
  ? value.trim().replace(/[^\p{L}\p{N} _-]/gu, "").slice(0, 18) : "";

export default {
  async fetch(request, env) {
    if (request.method === "OPTIONS") return new Response(null, { status: 204, headers: { "access-control-allow-origin": "*", "access-control-allow-methods": "GET,POST,OPTIONS", "access-control-allow-headers": "content-type" } });
    const url = new URL(request.url);
    if (url.pathname === "/health") return json({ ok: true, service: "ludoarena-backend", version: 1, time: new Date().toISOString() });
    if (url.pathname === "/api/rooms" && request.method === "POST") {
      let body;
      try { body = await request.json(); } catch { return json({ error: "Send valid JSON." }, 400); }
      const name = cleanName(body.name);
      if (!name) return json({ error: "Enter a player name (1–18 characters)." }, 400);
      for (let attempt = 0; attempt < 5; attempt++) {
        const code = randomCode();
        const room = env.GAME_ROOMS.getByName(code);
        const response = await room.fetch("https://room.internal/create", { method: "POST", body: JSON.stringify({ code, name, playerId: crypto.randomUUID() }) });
        if (response.status === 201) return response;
      }
      return json({ error: "Could not create a room. Please try again." }, 503);
    }
    const match = url.pathname.match(/^\/api\/rooms\/([A-HJ-NP-Z2-9]{6})(?:\/(join|ws|state))?$/);
    if (match) {
      const code = match[1], action = match[2] || "state";
      const room = env.GAME_ROOMS.getByName(code);
      if (action === "join" && request.method === "POST") {
        let body;
        try { body = await request.json(); } catch { return json({ error: "Send valid JSON." }, 400); }
        const name = cleanName(body.name);
        if (!name) return json({ error: "Enter a player name (1–18 characters)." }, 400);
        return room.fetch("https://room.internal/join", { method: "POST", body: JSON.stringify({ name, playerId: crypto.randomUUID() }) });
      }
      if (action === "state" && request.method === "GET") return room.fetch("https://room.internal/state");
      if (action === "ws" && request.headers.get("Upgrade")?.toLowerCase() === "websocket") return room.fetch(new Request("https://room.internal/ws" + url.search, request));
    }
    return json({ error: "Not found." }, 404);
  }
};

export class GameRoom extends DurableObject {
  constructor(ctx, env) {
    super(ctx, env);
    this.state = null;
    ctx.blockConcurrencyWhile(async () => { this.state = await ctx.storage.get("room") || null; });
  }
  async save() { if (this.state) await this.ctx.storage.put("room", this.state); }
  publicState() {
    if (!this.state) return null;
    return {
      code: this.state.code,
      players: this.state.players.map((p, seat) => ({ id: p.id, name: p.name, connected: p.connected, seat, isHost: p.id === this.state.hostId })),
      status: this.state.status,
      maxPlayers: 4,
      match: this.state.match ? {
        currentPlayer: this.state.match.currentPlayer,
        turnPlayerId: this.state.players[this.state.match.currentPlayer]?.id ?? null,
        tokens: this.state.match.tokens,
        dice: this.state.match.dice,
        legalTokens: this.state.match.legalTokens,
        winner: this.state.match.winner,
        turnNumber: this.state.match.turnNumber
      } : null
    };
  }
  broadcast() {
    if (!this.state) return;
    const message = JSON.stringify({ type: "room_state", room: this.publicState() });
    for (const socket of this.ctx.getWebSockets()) { try { socket.send(message); } catch {} }
  }
  async fetch(request) {
    const url = new URL(request.url);
    if (url.pathname === "/create" && request.method === "POST") {
      if (this.state) return json({ error: "Room code collision." }, 409);
      const body = await request.json();
      this.state = { code: body.code, hostId: body.playerId, players: [{ id: body.playerId, name: body.name, joinedAt: Date.now(), connected: false }], createdAt: Date.now(), status: "waiting", match: null };
      await this.save();
      return json({ room: this.publicState(), playerId: body.playerId }, 201);
    }
    if (url.pathname === "/join" && request.method === "POST") {
      if (!this.state) return json({ error: "Room not found. Check the code." }, 404);
      if (this.state.status !== "waiting") return json({ error: "This game has already started." }, 409);
      if (this.state.players.length >= 4) return json({ error: "This room is full." }, 409);
      const body = await request.json();
      const player = { id: body.playerId, name: body.name, joinedAt: Date.now(), connected: false };
      this.state.players.push(player);
      await this.save();
      this.broadcast();
      return json({ room: this.publicState(), playerId: player.id });
    }
    if (url.pathname === "/state" && request.method === "GET") return this.state ? json({ room: this.publicState() }) : json({ error: "Room not found." }, 404);
    if (url.pathname === "/ws" && request.headers.get("Upgrade")?.toLowerCase() === "websocket") {
      if (!this.state) return json({ error: "Room not found." }, 404);
      const player = this.state.players.find(p => p.id === url.searchParams.get("playerId"));
      if (!player) return json({ error: "Invalid player session." }, 403);
      const pair = new WebSocketPair(), client = pair[0], server = pair[1];
      server.serializeAttachment({ playerId: player.id });
      this.ctx.acceptWebSocket(server);
      player.connected = true;
      await this.save();
      server.send(JSON.stringify({ type: "room_state", room: this.publicState() }));
      this.broadcast();
      return new Response(null, { status: 101, webSocket: client });
    }
    return json({ error: "Not found." }, 404);
  }
  legalTokens(player, dice) {
    const tokens = this.state.match.tokens[player];
    return tokens.map((progress, index) => {
      if (progress === 57) return -1;
      if (progress === -1) return dice === 6 ? index : -1;
      return progress + dice <= 57 ? index : -1;
    }).filter(index => index >= 0);
  }
  async webSocketMessage(socket, message) {
    if (typeof message !== "string" || message.length > 1024) return;
    let data;
    try { data = JSON.parse(message); } catch {
      socket.send(JSON.stringify({ type: "error", error: "Invalid message." }));
      return;
    }
    if (data.type === "ping") {
      socket.send(JSON.stringify({ type: "pong", time: Date.now() }));
      return;
    }
    const attachment = socket.deserializeAttachment();
    const playerIndex = this.state?.players.findIndex(p => p.id === attachment?.playerId) ?? -1;
    if (playerIndex < 0) {
      socket.send(JSON.stringify({ type: "error", error: "Invalid player session." }));
      return;
    }
    if (data.type === "start_game") {
      if (attachment.playerId !== this.state.hostId) {
        socket.send(JSON.stringify({ type: "error", error: "Only the room host can start the match." }));
        return;
      }
      if (this.state.status !== "waiting" || this.state.players.length < 2) {
        socket.send(JSON.stringify({ type: "error", error: "At least two players are required and the match must not have started." }));
        return;
      }
      this.state.status = "playing";
      this.state.match = {
        tokens: Array.from({ length: 4 }, () => [-1, -1, -1, -1]),
        currentPlayer: 0,
        dice: null,
        legalTokens: [],
        winner: null,
        turnNumber: 1
      };
      await this.save();
      this.broadcast();
      return;
    }
    const match = this.state.match;
    if (this.state.status !== "playing" || !match || match.winner !== null) {
      socket.send(JSON.stringify({ type: "error", error: "There is no active match." }));
      return;
    }
    if (this.state.players[match.currentPlayer]?.id !== attachment.playerId) {
      socket.send(JSON.stringify({ type: "error", error: "It is not your turn." }));
      return;
    }
    if (data.type === "roll") {
      if (match.dice !== null) {
        socket.send(JSON.stringify({ type: "error", error: "Move a token or pass before rolling again." }));
        return;
      }
      const dice = crypto.getRandomValues(new Uint32Array(1))[0] % 6 + 1;
      match.dice = dice;
      match.legalTokens = this.legalTokens(match.currentPlayer, dice);
      await this.save();
      this.broadcast();
      return;
    }
    if (data.type === "pass") {
      if (match.dice === null || match.legalTokens.length !== 0) {
        socket.send(JSON.stringify({ type: "error", error: "You can only pass when no token can move." }));
        return;
      }
      this.advanceTurn();
      await this.save();
      this.broadcast();
      return;
    }
    if (data.type === "move") {
      const token = Number(data.token);
      if (!Number.isInteger(token) || token < 0 || token > 3 ||
          match.dice === null || !match.legalTokens.includes(token)) {
        socket.send(JSON.stringify({ type: "error", error: "That token cannot move." }));
        return;
      }
      const player = match.currentPlayer;
      const dice = match.dice;
      const oldProgress = match.tokens[player][token];
      const next = oldProgress === -1 ? 0 : oldProgress + dice;
      match.tokens[player][token] = next;
      let captured = false;
      if (next <= 51) {
        const landing = (next + [0, 13, 26, 39][player]) % 52;
        if (![0, 8, 13, 21, 26, 34, 39, 47].includes(landing)) {
          for (let otherPlayer = 0; otherPlayer < 4; otherPlayer++) {
            if (otherPlayer === player || !this.state.players[otherPlayer]) continue;
            for (let otherToken = 0; otherToken < 4; otherToken++) {
              const progress = match.tokens[otherPlayer][otherToken];
              if (progress >= 0 && progress <= 51 &&
                  (progress + [0, 13, 26, 39][otherPlayer]) % 52 === landing) {
                match.tokens[otherPlayer][otherToken] = -1;
                captured = true;
              }
            }
          }
        }
      }
      const reachedHome = next === 57;
      if (match.tokens[player].every(value => value === 57)) {
        match.winner = player;
        this.state.status = "finished";
      }
      const extraTurn = dice === 6 || captured || reachedHome;
      match.dice = null;
      match.legalTokens = [];
      if (!extraTurn && match.winner === null) this.advanceTurn();
      await this.save();
      this.broadcast();
      return;
    }
    socket.send(JSON.stringify({ type: "error", error: "Unknown game action." }));
  }
  advanceTurn() {
    const count = this.state.players.length;
    const currentSeat = this.state.match.currentPlayer;
    this.state.match.currentPlayer = (currentSeat + 1) % count;
    this.state.match.dice = null;
    this.state.match.legalTokens = [];
    this.state.match.turnNumber += 1;
  }
  async webSocketClose(socket) {
    const attachment = socket.deserializeAttachment();
    if (this.state && attachment?.playerId) {
      const player = this.state.players.find(p => p.id === attachment.playerId);
      if (player) { player.connected = false; await this.save(); this.broadcast(); }
    }
  }
  async webSocketError(socket) { await this.webSocketClose(socket); }
}
