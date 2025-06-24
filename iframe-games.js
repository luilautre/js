class PageJeuExtension {
  constructor() {
    this.json = {};
  }

  getInfo() {
    return {
      id: 'pageJeuExtension',
      name: 'Page Jeu JSON',
      color1: '#00AAFF',
      blocks: [
        {
          opcode: 'setJson',
          blockType: Scratch.BlockType.COMMAND,
          text: 'définir page JSON à [json]',
          arguments: {
            json: { type: Scratch.ArgumentType.STRING }
          }
        },
        {
          opcode: 'ouvrirPage',
          blockType: Scratch.BlockType.COMMAND,
          text: 'ouvrir page personnalisée'
        }
      ]
    };
  }

  setJson(args) {
    try {
      this.json = JSON.parse(args.json);
    } catch (e) {
      console.error("Erreur JSON:", e);
    }
  }

  ouvrirPage() {
    const win = window.open("https://TONSITE.github.io/page.html", "_blank");
    const tryPost = setInterval(() => {
      if (win && win.postMessage) {
        win.postMessage(this.json, "*");
        clearInterval(tryPost);
      }
    }, 300);
  }
}

Scratch.extensions.register(new PageJeuExtension());
