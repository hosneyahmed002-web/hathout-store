import base64
F='node_modules/@fontsource/ibm-plex-sans-arabic/files/ibm-plex-sans-arabic-'
R={'arabic':'U+0600-06FF,U+0750-077F,U+0870-088E,U+0890-0891,U+0897-08E1,U+08E3-08FF,U+200C-200E,U+2010-2011,U+204F,U+2E41,U+FB50-FDFF,U+FE70-FE74,U+FE76-FEFC','latin':'U+0000-00FF,U+0131,U+0152-0153,U+02BB-02BC,U+02C6,U+02DA,U+02DC,U+2000-206F,U+20AC,U+2122,U+2191,U+2193,U+2212,U+2215,U+FEFF,U+FFFD'}
css=''
for sub,rng in R.items():
  for w in (300,400,500,600,700):
    b=base64.b64encode(open(f'{F}{sub}-{w}-normal.woff2','rb').read()).decode()
    css+=f"@font-face{{font-family:Plex;font-weight:{w};font-display:swap;src:url(data:font/woff2;base64,{b}) format('woff2');unicode-range:{rng}}}\n"
h=open('index.src.html',encoding='utf8').read().replace('{{FONTS}}',css).replace('{{ICON}}','data:image/webp;base64,'+base64.b64encode(open('assets/icon_black.webp','rb').read()).decode()).replace('{{LOGO}}','data:image/webp;base64,'+base64.b64encode(open('assets/logo_black_s.webp','rb').read()).decode())
open('../index.html','w',encoding='utf8').write(h); print(len(h)//1024,'KB')
