$ErrorActionPreference = 'Stop'
$port = 9222

# ===== EDIT THESE TO CHANGE WHAT THE PROTOTYPE SHOWS =====
$URL = 'https://localcoinswap.com/profile/LavenderDuckc80f'   # profile page to open
$OLD = 'LavenderDuckc80f'   # the real text on that page
$NEW = 'My Profile'         # what you want it to say
# =========================================================

$oldJson = $OLD | ConvertTo-Json
$newJson = $NEW | ConvertTo-Json
$js = @"
(function(){
  var OLD=$oldJson, NEW=$newJson;
  function swap(root){ if(!root) return; var w=document.createTreeWalker(root,NodeFilter.SHOW_TEXT,null),n; while(n=w.nextNode()){ if(n.nodeValue&&n.nodeValue.indexOf(OLD)!==-1){ n.nodeValue=n.nodeValue.split(OLD).join(NEW);} } if(document.title.indexOf(OLD)!==-1){ document.title=document.title.split(OLD).join(NEW);} }
  function run(){ swap(document.body||document.documentElement); }
  run();
  if(!window.__lcsRenamer){ window.__lcsRenamer=true; document.addEventListener("DOMContentLoaded",run); new MutationObserver(run).observe(document.documentElement,{childList:true,subtree:true,characterData:true}); }
})();
"@

$TEXT = [System.Net.WebSockets.WebSocketMessageType]::Text
$OPEN = [System.Net.WebSockets.WebSocketState]::Open
$NOCT = [System.Threading.CancellationToken]::None

function Get-Page($port){
  try { return (Invoke-RestMethod -Uri "http://localhost:$port/json/list" -TimeoutSec 5) | Where-Object { $_.type -eq 'page' } | Select-Object -First 1 } catch { return $null }
}
function Test-BrowserAlive($port){
  try { Invoke-RestMethod -Uri "http://localhost:$port/json/version" -TimeoutSec 3 | Out-Null; return $true } catch { return $false }
}

$script:msgId = 0
$script:evq = New-Object System.Collections.Queue
function Send-Cmd($ws,$method,$params){
  $script:msgId++; $id = $script:msgId
  $o = @{ id=$id; method=$method }; if($params){ $o.params=$params }
  $bytes = [System.Text.Encoding]::UTF8.GetBytes(($o | ConvertTo-Json -Depth 40 -Compress))
  $ws.SendAsync([System.ArraySegment[byte]]::new($bytes), $TEXT, $true, $NOCT).Wait()
  return $id
}
function Recv-Msg($ws){
  $buf = New-Object byte[] 65536; $sb = New-Object System.Text.StringBuilder
  do {
    $r = $ws.ReceiveAsync([System.ArraySegment[byte]]::new($buf), $NOCT); $r.Wait(); $res = $r.Result
    if($res.MessageType -eq [System.Net.WebSockets.WebSocketMessageType]::Close){ return $null }
    [void]$sb.Append([System.Text.Encoding]::UTF8.GetString($buf,0,$res.Count))
  } while(-not $res.EndOfMessage)
  return $sb.ToString()
}
function Send-Wait($ws,$method,$params){
  $id = Send-Cmd $ws $method $params
  while($true){
    $m = Recv-Msg $ws; if($null -eq $m){ throw "socket closed" }
    $o = $m | ConvertFrom-Json
    if(($o.PSObject.Properties.Name -contains 'id') -and ($o.id -eq $id)){ return $o }
    elseif($o.method){ $script:evq.Enqueue($o) }
  }
}
function Handle-Paused($ws,$p){
  $reqId = $p.requestId
  $isResp = ($p.PSObject.Properties.Name -contains 'responseStatusCode') -and ($null -ne $p.responseStatusCode)
  if(-not $isResp){ Send-Cmd $ws "Fetch.continueRequest" @{ requestId=$reqId } | Out-Null; return }
  try {
    $br = Send-Wait $ws "Fetch.getResponseBody" @{ requestId=$reqId }
    $body = $br.result.body
    if($br.result.base64Encoded){ $body = [System.Text.Encoding]::UTF8.GetString([Convert]::FromBase64String($body)) }
    if($body.Contains($OLD)){ $body = $body.Replace($OLD, $NEW) }
    $b64 = [Convert]::ToBase64String([System.Text.Encoding]::UTF8.GetBytes($body))
    $hdrs = @()
    foreach($h in $p.responseHeaders){ if($h.name -match '^(?i)(content-encoding|content-length)$'){ continue }; $hdrs += @{ name=$h.name; value=[string]$h.value } }
    Send-Cmd $ws "Fetch.fulfillRequest" @{ requestId=$reqId; responseCode=$p.responseStatusCode; responseHeaders=$hdrs; body=$b64 } | Out-Null
  } catch { try { Send-Cmd $ws "Fetch.continueRequest" @{ requestId=$reqId } | Out-Null } catch {} }
}

while ($true) {
  if(-not (Test-BrowserAlive $port)){ Write-Output "BROWSER_GONE"; break }
  $page = Get-Page $port
  if(-not $page){ Start-Sleep 1; continue }
  $ws = $null
  try {
    $ws = New-Object System.Net.WebSockets.ClientWebSocket
    $ws.ConnectAsync([Uri]$page.webSocketDebuggerUrl, $NOCT).Wait()
    Send-Wait $ws "Network.enable" $null | Out-Null
    Send-Wait $ws "Network.setBypassServiceWorker" @{ bypass=$true } | Out-Null
    Send-Wait $ws "Fetch.enable" @{ patterns=@(@{ urlPattern="$URL*"; requestStage="Response" }) } | Out-Null
    Send-Wait $ws "Page.addScriptToEvaluateOnNewDocument" @{ source=$js } | Out-Null
    # First connect (browser opened at about:blank): navigate through the override so the FIRST paint is already correct.
    if($page.url -notlike "$URL*"){ Send-Cmd $ws "Page.navigate" @{ url=$URL } | Out-Null }
    Write-Output "OVERRIDE_ACTIVE"
    while($ws.State -eq $OPEN){
      while($script:evq.Count -gt 0){ $e = $script:evq.Dequeue(); if($e.method -eq 'Fetch.requestPaused'){ Handle-Paused $ws $e.params } }
      $m = Recv-Msg $ws; if($null -eq $m){ break }
      $o = $m | ConvertFrom-Json
      if($o.method -eq 'Fetch.requestPaused'){ Handle-Paused $ws $o.params }
    }
  } catch { Write-Output ("RECONNECT: " + $_.Exception.Message) }
  finally { if($ws){ try { $ws.Dispose() } catch {} } }
  Start-Sleep -Milliseconds 500
}
