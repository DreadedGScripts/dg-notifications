fx_version 'cerulean'
game 'gta5'
lua54 'yes'

name 'dg-notifications'
description 'Configurable popup notification system for admin, dispatch, EMS, and general events'
author 'DG-Scripts'
version '1.0.0'

shared_scripts {
    'config.lua'
}

ui_page 'html/index.html'

client_scripts {
    'client/main.lua'
}

server_scripts {
    'server/version_check.lua'
}

files {
    'config.lua',
    'html/index.html',
    'html/style.css',
    'html/app.js'
}
