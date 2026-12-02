window.CormasJoin = {
  url(addresses, port) {
    const host = addresses && addresses.length ? addresses[0] : location.hostname;
    return "http://" + host + ":" + (port || location.port) + "/";
  },
  show(qrElement, textElement, url) {
    textElement.textContent = url;
    try {
      const qr = qrcode(0, "M");
      qr.addData(url);
      qr.make();
      qrElement.innerHTML = qr.createSvgTag({ cellSize: 6, margin: 2, scalable: true });
    } catch (e) {
      qrElement.textContent = "No QR code";
    }
  }
};
