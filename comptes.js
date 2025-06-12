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
          opcode: 'ajouterCompte',
          blockType: Scratch.BlockType.COMMAND,
          text: 'ajouter compte [user] [pass]',
          arguments: {
            user: { type: Scratch.ArgumentType.STRING, defaultValue: 'utilisateur' },
            pass: { type: Scratch.ArgumentType.STRING, defaultValue: 'motdepasse' }
          }
        },
        {
          opcode: 'supprimerCompte',
          blockType: Scratch.BlockType.COMMAND,
          text: 'supprimer compte [user]',
          arguments: {
            user: { type: Scratch.ArgumentType.STRING, defaultValue: 'utilisateur' }
          }
        },
        {
          opcode: 'connexion',
          blockType: Scratch.BlockType.BOOLEAN,
          text: 'connexion [user] [pass]',
          arguments: {
            user: { type: Scratch.ArgumentType.STRING, defaultValue: 'utilisateur' },
            pass: { type: Scratch.ArgumentType.STRING, defaultValue: 'motdepasse' }
          }
        },
        {
          opcode: 'utilisateurExiste',
          blockType: Scratch.BlockType.BOOLEAN,
          text: 'utilisateur existe [user]',
          arguments: {
            user: { type: Scratch.ArgumentType.STRING, defaultValue: 'utilisateur' }
          }
        },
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

  ajouterCompte(args) {
    const { user, pass } = args;
    if (user && pass) {
      this.comptes[user] = pass;
    }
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

  utilisateurExiste(args) {
    const { user } = args;
    return this.comptes.hasOwnProperty(user);
  }

  comptesJSON() {
    return JSON.stringify(this.comptes);
  }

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

Scratch.extensions.register(new GestionUtilisateursExtension());
