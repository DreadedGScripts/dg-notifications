fx_version 'cerulean'
game 'gta5'
lua54 'yes'

name 'dg-notifications'
description 'Admin popup alerts for dg-adminmenu detections'
author 'DG-Scripts'
version '1.0.0'

dependencies {
    'dg-adminmenu'
}

ui_page 'html/index.html'

client_scripts {
    'client/main.lua'
}

files {
    'html/index.html',
    'html/style.css',
    'html/app.js'
}
