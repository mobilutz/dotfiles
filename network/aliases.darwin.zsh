# Flush the macOS DNS cache (both the directory service cache and mDNSResponder)
alias flushdns='sudo dscacheutil -flushcache; sudo killall -HUP mDNSResponder'
