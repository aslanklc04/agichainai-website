// Base Builder Code (ERC-8021) atfı: cüzdana giden her sözleşme çağrısının verisinin sonuna AGIChainAI kodunu ekler.
// Kod: bc_38ct6ut7. Sözleşmeler bu son ekleri yok sayar; işlemin sonucu değişmez, yalnızca Base işlemi bu siteye atfeder.
// Sözleşme kurulumlarına (to yok) ve verisiz ETH gönderimlerine dokunulmaz.
(function () {
  var EK = "62635f33386374367574370b0080218021802180218021802180218021";
  function sar(eth) {
    if (!eth || eth.__agiAtif || typeof eth.request !== "function") return;
    var asil = eth.request.bind(eth);
    eth.request = function (a) {
      try {
        if (a && a.method === "eth_sendTransaction" && Array.isArray(a.params) && a.params[0]) {
          var tx = a.params[0], d = tx.data || tx.input;
          if (tx.to && typeof d === "string" && /^0x[0-9a-fA-F]{8,}$/.test(d) && d.slice(-EK.length).toLowerCase() !== EK) {
            var yeni = Object.assign({}, tx);
            if (tx.data) yeni.data = d + EK; else yeni.input = d + EK;
            if (yeni.gas) yeni.gas = "0x" + (parseInt(yeni.gas, 16) + 2000).toString(16); // 29 bayt × 16 gaz + pay
            a = Object.assign({}, a, { params: [yeni].concat(a.params.slice(1)) });
          }
        }
      } catch (e) {}
      return asil(a);
    };
    try { Object.defineProperty(eth, "__agiAtif", { value: true }); } catch (e) { eth.__agiAtif = true; }
  }
  sar(window.ethereum);
  window.addEventListener("ethereum#initialized", function () { sar(window.ethereum); }, { once: true });
  window.__agiAtifSar = sar;
})();
