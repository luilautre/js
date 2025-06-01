(function(Scratch) {
  'use strict';

  if (!Scratch.extensions.unsandboxed) {
    throw new Error('Cette extension doit être utilisée dans TurboWarp avec les extensions non-sécurisées activées.');
  }

  class DeviceIdExtension {
    constructor() {
      this.deviceID = this.getOrCreateID();
    }

    getInfo() {
      return {
        id: 'deviceid',
        name: 'ID Appareil',
        blocks: [
          {
            opcode: 'getDeviceID',
            blockType: Scratch.BlockType.REPORTER,
            text: 'ID de mon appareil'
          }
        ]
      };
    }

    getDeviceID() {
      return this.deviceID;
    }

    getOrCreateID() {
      const key = 'turbowarp_device_id';
      let id = localStorage.getItem(key);
      if (!id) {
        id = this.generateUUID();
        localStorage.setItem(key, id);
      }
      return id;
    }

    generateUUID() {
      return 'xxxxxxxx-xxxx-4xxx-yxxx-xxxxxxxxxxxx'.replace(/[xy]/g, function(c) {
        const r = Math.random() * 16 | 0;
        const v = c === 'x' ? r : (r & 0x3 | 0x8);
        return v.toString(16);
      });
    }
  }

  Scratch.extensions.register(new DeviceIdExtension());
})(Scratch);
