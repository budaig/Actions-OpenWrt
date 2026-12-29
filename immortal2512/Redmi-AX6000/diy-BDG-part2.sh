#!/bin/bash
#
# https://github.com/P3TERX/Actions-OpenWrt
# File name: diy-part2.sh
# Description: OpenWrt DIY script part 2 (After Update feeds)
#
# Copyright (c) 2019-2024 P3TERX <https://p3terx.com>
#
# This is free software, licensed under the MIT License.
# See /LICENSE for more information.
#

# ## TIME y "更换内核"
#sed -i 's/KERNEL_PATCHVER:=5.4/KERNEL_PATCHVER:=4.19/g' ./target/linux/mediatek/Makefile
#sed -i 's/KERNEL_TESTING_PATCHVER:=5.4/KERNEL_TESTING_PATCHVER:=4.19/g' ./target/linux/mediatek/Makefile
#TIME y "更换内核结束"

# ## Modify default IP
# package/base-files/files/bin/config_generate
# sed -i 's/192.168.6.1/192.168.8.1/g' package/base-files/files/bin/config_generate
sed -i 's/192.168.1.1/192.168.8.1/g' package/base-files/files/bin/config_generate


#  ## Modify hostname
#sed -i 's/OpenWrt/budairt/g' package/base-files/files/bin/config_generate

