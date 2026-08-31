fx_version 'cerulean'
game 'gta5'
lua54 'yes'

name 'pixtill-plugin-fivem'
author 'Pixtill'
description 'Connects a FiveM server to a Pixtill store: polls the API for paid-order commands and runs them.'
version '1.0.0'

server_only 'yes'

server_scripts {
    'src/pixtill_loader.lua',
    'config.lua',
    'src/pixtill/bootstrap.lua',
}
