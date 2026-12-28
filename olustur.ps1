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
$b = if ($ayar.siteAdresi) { $ayar.siteAdresi.TrimEnd('/') + '/' } else { '' }
$harita = @()
$liste = @{ tr = @(); en = @() }

# index.html yerine klasor adresi yazilir: / ve /en/
function Get-Adres($yol) { $b + ($yol -replace 'index\.html$', '') }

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
      if ($b) { $adres += "`n  <meta property=`"og:image`" content=`"$($b)gorsel/paylasim-$dil.jpg`">`n  <meta name=`"twitter:card`" content=`"summary_large_image`">" }
    } elseif ($ayar.siteAdresi) {
      $tr = Get-Adres $sayfa.Value.tr
      $en = Get-Adres $sayfa.Value.en
      $bu = Get-Adres $sayfa.Value.$dil
      $veri = @{
        '@context' = 'https://schema.org'
        '@graph' = @(
          @{ '@type' = 'Organization'; '@id' = "$b#marka"; name = 'Yuva'; url = $b; logo = "$($b)gorsel/simge.svg"; description = $metin.'ana.aciklama' },
          @{ '@type' = 'WebSite'; '@id' = "$b#site"; name = 'Yuva'; url = $b; inLanguage = @('tr', 'en'); publisher = @{ '@id' = "$b#marka" } },
          @{ '@type' = 'WebPage'; '@id' = $bu; url = $bu; name = $metin."$id.baslik"; description = $metin."$id.aciklama"; inLanguage = $dil; isPartOf = @{ '@id' = "$b#site" } }
        )
      } | ConvertTo-Json -Depth 6 -Compress
      $adres = @(
        "  <link rel=`"canonical`" href=`"$bu`">"
        "  <link rel=`"alternate`" hreflang=`"tr`" href=`"$tr`">"
        "  <link rel=`"alternate`" hreflang=`"en`" href=`"$en`">"
        "  <link rel=`"alternate`" hreflang=`"x-default`" href=`"$tr`">"
        "  <meta property=`"og:url`" content=`"$bu`">"
        "  <meta property=`"og:image`" content=`"$($b)gorsel/paylasim-$dil.jpg`">"
        "  <meta property=`"og:image:width`" content=`"1200`">"
        "  <meta property=`"og:image:height`" content=`"630`">"
        "  <meta name=`"twitter:card`" content=`"summary_large_image`">"
        "  <script type=`"application/ld+json`">$veri</script>"
      ) -join "`n"
      $harita += "  <url>`n    <loc>$bu</loc>`n    <xhtml:link rel=`"alternate`" hreflang=`"tr`" href=`"$tr`"/>`n    <xhtml:link rel=`"alternate`" hreflang=`"en`" href=`"$en`"/>`n  </url>"
      $liste[$dil] += "- [$($metin."$id.baslik")]($bu): $($metin."$id.aciklama")"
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
if ($b) {
  $xml = "<?xml version=`"1.0`" encoding=`"UTF-8`"?>`n<urlset xmlns=`"http://www.sitemaps.org/schemas/sitemap/0.9`" xmlns:xhtml=`"http://www.w3.org/1999/xhtml`">`n" + ($harita -join "`n") + "`n</urlset>`n"
  [IO.File]::WriteAllText((Join-Path $kok 'site/sitemap.xml'), $xml, $utf8)
  [IO.File]::WriteAllText((Join-Path $kok 'site/robots.txt'), "User-agent: *`nAllow: /`n`nSitemap: $($b)sitemap.xml`n", $utf8)
  $llms = (Read-Metin 'kaynak/metin/llms.txt').Replace('{{tr}}', $liste.tr -join "`n").Replace('{{en}}', $liste.en -join "`n")
  [IO.File]::WriteAllText((Join-Path $kok 'site/llms.txt'), $llms, $utf8)
  Write-Output 'Yazildi: sitemap.xml, robots.txt, llms.txt'
}
if ($eksik) { Write-Output "Henuz hazir olmayan sayfalar: $($eksik -join ', ')" }
