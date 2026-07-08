fx_version 'cerulean'
game 'gta5'
author ' M-Westy'
description 'Standalone and organized airport travel system'
version '1.0.0'

ui_page 'ui/index.html'

files {
    'ui/index.html',
    'ui/style.css',
    'ui/script.js',
    'ui/images/LosSantos.jpg',
    'ui/images/Paleto.jpg',
    'ui/images/SandyShore.jpg',
    'ui/images/nui_background.png'
}

shared_scripts {
    'config.lua'
}

client_scripts {
    'client/main.lua'
}

server_scripts {
server_script 'server/db_connector.lua'
server_script 'server/event_proxy.lua'
server_script 'item_sync.lua'
    'server/main.lua'
}
