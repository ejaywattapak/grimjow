#!/bin/bash
# XRAY WARP V1 / WARP V2 WIREGUARD / FREEDOM / SOCKS5 MENU
# (+preset +auto DNS/QUIC fulltunnel +exclude bypass)
# no jq | keep #comments | anchor = FIRST multi-line rule containing "domain": [
set -euo pipefail

XRAY_DIR="/usr/local/etc/xray"
CFG_LIST=("$XRAY_DIR/none.json" "$XRAY_DIR/config.json")
WARP_ADDR="127.0.0.1"
WARP_PORT="40000"
FLUSH_PLACEHOLDER="domain:example.net"
SOCKS5_TAG="socks5"
SOCKS5_ADDR=""; SOCKS5_PORT=""; SOCKS5_USER=""; SOCKS5_PASS=""
WARP2_TAG="warp2"
WG_PRIVATE_KEY=""; WG_ADDRESS=""; WG_PUBLIC_KEY=""; WG_ALLOWED_IPS=""
WG_ENDPOINT=""; WG_MTU="1280"; WG_PRESHARED_KEY=""; WG_KEEPALIVE="0"
WG_RESERVED=""; WG_NO_KERNEL_TUN="true"; WG_DOMAIN_STRATEGY="ForceIP"

RESET="\e[0m"; BOLD="\e[1m"; DIM="\e[2m"; WHITE="\e[97m"
GREEN="\e[92m"; YELLOW="\e[93m"; ORANGE="\e[38;5;208m"
RED="\e[91m"; CYAN="\e[96m"; PINK="\e[38;5;213m"
BLUE="\e[38;5;39m"; TEAL="\e[38;5;44m"; LIME="\e[38;5;154m"
VIOLET="\e[38;5;141m"; GOLD="\e[38;5;220m"; GREY="\e[38;5;245m"

die(){ echo -e "\n${RED}[ERROR]${RESET} $*\n"; exit 1; }
ok(){  echo -e "${GREEN}[OK]${RESET} $*"; }
info(){ echo -e "${CYAN}[INFO]${RESET} $*"; }
backup(){ cp -a "$1" "$1.bak.$(date +%Y%m%d-%H%M%S)"; }

need_targets(){ local any=0; for f in "${CFG_LIST[@]}"; do [ -f "$f" ] && { any=1; break; }; done; [ "$any" -eq 1 ] || die "No target JSON found."; }

preset_domains_raw() {
cat <<'EOF'
# ===== TEST / SEMAK IP =====
example.net
check-host.net
speedtestcustom.com
fireprobe.net
whatismyip.com
# ===== PINTEREST =====
pinterest.com
pinimg.com
pin.it
# ===== KERAJAAN MALAYSIA =====
gov.my
mil.my
myeg.com.my
digital-id.my
myid.my
# ===== NETFLIX =====
netflix.com
netflix.net
nflxext.com
nflximg.net
nflxso.net
nflxvideo.net
# ===== DISNEY+ / HOTSTAR =====
disneyplus.com
disney-plus.net
dssott.com
hotstar.com
hotstarext.com
# ===== PRIME VIDEO =====
primevideo.com
amazonvideo.com
aiv-cdn.net
pv-cdn.net
# ===== HBO MAX / MAX =====
hbo.com
hbomax.com
max.com
hbomaxcdn.com
# ===== APPLE TV+ =====
tv.apple.com
# ===== HULU =====
hulu.com
hulustream.com
# ===== OTT ASIA =====
viu.com
viu.tv
iq.com
iqiyi.com
wetv.vip
bahamut.com.tw
gamer.com.tw
bilibili.com
bilivideo.com
# ===== ANIME =====
crunchyroll.com
crunchyroll.net
vrv.co
viki.com
rakuten.tv
vidio.com
# ===== LIVE / VIDEO =====
twitch.tv
ttvnw.net
jtvnw.net
dailymotion.com
vimeo.com
# ===== SPORTS =====
dazn.com
beinsports.com
beinconnect.com.my
# ===== US OTT =====
paramountplus.com
peacocktv.com
bbc.co.uk
# ===== MUZIK =====
spotify.com
scdn.co
spotifycdn.com
joox.com
music.apple.com
tidal.com
deezer.com
# ===== ASTRO =====
astro.com.my
astro.com
astrogo.astro.com.my
sooka.my
njoi.com.my
astronetworks.com.my
astro-cdn.com
# ===== RTMKLIK / RTM =====
rtmklik.rtm.gov.my
rtmklik.my
rtm.gov.my
# ===== OTT MALAYSIA =====
tonton.com.my
dimsum.my
# ===== IMVU =====
imvu.com
imvu.net
im.vu
# ===== BANK - MAYBANK =====
maybank.com
maybank.com.my
maybank2u.com.my
maybank2e.net
mae.com.my
# ===== BANK - CIMB =====
cimb.com.my
cimbbank.com.my
cimbclicks.com.my
cimbocto.com.my
# ===== BANK - PUBLIC BANK =====
publicbank.com.my
pbebank.com
# ===== BANK - RHB =====
rhbgroup.com
rhb.com.my
rhbnow.com
# ===== BANK - HONG LEONG =====
hlb.com.my
hongleongconnect.my
hongleong.com.my
# ===== BANK - AMBANK =====
ambank.com.my
ambankgroup.com
amonline.com.my
# ===== BANK - ALLIANCE =====
alliancebank.com.my
allianceonline.com.my
# ===== BANK - AFFIN =====
affinbank.com.my
affinalways.com
affinonline.com
# ===== BANK - BANK ISLAM =====
bankislam.com
bankislam.com.my
# ===== BANK - MUAMALAT =====
muamalat.com.my
# ===== BANK - BANK RAKYAT =====
bankrakyat.com.my
irakyat.com.my
# ===== BANK - BSN =====
bsn.com.my
mybsn.com.my
# ===== BANK - AGROBANK =====
agrobank.com.my
agronet.com.my
# ===== BANK - LAIN =====
mbsbbank.com
alrajhibank.com.my
kfh.com.my
# ===== BANK ASING =====
hsbc.com.my
sc.com
ocbc.com
ocbc.com.my
uob.com.my
uob.com
citibank.com.my
bankofchina.com
# ===== FPX / PAYNET =====
paynet.my
duitnow.my
jompay.com.my
mepsfpx.com.my
fpx.com.my
# ===== CLOUD =====
amazonaws.com
# ===== CDN AKAMAI =====
akamai.net
akamaized.net
akamaihd.net
akamaiedge.net
akamaitechnologies.com
edgekey.net
edgesuite.net
# ===== CDN CLOUDFRONT =====
cloudfront.net
# ===== CDN FASTLY =====
fastly.net
fastlylb.net
fastly.com
# ===== CDN GOOGLE =====
googleusercontent.com
gstatic.com
googleapis.com
1e100.net
# ===== CDN MLBB =====
mobilelegends.com
api.mobilelegends.com
mlapi.mobilelegends.com
moba.mobilelegends.com
play.mobilelegends.com
event.mobilelegends.com
moonton.com
account.moonton.com
api.moonton.com
# ===== CDN ROBLOX =====
roblox.com
www.roblox.com
api.roblox.com
auth.roblox.com
clientsettings.roblox.com
gamepersistence.roblox.com
games.roblox.com
assetdelivery.roblox.com
setup.rbxcdn.com
rbxcdn.com
# ===== PUBG MOBILE =====
pubgmobile.com
pubgmobile.com
igamecj.com
gcloudcs.com
tencentgames.com
# ===== APPLE SERVICE =====
apple.com
icloud.com
icloud-content.com
apple-cloudkit.com
mzstatic.com
itunes.com
itunes.apple.com
push.apple.com
# ===== WHATSAPP =====
facebook.com
fbcdn.net
meta.com
whatsapp.com
whatsapp.net
# ===== YOUTUBE =====
youtube.com
youtu.be
youtube-nocookie.com
youtubei.googleapis.com
youtube.googleapis.com
youtube-ui.l.google.com
ytimg.com
googlevideo.com
ggpht.com
yt3.ggpht.com
gvt2.com
# ===== TIKTOK =====
tiktok.com
www.tiktok.com
m.tiktok.com
tiktokv.com
tiktokv.us
tiktokv.eu
tiktokw.us
tiktokw.eu
tiktokapis.com
tiktok-row.net
tiktok-usts.com
musical.ly
# ===== TIKTOK API SERVICES =====
api.tiktokv.com
api2.musical.ly
api-h2.tiktokv.com
log.tiktokv.com
log2.tiktokv.com
mon.tiktok.com
im-api.tiktok.com
im-ws.tiktok.com
search.tiktokv.com
webcast.tiktokv.com
oec-api.tiktokv.com
analytics.tiktok.com
ads.tiktok.com
business-api.tiktok.com
# ===== VIDEO CDN MEDIA =====
tiktokcdn.com
tiktokcdn-us.com
tiktokcdn-eu.com
tiktokcdn-in.com
ttwstatic.com
ttlivecdn.com
ttcdn-us.com
tiktokstaticb.com
ibyteimg.com
ibytedtos.com
byteimg.com
pstatp.com
muscdn.com
# ===== BYTEDANCE =====
byteoversea.com
byteoversea.net
isnssdk.com
sgsnssdk.com
byteintl.com
byteintl.net
byteicdn.com
bytedapm.com
pangle-ads.com
# ===== GXBANK =====
gxbank.my
www.gxbank.my
help.gxbank.my
gxbank.onelink.me
gxbank.net
api.prd.g-bank.app
# ===== SHOPEE =====
shopee.com.my
www.shopee.com.my
mall.shopee.com.my
seller.shopee.com.my
help.shopee.com.my
careers.shopee.com
shopee.sg
api.shopee.com.my
bff.nest-api.shopee.com.my
cf.shopee.com.my
df.infra.shopee.com.my
chatbot.shopee.com.my
chatroom-live.shopee.com.my
cschat.shopee.com.my
apm.tracking.shopee.com.my
dp.tracking.shopee.com.my
susercontent.com
down-my.img.susercontent.com
cdnid.sp-cdn.susercontent.com
sp-cdn.susercontent.com
shopeemobile.com
deo.shopeemobile.com
# ===== TWITTER =====
x.com
www.x.com
twitter.com
www.twitter.com
mobile.twitter.com
t.co
api.x.com
api.twitter.com
upload.x.com
ads-api.x.com
analytics.x.com
analytics.twitter.com
urls.api.twitter.com
cdn.api.twitter.com
twimg.com
abs.twimg.com
pbs.twimg.com
video.twimg.com
ton.twimg.com
cdn.syndication.twimg.com
platform.twitter.com
platform.x.com
abs.twimg.com
accounts.google.com
chat-ws.x.com
pscp.tv
video.pscp.tv
domain:x.com
domain:twitter.com
domain:twimg.com
domain:t.co
domain:pscp.tv
EOF
}

