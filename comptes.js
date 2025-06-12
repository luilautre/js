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
            user: { type: Scratch.ArgumentType.STRING },
            pass: { type: Scratch.ArgumentType.STRING }
          }
        },
        {
          opcode: 'supprimerCompte',
          blockType: Scratch.BlockType.COMMAND,
          text: 'supprimer compte [user]',
          arguments: {
            user: { type: Scratch.ArgumentType.STRING }
          }
        },
        {
          opcode: 'connexion',
          blockType: Scratch.BlockType.BOOLEAN,
          text: 'connexion [user] [pass]',
          arguments: {
            user: { type: Scratch.ArgumentType.STRING },
            pass: { type: Scratch.ArgumentType.STRING }
          }
        },
        {
          opcode: 'utilisateurExiste',
          blockType: Scratch.BlockType.BOOLEAN,
          text: 'utilisateur existe [user]',
          arguments: {
            user: { type: Scratch.ArgumentType.STRING }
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
            json: { type: Scratch.ArgumentType.STRING }
          }
        }
      ]
    };
  }

  ajouterCompte(args) {
    const { user, pass } = args;
    if (user && pass) {
      this.comptes[user] =
