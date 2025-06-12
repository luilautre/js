class GestionUtilisateursExtension {
  constructor() {
    this.comptes = {};
  }

  getInfo() {
    return {
      id: 'gestionUtilisateurs',
      name: 'Gestion Utilisateurs',
      color1: '#FF5733',
      color2: '#C70039',
      color3: '#900C3F',
      blocks: [
        // ... autres blocs ...
        {
          opcode: 'comptesJSON',
          blockType: Scratch.BlockType.REPORTER,
          text: 'comptes (JSON)'
        },
        {
          opcode: 'setJSON',
          blockType: Scratch.BlockType.COMMAND,
          text: 'set JSON comptes à [json]',
          arguments: {
            json: { type: Scratch.ArgumentType.STRING, defaultValue: '{"user1":"pass1"}' }
          }
        }
      ]
    };
  }

  // ... autres méthodes ...

  setJSON(args) {
    try {
      const data = JSON.parse(args.json);
      if (typeof data === 'object' && data !== null) {
        this.comptes = data;
      }
    } catch (e) {
      console.warn('JSON invalide fourni au bloc [set JSON]', e);
    }
  }
}