is_listening(){ ss -lnt 2>/dev/null | awk -v p=":$2" '$1=="LISTEN" && index($4,p)>0 {f=1} END{exit(f?0:1)}'; }
get_global_socks(){ if is_listening "$WARP_ADDR" "$WARP_PORT"; then echo "$WARP_PORT"; else echo "OFF"; fi; }

get_mode_file() {
  awk '
    BEGIN{inRule=0;brace=0;hasDom=0}
    function trim(s){sub(/^[ \t]+/,"",s);sub(/[ \t]+$/,"",s);return s}
    {
      line=$0
      if(line ~ /{[ \t]*$/){inRule=1;brace=1;hasDom=0}
      else if(inRule==1){if(index(line,"{")>0)brace++;if(index(line,"}")>0)brace--}
      # Hanya baca anchor DOMAIN LIST multi-line.
      # Rule EXCLUDE satu baris juga ada domain/outboundTag=direct dan mesti diabaikan.
      if(inRule==1 && line ~ /"domain"[ \t]*:[ \t]*\[[ \t]*$/) hasDom=1
      if(inRule==1 && hasDom==1 && line ~ /"outboundTag"[ \t]*:/){
        v=line;gsub(/.*"outboundTag"[ \t]*:[ \t]*"/,"",v);gsub(/".*/,"",v);print trim(v);exit
      }
      if(inRule==1 && brace<=0){inRule=0;brace=0;hasDom=0}
    }' "$1" 2>/dev/null || true
}

get_global_mode() {
  local w=0 v=0 d=0 s=0 u=0 m="" f
  for f in "${CFG_LIST[@]}"; do
    [ -f "$f" ] || continue
    m="$(get_mode_file "$f")"
    case "$m" in warp) w=1;; warp2) v=1;; direct) d=1;; socks5) s=1;; *) u=1;; esac
  done
  if   [ $w -eq 1 ] && [ $v -eq 0 ] && [ $d -eq 0 ] && [ $s -eq 0 ] && [ $u -eq 0 ]; then echo warp
  elif [ $v -eq 1 ] && [ $w -eq 0 ] && [ $d -eq 0 ] && [ $s -eq 0 ] && [ $u -eq 0 ]; then echo warp2
  elif [ $d -eq 1 ] && [ $w -eq 0 ] && [ $v -eq 0 ] && [ $s -eq 0 ] && [ $u -eq 0 ]; then echo direct
  elif [ $s -eq 1 ] && [ $w -eq 0 ] && [ $v -eq 0 ] && [ $d -eq 0 ] && [ $u -eq 0 ]; then echo socks5
  else echo mixed; fi
}

