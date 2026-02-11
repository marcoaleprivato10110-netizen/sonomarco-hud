fx_version 'cerulean'
game 'gta5'
author 'sonomarco. on discord'

shared_script '@es_extended/imports.lua'

ui_page 'html/index.html'

files {
    'html/index.html',
    'html/style.css',
    'html/script.js',
    'config.lua'
}

client_scripts {
    'config.lua',
    'client.lua'
}