// TABLE FORGE - mundo compartilhado (PC + celular no MESMO mundo).
// Sala unica "mundo": presenca dos jogadores, cristais da quest e
// posicoes dos NPCs da equipe (host eleito transmite, todos veem igual).
export class WorldRoom {
  constructor(state, env) {
    this.state = state;
    this.players = new Map(); // ws -> {id,name,device,x,z,ry,walking}
    this.crystals = [false, false, false];
    this.resets = 0;
    this.hostId = null;
    this.npcs = null;
    this.ready = this.state.storage.get("world").then((w) => {
      if (w) { this.crystals = w.crystals || this.crystals; this.resets = w.resets || 0; }
    });
  }
  async persist() {
    await this.state.storage.put("world", { crystals: this.crystals, resets: this.resets });
  }
  snapshot() {
    return {
      t: "snapshot",
      crystals: this.crystals,
      resets: this.resets,
      host: this.hostId,
      npcs: this.npcs,
      players: [...this.players.values()],
      server_time: Date.now(),
    };
  }
  broadcast(obj, except) {
    const s = JSON.stringify(obj);
    for (const ws of this.players.keys()) {
      if (ws !== except) { try { ws.send(s); } catch (e) {} }
    }
  }
  electHost() {
    const first = this.players.values().next().value;
    this.hostId = first ? first.id : null;
    this.broadcast({ t: "host", host: this.hostId });
  }
  async fetch(request) {
    await this.ready;
    if (request.headers.get("Upgrade") !== "websocket") {
      return new Response(JSON.stringify({ ok: true, game: "TABLE FORGE", online: this.players.size, crystals: this.crystals }), {
        headers: { "content-type": "application/json", "access-control-allow-origin": "*" },
      });
    }
    const pair = new WebSocketPair();
    const [client, server] = [pair[0], pair[1]];
    server.accept();
    let me = null;
    server.addEventListener("message", async (ev) => {
      let m;
      try { m = JSON.parse(ev.data); } catch (e) { return; }
      if (m.t === "hello") {
        me = {
          id: String(m.id || Math.random().toString(36).slice(2)).slice(0, 40),
          name: String(m.name || "Caleu").slice(0, 24),
          device: m.device === "celular" ? "celular" : "pc",
          x: +m.x || 0, z: +m.z || 8, ry: +m.ry || 0, walking: false,
        };
        this.players.set(server, me);
        if (!this.hostId) this.hostId = me.id;
        server.send(JSON.stringify({ ...this.snapshot(), you: me.id }));
        this.broadcast({ t: "join", player: me, online: this.players.size }, server);
        this.broadcast({ t: "online", online: this.players.size });
      } else if (!me) {
        return;
      } else if (m.t === "pos") {
        me.x = Math.max(-30, Math.min(30, +m.x || 0));
        me.z = Math.max(-30, Math.min(30, +m.z || 0));
        me.ry = +m.ry || 0;
        me.walking = !!m.walking;
        this.broadcast({ t: "pos", id: me.id, x: me.x, z: me.z, ry: me.ry, walking: me.walking }, server);
      } else if (m.t === "npcs" && me.id === this.hostId && Array.isArray(m.list)) {
        const clamp = (v, a, b) => Math.max(a, Math.min(b, +v || 0));
        this.npcs = m.list.slice(0, 11).map((n) => [clamp(n[0], -9.4, 9.4), clamp(n[1], -9.6, -1.2), +n[2] || 0, n[3] ? 1 : 0]);
        this.broadcast({ t: "npcs", list: this.npcs }, server);
      } else if (m.t === "collect") {
        const i = m.i | 0;
        if (i >= 0 && i < 3 && !this.crystals[i]) {
          this.crystals[i] = true;
          await this.persist();
          this.broadcast({ t: "crystals", crystals: this.crystals, by: me.name });
        }
      } else if (m.t === "reset") {
        this.crystals = [false, false, false];
        this.resets += 1;
        await this.persist();
        this.broadcast({ t: "reset", crystals: this.crystals, resets: this.resets, by: me.name });
      } else if (m.t === "talk") {
        this.broadcast({ t: "talk", npc: String(m.npc || "").slice(0, 24), by: me.name }, server);
      }
    });
    const leave = () => {
      if (me && this.players.delete(server)) {
        this.broadcast({ t: "leave", id: me.id, online: this.players.size });
        if (this.players.size === 0) { this.hostId = null; this.npcs = null; }
        else if (this.hostId === me.id) this.electHost();
      }
    };
    server.addEventListener("close", leave);
    server.addEventListener("error", leave);
    return new Response(null, { status: 101, webSocket: client });
  }
}

export default {
  async fetch(request, env) {
    const id = env.WORLD.idFromName("mundo");
    return env.WORLD.get(id).fetch(request);
  },
};
