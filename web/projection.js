(() => {
  if (location.pathname !== "/projection") return;
  const READS = ["bonjour", "ping", "gmLogin", "lobby", "gmPlayers", "gmGrid"];
  const send = WebSocket.prototype.send;
  WebSocket.prototype.send = function (data) {
    let message;
    try { message = JSON.parse(data); } catch (e) { return; }
    if (!READS.includes(message.type)) return;
    if (message.type === "bonjour") {
      message.name = "[Projection]";
      delete message.gameMaster;
    }
    return send.call(this, JSON.stringify(message));
  };
  document.documentElement.classList.add("cormas-projection");
})();
