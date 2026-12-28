# Yuva site olusturucu
# kaynak/ icindeki parcalari ve metinleri birlestirip site/ klasorune HTML yazar.
# Calistirma: powershell -ExecutionPolicy Bypass -File olustur.ps1
$ErrorActionPreference = 'Stop'
$kok = $PSScriptRoot
$utf8 = New-Object System.Text.UTF8Encoding($false)

function Read-Metin($yol) { [IO.File]::ReadAllText((Join-Path $kok $yol), $utf8) }

$ayar = Read-Metin 'kaynak/ayarlar.json' | ConvertFrom-Json
$parca = @{}
foreach ($ad in 'bas', 'ust', 'alt') { $parca[$ad] = Read-Metin "kaynak/parcalar/$ad.html" }
$eksik = @()

foreach ($sayfa in $ayar.sayfalar.PSObject.Properties) {
  $id = $sayfa.Name
  if (-not (Test-Path -LiteralPath (Join-Path $kok "kaynak/sayfalar/$id.html"))) { $eksik += $id; continue }
  $sablon = $parca['bas'] + $parca['ust'] + (Read-Metin "kaynak/sayfalar/$id.html") + $parca['alt']

  foreach ($dil in 'tr', 'en') {
    $metin = Read-Metin "kaynak/metin/$dil.json" | ConvertFrom-Json
    $diger = if ($dil -eq 'tr') { 'en' } else { 'tr' }
    $on = if ($dil -eq 'tr') { '' } else { '../' }
    $html = $sablon
    # 404 her adreste acilabildigi icin baglantilari sitenin kokunden baslar.
    if ($id -eq 'bulunamadi') { $on = '/' }

    # Paylasim ve arama motoru adresleri yalnizca canli adres belliyse yazilir.
    $adres = ''
    if ($id -eq 'bulunamadi') {
      $adres = '  <meta name="robots" content="noindex">'
    } elseif ($ayar.siteAdresi) {
      $b = $ayar.siteAdresi.TrimEnd('/') + '/'
      $adres = "  <link rel=`"canonical`" href=`"$b$($sayfa.Value.$dil)`">`n" +
        "  <link rel=`"alternate`" hreflang=`"tr`" href=`"$b$($sayfa.Value.tr)`">`n" +
        "  <link rel=`"alternate`" hreflang=`"en`" href=`"$b$($sayfa.Value.en)`">`n" +
        "  <meta property=`"og:url`" content=`"$b$($sayfa.Value.$dil)`">`n" +
        "  <meta property=`"og:image`" content=`"$($b)gorsel/paylasim-$dil.jpg`">"
    }
    $html = $html.Replace('{{adres-etiketleri}}', $adres)
    $html = $html.Replace('{{dil}}', $dil).Replace('{{kok}}', $on).Replace('{{diger-dil}}', $on + $sayfa.Value.$diger)
    $html = $html.Replace('{{t:sayfa.', "{{t:$id.")
    $html = $html.Replace("{{aktif:$id}}", ' aria-current="page"')
    # Aydinlatma, Cozumler bolumunun alt sayfasidir.
    if ($id -eq 'aydinlatma') { $html = $html.Replace('{{aktif:cozumler}}', ' aria-current="true"') }
    $html = [regex]::Replace($html, '\{\{aktif:[^}]+\}\}', '')

    $html = [regex]::Replace($html, '\{\{link:([^}]+)\}\}', {
      param($m) $on + $ayar.sayfalar.($m.Groups[1].Value).$dil })
    $html = [regex]::Replace($html, '\{\{ikon:([^}]+)\}\}', {
      param($m) (Read-Metin "kaynak/ikonlar/$($m.Groups[1].Value).svg").Replace('<svg ', '<svg class="ikon" aria-hidden="true" ') })
    $html = [regex]::Replace($html, '\{\{t:([^}]+)\}\}', {
      param($m)
      $deger = $metin.PSObject.Properties[$m.Groups[1].Value]
      if (-not $deger) { throw "Eksik metin ($dil): $($m.Groups[1].Value)" }
      $deger.Value.Replace('&', '&amp;').Replace('<', '&lt;').Replace('"', '&quot;') })
    if ($html -match '\{\{') { throw "Cozulmemis etiket: $id ($dil)" }

    [IO.File]::WriteAllText((Join-Path $kok "site/$($sayfa.Value.$dil)"), $html, $utf8)
    Write-Output "Yazildi: site/$($sayfa.Value.$dil)"
  }
}
if ($eksik) { Write-Output "Henuz hazir olmayan sayfalar: $($eksik -join ', ')" }
