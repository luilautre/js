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
        {
          opcode: 'supprimerCompte',
          blockType: Scratch.BlockType.COMMAND,
          text: 'supprimer compte [user]',
          arguments: {
            user: { type: Scratch.ArgumentType.STRING, defaultValue: '' }
          }
        },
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

  supprimerCompte(args) {
    const { user } = args;
    if (user !== '') {
      delete this.comptes[user];
    }
  }

  connexion(args) {
    const { user, pass } = args;
    return this.comptes[user] === pass;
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
