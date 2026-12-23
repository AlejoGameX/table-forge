// TABLE FORGE - mundo compartilhado (PC + celular no MESMO mundo).
// Sala unica "mundo": presenca dos jogadores, cristais da quest e a
// equipe MAVEST. O SERVIDOR e a autoridade das posicoes da equipe:
// calcula a rotina de cada NPC pelo relogio do servidor e transmite
// pra todos. Sem host eleito: nenhum aparelho arrasta a equipe pra
// fora do mapa, cliente velho em cache segue igual, e PC/celular veem
// a equipe no mesmo lugar sempre.

// Mesma ordem do roster em scripts/team_npcs.gd:
// [x casa, z casa, raio x, raio z, velocidade, fase]
const TEAM = [
  [0, -5.0, 1.4, 0.9, 0.10, 0.0],    // DnaK grande
  [-7.5, -7.6, 1.6, 0.8, 0.13, 1.1], // ATLAS
  [-5.0, -7.6, 1.1, 0.7, 0.16, 2.2], // FORJA
  [-2.5, -7.6, 1.5, 0.8, 0.18, 3.3], // REC
  [2.5, -7.6, 1.8, 0.9, 0.30, 4.4],  // GATILHO
  [5.0, -7.6, 1.7, 0.9, 0.22, 5.5],  // PIXEL
  [7.5, -7.6, 1.3, 0.7, 0.09, 0.7],  // RADAR
  [-6.0, -3.4, 1.5, 0.8, 0.13, 1.8], // BASE
  [-3.8, -3.4, 1.6, 0.8, 0.17, 2.9], // PONTE
  [3.8, -3.4, 1.4, 0.8, 0.11, 4.0],  // FECHO
  [6.0, -3.4, 1.0, 0.7, 0.15, 5.1],  // ESCUDO
];
const clamp = (v, a, b) => Math.max(a, Math.min(b, v));
// Passeio deterministico: sin^3 faz pausas naturais nas pontas (para,
// observa/trabalha, volta), cada um no seu ritmo e personalidade.
function teamAt(nowMs) {
  const t = nowMs / 1000;
  return TEAM.map(([hx, hz, rx, rz, sp, ph]) => {
    const ax = t * sp * Math.PI * 2 + ph;
    const az = t * sp * 0.63 * Math.PI * 2 + ph * 1.7;
    const sx = Math.sin(ax), sz = Math.sin(az);
    const x = clamp(hx + sx * sx * sx * rx, -9.4, 9.4);
    const z = clamp(hz + sz * sz * sz * rz, -9.6, -1.2);
    const vx = 3 * sx * sx * Math.cos(ax) * rx * sp;
    const vz = 3 * sz * sz * Math.cos(az) * rz * sp * 0.63;
    const moving = Math.hypot(vx, vz) > 0.045 ? 1 : 0;
    const yaw = moving ? Math.atan2(vx, vz) : Math.sin(t * 0.4 + ph) * 0.6;
    return [Math.round(x * 1000) / 1000, Math.round(z * 1000) / 1000,
      Math.round(yaw * 1000) / 1000, moving];
  });
}

export class WorldRoom {
  constructor(state, env) {
    this.state = state;
    this.players = new Map(); // ws -> {id,name,device,x,z,ry,walking}
    this.crystals = [false, false, false];
    this.resets = 0;
    this.timer = null;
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
      host: "server",
      npcs: teamAt(Date.now()),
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
  startTeam() {
    if (this.timer) return;
    this.timer = setInterval(() => {
      if (this.players.size === 0) { clearInterval(this.timer); this.timer = null; return; }
      this.broadcast({ t: "npcs", list: teamAt(Date.now()), server_time: Date.now() });
    }, 200);
  }
  async fetch(request) {
    await this.ready;
    if (request.headers.get("Upgrade") !== "websocket") {
      return new Response(JSON.stringify({
        ok: true, game: "TABLE FORGE", online: this.players.size,
        crystals: this.crystals, npcs: teamAt(Date.now()).length, host: "server",
      }), { headers: { "content-type": "application/json", "access-control-allow-origin": "*" } });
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
          x: clamp(+m.x || 0, -30, 30), z: clamp(+m.z || 8, -30, 30),
          ry: +m.ry || 0, walking: false,
        };
        this.players.set(server, me);
        server.send(JSON.stringify({ ...this.snapshot(), you: me.id }));
        this.broadcast({ t: "join", player: me, online: this.players.size }, server);
        this.broadcast({ t: "online", online: this.players.size });
        this.startTeam();
      } else if (!me) {
        return;
      } else if (m.t === "pos") {
        me.x = clamp(+m.x || 0, -30, 30);
        me.z = clamp(+m.z || 0, -30, 30);
        me.ry = +m.ry || 0;
        me.walking = !!m.walking;
        this.broadcast({ t: "pos", id: me.id, x: me.x, z: me.z, ry: me.ry, walking: me.walking }, server);
      } else if (m.t === "npcs") {
        // Cliente antigo tentando ser host: ignorado. Servidor manda.
        return;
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
        this.broadcast({ t: "online", online: this.players.size });
      }
    };
    server.addEventListener("close", leave);
    server.addEventListener("error", leave);
    return new Response(null, { status: 101, webSocket: client });
  }
}

export default {
  async fetch(request, env) {
    const id = env.WORLD.idFromName("mundo-v2");
    return env.WORLD.get(id).fetch(request);
  },
};