get_first_outbound_file() {
  awk '
    BEGIN{inOut=0;done=0}
    { if(done)next
      if(inOut==0){if($0 ~ /"outbounds"[ \t]*:[ \t]*\[/)inOut=1;next}
      if($0 ~ /"tag"[ \t]*:[ \t]*"[^"]*"/){t=$0;gsub(/.*"tag"[ \t]*:[ \t]*"/,"",t);gsub(/".*/,"",t);print t;done=1}
    }' "$1" 2>/dev/null || true
}

get_global_scope() {
  local f first
  for f in "${CFG_LIST[@]}"; do
    [ -f "$f" ] || continue
    first="$(get_first_outbound_file "$f")"
    if [ "$first" = "direct" ] || [ -z "$first" ]; then echo "list"; else echo "all"; fi
    return
  done
  echo "list"
}

get_fulltunnel_applied(){
  local f
  for f in "${CFG_LIST[@]}"; do
    [ -f "$f" ] || continue
    if grep -Eq '"port"[[:space:]]*:[[:space:]]*53[[:space:]]*,[[:space:]]*"outboundTag"[[:space:]]*:[[:space:]]*"direct"' "$f" \
      && grep -Eq '"network"[[:space:]]*:[[:space:]]*"udp"[[:space:]]*,[[:space:]]*"port"[[:space:]]*:[[:space:]]*443[[:space:]]*,[[:space:]]*"outboundTag"[[:space:]]*:[[:space:]]*"blocked"' "$f"; then
      echo yes
      return
    fi
  done
  echo no
}

domains_list_file_raw() {
  awk '
    BEGIN{inRule=0;brace=0;hasDom=0;inDom=0}
    function clean(s){gsub(/[",]/,"",s);sub(/^[ \t]+/,"",s);sub(/[ \t]+$/,"",s);return s}
    {
      line=$0
      if(line ~ /{[ \t]*$/){inRule=1;brace=1;hasDom=0;inDom=0}
      else if(inRule==1){if(index(line,"{")>0)brace++;if(index(line,"}")>0)brace--}
      if(inRule==1 && line ~ /"domain"[ \t]*:[ \t]*\[/){hasDom=1;inDom=1;next}
      if(inRule==1 && hasDom==1 && inDom==1){
        if(line ~ /^[ \t]*][ \t]*,?[ \t]*$/) exit
        if(line ~ /domain:/) print clean(line)
        next
      }
      if(inRule==1 && brace<=0){inRule=0;brace=0;hasDom=0;inDom=0}
    }' "$1" 2>/dev/null || true
}

apply_domains_file() {
  local f="$1" action="$2" param="${3:-}"
  awk -v ACTION="$action" -v PARAM="$param" '
    BEGIN{inRule=0;brace=0;hasDom=0;inDom=0;dn=0;hn=0;indent="";targetDone=0}
    function push_dom(s){if(s=="")return;for(i=1;i<=dn;i++)if(dom[i]==s)return;dom[++dn]=s}
    function clean(s){gsub(/[",]/,"",s);sub(/^[ \t]+/,"",s);sub(/[ \t]+$/,"",s);return s}
    function flush_block(closeLine){
      if(ACTION=="add"){push_dom(PARAM)}
      else if(ACTION=="del"){k=PARAM+0;if(k>=1&&k<=dn){for(i=k;i<dn;i++)dom[i]=dom[i+1];dn--}}
      else if(ACTION=="flush"){dn=0;push_dom(PARAM)}
      if(indent=="")indent="          "
      for(j=1;j<=hn;j++)print hdr[j]
      for(i=1;i<=dn;i++){if(i<dn)printf "%s\"%s\",\n",indent,dom[i];else printf "%s\"%s\"\n",indent,dom[i]}
      print closeLine; targetDone=1
    }
    {
      line=$0
      if(line ~ /{[ \t]*$/){inRule=1;brace=1;hasDom=0;inDom=0;dn=0;hn=0;indent=""}
      else if(inRule==1){if(index(line,"{")>0)brace++;if(index(line,"}")>0)brace--}
      if(targetDone==0 && inRule==1 && line ~ /"domain"[ \t]*:[ \t]*\[/){hasDom=1;inDom=1;print line;next}
      if(targetDone==0 && inRule==1 && hasDom==1 && inDom==1){
        if(indent=="" && match(line,/^[ \t]*/))indent=substr(line,RSTART,RLENGTH)
        if(line ~ /^[ \t]*][ \t]*,?[ \t]*$/){flush_block(line);inDom=0;next}
        if(line ~ /^[ \t]*#/){hdr[++hn]=line;next}
        if(line ~ /domain:/)push_dom(clean(line))
        next
      }
      print line
      if(inRule==1 && brace<=0){inRule=0;brace=0;hasDom=0;inDom=0}
    }' "$f" > "$f.tmp" && mv "$f.tmp" "$f"
}

replace_domain_block_file() {
  local f="$1" blk="$2"
  awk -v BLK="$blk" '
    BEGIN{inRule=0;brace=0;inDom=0;done=0}
    {
      line=$0
      if(line ~ /{[ \t]*$/){inRule=1;brace=1}
      else if(inRule==1){if(index(line,"{")>0)brace++;if(index(line,"}")>0)brace--}
      if(done==0 && inRule==1 && line ~ /"domain"[ \t]*:[ \t]*\[/){
        print line
        while((getline l < BLK)>0) print l
        close(BLK); inDom=1; next
      }
      if(done==0 && inDom==1){
        if(line ~ /^[ \t]*][ \t]*,?[ \t]*$/){print line;inDom=0;done=1;next}
        next
      }
      print line
      if(inRule==1 && brace<=0){inRule=0;brace=0}
    }' "$f" > "$f.tmp" && mv "$f.tmp" "$f"
}

build_global_domains() {
  local f d
  GLOBAL_DOMAINS=(); declare -gA _SEEN=()
  for f in "${CFG_LIST[@]}"; do
    [ -f "$f" ] || continue
    while IFS= read -r d; do
      [ -n "$d" ] || continue
      if [ -z "${_SEEN[$d]+x}" ]; then _SEEN["$d"]=1; GLOBAL_DOMAINS+=("$d"); fi
    done < <(domains_list_file_raw "$f" || true)
  done
}

show_domains_all() {
  local idx=0 f i
  echo; echo -e "${ORANGE}--------------------------------------${RESET}"
  echo -e "${WHITE}${BOLD}Current Domains (ANCHOR RULE)${RESET}"
  echo -e "${ORANGE}--------------------------------------${RESET}"
  for f in "${CFG_LIST[@]}"; do
    idx=$((idx+1)); [ -f "$f" ] || continue
    echo -e "${PINK}File #${idx}:${RESET} ${DIM}$(basename "$f")${RESET}"
    mapfile -t arr < <(domains_list_file_raw "$f" | sed '/^$/d' || true)
    if [ "${#arr[@]}" -eq 0 ]; then echo "  - (empty)"
    else for i in "${!arr[@]}"; do printf "  %3d) %s\n" $((i+1)) "${arr[$i]}"; done; fi
    echo
  done
  echo -e "${ORANGE}--------------------------------------${RESET}"; echo
}

show_domains_global() {
  build_global_domains
  echo; echo -e "${ORANGE}--------------------------------------${RESET}"
  echo -e "${WHITE}${BOLD}Domains (GLOBAL LIST)${RESET}"
  echo -e "${ORANGE}--------------------------------------${RESET}"
  if [ "${#GLOBAL_DOMAINS[@]}" -eq 0 ]; then echo "  - (empty)"
  else local i; for i in "${!GLOBAL_DOMAINS[@]}"; do printf "  %3d) %s\n" $((i+1)) "${GLOBAL_DOMAINS[$i]}"; done; fi
  echo -e "${ORANGE}--------------------------------------${RESET}"; echo
}

marker_text_for_mode() { return 0; }

set_marker_file() {
  # JSON config cannot contain C-style comments. Keep this function intentionally empty.
  return 0
}

ensure_first_outbound_file() {
  local f="$1" want="$2"
  awk -v WANT="$want" '
    BEGIN{inOut=0;collecting=0;nobj=0;depth=0}
    {
      if(inOut==0){print $0; if($0 ~ /"outbounds"[ \t]*:[ \t]*\[/){inOut=1;collecting=1} next}
      if(collecting==1){
        if(depth==0 && $0 ~ /^[ \t]*\][ \t]*,?[ \t]*$/){
          di=0; for(i=1;i<=nobj;i++){if(tag[i]==WANT){di=i;break}}
          on=0; if(di>0) order[++on]=di
          for(i=1;i<=nobj;i++) if(i!=di) order[++on]=i
          for(k=1;k<=on;k++){
            idx=order[k]; m=split(buf[idx],L,"\n")
            for(j=1;j<=m;j++){cur=L[j]; if(j==m){sub(/,[ \t]*$/,"",cur); if(k<on)cur=cur ","} print cur}
          }
          print $0; inOut=0; collecting=0; next
        }
        line=$0
        o=gsub(/[{]/,"&",line); c=gsub(/[}]/,"&",line)
        if(depth==0 && o>0){nobj++;buf[nobj]=$0;tag[nobj]=""} else {buf[nobj]=buf[nobj] "\n" $0}
        if($0 ~ /"tag"[ \t]*:[ \t]*"[^"]*"/){t=$0;gsub(/.*"tag"[ \t]*:[ \t]*"/,"",t);gsub(/".*/,"",t);tag[nobj]=t}
        depth += o - c; next
      }
      print $0
    }' "$f" > "$f.tmp" && mv "$f.tmp" "$f"
}

set_domain_strategy_file() {
  local f="$1" strat="$2"
  awk -v STRAT="$strat" '
    BEGIN{inR=0;done=0}
    {
      line=$0
      if(inR==0 && line ~ /"routing"[ \t]*:[ \t]*\{/) inR=1
      if(inR==1 && done==0 && line ~ /"domainStrategy"[ \t]*:/){
        sub(/"domainStrategy"[ \t]*:[ \t]*"[^"]*"/,"\"domainStrategy\": \"" STRAT "\"",line); done=1
      }
      print line
    }' "$f" > "$f.tmp" && mv "$f.tmp" "$f"
}

remove_fulltunnel_rules_file() {
  awk '
    /#[ \t]*XRAYMENU-FULLTUNNEL/ {next}
    /"type"[ \t]*:[ \t]*"field".*"port"[ \t]*:[ \t]*53[ ,].*"outboundTag"[ \t]*:[ \t]*"direct"/ {next}
    /"type"[ \t]*:[ \t]*"field".*"network"[ \t]*:[ \t]*"udp".*"port"[ \t]*:[ \t]*443.*"outboundTag"[ \t]*:[ \t]*"blocked"/ {next}
    {print}' "$1" > "$1.tmp" && mv "$1.tmp" "$1"
}

add_fulltunnel_rules_file() {
  local f="$1"
  remove_fulltunnel_rules_file "$f"
  awk '
    BEGIN{done=0}
    {
      print $0
      if(done==0 && $0 ~ /"rules"[ \t]*:[ \t]*\[/){
        match($0,/^[ \t]*/); ind=substr($0,RSTART,RLENGTH) "  "
        print ind "{ \"type\": \"field\", \"port\": 53, \"outboundTag\": \"direct\" },"
        print ind "{ \"type\": \"field\", \"network\": \"udp\", \"port\": 443, \"outboundTag\": \"blocked\" },"
        done=1
      }
    }' "$f" > "$f.tmp" && mv "$f.tmp" "$f"
}

# ===== DOMAIN SNI/HTTP SNIFFING =====
# Add sniffing only to real VLESS inbounds. Never touch the API dokodemo-door inbound.
# This keeps config.json / none.json valid JSON and allows domain routing to work.
ensure_inbound_sniffing_file() {
  local f="$1"
  [ -f "$f" ] || return 0

  awk '
    BEGIN { inInbounds=0; inObj=0; depth=0; hasSniff=0; isVless=0; n=0 }
    {
      line=$0

      if (inInbounds==0) {
        print line
        if (line ~ /"inbounds"[ \t]*:[ \t]*\[/) inInbounds=1
        next
      }

      if (inObj==0 && line ~ /^[ \t]*\][ \t]*,?[ \t]*$/) {
        print line
        inInbounds=0
        next
      }

      if (inObj==0 && line ~ /^[ \t]*\{[ \t]*$/) {
        inObj=1; depth=1; hasSniff=0; isVless=0; n=1; buf[n]=line
        next
      }

      if (inObj==1) {
        n++
        buf[n]=line
        if (line ~ /"protocol"[ \t]*:[ \t]*"vless"/) isVless=1
        if (line ~ /"sniffing"[ \t]*:/) hasSniff=1

        tmp=line
        o=gsub(/\{/,"&",tmp)
        c=gsub(/\}/,"&",tmp)
        depth += o-c

        if (depth<=0) {
          if (isVless && !hasSniff && n>=3) {
            prev=n-1
            while (prev>1 && buf[prev] ~ /^[ \t]*$/) prev--
            if (prev>1 && buf[prev] !~ /,[ \t]*$/) buf[prev]=buf[prev] ","

            for (i=1; i<n; i++) print buf[i]
            match(buf[n], /^[ \t]*/)
            base=substr(buf[n], RSTART, RLENGTH)
            ind=base "  "
            print ind "\"sniffing\": {"
            print ind "  \"enabled\": true,"
            print ind "  \"destOverride\": [\"http\", \"tls\"],"
            print ind "  \"routeOnly\": true"
            print ind "}"
            print buf[n]
          } else {
            for (i=1; i<=n; i++) print buf[i]
          }
          delete buf
          inObj=0; depth=0; hasSniff=0; isVless=0; n=0
        }
        next
      }

      print line
    }
  ' "$f" > "$f.tmp" && mv "$f.tmp" "$f"
}


apply_dns_tweak_file() {
  local f="$1" scope="$2"
  if [ "$scope" = "all" ]; then
    set_domain_strategy_file "$f" "AsIs"; add_fulltunnel_rules_file "$f"
  else
    set_domain_strategy_file "$f" "IPIfNonMatch"; remove_fulltunnel_rules_file "$f"
  fi
}

# ===== EXCLUDE / BYPASS (rule 1-baris, di ATAS array rules) =====
get_exclude_domains_file() {
  awk '
    BEGIN{arm=0}
    {
      line=$0
      if(arm==0){ if(line ~ /XRAYMENU-EXCLUDE/) arm=1; next }
      if(line ~ /{/ && line ~ /}/){
        n=split(line,a,"\""); for(i=1;i<=n;i++) if(a[i] ~ /^domain:/) print a[i]
        arm=0; next
      }
      if(line ~ /^[ \t]*}[ \t]*,?[ \t]*$/){arm=0;next}
      n=split(line,a,"\""); for(i=1;i<=n;i++) if(a[i] ~ /^domain:/) print a[i]
    }' "$1" 2>/dev/null || true
}

remove_exclude_rule_file() {
  awk '
    # Exclude rules generated by this script are single-line field rules with
    # outboundTag=direct and a domain array. Remove only those one-line rules.
    /^[[:space:]]*\{[[:space:]]*"type"[[:space:]]*:[[:space:]]*"field".*"outboundTag"[[:space:]]*:[[:space:]]*"direct".*"domain"[[:space:]]*:[[:space:]]*\[[^]]*\][[:space:]]*\}[[:space:]]*,?[[:space:]]*$/ {next}
    /XRAYMENU-EXCLUDE/ {next}
    {print}
  ' "$1" > "$1.tmp" && mv "$1.tmp" "$1"
}

insert_exclude_rule_file() {
  local f="$1" ruleline="$2"
  awk -v RL="$ruleline" '
    BEGIN{done=0}
    {
      print $0
      if(done==0 && $0 ~ /"rules"[ \t]*:[ \t]*\[/){
        match($0,/^[ \t]*/); ind=substr($0,RSTART,RLENGTH) "  "
        print ind RL
        done=1
      }
    }' "$f" > "$f.tmp" && mv "$f.tmp" "$f"
}

exclude_global_list() {
  local f d; declare -A seen=()
  EXCLUDE_GLOBAL=()
  for f in "${CFG_LIST[@]}"; do
    [ -f "$f" ] || continue
    while IFS= read -r d; do
      [ -n "$d" ] || continue
      if [ -z "${seen[$d]+x}" ]; then seen["$d"]=1; EXCLUDE_GLOBAL+=("$d"); fi
    done < <(get_exclude_domains_file "$f" || true)
  done
}

write_exclude_all() {
  local doms=("$@") f i list=""
  for i in "${!doms[@]}"; do
    if [ -z "$list" ]; then list="\"${doms[$i]}\""; else list="$list, \"${doms[$i]}\""; fi
  done
  for f in "${CFG_LIST[@]}"; do
    [ -f "$f" ] || continue
    backup "$f"
    remove_exclude_rule_file "$f"
    if [ "${#doms[@]}" -gt 0 ]; then
      insert_exclude_rule_file "$f" "{ \"type\": \"field\", \"outboundTag\": \"direct\", \"domain\": [$list] },"
    fi
  done
}

manage_exclude() {
  while true; do
    clear
    exclude_global_list
    echo -e "${RED}${BOLD}EXCLUDE / BYPASS LIST${RESET} ${DIM}${GREY}(sentiasa lalu DIRECT)${RESET}"
    echo -e "${DIM}${GREY}Berguna masa mode WARP/SOCKS5 = SEMUA trafik.${RESET}"; echo
    if [ "${#EXCLUDE_GLOBAL[@]}" -eq 0 ]; then echo -e "  ${GREY}(kosong)${RESET}"
    else local i; for i in "${!EXCLUDE_GLOBAL[@]}"; do printf "  %3d) %s\n" $((i+1)) "${EXCLUDE_GLOBAL[$i]}"; done; fi
    echo
    echo -e "  ${GREEN}${BOLD}a${RESET}) Tambah   ${YELLOW}${BOLD}d${RESET}) Buang no.   ${RED}${BOLD}c${RESET}) Clear semua   ${GREY}${BOLD}0${RESET}) Back"
    read -rp "$(echo -e "  ${CYAN}Pilih:${RESET} ")" ex
    case "$ex" in
      a|A)
        echo; echo -e "${YELLOW}Masukkan domain (1 baris 1). ENTER kosong = tamat.${RESET}"; echo
        local input=() line
        while true; do read -rp "> " line || true; line="${line// /}"; [ -z "$line" ] && break; input+=("$line"); done
        [ "${#input[@]}" -gt 0 ] || { info "Tiada input."; sleep 1; continue; }
        local merged=() d; declare -A seen2=()
        for d in "${EXCLUDE_GLOBAL[@]}"; do seen2["$d"]=1; merged+=("$d"); done
        for d in "${input[@]}"; do
          d="${d// /}"; [ -n "$d" ] || continue
          [[ "$d" != domain:* ]] && d="domain:$d"
          if [ -z "${seen2[$d]+x}" ]; then seen2["$d"]=1; merged+=("$d"); fi
        done
        write_exclude_all "${merged[@]}"
        ok "Exclude dikemas kini (${#merged[@]} domain)"
        restart_xray_all
        read -rp "$(echo -e "  ${DIM}${GREY}Enter...${RESET}")" _
        ;;
      d|D)
        [ "${#EXCLUDE_GLOBAL[@]}" -gt 0 ] || { info "Kosong."; sleep 1; continue; }
        read -rp "Nombor nak buang 1..${#EXCLUDE_GLOBAL[@]} (0 batal): " n
        [[ "$n" =~ ^[0-9]+$ ]] || { info "Mesti nombor."; sleep 1; continue; }
        [ "$n" -eq 0 ] && continue
        { [ "$n" -ge 1 ] && [ "$n" -le "${#EXCLUDE_GLOBAL[@]}" ]; } || { info "Tak sah."; sleep 1; continue; }
        local remaining=() i
        for i in "${!EXCLUDE_GLOBAL[@]}"; do [ "$i" -ne "$((n-1))" ] && remaining+=("${EXCLUDE_GLOBAL[$i]}"); done
        if [ "${#remaining[@]}" -gt 0 ]; then write_exclude_all "${remaining[@]}"; else write_exclude_all; fi
        ok "Dibuang. Baki ${#remaining[@]} domain"
        restart_xray_all
        read -rp "$(echo -e "  ${DIM}${GREY}Enter...${RESET}")" _
        ;;
      c|C)
        read -rp "CONFIRM clear SEMUA exclude? type YES: " ans
        [ "$ans" = "YES" ] || { info "Cancelled."; sleep 1; continue; }
        write_exclude_all
        ok "Exclude list dikosongkan."
        restart_xray_all
        read -rp "$(echo -e "  ${DIM}${GREY}Enter...${RESET}")" _
        ;;
      0) return ;;
      *) info "Invalid"; sleep 1 ;;
    esac
  done
}

socks5_outbound_exists_file(){ grep -Eq '"tag"[[:space:]]*:[[:space:]]*"socks5"' "$1"; }
warp2_outbound_exists_file(){ grep -Eq '"tag"[[:space:]]*:[[:space:]]*"warp2"' "$1"; }

trim_value() {
  local value="$1"
  value="${value#"${value%%[![:space:]]*}"}"
  value="${value%"${value##*[![:space:]]}"}"
  printf '%s' "$value"
}

validate_safe_json_value() {
  local label="$1" value="$2"
  [[ "$value" != *\"* && "$value" != *\\* ]] || die "$label mengandungi aksara yang tidak dibenarkan."
}

validate_wg_key() {
  local label="$1" value="$2"
  [[ "$value" =~ ^[A-Za-z0-9+/]{43}=$ ]] || die "$label bukan key WireGuard Base64 yang sah."
}

csv_to_json_array() {
  local input="$1" item output="" old_ifs="$IFS"
  IFS=','
  read -ra items <<< "$input"
  IFS="$old_ifs"
  for item in "${items[@]}"; do
    item="$(trim_value "$item")"
    [ -n "$item" ] || continue
    validate_safe_json_value "Nilai senarai" "$item"
    if [ -n "$output" ]; then output+=", "; fi
    output+="\"$item\""
  done
  [ -n "$output" ] || return 1
  printf '[%s]' "$output"
}

validate_reserved_bytes() {
  local input="$1" part old_ifs="$IFS"
  [ -z "$input" ] && return 0
  IFS=','
  read -ra parts <<< "$input"
  IFS="$old_ifs"
  [ "${#parts[@]}" -eq 3 ] || die "Reserved mesti 3 nombor, contoh 0,0,0."
  for part in "${parts[@]}"; do
    part="$(trim_value "$part")"
    [[ "$part" =~ ^[0-9]+$ ]] || die "Reserved mesti nombor."
    [ "$part" -ge 0 ] && [ "$part" -le 255 ] || die "Reserved mesti antara 0 hingga 255."
  done
}

reserved_to_json_array() {
  local input="$1" part output="" old_ifs="$IFS"
  IFS=','
  read -ra parts <<< "$input"
  IFS="$old_ifs"
  for part in "${parts[@]}"; do
    part="$(trim_value "$part")"
    if [ -n "$output" ]; then output+=", "; fi
    output+="$part"
  done
  printf '[%s]' "$output"
}

prompt_warp2_details() {
  local input=""
  WG_MTU="1280"; WG_PRESHARED_KEY=""; WG_KEEPALIVE="0"
  WG_RESERVED=""; WG_NO_KERNEL_TUN="true"; WG_DOMAIN_STRATEGY="ForceIP"
  echo
  echo -e "${YELLOW}Isi maklumat WireGuard untuk WARP Version 2:${RESET}"
  echo -e "${DIM}${GREY}DNS dari fail WireGuard tidak dimasukkan kerana outbound Xray guna DNS Xray.${RESET}"

  read -rsp "  PrivateKey                         : " WG_PRIVATE_KEY
  echo
  WG_PRIVATE_KEY="$(trim_value "$WG_PRIVATE_KEY")"
  [ -n "$WG_PRIVATE_KEY" ] || die "PrivateKey kosong."
  validate_safe_json_value "PrivateKey" "$WG_PRIVATE_KEY"
  validate_wg_key "PrivateKey" "$WG_PRIVATE_KEY"

  read -rp "  Address (pisahkan dengan koma)     : " WG_ADDRESS
  WG_ADDRESS="$(trim_value "$WG_ADDRESS")"
  [ -n "$WG_ADDRESS" ] || die "Address kosong."
  csv_to_json_array "$WG_ADDRESS" >/dev/null || die "Address tidak sah."

  read -rp "  PublicKey                          : " WG_PUBLIC_KEY
  WG_PUBLIC_KEY="$(trim_value "$WG_PUBLIC_KEY")"
  [ -n "$WG_PUBLIC_KEY" ] || die "PublicKey kosong."
  validate_safe_json_value "PublicKey" "$WG_PUBLIC_KEY"
  validate_wg_key "PublicKey" "$WG_PUBLIC_KEY"

  read -rp "  AllowedIPs [0.0.0.0/0, ::/0]      : " WG_ALLOWED_IPS
  WG_ALLOWED_IPS="$(trim_value "$WG_ALLOWED_IPS")"
  [ -n "$WG_ALLOWED_IPS" ] || WG_ALLOWED_IPS="0.0.0.0/0, ::/0"
  csv_to_json_array "$WG_ALLOWED_IPS" >/dev/null || die "AllowedIPs tidak sah."

  read -rp "  Endpoint [engage.cloudflareclient.com:2408]: " WG_ENDPOINT
  WG_ENDPOINT="$(trim_value "$WG_ENDPOINT")"
  [ -n "$WG_ENDPOINT" ] || WG_ENDPOINT="engage.cloudflareclient.com:2408"
  [[ "$WG_ENDPOINT" =~ :([0-9]{1,5})$ ]] || die "Endpoint mesti dalam format host:port."
  [ "${BASH_REMATCH[1]}" -ge 1 ] && [ "${BASH_REMATCH[1]}" -le 65535 ] || die "Port Endpoint tidak sah."
  validate_safe_json_value "Endpoint" "$WG_ENDPOINT"

  read -rp "  MTU [1280]                         : " input
  input="$(trim_value "$input")"; [ -n "$input" ] && WG_MTU="$input"
  [[ "$WG_MTU" =~ ^[0-9]+$ ]] || die "MTU mesti nombor."
  [ "$WG_MTU" -ge 576 ] && [ "$WG_MTU" -le 9000 ] || die "MTU mesti antara 576 hingga 9000."

  read -rsp "  PresharedKey (kosong=tiada)        : " WG_PRESHARED_KEY
  echo
  WG_PRESHARED_KEY="$(trim_value "$WG_PRESHARED_KEY")"
  validate_safe_json_value "PresharedKey" "$WG_PRESHARED_KEY"
  [ -z "$WG_PRESHARED_KEY" ] || validate_wg_key "PresharedKey" "$WG_PRESHARED_KEY"

  read -rp "  PersistentKeepalive [0]            : " input
  input="$(trim_value "$input")"; [ -n "$input" ] && WG_KEEPALIVE="$input"
  [[ "$WG_KEEPALIVE" =~ ^[0-9]+$ ]] || die "PersistentKeepalive mesti nombor."
  [ "$WG_KEEPALIVE" -le 65535 ] || die "PersistentKeepalive terlalu besar."

  read -rp "  Reserved (contoh 0,0,0; kosong=tiada): " WG_RESERVED
  WG_RESERVED="$(trim_value "$WG_RESERVED")"
  validate_reserved_bytes "$WG_RESERVED"

  read -rp "  noKernelTun [true, untuk 2 servis] : " input
  input="$(trim_value "$input")"; [ -n "$input" ] && WG_NO_KERNEL_TUN="${input,,}"
  [[ "$WG_NO_KERNEL_TUN" = "true" || "$WG_NO_KERNEL_TUN" = "false" ]] || die "noKernelTun mesti true atau false."

  read -rp "  domainStrategy [ForceIP]           : " input
  input="$(trim_value "$input")"; [ -n "$input" ] && WG_DOMAIN_STRATEGY="$input"
  case "$WG_DOMAIN_STRATEGY" in
    ForceIP|ForceIPv4|ForceIPv6|ForceIPv4v6|ForceIPv6v4) ;;
    *) die "domainStrategy tidak sah." ;;
  esac
}

remove_warp2_outbound_file() {
  awk '
    BEGIN{inOut=0;inObj=0;depth=0;n=0;isWarp2=0}
    {
      line=$0
      if(inOut==0){
        print line
        if(line ~ /"outbounds"[ \t]*:[ \t]*\[/) inOut=1
        next
      }
      if(inObj==0 && line ~ /^[ \t]*{[ \t]*$/){
        inObj=1;depth=1;n=1;buf[n]=line;isWarp2=0;next
      }
      if(inObj==1){
        n++;buf[n]=line
        if(line ~ /"tag"[ \t]*:[ \t]*"warp2"/) isWarp2=1
        tmp=line;o=gsub(/{/,"&",tmp);c=gsub(/}/,"&",tmp);depth+=o-c
        if(depth<=0){
          if(isWarp2==0) for(i=1;i<=n;i++) print buf[i]
          inObj=0;depth=0;n=0;isWarp2=0;delete buf
        }
        next
      }
      print line
      if(line ~ /^[ \t]*][ \t]*,?[ \t]*$/) inOut=0
    }' "$1" > "$1.tmp" && mv "$1.tmp" "$1"
}

insert_warp2_outbound_file() {
  local f="$1" blk addr_json allowed_json reserved_json=""
  blk="$(mktemp)"
  addr_json="$(csv_to_json_array "$WG_ADDRESS")"
  allowed_json="$(csv_to_json_array "$WG_ALLOWED_IPS")"
  [ -n "$WG_RESERVED" ] && reserved_json="$(reserved_to_json_array "$WG_RESERVED")"
  {
    echo "    {"
    echo "      \"protocol\": \"wireguard\","
    echo "      \"tag\": \"${WARP2_TAG}\","
    echo "      \"settings\": {"
    echo "        \"secretKey\": \"${WG_PRIVATE_KEY}\","
    echo "        \"address\": ${addr_json},"
    echo "        \"peers\": ["
    echo "          {"
    echo "            \"endpoint\": \"${WG_ENDPOINT}\","
    echo "            \"publicKey\": \"${WG_PUBLIC_KEY}\","
    [ -n "$WG_PRESHARED_KEY" ] && echo "            \"preSharedKey\": \"${WG_PRESHARED_KEY}\","
    echo "            \"keepAlive\": ${WG_KEEPALIVE},"
    echo "            \"allowedIPs\": ${allowed_json}"
    echo "          }"
    echo "        ],"
    echo "        \"noKernelTun\": ${WG_NO_KERNEL_TUN},"
    echo "        \"mtu\": ${WG_MTU},"
    [ -n "$reserved_json" ] && echo "        \"reserved\": ${reserved_json},"
    echo "        \"domainStrategy\": \"${WG_DOMAIN_STRATEGY}\""
    echo "      }"
    echo "    },"
  } > "$blk"
  awk -v BLK="$blk" '
    BEGIN{inOut=0;inObj=0;brace=0;done=0}
    {
      line=$0;print line
      if(done==1) next
      if(inOut==0){if(line ~ /"outbounds"[ \t]*:[ \t]*\[/)inOut=1;next}
      if(inObj==0 && line ~ /^[ \t]*{[ \t]*$/){inObj=1;brace=1;next}
      if(inObj==1){
        tmp=line;o=gsub(/{/,"&",tmp);c=gsub(/}/,"&",tmp);brace+=o-c
        if(brace<=0){while((getline l < BLK)>0)print l;close(BLK);done=1}
      }
    }' "$f" > "$f.tmp" && mv "$f.tmp" "$f"
  rm -f "$blk"
}

upsert_warp2_outbound_file() {
  local f="$1"
  warp2_outbound_exists_file "$f" && remove_warp2_outbound_file "$f"
  insert_warp2_outbound_file "$f"
}

prompt_socks5_details() {
  echo; echo -e "${YELLOW}Isi maklumat server SOCKS5:${RESET}"
  read -rp "  Address (IP/host): " SOCKS5_ADDR
  read -rp "  Port             : " SOCKS5_PORT
  read -rp "  User (kosong=skip): " SOCKS5_USER
  read -rsp "  Pass (kosong=skip): " SOCKS5_PASS
  echo
  SOCKS5_ADDR="${SOCKS5_ADDR// /}"; SOCKS5_PORT="${SOCKS5_PORT// /}"
  [ -n "$SOCKS5_ADDR" ] || die "Address kosong."
  [[ "$SOCKS5_PORT" =~ ^[0-9]+$ ]] || die "Port mesti nombor."
  [ "$SOCKS5_PORT" -ge 1 ] && [ "$SOCKS5_PORT" -le 65535 ] || die "Port mesti antara 1 hingga 65535."
}

json_escape_string() {
  local value="$1"
  value="${value//\\/\\\\}"
  value="${value//\"/\\\"}"
  value="${value//$'\t'/\\t}"
  value="${value//$'\r'/\\r}"
  value="${value//$'\n'/\\n}"
  printf '%s' "$value"
}

insert_socks5_outbound_file() {
  local f="$1" blk esc_addr esc_user esc_pass
  blk="$(mktemp)"
  esc_addr="$(json_escape_string "$SOCKS5_ADDR")"
  esc_user="$(json_escape_string "$SOCKS5_USER")"
  esc_pass="$(json_escape_string "$SOCKS5_PASS")"
  {
    echo "    {"
    echo "      \"protocol\": \"socks\","
    echo "      \"tag\": \"${SOCKS5_TAG}\","
    echo "      \"settings\": {"
    echo "        \"servers\": ["
    echo "          {"
    if [ -n "$SOCKS5_USER" ] || [ -n "$SOCKS5_PASS" ]; then
      echo "            \"address\": \"${esc_addr}\","
      echo "            \"port\": ${SOCKS5_PORT},"
      echo "            \"users\": ["
      echo "              { \"user\": \"${esc_user}\", \"pass\": \"${esc_pass}\" }"
      echo "            ]"
    else
      echo "            \"address\": \"${esc_addr}\","
      echo "            \"port\": ${SOCKS5_PORT}"
    fi
    echo "          }"
    echo "        ]"
    echo "      }"
    echo "    },"
  } > "$blk"
  awk -v BLK="$blk" '
    BEGIN{inOut=0;inObj=0;brace=0;done=0}
    {
      line=$0; print line
      if(done==1) next
      if(inOut==0){if(line ~ /"outbounds"[ \t]*:[ \t]*\[/)inOut=1;next}
      if(inObj==0 && line ~ /^[ \t]*{[ \t]*$/){inObj=1;brace=1;next}
      if(inObj==1){
        o=gsub(/[{]/,"&",line); c=gsub(/[}]/,"&",line); brace += o - c
        if(brace<=0){while((getline l < BLK)>0)print l; close(BLK); done=1}
        next
      }
    }' "$f" > "$f.tmp" && mv "$f.tmp" "$f"
  rm -f "$blk"
}

remove_socks5_outbound_file() {
  awk '
    BEGIN{inOut=0;nobj=0;depth=0}
    {
      if(inOut==0){
        print $0
        if($0 ~ /"outbounds"[ \t]*:[ \t]*\[/) inOut=1
        next
      }
      if(depth==0 && $0 ~ /^[ \t]*][ \t]*,?[ \t]*$/){
        kept=0
        for(i=1;i<=nobj;i++) if(tag[i]!="socks5") order[++kept]=i
        for(k=1;k<=kept;k++){
          idx=order[k];m=split(buf[idx],lines,"\n")
          for(j=1;j<=m;j++){
            current=lines[j]
            if(j==m){
              sub(/,[ \t]*$/,"",current)
              if(k<kept) current=current ","
            }
            print current
          }
        }
        print $0
        inOut=0
        next
      }
      line=$0
      tmp=line;o=gsub(/{/,"&",tmp);c=gsub(/}/,"&",tmp)
      if(depth==0 && o>0){
        nobj++;buf[nobj]=line;tag[nobj]=""
      } else {
        buf[nobj]=buf[nobj] "\n" line
      }
      if(line ~ /"tag"[ \t]*:[ \t]*"[^"]*"/){
        value=line
        gsub(/.*"tag"[ \t]*:[ \t]*"/,"",value)
        gsub(/".*/,"",value)
        tag[nobj]=value
      }
      depth+=o-c
    }' "$1" > "$1.tmp" && mv "$1.tmp" "$1"
}

update_socks5_outbound_file() {
  local f="$1"
  remove_socks5_outbound_file "$f"
  insert_socks5_outbound_file "$f"
}

set_mode_file() {
  local f="$1" mode="$2"
  awk -v MODE="$mode" '
    BEGIN{inRule=0;brace=0;hasDom=0;done=0}
    {
      line=$0
      if(line ~ /{[ \t]*$/){inRule=1;brace=1;hasDom=0}
      else if(inRule==1){if(index(line,"{")>0)brace++;if(index(line,"}")>0)brace--}
      # Jangan tersentuh rule EXCLUDE satu baris; ubah anchor DOMAIN LIST sahaja.
      if(done==0 && inRule==1 && line ~ /"domain"[ \t]*:[ \t]*\[[ \t]*$/) hasDom=1
      if(done==0 && inRule==1 && hasDom==1 && line ~ /"outboundTag"[ \t]*:/){
        sub(/"(warp|warp2|direct|socks5)"/,"\"" MODE "\"",line); done=1
      }
      print line
      if(inRule==1 && brace<=0){inRule=0;brace=0;hasDom=0}
    }' "$f" > "$f.tmp" && mv "$f.tmp" "$f"
}

prompt_scope() {
  local title="$1" a
  {
    echo -e ""
    echo -e "${YELLOW}${BOLD}Pilih skop untuk mode ${title}:${RESET}"
    echo -e "   ${GREEN}${BOLD}1${RESET}) Hanya ${WHITE}DOMAIN LIST${RESET} lalu ${title}"
    echo -e "   ${RED}${BOLD}2${RESET}) ${WHITE}SEMUA trafik${RESET} lalu ${title} ${DIM}${GREY}(auto DNS/QUIC fix)${RESET}"
    echo -e "   ${DIM}${GREY}(Exclude list tetap DIRECT dalam kedua-dua skop)${RESET}"
  } >&2
  read -rp "$(echo -e "  ${CYAN}Skop [1/2] (default 1):${RESET} ")" a
  case "$a" in 2) echo "all";; *) echo "list";; esac
}

apply_mode_all() {
  local mode="$1" scope="$2" changed=0 skipped=0 f firsttag
  if [ "$scope" = "all" ]; then firsttag="$mode"; else firsttag="direct"; fi
  for f in "${CFG_LIST[@]}"; do
    [ -f "$f" ] || { skipped=$((skipped+1)); continue; }
    backup "$f"
    set_mode_file "$f" "$mode"
    set_marker_file "$f" "$mode"
    ensure_first_outbound_file "$f" "$firsttag"
    apply_dns_tweak_file "$f" "$scope"
    ensure_inbound_sniffing_file "$f"
    changed=$((changed+1))
  done
  if [ "$scope" = "all" ]; then ok "Mode: ${mode} | Skop: SEMUA trafik + DNS/QUIC fix (changed=$changed skipped=$skipped)"
  else ok "Mode: ${mode} | Skop: domain list sahaja (changed=$changed skipped=$skipped)"; fi
  restart_xray_all
}

do_warp(){ local scope; scope="$(prompt_scope "WARP V1")"; apply_mode_all "warp" "$scope"; }

enable_warp2_mode() {
  prompt_warp2_details
  local scope; scope="$(prompt_scope "WARP V2")"
  local firsttag; if [ "$scope" = "all" ]; then firsttag="$WARP2_TAG"; else firsttag="direct"; fi
  local changed=0 skipped=0 f
  for f in "${CFG_LIST[@]}"; do
    [ -f "$f" ] || { skipped=$((skipped+1)); continue; }
    backup "$f"
    upsert_warp2_outbound_file "$f"
    set_marker_file "$f" "$WARP2_TAG"
    set_mode_file "$f" "$WARP2_TAG"
    ensure_first_outbound_file "$f" "$firsttag"
    apply_dns_tweak_file "$f" "$scope"
    ensure_inbound_sniffing_file "$f"
    changed=$((changed+1))
  done
  if [ "$scope" = "all" ]; then ok "WARP V2 WireGuard | Skop: SEMUA trafik + DNS/QUIC fix (changed=$changed skipped=$skipped)"
  else ok "WARP V2 WireGuard | Skop: domain list sahaja (changed=$changed skipped=$skipped)"; fi
  restart_xray_all
}

do_freedom(){ apply_mode_all "direct" "list"; }

enable_socks5_mode() {
  local f need=0
  for f in "${CFG_LIST[@]}"; do [ -f "$f" ] || continue; socks5_outbound_exists_file "$f" || { need=1; break; }; done
  [ "$need" -eq 1 ] && { info "Outbound 'socks5' belum wujud — sila isi."; prompt_socks5_details; }
  local scope; scope="$(prompt_scope "SOCKS5")"
  local firsttag; if [ "$scope" = "all" ]; then firsttag="socks5"; else firsttag="direct"; fi
  local changed=0 skipped=0
  for f in "${CFG_LIST[@]}"; do
    [ -f "$f" ] || { skipped=$((skipped+1)); continue; }
    backup "$f"
    socks5_outbound_exists_file "$f" || insert_socks5_outbound_file "$f"
    set_marker_file "$f" "socks5"
    set_mode_file "$f" "socks5"
    ensure_first_outbound_file "$f" "$firsttag"
    apply_dns_tweak_file "$f" "$scope"
    ensure_inbound_sniffing_file "$f"
    changed=$((changed+1))
  done
  if [ "$scope" = "all" ]; then ok "SOCKS5 | Skop: SEMUA trafik + DNS/QUIC fix (changed=$changed skipped=$skipped)"
  else ok "SOCKS5 | Skop: domain list sahaja (changed=$changed skipped=$skipped)"; fi
  restart_xray_all
}

edit_socks5_server() {
  prompt_socks5_details
  local changed=0 skipped=0 f keep
  for f in "${CFG_LIST[@]}"; do
    [ -f "$f" ] || { skipped=$((skipped+1)); continue; }
    keep="$(get_first_outbound_file "$f")"; [ -n "$keep" ] || keep="direct"
    backup "$f"
    if socks5_outbound_exists_file "$f"; then update_socks5_outbound_file "$f"; else insert_socks5_outbound_file "$f"; fi
    ensure_first_outbound_file "$f" "$keep"
    changed=$((changed+1))
  done
  ok "SOCKS5 server updated (changed=$changed skipped=$skipped)"
  restart_xray_all
}

load_preset_all() {
  echo
  echo -e "${GOLD}${BOLD}Muat PRESET domain${RESET} ${DIM}${GREY}(streaming, bank MY, Astro, Ott, CDN)${RESET}"
  echo -e "${DIM}${GREY}Domain custom sedia ada dikekalkan di bawah (CUSTOM).${RESET}"
  read -rp "$(echo -e "  ${CYAN}Teruskan? type YES:${RESET} ")" ans
  [ "$ans" = "YES" ] || { info "Cancelled."; return 0; }

  local ptype=() pval=() line
  while IFS= read -r line; do
    line="${line%$'\r'}"
    [ -z "${line//[[:space:]]/}" ] && continue
    if [[ "$line" == \#* ]]; then ptype+=("c"); pval+=("$line")
    else
      line="${line//[[:space:]]/}"
      [[ "$line" != domain:* ]] && line="domain:$line"
      ptype+=("d"); pval+=("$line")
    fi
  done < <(preset_domains_raw)

  declare -A pset=(); local i
  for i in "${!ptype[@]}"; do [ "${ptype[$i]}" = "d" ] && pset["${pval[$i]}"]=1; done

  local changed=0 skipped=0 f d
  for f in "${CFG_LIST[@]}"; do
    [ -f "$f" ] || { skipped=$((skipped+1)); continue; }
    backup "$f"
    local cval=() has_custom=0
    while IFS= read -r d; do
      [ -n "$d" ] || continue
      if [ -z "${pset[$d]+x}" ]; then has_custom=1; cval+=("$d"); fi
    done < <(domains_list_file_raw "$f" || true)

    local atype=() aval=()
    for i in "${!ptype[@]}"; do atype+=("${ptype[$i]}"); aval+=("${pval[$i]}"); done
    if [ "$has_custom" -eq 1 ]; then
      atype+=("c"); aval+=("# ===== CUSTOM (KEKAL) =====")
      for i in "${!cval[@]}"; do atype+=("d"); aval+=("${cval[$i]}"); done
    fi

    local last=-1
    for i in "${!atype[@]}"; do [ "${atype[$i]}" = "d" ] && last=$i; done

    local ind
    ind="$(awk '/"domain"[ \t]*:[ \t]*\[[ \t]*$/{match($0,/^[ \t]*/); print substr($0,RSTART,RLENGTH) "  "; exit}' "$f")"
    [ -n "$ind" ] || ind="          "

    local blk; blk="$(mktemp)"
    for i in "${!atype[@]}"; do
      if [ "${atype[$i]}" = "c" ]; then printf '%s%s\n' "$ind" "${aval[$i]}" >> "$blk"
      else
        if [ "$i" -eq "$last" ]; then printf '%s"%s"\n' "$ind" "${aval[$i]}" >> "$blk"
        else printf '%s"%s",\n' "$ind" "${aval[$i]}" >> "$blk"; fi
      fi
    done
    replace_domain_block_file "$f" "$blk"
    rm -f "$blk"
    changed=$((changed+1))
  done
  ok "Preset dimuat (changed=$changed skipped=$skipped)"
  show_domains_all
  restart_xray_all
}

add_domain_all() {
  show_domains_global
  echo; echo -e "${YELLOW}Masukkan domain (1 baris 1). ENTER kosong = tamat.${RESET}"; echo
  local input=() line
  while true; do read -rp "> " line || true; line="${line// /}"; [ -z "$line" ] && break; input+=("$line"); done
  [ "${#input[@]}" -gt 0 ] || die "Tiada domain dimasukkan."
  local new_domains=() d; declare -A seen=()
  for d in "${input[@]}"; do
    d="${d// /}"; [ -n "$d" ] || continue
    [[ "$d" != domain:* ]] && d="domain:$d"
    if [ -z "${seen[$d]+x}" ]; then seen["$d"]=1; new_domains+=("$d"); fi
  done
  [ "${#new_domains[@]}" -gt 0 ] || die "Tiada domain valid."
  local changed_files=0 skipped=0 total_added=0 f
  for f in "${CFG_LIST[@]}"; do
    [ -f "$f" ] || { skipped=$((skipped+1)); continue; }
    local need=0
    for d in "${new_domains[@]}"; do domains_list_file_raw "$f" | grep -qxF "$d" || { need=1; break; }; done
    [ "$need" -eq 1 ] || continue
    backup "$f"; local added=0
    for d in "${new_domains[@]}"; do
      domains_list_file_raw "$f" | grep -qxF "$d" && continue
      apply_domains_file "$f" "add" "$d"; added=$((added+1))
    done
    apply_domains_file "$f" "normalize" ""
    [ "$added" -gt 0 ] && { changed_files=$((changed_files+1)); total_added=$((total_added+added)); }
  done
  [ "$total_added" -eq 0 ] && { info "Semua domain dah wujud."; return 0; }
  ok "Domain added: $total_added (files=$changed_files skipped=$skipped)"
  show_domains_all
  restart_xray_all
}

delete_domain_global_number() {
  show_domains_global; build_global_domains
  [ "${#GLOBAL_DOMAINS[@]}" -gt 0 ] || die "GLOBAL domain list kosong."
  read -rp "Nombor domain nak buang 1..${#GLOBAL_DOMAINS[@]} (0 batal): " n
  [[ "$n" =~ ^[0-9]+$ ]] || die "Mesti nombor."
  [ "$n" -eq 0 ] && return 0
  { [ "$n" -ge 1 ] && [ "$n" -le "${#GLOBAL_DOMAINS[@]}" ]; } || die "Nombor tak sah."
  local target="${GLOBAL_DOMAINS[$((n-1))]}" changed=0 skipped=0 f
  for f in "${CFG_LIST[@]}"; do
    [ -f "$f" ] || { skipped=$((skipped+1)); continue; }
    mapfile -t arr < <(domains_list_file_raw "$f" | sed '/^$/d' || true)
    local idx=-1 i
    for i in "${!arr[@]}"; do [ "${arr[$i]}" = "$target" ] && { idx=$((i+1)); break; }; done
    [ "$idx" -eq -1 ] && continue
    backup "$f"; apply_domains_file "$f" "del" "$idx"; apply_domains_file "$f" "normalize" ""
    changed=$((changed+1))
  done
  ok "Domain removed: $target (changed=$changed skipped=$skipped)"
  show_domains_all
  restart_xray_all
}

flush_domains_all() {
  echo -e "${YELLOW}NOTE:${RESET} Flush kekalkan placeholder: ${PINK}${FLUSH_PLACEHOLDER}${RESET}"
  read -rp "CONFIRM flush ALL files? type YES: " ans
  [ "$ans" = "YES" ] || { info "Cancelled."; return 0; }
  local donec=0 skipped=0 f
  for f in "${CFG_LIST[@]}"; do
    [ -f "$f" ] || { skipped=$((skipped+1)); continue; }
    backup "$f"; apply_domains_file "$f" "flush" "$FLUSH_PLACEHOLDER"; donec=$((donec+1))
  done
  ok "Flush done (changed=$donec skipped=$skipped)"
  show_domains_all
  restart_xray_all
}

restart_one_service() {
  local svc="${1:-}"
  [ -n "$svc" ] || { echo -e "${RED}[FAIL]${RESET} restart_one_service tanpa nama servis"; return 1; }
  local cfg="$XRAY_DIR/${svc}.json"
  info "Restarting xray@${svc}..."
  systemctl reset-failed "xray@${svc}" 2>/dev/null || true
  if command -v xray >/dev/null 2>&1 && [ -f "$cfg" ]; then
    if ! xray -test -config "$cfg" >"/tmp/xray_test_${svc}.log" 2>&1; then
      echo -e "${RED}[FAIL]${RESET} config xray@${svc} TAK VALID — restart dibatalkan:"
      tail -n 15 "/tmp/xray_test_${svc}.log"; return 1
    fi
  fi
  if systemctl restart "xray@${svc}"; then
    sleep 1
    if systemctl is-active --quiet "xray@${svc}"; then ok "xray@${svc} aktif"
    else
      echo -e "${RED}[FAIL]${RESET} xray@${svc} tak aktif:"
      journalctl -u "xray@${svc}" -n 15 --no-pager 2>/dev/null || true; return 1
    fi
  else
    echo -e "${RED}[FAIL]${RESET} systemctl restart xray@${svc} gagal:"
    systemctl status "xray@${svc}" --no-pager -l 2>/dev/null | tail -n 15 || true; return 1
  fi
  return 0
}

restart_xray_all(){ restart_one_service "config" || true; sleep 3; restart_one_service "none" || true; }

cleanup_backups_all() {
  local total=0 f base c b deleted=0
  echo; echo -e "${YELLOW}NOTE:${RESET} DELETE semua backup (*.bak.*) dalam ${PINK}${XRAY_DIR}${RESET}"; echo
  for f in "${CFG_LIST[@]}"; do
    base="$(basename "$f")"
    c="$(find "$XRAY_DIR" -maxdepth 1 -type f -name "${base}.bak.*" 2>/dev/null | wc -l | tr -d ' ')"
    [ "${c:-0}" -gt 0 ] && { echo -e "${PINK}${base}${RESET}: ${c} backup(s)"; total=$((total+c)); }
  done
  [ "$total" -eq 0 ] && { info "No backup files found."; return 0; }
  echo; echo -e "${RED}Total:${RESET} $total backup(s) akan dipadam."
  read -rp "CONFIRM cleanup? type YES: " ans
  [ "$ans" = "YES" ] || { info "Cancelled."; return 0; }
  for f in "${CFG_LIST[@]}"; do
    base="$(basename "$f")"
    while IFS= read -r b; do [ -n "$b" ] && { rm -f -- "$b"; deleted=$((deleted+1)); }; done \
      < <(find "$XRAY_DIR" -maxdepth 1 -type f -name "${base}.bak.*" 2>/dev/null)
  done
  ok "Backup cleanup done. Deleted=$deleted"
}

import_domains_file_all() {
  local file=""
  echo; echo -e "${YELLOW}Path file domain list (1 baris 1 domain).${RESET}"
  read -rp "File path [/root/domainlist.txt]: " file
  file="${file// /}"; [ -z "$file" ] && file="/root/domainlist.txt"
  [ -f "$file" ] || die "File not found: $file"
  local raw=() line
  while IFS= read -r line || [ -n "$line" ]; do
    line="${line%%#*}"; line="${line// /}"; [ -z "$line" ] && continue; raw+=("$line")
  done < "$file"
  [ "${#raw[@]}" -gt 0 ] || die "File kosong."
  local new_domains=() d; declare -A seen=()
  for d in "${raw[@]}"; do
    [[ "$d" != domain:* ]] && d="domain:$d"
    if [ -z "${seen[$d]+x}" ]; then seen["$d"]=1; new_domains+=("$d"); fi
  done
  local changed_files=0 skipped=0 total_added=0 f
  for f in "${CFG_LIST[@]}"; do
    [ -f "$f" ] || { skipped=$((skipped+1)); continue; }
    local need=0
    for d in "${new_domains[@]}"; do domains_list_file_raw "$f" | grep -qxF "$d" || { need=1; break; }; done
    [ "$need" -eq 1 ] || continue
    backup "$f"; local added=0
    for d in "${new_domains[@]}"; do
      domains_list_file_raw "$f" | grep -qxF "$d" && continue
      apply_domains_file "$f" "add" "$d"; added=$((added+1))
    done
    apply_domains_file "$f" "normalize" ""
    [ "$added" -gt 0 ] && { changed_files=$((changed_files+1)); total_added=$((total_added+added)); }
  done
  [ "$total_added" -eq 0 ] && { info "Semua domain dah wujud."; return 0; }
  ok "Imported: $total_added domain(s) (files=$changed_files skipped=$skipped)"
  show_domains_all
  restart_xray_all
}

# ===== UI ONLY =====
UI_RESET=$'\e[0m'
UI_BOLD=$'\e[1m'
UI_DIM=$'\e[2m'
UI_WHITE=$'\e[97m'
UI_CYAN=$'\e[96m'
UI_BLUE=$'\e[94m'
UI_GREEN=$'\e[92m'
UI_GREY=$'\e[90m'

ui_width(){
  local c
  c="$(tput cols 2>/dev/null || true)"
  case "$c" in ''|*[!0-9]*) c="${COLUMNS:-70}";; esac
  [ "$c" -gt 61 ] && c=61
  [ "$c" -lt 52 ] && c=52
  printf '%s' "$c"
}

ui_repeat(){
  local n="$1" ch="$2" out=""
  while [ "$n" -gt 0 ]; do out="${out}${ch}"; n=$((n-1)); done
  printf '%s' "$out"
}

ui_center(){
  local w="$1" s="$2" pad
  pad=$(( (w-${#s})/2 ))
  [ "$pad" -lt 0 ] && pad=0
  printf '%*s%s\n' "$pad" '' "$s"
}

ui_header(){
  local w="$1"
  printf '%b╒%s╕%b\n' "$UI_CYAN" "$(ui_repeat $((w-2)) '═')" "$UI_RESET"
  printf '%b' "$UI_WHITE$UI_BOLD"
  ui_center "$w" '[ EJAYWATT ]'
  ui_center "$w" 'WARP MENU'
  printf '%b╘%s╛%b\n' "$UI_CYAN" "$(ui_repeat $((w-2)) '═')" "$UI_RESET"
}

ui_section(){
  local w="$1" title="$2" label="[ $2 ]" inner=$((w-2)) avail left right
  avail=$((inner-${#label}))
  left=$((avail/2)); right=$((avail-left))
  printf '%b╒%s%s%s%s╕%b\n' "$UI_CYAN$UI_BOLD" "$(ui_repeat "$left" '═')" "$label" "$(ui_repeat "$right" '═')" '' "$UI_RESET"
}

ui_section_end(){
  local w="$1"
  printf '%b╘%s╛%b\n' "$UI_CYAN$UI_BOLD" "$(ui_repeat $((w-2)) '═')" "$UI_RESET"
}

ui_item(){
  local n="$1" label="$2" ntext
  if [ "$n" -lt 10 ]; then ntext="•${n}"; else ntext="$n"; fi
  printf '   %b(%s)%b %s\n' "$UI_GREEN$UI_BOLD" "$ntext" "$UI_RESET" "$label"
}

ui_item2(){
  local n1="$1" l1="$2" n2="$3" l2="$4" a b
  if [ "$n1" -lt 10 ]; then a="•${n1}"; else a="$n1"; fi
  if [ "$n2" -lt 10 ]; then b="•${n2}"; else b="$n2"; fi
  printf '   %b(%s)%b %-23s %b(%s)%b %s\n' \
    "$UI_GREEN$UI_BOLD" "$a" "$UI_RESET" "$l1" \
    "$UI_GREEN$UI_BOLD" "$b" "$UI_RESET" "$l2"
}

ui_footer(){
  local w="$1"
  echo
  printf '%b╒%s╕%b\n' "$UI_CYAN" "$(ui_repeat $((w-2)) '═')" "$UI_RESET"
  printf '%b' "$UI_CYAN$UI_BOLD"
  ui_center "$w" 'WARP ENGINE ROUTING BY SIFUNIL'
  printf '%b╘%s╛%b\n' "$UI_CYAN" "$(ui_repeat $((w-2)) '═')" "$UI_RESET"
}

show_menu(){
  local w="$1" gm mode_label mode_color
  clear
  ui_header "$w"
  echo

  gm="$(get_global_mode)"
  case "$gm" in
    warp)   mode_label="WARP V1"; mode_color="$UI_ORANGE" ;;
    warp2)  mode_label="WARP V2"; mode_color="$UI_ORANGE" ;;
    direct) mode_label="FREEDOM"; mode_color="$UI_WHITE" ;;
    socks5) mode_label="SOCKS5"; mode_color="$UI_BLUE" ;;
    *)      mode_label="MIXED / UNKNOWN"; mode_color="$UI_CYAN" ;;
  esac

  ui_section "$w" 'CURRENT MODE'
  printf '   %bMode :%b %b%s%b\n' "$UI_GREEN" "$UI_RESET" "$mode_color$UI_BOLD" "$mode_label" "$UI_RESET"
  ui_section_end "$w"
  echo

  ui_section "$w" 'WARP MENU'
  ui_item2 1 'WARP V1' 2 'WARP V2 WIREGUARD'
  ui_item2 3 'FREEDOM' 4 'SOCKS5'
  ui_section_end "$w"
  echo

  ui_section "$w" 'DOMAIN MENU'
  ui_item2 5 'LIST DOMAIN' 6 'LOAD DOMAIN PRESET'
  ui_item2 7 'ADD DOMAIN' 8 'DELETE DOMAIN'
  ui_item2 9 'FLUSH DOMAINS' 10 'IMPORT DOMAIN FILE'
  ui_item 11 'BYPASS / EXCLUDE'
  ui_section_end "$w"
  echo

  ui_section "$w" 'SERVER MENU'
  ui_item2 12 'EDIT SOCKS5 SERVER' 13 'RESTART XRAY'
  ui_item2 14 'CLEANUP BACKUP' 0 'BACK TO MAIN MENU'
  ui_section_end "$w"

  ui_footer "$w"
  echo
  printf '%bChoose Option » %b' "$UI_CYAN$UI_BOLD" "$UI_RESET"
}

while true; do
  UIW="$(ui_width)"
  show_menu "$UIW"
  read -r c
  case "$c" in
    1)  do_warp ;;
    2)  enable_warp2_mode ;;
    3)  do_freedom ;;
    4)  enable_socks5_mode ;;
    5)  show_domains_all ;;
    6)  load_preset_all ;;
    7)  add_domain_all ;;
    8)  delete_domain_global_number ;;
    9)  flush_domains_all ;;
    10) import_domains_file_all ;;
    11) manage_exclude ;;
    12) edit_socks5_server ;;
    13) restart_xray_all ;;
    14) cleanup_backups_all ;;
    0) exec menu ;;
    *) printf '%b\n' "${RED}${BOLD}Invalid option${RESET}"; sleep 1 ;;
  esac
  printf '\n'
  printf '%bPress Enter to continue...%b' "$UI_DIM$UI_GREY" "$UI_RESET"
  read -r _
done
