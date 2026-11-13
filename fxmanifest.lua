fx_version 'cerulean'
game 'gta5'
lua54 'yes'

name 'zyra_townhall'
author 'Zyra Store'
description 'Zyra Town Hall NPC'
version '1.0.0'

shared_scripts {
    '@ox_lib/init.lua',
}

client_scripts {
    'config.lua',
    'client.lua',
}

server_scripts {
    '@oxmysql/lib/MySQL.lua',
    'config.lua',
    'server.lua',
}

ui_page 'html/index.html'

files {
    'html/index.html',
    'html/css/*.css',
    'html/js/*.js',
    'html/assets/*.*',
}
