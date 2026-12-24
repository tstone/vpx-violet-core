// Opens Violet Core as soon as VPX's web player is ready, instead of its table picker.
// `uv run virtual/scripts/vc.py web` adds this file to the player's page. It uses the page's own
// functions (args, Module, setStatus, importTableFiles), so it has to run after the page's script.
(() => {
   if (args.length > 0)        // ?arg=... still starts VPX with those arguments, as on VPX's own page
      return;

   const TABLE = 'violet-core.zip';     // the release zip: the table, its backglass, the game library and dmd/
   const source = document.currentScript.dataset.source;     // VPX's source at the build's commit, which its license asks for
   const ready = Module.onRuntimeInitialized;

   Module.onRuntimeInitialized = async () => {
      await ready();
      const version = document.getElementById('version');      // the player's version line, under the picker
      const link = Object.assign(document.createElement('a'), { href: source, textContent: 'source code and license' });
      version.append(' \u00b7 ', link);
      try {
         const response = await fetch(TABLE);
         if (!response.ok)
            throw new Error(`${TABLE}: ${response.status}`);
         const total = Number(response.headers.get('Content-Length')) || 0;
         const reader = response.body.getReader();
         const chunks = [];
         let received = 0;
         for (;;) {
            const { done, value } = await reader.read();
            if (done)
               break;
            chunks.push(value);
            received += value.length;
            const mb = (n) => Math.round(n / 2 ** 20);
            setStatus(total ? `Loading Violet Core: ${mb(received)} of ${mb(total)} MB` : `Loading Violet Core: ${mb(received)} MB`);
         }
         // The folder name comes from the file name: the table opens as /tables/Violet Core/Violet Core.vpx
         await importTableFiles([new File(chunks, 'Violet Core.zip')]);
      } catch (e) {
         console.error(e);
         setStatus('Violet Core could not be loaded. Reload the page to try again.');
      }
   };
})();
