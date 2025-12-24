fx_version 'cerulean'
game 'gta5'

name 'moritz-blitzer'
description 'moritz-blitzer - sauberes Speedcamera Script (ESX), 2 Zonen (90/130), Prop Spawn'
author 'Moritz / Neuberg RP'

-- NUI: Flash + Sound
ui_page 'html/index.html'

shared_scripts {
  'shared/config.lua'
}

client_scripts {
  'client/main.lua'
}

server_scripts {
  'server/main.lua'
}

files {
  -- NUI
  'html/index.html',
  'html/speedcamera.ogg',
  'html/femboybild.png',



  -- Prop streaming
  'stream/blitzer.ytd',
  'stream/blitzer.ydr',
  'stream/blitzer.ytyp' -- falls deine Datei YTYP.1.ytyp heißt: hier ändern
}

data_file 'DLC_ITYP_REQUEST' 'stream/blitzer.ytyp' -- falls YTYP.1.ytyp: hier ändern
dependency '/assetpacks'