cat > package/base-files/files/etc/banner << EOF
.___                               __         .__
|   | _____   _____   ____________/  |______  |  |
|   |/     \ /     \ /  _ \_  __ \   __\__  \ |  |
|   |  Y Y  \  Y Y  (  <_> )  | \/|  |  / __ \|  |__
|___|__|_|  /__|_|  /\____/|__|   |__| (____  /____/
          \/      \/  Redmi AX6K  \/
 ------------------------------------------------------
 %D %V, %C
 ------------------------------------------------------
EOF

# pushd feeds/packages/net/xray-core/tools/po2lmo
# make && sudo make install
# popd
# sleep 3

del_data="
package/feeds/luci/luci-app-passwall
package/feeds/luci/luci-app-passwall2
package/feeds/luci/luci-app-shadowsocks-libev
package/feeds/luci/luci-app-ssr-libev-server
package/feeds/luci/luci-app-ssr-plus
package/feeds/luci/luci-app-vssr
#package/network/utils/fullconenat-nft
# feeds/packages/net/geoview
# feeds/packages/net/sing-box
# feeds/packages/net/v2ray-geodata
# feeds/packages/net/v2ray-core
# feeds/packages/net/v2ray-plugin
# feeds/packages/net/xray-plugin
# feeds/packages/net/xray-core
# feeds/packages/net/shadowsocks-libev
# feeds/packages/net/shadowsocks-rust
# feeds/packages/net/shadowsocksr-libev
"

for cmd in $del_data;
do
 rm -rf $cmd
 echo "Deleted $cmd"
done

# firewall4 FullCone 补丁：25.12（master）的 firewall4 已升级到 2026-11-08，
# 上游删掉了 config 里的 disable_ipv6 行，自带旧补丁第一块打不上导致编译失败；
# 只有新版才用仓库里重做过的补丁替换，24.10 保持原样不动
if grep -q "^PKG_SOURCE_DATE:=2026-11-08" package/network/config/firewall4/Makefile 2>/dev/null; then
  cp "${GITHUB_WORKSPACE:-..}/immortal2512/Redmi-AX6000/patches/001-firewall4-add-support-for-fullcone-nat.patch" package/network/config/firewall4/patches/001-firewall4-add-support-for-fullcone-nat.patch
  echo "已替换 firewall4 FullCone 补丁为适配新版（2026-11-08）的版本"
fi

# ============ 110m 大分区机型注入 ============
# # 注入的两样东西都在仓库 devices/ax6000-110m/ 里：
# #   mt7986a-xiaomi-redmi-router-ax6000-110m.dts → target/linux/mediatek/dts/
# #   filogic-110m-device.mk（机型定义）→ 追加到 target/linux/mediatek/image/filogic.mk 末尾

# # DTS_SRC="${GITHUB_WORKSPACE:-..}/devices/ax6000-110m/mt7986a-xiaomi-redmi-router-ax6000-110m.dts"
# # MK_SRC="${GITHUB_WORKSPACE:-..}/devices/ax6000-110m/filogic-110m-device.mk"
# # cp "$DTS_SRC" target/linux/mediatek/dts/mt7986a-xiaomi-redmi-router-ax6000-110m.dts || { echo "110m DTS 注入失败"; exit 1; }
# # cat "$MK_SRC" >> target/linux/mediatek/image/filogic.mk || { echo "110m 机型定义注入失败"; exit 1; }
# # grep -q "xiaomi_redmi-router-ax6000-110m" target/linux/mediatek/image/filogic.mk || { echo "110m 机型定义未写入 filogic.mk"; exit 1; }
# # [ -f target/linux/mediatek/dts/mt7986a-xiaomi-redmi-router-ax6000-110m.dts ] || { echo "110m DTS 未就位"; exit 1; }
# # echo "110m 机型注入完成"
# ============ 110m 大分区机型注入 ============

# 注入的两样东西都在仓库 immortal2512/Redmi-AX6000/ax6000-110m/ 里：
#   mt7986a-xiaomi-redmi-router-ax6000-110m.dts → target/linux/mediatek/dts-ext/
#   filogic-110m-device.mk（机型定义）→ 追加到 target/linux/mediatek/image/filogic-ext.mk 末尾

# DTS_SRC="${GITHUB_WORKSPACE:-..}/immortal2512/Redmi-AX6000/ax6000-110m/mt7986a-xiaomi-redmi-router-ax6000-110m.dts"
# MK_SRC="${GITHUB_WORKSPACE:-..}/immortal2512/Redmi-AX6000/ax6000-110m/filogic-110m-device.mk"
# cp "$DTS_SRC" target/linux/mediatek/dts-ext/mt7986a-xiaomi-redmi-router-ax6000-110m.dts || { echo "110m DTS 注入失败"; exit 1; }
# cat "$MK_SRC" >> target/linux/mediatek/image/filogic-ext.mk || { echo "110m 机型定义注入失败"; exit 1; }
# grep -q "xiaomi_redmi-router-ax6000-110m" target/linux/mediatek/image/filogic-ext.mk || { echo "110m 机型定义未写入 filogic-ext.mk"; exit 1; }
# [ -f target/linux/mediatek/dts-ext/mt7986a-xiaomi-redmi-router-ax6000-110m.dts ] || { echo "110m DTS 未就位"; exit 1; }
# echo "110m 机型注入完成"
# ============ 110m 大分区机型注入 ============

# ## update golang 20.x to 27.x
rm -rf feeds/packages/lang/golang
git clone https://github.com/sbwml/packages_lang_golang -b 27.x feeds/packages/lang/golang


# ## -------------- adguardhome ---------------------------
rm -rf feeds/packages/net/adguardhome
rm -rf feeds/luci/applications/luci-app-adguardhome
git clone https://github.com/xiaoxiao29/luci-app-adguardhome -b master package/diy/adguardhome
# mv package/diy/adguardhome/AdGuardHome feeds/packages/net/adguardhome
# mv package/diy/adguardhome/luci-app-adguardhome feeds/luci/applications/luci-app-adguardhome

# sleep 1
# aghver=0.107.61
# aghsha256=($(curl -sL https://github.com/AdguardTeam/AdGuardHome/releases/download/v$aghver/AdGuardHome_linux_arm64.tar.gz | shasum -a 256))
# echo adguardhome $aghver sha256=$aghsha256
# sed -i '10 s/.*/PKG_VERSION:='"$aghver"'/g;17 s/.*/PKG_MIRROR_HASH:='"$aghsha256"'/g' package/diy/adguardhome/AdguardHome/Makefile
# ## ---------------------------------------------------------


# ## -------------- clonemac ---------------------------
# rm -rf feeds/luci/applications/luci-app-mac
# git clone https://github.com/pkq66882/luci-app-mac -b main package/diy/clonemac
# ## ---------------------------------------------------------


# ## -------------- VNT ---------------------------
# rm -rf feeds/packages/net/vnt
# rm -rf feeds/luci/applications/luci-app-vnt
# git clone https://github.com/lmq8267/luci-app-vnt -b main package/diy/vnt
# ## ---------------------------------------------------------


# ## -------------- openlist ---------------------------
rm -rf feeds/packages/net/openlist
rm -rf feeds/luci/applications/luci-app-openlist

# last lite frontend version
# git clone -b v4.2.9 --single-branch https://github.com/sbwml/luci-app-openlist2 package/diy/openlist2

# git clone https://github.com/OpenListTeam/OpenList-OpenWRT -b main package/diy/openlist
# git clone https://github.com/sbwml/luci-app-openlist2 -b main package/diy/openlist2
# 终端命令（TTYD）执行命令：
# [ -f "/www/luci-static/resources/ui.js" ] && echo "Yes" || echo "No"
# 返回 Yes 表示支持，返回 No 表示不支持。

# custom Lite openlist & frontend ver

# sleep 1
# ol2ver=4.2.10
# ol2sha256=($(curl -sL https://codeload.github.com/OpenListTeam/OpenList/tar.gz/v$ol2ver | shasum -a 256))
# echo openlist2 v$ol2ver sha256=$ol2sha256
# sed -i 's/PKG_VERSION:=.*/PKG_VERSION:='"$ol2ver"'/g;s/PKG_HASH:=.*/PKG_HASH:='"$ol2sha256"'/g' package/diy/openlist2/openlist2/Makefile

# ol2frontendver=4.2.10
# ol2frontendsha256=($(curl -sL https://github.com/OpenListTeam/OpenList-Frontend/releases/download/v$ol2frontendver/openlist-frontend-dist-lite-v$ol2frontendver.tar.gz | shasum -a 256)) 
# or api : https://api.github.com/repos/OpenListTeam/OpenList-Frontend/releases/latest / https://api.github.com/repos/OpenListTeam/OpenList-Frontend/releases/tags/v
# # ol2frontendsha256=$(echo -n `curl -sL "https://api.github.com/repos/OpenListTeam/OpenList-Frontend/releases/tags/v4.1.10" |
# # jq -r '.assets[] | select(.name == "openlist-frontend-dist-lite-v4.1.10.tar.gz") | .digest | split(":")[1]'`)

# echo openlist2frontend v$ol2frontendver sha256=$ol2frontendsha256
# sed -i 's/PKG_WEB_VERSION:=.*/PKG_WEB_VERSION:='"$ol2frontendver"'/g;27 s/  HASH:=.*/  HASH:='"$ol2frontendsha256"'/g' package/diy/openlist2/openlist2/Makefile
# sed -i 's/openlist-frontend-dist-v/openlist-frontend-dist-lite-v'/g' package/diy/openlist2/openlist2/Makefile

# ## ---------------------------------------------------------


# ## -------------- lucky ---------------------------
rm -rf feeds/packages/net/lucky
rm -rf feeds/luci/applications/luci-app-lucky

#-- #/etc/config/lucky.daji/lucky.conf
# To clone the latest tag, you can use a combination of git commands to sort and retrieve the latest tag name, then use it to clone:
# git clone --branch $(git ls-remote --tags --sort="v:refname" https://github.com/example/repo.git | tail -n1 | sed 's/.*\///; s/\^{}//') --single-branch https://github.com/example/repo.git

git clone -b v2.19.5 --single-branch https://github.com/gdy666/luci-app-lucky.git package/diy/lucky
# git clone -b main https://github.com/gdy666/luci-app-lucky.git package/diy/lucky
sleep 1

## fix 21.02 loading webpage error
# # sed -i 's/admin\/services\/lucky/admin\/services\/lucky\/setting/g' package/diy/lucky/luci-app-lucky/root/usr/share/luci/menu.d/luci-app-lucky.json 
# cp -f ${GITHUB_WORKSPACE}/_modFiles/2lucky/luci-app-lucky.json package/diy/lucky/luci-app-lucky/root/usr/share/luci/menu.d/luci-app-lucky.json
# if [ $? -eq 0 ]; then
    # echo "luci-app-lucky.json copied"
# else
    # echo "luci-app-lucky.json copy failed"
# fi

# ## use custom binary ver 2.24.0
# cp -f ${GITHUB_WORKSPACE}/_modFiles/2lucky/luckyMakefile package/diy/lucky/lucky/Makefile
# if [ $? -eq 0 ]; then
    # echo "luckyMakefile copied"
# else
    # echo "luckyMakefile copy failed"
# fi
# cp -f ${GITHUB_WORKSPACE}/_modFiles/2lucky/lucky package/diy/lucky/lucky/files/lucky
# if [ $? -eq 0 ]; then
    # echo "lucky bin copied"
# else
    # echo "lucky bin copy failed"
# fi

# cat package/diy/lucky/lucky/Makefile
# ## ---------------------------------------------------------

# ## add quiclfile-go
rm -rf feeds/luci/applications/luci-app-quickfile
rm -rf feeds/packages/net/quickfile
git clone -b main https://github.com/home16668/luci-app-quickfile-go  package/diy/quickfile-go
# cp -f ${GITHUB_WORKSPACE}/_modFiles/2quickfilego/quickfile-go package/diy/quickfile-go/luci-app-quickfile-go/htdocs/luci-static/resources/view/quickfile-go.js
# if [ $? -eq 0 ]; then
    # echo "quickfile-go.js copied"
# else
    # echo "quickfile-go.js copy failed"
# fi

rm -rf package/diy/quickfile-go/luci-app-quickfile-go
mv -f  ${GITHUB_WORKSPACE}/_modFiles/2quickfilego/luci-app-quickfile-go/* package/diy/quickfile-go/
if [ $? -eq 0 ]; then
    echo "quickfile-go folder copied"
else
    echo "quickfile-go folder copy failed"
fi
chmod +x package/diy/quickfile-go/
# ls -al package/diy/quickfile-go/

# ## add OpenAppFilter oaf
rm -rf feeds/luci/applications/luci-app-appfilter
rm -rf feeds/packages/net/open-app-filter
git clone -b master https://github.com/destan19/OpenAppFilter.git package/diy/OpenAppFilter


# ## add parentcontrol
# git clone -b main https://github.com/sirpdboy/luci-app-parentcontrol package/diy/parentcontrol   #iptables
# git clone -b main https://github.com/budaig/luci-app-parentcontrol package/diy/parentcontrol
git clone -b main https://github.com/AresDown/luci-app-parentcontrol package/diy/parentcontrol   #(fw4)
# ## ---------------------------------------------------------


# ##  -------------- Passwall ---------------------------
rm -rf feeds/luci/applications/luci-app-passwall
# git clone https://github.com/Openwrt-Passwall/openwrt-passwall -b main package/diy/passwall
# 原repo: git clone https://github.com/xiaorouji/openwrt-passwall -b main package/diy/passwall

# ##  -------------- Passwall2 ---------------------------
rm -rf feeds/luci/applications/luci-app-passwall2
# git clone https://github.com/Openwrt-Passwall/openwrt-passwall2 -b main package/diy/passwall2
# 原repo: git clone https://github.com/xiaorouji/openwrt-passwall2 -b main package/diy/passwall2
# # 不安装 Haproxy
# sed -i '/	CONFIG_PACKAGE_$(PKG_NAME)_INCLUDE_Haproxy/d' package/diy/passwall2/luci-app-passwall2/Makefile
# # sed -i '/	CONFIG_PACKAGE_$(PKG_NAME)_INCLUDE_Hysteria/d' package/diy/passwall2/luci-app-passwall2/Makefile
# sed -i '/	CONFIG_PACKAGE_$(PKG_NAME)_INCLUDE_Shadowsocks_Libev_Client/d' package/diy/passwall2/luci-app-passwall2/Makefile
# sed -i '/	CONFIG_PACKAGE_$(PKG_NAME)_INCLUDE_Shadowsocks_Libev_Server/d' package/diy/passwall2/luci-app-passwall2/Makefile
# sed -i '/	CONFIG_PACKAGE_$(PKG_NAME)_INCLUDE_Shadowsocks_Rust_Client/d' package/diy/passwall2/luci-app-passwall2/Makefile
# sed -i '/	CONFIG_PACKAGE_$(PKG_NAME)_INCLUDE_Shadowsocks_Rust_Server/d' package/diy/passwall2/luci-app-passwall2/Makefile
# sed -i '/	CONFIG_PACKAGE_$(PKG_NAME)_INCLUDE_ShadowsocksR_Libev_Client/d' package/diy/passwall2/luci-app-passwall2/Makefile
# sed -i '/	CONFIG_PACKAGE_$(PKG_NAME)_INCLUDE_ShadowsocksR_Libev_Server/d' package/diy/passwall2/luci-app-passwall2/Makefile
# sed -i '/	CONFIG_PACKAGE_$(PKG_NAME)_INCLUDE_Simple_Obfs/d' package/diy/passwall2/luci-app-passwall2/Makefile
# sed -i '/	CONFIG_PACKAGE_$(PKG_NAME)_INCLUDE_SingBox/d' package/diy/passwall2/luci-app-passwall2/Makefile
# # 使用 openwrt-xray 不需要 +xray-core +geoview +v2ray-geoip +v2ray-geosite
# sed -i '/	+xray-core +geoview +v2ray-geoip +v2ray-geosite/d'  package/diy/passwall2/luci-app-passwall2/Makefile
# 使用 sing-box 需要 +geoview
# sed -i 's/	+xray-core +geoview +v2ray-geoip +v2ray-geosite/	+geoview/g' package/diy/passwall2/luci-app-passwall2/Makefile


# ##  -------------- xray +  ---------------------------
## geodata
# git clone https://github.com/yichya/openwrt-xray-geodata-cut -b master package/diy/openwrt-geodata
   # #与 mosdns geodata 相同
# ### replace cut geosite.dat with bettergeosite
# #### use custom geosite.dat
# cp -f ${GITHUB_WORKSPACE}/_modFiles/2geodata/geodatacutmodMakefile package/diy/openwrt-geodata/Makefile
# if [ $? -eq 0 ]; then
    # echo "geodatacutmodMakefile copied"
# else
    # echo "geodatacutmodMakefile copy failed"
# fi

##### cp dat
# cp -f ${GITHUB_WORKSPACE}/_modFiles/2geodata/geosite.dat package/diy/openwrt-geodata/geosite.dat
# if [ $? -eq 0 ]; then
    # echo "better geosite.dat copied"
# else
    # echo "better geosite.dat copy failed"
# fi
#####   or   direct download dat
# mkdir -p package/diy/openwrt-geodata/root/usr/share/xray
# urlgeosite="https://github.com/vrichv/better-geosite/raw/refs/heads/release/geosite.dat"
# # urlgeosite="https://github.com/vrichv/better-geosite/blob/release/geosite.dat"
# curl -sL -m 30 --retry 2 "$urlgeosite" -o package/diy/openwrt-geodata/geosite.dat || echo "Failed to download better geosite.dat"

# chmod +x package/diy/openwrt-geodata/geosite.dat

## core
# git clone https://github.com/yichya/openwrt-xray -b master package/diy/openwrt-xray
# custom ver
#   git clone -b v25.12.8 --single-branch https://github.com/yichya/openwrt-xray package/diy/openwrt-xray
# https://api.github.com/repos/XTLS/Xray-core/commits   https://codeload.github.com/XTLS/Xray-core/tar.gz/v25.3.3?/Xray-core-25.3.3.tar.gz
# # or xrver=26.1.23
# xrver=25.12.8
# xrsha256=($(curl -sL https://codeload.github.com/XTLS/Xray-core/tar.gz/v$xrver | shasum -a 256))
# echo xray $xrver sha256=$xrsha256
# sed -i '4 s/.*/PKG_VERSION:='"$xrver"'/g;12 s/.*/PKG_HASH:='"$xrsha256"'/g' package/diy/openwrt-xray/Makefile

##  -------------- luci app xray ---------------------------
rm -rf feeds/luci/applications/luci-app-xray || echo "Failed to delete /luci-app-xray"

## yicha xray xstatus luci for 22.03 and up---------------
# git clone https://github.com/yichya/luci-app-xray -b master package/diy/luci-app-xstatus
# rm -rf package/diy/luci-app-xstatus/geodata
# # disable auto start
# cp -f ${GITHUB_WORKSPACE}/_modFiles/2xapp-xstatus/etcconfigxstatus.conf package/diy/luci-app-xstatus/core/root/etc/config/xray_core
# if [ $? -eq 0 ]; then
    # echo "xstatus.conf copied"
# else
    # echo "xstatus.conf copy failed"
# fi
# yicha xray xstatus ---------------
# ## ---------------------------------------------------------

# ## --------------- clashoo = sing-box + mihomo (clash meta) -----------------------------
# git clone -b main https://github.com/kenzok8/openwrt-clashoo package/diy/clashoo


# ## --------------- homeproxy + sing-box + chinadns-ng -----------------------------
# 使用 sing-box 需要 +geoview
# rm -rf feeds/packages/net/geoview
# git clone -b master https://github.com/snowie2000/geoview.git package/diy/geoview

# rm -rf feeds/packages/net/sing-box

# git clone https://github.com/immortalwrt/homeproxy -b main package/diy/homeproxy

# git clone https://github.com/lxiaya/openwrt-homeproxy -b main package/diy/singbox #(250609 chinadns-ng PKG_VERSION:=2025.03.27 sing-box 1.11.6   immoralwrt23.05 chinadns-ng PKG_VERSION:=2024.10.14)

# rm -rf package/diy/singbox/luci-app-homeproxy
# rm -rf package/diy/singbox/sing-box

## customize singbox ver
# sleep 1
# sbxver=1.11.13
# sbxsha256=($(curl -sL =https://codeload.github.com/SagerNet/sing-box/tar.gz/v$sbxver | shasum -a 256))
# echo sing-box v$sbxver sha256=$sbxsha256
# sed -i 's/PKG_VERSION:=.*/PKG_VERSION:='"$sbxver"'/g;s/PKG_HASH:=.*/PKG_HASH:='"$sbxsha256"'/g' package/diy/singbox/sing-box/Makefile

# chng_ver=2024.11.17
# chng_SHA256=($(curl -sL https://github.com/zfl9/chinadns-ng/releases/download/$chng_ver/chinadns-ng+wolfssl@aarch64-linux-musl@generic+v8a@fast+lto | shasum -a 256))
# # echo chinadns-ng v$chng_ver sha256=$chng_SHA256
# sed -i '6 s/.*/PKG_VERSION:='"$chng_ver"'/g;12 s/.*/PKG_HASH:='"$chng_SHA256"'/g' package/diy/homeproxy/chinadns-ng/Makefile
# echo chinadns-ng v$chng_ver sha256=$chng_SHA256
# ## ---------------------------------------------------------

# ## --------------- nikki-rs (clash-rs) -----------------------------
git clone -b main https://github.com/CHKayanami/OpenWrt-nikki-rs package/diy/nikki-rs
# cp -f ${GITHUB_WORKSPACE}/_modFiles/2nikkirs/bdconfig.yaml package/diy/nikki-rs/nikki-rs/files/default.yaml
# if [ $? -eq 0 ]; then
    # echo "bdconfig.yaml copied"
# else
    # echo "bdconfig.yaml copy failed"
# fi

# ## -------------- Dae   内核 >= 5.17 (immortalwrt 已包含) #As a successor of v2rayA, dae abandoned v2ray-core to meet the needs of users more freely.# ---------------------------

rm -rf package/feeds/packages/dae
rm -rf feeds/luci/applications/luci-app-dae
rm -rf package/feeds/packages/daed
rm -rf feeds/luci/applications/luci-app-daed

# OpenWrt official 24.10+/SnapShots
# https://github.com/Pacalini/luci-app-dae
# git clone -b main https://github.com/189160/luci-app-daeuniverse package/diy/dae
# git clone -b main https://github.com/kenzok8/openwrt-daede package/diy/daede   
	#一键安装包 wget -O - https://raw.githubusercontent.com/kenzok8/openwrt-daede/refs/heads/main/scripts/install.sh | DAEDE_CORE=daed ash   
	#一键安装包 wget -O - https://raw.githubusercontent.com/kenzok8/openwrt-daede/refs/heads/main/scripts/install.sh | ash   
	# 卸载 wget -O - https://raw.githubusercontent.com/kenzok8/openwrt-daede/refs/heads/main/scripts/uninstall.sh | ash
# git clone https://github.com/sbwml/v2ray-geodata package/diy/v2ray-geodata

# git clone -b main https://github.com/kozhini/luci-app-dae package/diy/dae   # with bin geo file, with geoo and bin update function
# # 去除 +dae
# sed -i 's/LUCI_DEPENDS:=+luci-base +dae +curl +unzip +ca-bundle/LUCI_DEPENDS:=+luci-base +curl +unzip/g' package/diy/dae/Makefile

git clone -b main https://github.com/Pacalini/luci-app-dae package/diy/dae   # no bin geo file, need to combine with install script

# git clone -b master https://github.com/QiuSimons/luci-app-daeuniverse package/diy/dae
# git clone -b kix https://github.com/QiuSimons/luci-app-daed package/diy/daed
# sed -i 's/    +kmod-veth +v2ray-geoip +v2ray-geosite/    +kmod-veth/g' package/diy/daed/daed/Makefile

# OpenWrt Official 23.05/SNAPSHOT
# git clone -b main https://github.com/sbwml/luci-app-dae package/diy/dae
# git clone https://github.com/sbwml/v2ray-geodata package/diy/v2ray-geodata

# ## ---------------------------------------------------------

# ## -------------- Hiddify ---------------------------
# # method 1: replace whole dir
# mkdir -p package/diy/hiddify
# mv -f ${GITHUB_WORKSPACE}/_modFiles/2hiddify/* package/diy/hiddify/
# if [ $? -eq 0 ]; then
    # echo "hiddify dir copied"
# else
    # echo "hiddify dir copy failed"
# fi
# chmod +x package/diy/hiddify/files/hiddify.init
# chmod +x package/diy/hiddify/files/hiddify.conf
# chmod +x package/diy/hiddify/
# ls package/diy/hiddify

# ## -------------- v2raya ---------------------------
# nl feeds/packages/net/v2raya/Makefile   #24.10 org ver2.2.7.3
rm -rf feeds/packages/net/v2raya
rm -rf feeds/luci/applications/luci-app-v2raya

## method 1: replace whole dir
# mkdir -p package/diy/v2raya
# mv -f ${GITHUB_WORKSPACE}/_modFiles/v2raya-openwrt/* package/diy/v2raya/
# if [ $? -eq 0 ]; then
    # echo "v2raya dir copied"
# else
    # echo "v2raya dir copy failed"
# fi
# chmod +x package/diy/v2raya/v2raya/files/v2raya.init
# chmod +x package/diy/v2raya/
# ls package/diy/v2raya

## method 2: clone then replace key files
# git clone https://github.com/v2rayA/v2raya-openwrt -b master package/diy/v2raya
# mv package/diy/v2raya/v2raya feeds/packages/net/v2raya
# mv package/diy/v2raya/luci-app-v2raya feeds/luci/applications/luci-app-v2raya

rm -rf package/diy/v2raya/v2ray-core
rm -rf package/diy/v2raya/v2fly-geodata
rm -rf package/diy/v2raya/xray-core

## customize ca ver
# rm -rf package/system/ca-certificates
# caver=20250419
# casha256=($(curl -sL https://ftp.debian.org/debian/pool/main/c/ca-certificates/ca-certificates_$caver.tar.xz | shasum -a 256))
# echo ca-certificates v$caver sha256=$casha256
# sed -i 's/PKG_VERSION:=.*/PKG_VERSION:='"$caver"'/g;s/PKG_HASH:=.*/PKG_HASH:='"$casha256"'/g' package/diy/v2raya/ca-certificates/Makefile
# nl feeds/packages/net/v2raya/Makefile

## customize v2raya ver
# sleep 1
# v2aver=2.4.8
# v2asha256=($(curl -sL https://codeload.github.com/v2rayA/v2rayA/tar.gz/v$v2aver | shasum -a 256))
# v2awebsha256=($(curl -sL https://github.com/v2rayA/v2rayA/releases/download/v$v2aver/web.tar.gz | shasum -a 256))
# echo v2raya v$v2aver sha256=$v2asha256
# echo v2raya-web v$v2aver sha256=$v2awebsha256
# sed -i 's/PKG_VERSION:=.*/PKG_VERSION:='"$v2aver"'/g;s/PKG_HASH:=.*/PKG_HASH:='"$v2asha256"'/g;59 s/	HASH:=.*/	HASH:='"$v2awebsha256"'/g' package/diy/v2raya/v2raya/Makefile

# ## ---------------------------------------------------------

# rm -rf package/network/utils/fullconenat-nft
# git clone https://github.com/sbwml/nft-fullcone -b master package/diy/nftfullcone   #https://github.com/yyjeqhc/nft_fullcone


# ## -------------- chinadns-ng   wolfssl_noasm 是没有硬件加速指令的版本---------------------------
rm -rf feeds/packages/net/chinadns-ng   #(250809  openwrt21.02 PKG_VERSION:=2023.10.28; openwrt23.05 PKG_VERSION:=2025.06.20; openwrt24.10 PKG_VERSION:=2025.06.20)
rm -rf feeds/luci/applications/luci-app-chinadns-ng

# git clone https://github.com/izilzty/openwrt-chinadns-ng -b master package/diy/chinadns-ng #(250809 PKG_VERSION:=2023.06.05)
# git clone https://github.com/pexcn/openwrt-chinadns-ng -b master package/diy/chinadns-ng  #(250809 PKG_VERSION:=2023.10.28   未适配 2.0 的新功能   PKG_VERSION:=2024.10.14 https://github.com/zfl9/chinadns-ng/commit/39d4881f83fa139b52cff9d8e306c4313bf758ad)
# # # chng_ver=2024.11.17
# # # chng_SHA256=($(curl -sL https://github.com/zfl9/chinadns-ng/releases/download/$chng_ver/chinadns-ng+wolfssl_noasm@aarch64-linux-musl@generic+v8a@fast+lto | shasum -a 256))
# chng_ver=2025.08.09
# chng_SHA256=($(curl -sL https://github.com/zfl9/chinadns-ng/releases/download/$chng_ver/chinadns-ng+wolfssl@aarch64-linux-musl@generic+v8a@fast+lto | shasum -a 256))
# echo chinadns-ng v$chng_ver sha256=$chng_SHA256
# sed -i '4 s/.*/PKG_VERSION:='"$chng_ver"'/g;9 s/.*/PKG_SOURCE_VERSION:='"$chng_SHA256"'/g' package/diy/chinadns-ng/Makefile

# git clone https://github.com/xiechangan123/openwrt-chinadns-ng -b master package/diy/chinadns-ng #(250809 PKG_VERSION:=2024.12.22   241216 PKG_VERSION:=2024.11.17   241119 PKG_VERSION:=2024.10.14)
# git clone https://github.com/muink/openwrt-chinadns-ng -b master package/diy/chinadns-ng #(250809 PKG_VERSION:=2024.10.14)

# op1 start: custom install chinadns-ng bin for chinadns-dn and xray bin for paswal
# cp -f ${GITHUB_WORKSPACE}/_modFiles/2chinadns-ng/ver2Makefile package/diy/chinadns-ng/Makefile
# if [ $? -eq 0 ]; then
    # echo "chinadns-ng.Makefile copied"
# else
    # echo "chinadns-ng.Makefile copy failed"
# fi
# op1 end

# op2 start: custom install chinadns-ng bin for chinadns-dn and sing-box bin for paswal
# cp -f ${GITHUB_WORKSPACE}/_modFiles/2chinadns-ng/ver2Makefilewsingbox package/diy/chinadns-ng/Makefile
# if [ $? -eq 0 ]; then
    # echo "chinadns-ng.Makefile copied"
# else
    # echo "chinadns-ng.Makefile copy failed"
# fi

#cp -f ${GITHUB_WORKSPACE}/_modFiles/2chinadns-ng/ver2Makefile package/diy/chinadns-ng/Makefile
#if [ $? -eq 0 ]; then
#    echo "chinadns-ng.Makefile copied"
#else
#    echo "chinadns-ng.Makefile copy failed"
#fi
#cp -f ${GITHUB_WORKSPACE}/_modFiles/2chinadns-ng/chinadns-ng.init package/diy/chinadns-ng/files/chinadns-ng.init
#if [ $? -eq 0 ]; then
#    echo "chinadns-ng.init copied"
#else
#    echo "chinadns-ng.init copy failed"
#fi
# rm package/diy/chinadns-ng/files/chinadns-ng.init
#cp -f ${GITHUB_WORKSPACE}/_modFiles/2chinadns-ng/etcchinadnsconfig.conf package/diy/chinadns-ng/files/config.conf
#if [ $? -eq 0 ]; then
#    echo "chinadns-ng config.conf copied"
#else
#    echo "chinadns-ng config.conf copy failed"
#fi
# ## ---------------------------------------------------------


# ## -------------- smartdns ---------------------------
rm -rf feeds/packages/net/smartdns
rm -rf feeds/luci/applications/luci-app-smartdns
git clone https://github.com/pymumu/openwrt-smartdns -b master package/diy/smartdns
git clone https://github.com/pymumu/luci-app-smartdns -b master package/diy/luci-app-smartdns
#git clone -b main https://github.com/pymumu/smartdns-webui package/diy/smartdns-webui

## do not compile smartdns-ui
# 1. clone mod makefile
# cp -f ${GITHUB_WORKSPACE}/_modFiles/2smartdns/openwrtsmartdns47.Makefile package/diy/smartdns/Makefile
# if [ $? -eq 0 ]; then
    # echo "openwrtsmartdns47.Makefile copied"
# else
    # echo "openwrtsmartdns47.Makefile copy failed"
# fi

# 2. mod Openwrt-smartdns makefile   -  prefer 2.
# # sed -i '/define Build\/Compile\/smartdns-ui/a\\t$(TAB)cargo install --force --locked bindgen-cli' feeds/packages/net/smartdns/Makefile
sed -i '31 s/.*/ifneq ($(CONFIG_PACKAGE_smartdns-ui),)/g' package/diy/smartdns/Makefile
sed -i '32 s/.*/PKG_BUILD_DEPENDS:=rust\/host/g' package/diy/smartdns/Makefile
sed -i '34i \endif' package/diy/smartdns/Makefile

# sed -i 's/..\/..\/luci.mk/$(TOPDIR)\/feeds\/luci\/luci.mk/g' package/diy/luci-app-smartdns/Makefile

## update to the newest
# SMARTDNS_VER=$(echo -n `curl -sL https://api.github.com/repos/pymumu/smartdns/commits | jq .[0].commit.committer.date | awk -F "T" '{print $1}' | sed 's/\"//g' | sed 's/\-/\./g'`)
# SMAERTDNS_SHA=$(echo -n `curl -sL https://api.github.com/repos/pymumu/smartdns/commits | jq .[0].sha | sed 's/\"//g'`)
# echo smartdns v$SMARTDNS_VER sha=$SMAERTDNS_SHA

# SMARTDNS_VER=$(echo -n `curl -sL https://api.github.com/repos/pymumu/smartdns/commits | jq '.[0].commit.committer.date' | awk -F "T" '{print $1}' | sed 's/\"//g' | sed 's/\-/\./g'`)
# SMAERTDNS_SHA=$(echo -n `curl -sL https://api.github.com/repos/pymumu/smartdns/commits | jq '.[0].sha' | sed 's/\"//g'`)
# echo smartdns v$SMARTDNS_VER sha=$SMAERTDNS_SHA

# sed -i '/PKG_MIRROR_HASH:=/d' package/diy/smartdns/Makefile
# # sed -i 's/PKG_VERSION:=.*/PKG_VERSION:='"$SMARTDNS_VER"'/g' package/diy/smartdns/Makefile
# sed -i 's/PKG_SOURCE_VERSION:=.*/PKG_SOURCE_VERSION:='"$SMAERTDNS_SHA"'/g' package/diy/smartdns/Makefile
# # sed -i 's/PKG_VERSION:=.*/PKG_VERSION:='"$SMARTDNS_VER"'/g' package/diy/luci-app-smartdns/Makefile

## add anti-ad data
mkdir -p package/diy/luci-app-smartdns/root/etc/smartdns || echo "Failed to create /luci-app-smartdns/root/etc/smartdns"
cp -f ${GITHUB_WORKSPACE}/_modFiles/2smartdns/dns_rules_update.sh package/diy/luci-app-smartdns/root/etc/dns_rules_update.sh
if [ $? -eq 0 ]; then
    echo "dns_rules_update copied"
else
    echo "dns_rules_update copy failed"
fi
chmod +x package/diy/luci-app-smartdns/root/etc/dns_rules_update.sh

cp -f ${GITHUB_WORKSPACE}/_modFiles/2smartdns/hostsfcm package/diy/luci-app-smartdns/root/etc/smartdns/hostsfcm.conf
if [ $? -eq 0 ]; then
    echo "hostsfcm copied"
else
    echo "hostsfcm copy failed"
fi

# cp -f ${GITHUB_WORKSPACE}/_modFiles/2smartdns/sitefcm.dns package/diy/luci-app-smartdns/root/etc/smartdns/sitefcm.conf
# if [ $? -eq 0 ]; then
    # echo "sitefcm copied"
# else
    # echo "sitefcm copy failed"
# fi

cp -f ${GITHUB_WORKSPACE}/_modFiles/2smartdns/hostsblockcustom package/diy/luci-app-smartdns/root/etc/hostsblockcustom
if [ $? -eq 0 ]; then
    echo "hostsblockcustom copied"
else
    echo "hostsblockcustom copy failed"
fi

# cp -f ${GITHUB_WORKSPACE}/_modFiles/2smartdns/blockADcooka.mos package/diy/luci-app-smartdns/root/etc/smartdns/blockADcooka.conf
# if [ $? -eq 0 ]; then
    # echo "blockADcooka copied"
# else
    # echo "blockADcooka copy failed"
# fi

cp -f ${GITHUB_WORKSPACE}/_modFiles/2smartdns/resolv.conf.auto package/diy/luci-app-smartdns/root/etc/resolv.conf.auto
if [ $? -eq 0 ]; then
    echo "resolv.conf.auto copied"
else
    echo "resolv.conf.auto copy failed"
fi

sleep 1

## add github & fcm hosts
# urlgitfcmhosts="https://raw.githubusercontent.com/budaig/hostsgitfcm/refs/heads/master/hosts"
urlgitfcmhosts="https://raw.githubusercontent.com/budaig/hostsgthfcm/refs/heads/main/hosts"
curl -sL -m 30 --retry 2 "$urlgitfcmhosts" -o package/diy/luci-app-smartdns/root/etc/hostsgitfcm.txt

## add fcm hosts
# urlfcmhosts="https://raw.githubusercontent.com/yangFenTuoZi/fcm-hosts/refs/heads/master/hosts" 
# curl -sL -m 30 --retry 2 "$urlfcmhosts" -o package/diy/luci-app-smartdns/root/etc/hostsfcm.txt

## add github hosts
# curl -sL -m 30 --retry 2 https://raw.hellogithub.com/hosts -o package/diy/luci-app-smartdns/root/etc/hostsgithub.txt
## add githubhosts for smartdns
urlgthosts="https://raw.githubusercontent.com/hululu1068/AdGuard-Rule/adrules/rules/github-hosts.conf"
curl -sL -m 30 --retry 2 "$urlgthosts" -o package/diy/luci-app-smartdns/root/etc/smartdns/hostsgithub.conf

## add hululu1068 / adguardDNS / 217heidai adblockfilters | hosts规则 三选一
# urlhostsreject="https://raw.githubusercontent.com/217heidai/adblockfilters/main/rules/adblockhosts.txt"
# urlhostsreject="https://raw.githubusercontent.com/r-a-y/mobile-hosts/master/AdguardDNS.txt"
urlhostsreject="https://raw.githubusercontent.com/hululu1068/AdGuard-Rule/main/rule/hosts.txt"
curl -sL -m 30 --retry 2 "$urlhostsreject" -o package/diy/luci-app-smartdns/root/etc/hostsreject.txt

## add hululu1068 / 217heidai/adblockfilters | smartdns规则 二选一
urlreject="https://raw.githubusercontent.com/217heidai/adblockfilters/main/rules/adblocksmartdnslite.conf"
# urlreject="https://raw.githubusercontent.com/hululu1068/AdGuard-Rule/adrules/smart-dns.conf"
curl -sL -m 30 --retry 2 "$urlreject" -o package/diy/luci-app-smartdns/root/etc/smartdns/sitereject.conf

## add direct-domain-list
# https://cdn.jsdelivr.net/gh/Loyalsoldier/v2ray-rules-dat@release/direct-list.txt
# urlcnlist="https://raw.githubusercontent.com/ixmu/smartdns-conf/main/direct-domain-list.conf"
# curl -sL -m 30 --retry 2 "$urlcnlist" -o package/diy/luci-app-smartdns/root/etc/smartdns/sitedirect
## add proxy-domain-list
# https://cdn.jsdelivr.net/gh/Loyalsoldier/v2ray-rules-dat@release/proxy-list.txt
# urlncnlist="https://raw.githubusercontent.com/ixmu/smartdns-conf/main/proxy-domain-list.conf"
# curl -sL -m 30 --retry 2 "$urlncnlist" -o package/diy/luci-app-smartdns/root/etc/smartdns/siteproxy
## add china-list
# https://raw.githubusercontent.com/pexcn/daily/gh-pages/chinalist/chinalist.txt
# urlchnlist="https://cdn.jsdelivr.net/gh/Loyalsoldier/v2ray-rules-dat@release/china-list.txt"
# curl -sL -m 30 --retry 2 "$urlchnlist" -o package/diy/luci-app-smartdns/root/etc/smartdns/chnlist
## add gfw list
# https://raw.githubusercontent.com/pexcn/daily/gh-pages/gfwlist/gfwlist.txt
# urlgfwlist="https://cdn.jsdelivr.net/gh/Loyalsoldier/v2ray-rules-dat@release/gfw.txt"
# curl -sL -m 30 --retry 2 "$urlgfwlist" -o package/diy/luci-app-smartdns/root/etc/smartdns/gfwlist
## add 秋风广告规则-hosts
# urladhosts="https://raw.githubusercontent.com/TG-Twilight/AWAvenue-Ads-Rule/main/Filters/AWAvenue-Ads-Rule-hosts.txt"
# curl -sL -m 30 --retry 2 "$urladhosts"  -o package/diy/luci-app-smartdns/root/etc/AWAvenueadshosts.txt
  #去除带!符号的6行
#sed -i '/!/d' package/diy/luci-app-smartdns/root/etc/AWAvenueadshosts.txt
  # or 替换!为#
#sed -i 's/!/#/g' package/diy/luci-app-smartdns/root/etc/AWAvenueadshosts.txt
## add reject-list
# urlrejlist="https://cdn.jsdelivr.net/gh/Loyalsoldier/v2ray-rules-dat@release/reject-list.txt"
# curl -sL -m 30 --retry 2 "$urlrejlist" -o package/diy/luci-app-smartdns/root/etc/smartdns/sitereject
# ls -l package/diy/luci-app-smartdns/root/etc/smartdns

# ## 若不安装 v2raya 则借用 smartdns 配置文件夹安装 xrayconfig
# mkdir -p package/diy/luci-app-smartdns/root/etc/init.d || echo "Failed to create /luci-app-smartdns/root/etc/init.d"
# cp -f ${GITHUB_WORKSPACE}/_modFiles/2xapp-xstatus/xraycore.init package/diy/luci-app-smartdns/root/etc/init.d/xray
# if [ $? -eq 0 ]; then
    # echo "xrayint copied"
# else
    # echo "xrayint copy failed"
# fi
# 2305 需要0755权限
# chmod +x package/diy/luci-app-smartdns/luci-app-smartdns/root/etc/init.d/xray

# mkdir -p package/diy/luci-app-smartdns/root/etc/xray || echo "Failed to create /luci-app-smartdns/root/etc/xray"
# cp -f ${GITHUB_WORKSPACE}/_modFiles/2xapp-xstatus/xraycorecfg.cst package/diy/luci-app-smartdns/root/etc/xray/xraycfg.json
# if [ $? -eq 0 ]; then
    # echo "xraycfg copied"
# else
    # echo "xraycfg copy failed"
# fi

# ## ---------------------------------------------------------


# ## replace a theme
rm -rf ./feeds/luci/themes/luci-theme-argon
# rm -rf ./feeds/luci/themes/luci-theme-argon-config
git clone -b master https://github.com/jerrykuku/luci-theme-argon.git ./feeds/luci/themes/luci-theme-argon
# replace theme bg
# rm feeds/luci/themes/luci-theme-argon/htdocs/luci-static/argon/img/bg1.jpg
rm feeds/luci/themes/luci-theme-argon/htdocs/luci-static/argon/img/bg1.webp
cp ${GITHUB_WORKSPACE}/_modFiles/bg1.webp feeds/luci/themes/luci-theme-argon/htdocs/luci-static/argon/img/bg1.webp
# cp ${GITHUB_WORKSPACE}/_modFiles/bg1.jpg feeds/luci/themes/luci-theme-argon/htdocs/luci-static/argon/background/bg1.jpg
if [ $? -eq 0 ]; then
    echo "bg1 copied"
else
    echo "bg1 copy failed"
fi
# or
# curl -sL -m 30 --retry 2 https://gitlab.com/budaig/budaig.gitlab.io/-/raw/source/source/foto/bg1.jpg -o /tmp/bg1.jpg 
# mv /tmp/bg1.jpg feeds/luci/themes/luci-theme-argon/htdocs/luci-static/argon/img/bg1.jpg

# ## Enable Cache
# echo -e 'CONFIG_DEVEL=y\nCONFIG_CCACHE=y' >> .config

# CONFIG_TARGET_mediatek_filogic_DEVICE_xiaomi_redmi-router-ax6000=y
# grep '^CONFIG_TARGET.*DEVICE.*=y' .config | sed -r 's/.*DEVICE_(.*)=y/\1/' > DEVICE_NAME
# grep '^CONFIG_TARGET.*DEVICE.*=y' .config | sed -r 's/.*DEVICE_([^=]+)=y$/\1/' > DEVICE_NAME
# cat DEVICE_NAME
# xiaomi_redmi-router-ax6000

# grep '^CONFIG_TARGET.*DEVICE.*=y' .config | sed -r 's/.*TARGET_.*_(.*)_DEVICE_.*=y/\1/' > TARGET_NAME
# cat TARGET_NAME
# mtk7986

# sleep 5

# ls -al tmp/
# ls -al tmp/info/

# rm -rf tmp/info/.packageinfo*
# ls -al tmp/info/
