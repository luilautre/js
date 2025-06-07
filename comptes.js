class GestionUtilisateursExtension {
  constructor() {
    this.comptes = {
      "luilautre": "Baga1332&JEU"
    };
  }

  getInfo() {
    return {
      id: 'gestionUtilisateurs',
      name: 'Gestion Utilisateurs',
      blocks: [
        {
          opcode: 'connexion',
          blockType: Scratch.BlockType.BOOLEAN,
          text: 'connexion [user] [pass]',
          arguments: {
            user: { type: Scratch.ArgumentType.STRING, defaultValue: '' },
            pass: { type: Scratch.ArgumentType.STRING, defaultValue: '' }
          }
        },
        {
          opcode: 'ajouterCompte',
          blockType: Scratch.BlockType.COMMAND,
          text: 'ajouter compte [user] [pass]',
          arguments: {
            user: { type: Scratch.ArgumentType.STRING, defaultValue: '' },
            pass: { type: Scratch.ArgumentType.STRING, defaultValue: '' }
          }
        },
        {
          opcode: 'comptesJSON',
          blockType: Scratch.BlockType.REPORTER,
          text: 'comptes (JSON)'
        }
      ]
    };
  }

  connexion(args) {
    const { user, pass } = args;
    if (this.comptes[user] && this.comptes[user] === pass) {
      return true;
    } else {
      return false;
    }
  }

  ajouterCompte(args) {
    const { user, pass } = args;
    if (user && pass) {
      this.comptes[user] = pass;
    }
  }

  comptesJSON() {
    return JSON.stringify(this.comptes);
  }
}

Scratch.extensions.register(new GestionUtilisateursExtension());
