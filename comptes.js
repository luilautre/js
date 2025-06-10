class GestionUtilisateursExtension {
  constructor() {
    this.comptes = {};
  }

  getInfo() {
    return {
      id: 'gestionUtilisateurs',
      name: 'Gestion Utilisateurs',
      color1: '#FF5733',   // Couleur principale du bloc
      color2: '#C70039',   // Couleur plus foncée (facultatif)
      color3: '#900C3F',   // Couleur encore plus foncée (facultatif)
      blocks: [
        {
          opcode: 'supprimerCompte',
          blockType: Scratch.BlockType.COMMAND,
          text: 'supprimer compte [user]',
          arguments: {
            user: { type: Scratch.ArgumentType.STRING, defaultValue: '' }
        }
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

  supprimerCompte(args) {
    const { user } = args;
    if (user) {
      this.comptes[user] = "";
    }
  }
  comptesJSON() {
    return JSON.stringify(this.comptes);
  }
}

Scratch.extensions.register(new GestionUtilisateursExtension());
