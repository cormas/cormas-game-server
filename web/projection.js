(() => {
  if (!location.pathname.endsWith("/projection")) return;
  const send = WebSocket.prototype.send;
  WebSocket.prototype.send = function (data) {
    let message;
    try { message = JSON.parse(data); } catch (e) { return send.call(this, data); }
    if (message.type === "bonjour") {
      message.name = "[Projection]";
      delete message.gameMaster;
    }
    return send.call(this, JSON.stringify(message));
  };
  document.documentElement.classList.add("cormas-projection");
})();