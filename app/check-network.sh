#!/bin/zsh
# Fails when any part of DayCal other than Updates.swift could go online, or when Updates.swift names another address.
cd "${0:A:h}"; bad=0
if grep -nE 'URLSession|URLRequest|URLConnection|NWConnection|NWBrowser|NWListener|NetService|CFSocket|CFStream|CFHTTP|import (Network|WebKit|MultipeerConnectivity)|https?://|\bsocket\(|/usr/bin/(curl|nc|ssh)|osascript' $(ls *.swift ../engine/*.swift | grep -v '^Updates.swift$'); then echo "network code outside Updates.swift"; bad=1; fi
if grep -oE 'https?://[^"]+' Updates.swift | grep -vxE 'https://(api\.github\.com/repos|github\.com)/doelemanrobert-wq/daycal/releases/latest'; then echo "unknown address in Updates.swift"; bad=1; fi
[[ $(grep -c 'dataTask' Updates.swift) == 1 ]] || { echo "more than one request in Updates.swift"; bad=1; }
[[ $bad == 0 ]] && echo "network: only the version check goes online"; exit $bad
