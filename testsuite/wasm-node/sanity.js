const fs = require('fs'),
      unzip = require('jszip-unzip').default;

global.parcelRequire = undefined;  // bundle isolation :/

const { ExecCore } = require('wasi-kernel');

async function main() {
    var td = new TextDecoder('utf-8');

    var core = new ExecCore({tty: true, fetchMode: 'fs'});
    core.tty.on('data', x => console.log(td.decode(x)));

    // It seems the start event arrives a bit too late, we do this at
    // risk for the fs not to be ready.

    // core.on('start', async () => {

        await unzip('base.zip', {to:
            {directory: '/usr/local/lib/ocaml', fs: core.fs}});

        core.fs.writeFileSync('/a.ml',
            `print_int @@ 4 + 9;; print_newline ();;
             print_endline "I am sane.";;`);

        // For debug
        if(false) console.log(core.fs.readdirSync('/usr/local/lib/ocaml'));

    // });

    core.start('runtime/ocamlrun.wasm',
        ['ocamlrun', '/usr/local/lib/ocaml/ocaml', '/a.ml']);
}


main();
