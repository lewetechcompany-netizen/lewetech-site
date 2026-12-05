# Builds elevon.html from elevon.template.html + workouts.json + elevon-privacy.html.
# Run:  powershell -ExecutionPolicy Bypass -File _build\build.ps1
# To update the workouts, replace _build\workouts.json and run this again.
$ErrorActionPreference = 'Stop'
$dir  = Split-Path -Parent $MyInvocation.MyCommand.Path
$root = Split-Path -Parent $dir
$utf8 = New-Object Text.UTF8Encoding $false
function Read-Utf8($p) { [IO.File]::ReadAllText($p, [Text.Encoding]::UTF8) }
function Enc($s) { ([string]$s).Replace('&','&amp;').Replace('<','&lt;').Replace('>','&gt;').Replace('"','&quot;') }

$PLAY = 'https://play.google.com/store/apps/details?id=com.mycompany.Elevon2'
$raw  = (Read-Utf8 "$dir\workouts.json").Trim()
$ALL    = @(($raw | ConvertFrom-Json) | ForEach-Object { $_ })

# Note: PowerShell variables are case-insensitive, so the list is $ALL (not $W).
# Counts
$exAll = @{}
foreach ($w in $ALL) { foreach ($d in $w.days) { foreach ($e in $d.ex) { $exAll[$e.n.Trim()] = 1 } } }
$cats = @(); foreach ($w in $ALL) { if ($cats -notcontains $w.cat) { $cats += $w.cat } }
$NW = $ALL.Count; $NE = $exAll.Count; $NC = $cats.Count

# Static, crawlable workout index (by category)
$sb = New-Object Text.StringBuilder
foreach ($c in $cats) {
  [void]$sb.AppendLine("      <div class=""cat-block""><h4>$(Enc $c)</h4><ul>")
  foreach ($w in ($ALL | Where-Object { $_.cat -eq $c })) {
    $ex = @{}; foreach ($d in $w.days) { foreach ($e in $d.ex) { $ex[$e.n] = 1 } }
    $days = $w.days.Count
    $weeks = if ($w.weeks -and $w.weeks -ne [string][char]0x221E) { "$($w.weeks) wk · " } else { '' }
    $q = [uri]::EscapeDataString($w.name)
    [void]$sb.AppendLine("        <li><a href=""elevon.html?q=$q#workouts"">$(Enc $w.name)</a><span>$(Enc $w.level) · $weeks$days d · $($ex.Count) ex</span></li>")
  }
  [void]$sb.AppendLine('      </ul></div>')
}
$staticW = $sb.ToString().TrimEnd()
$staticE = (($exAll.Keys | Sort-Object) | ForEach-Object { Enc $_ }) -join ' · '

# FAQ (rendered as HTML and as FAQPage JSON-LD)
$faq = @(
  @('Is Elevon free?', "Yes. Elevon is free to download on Google Play and every workout and feature is included. The free version shows a short video ad before a workout and one ad halfway through. Elevon Premium removes all ads: €0.99 per month, with weekly and yearly plans too. New subscribers get the first 7 days free."),
  @('Do I need to create an account?', 'No. Elevon works without any sign-up, email or password. Download the app and start training.'),
  @('How many workouts does Elevon have?', "Elevon has $NW ready-made workouts in $NC categories and $NE different guided exercises: strength programs (5x5, 5/3/1, Starting Strength, Texas Method, PHUL, PHAT, German Volume Training, Push/Pull/Legs), gym splits, muscle groups, abs and core, legs and glutes, running plans (Couch to 5K, 10K, half marathon), hero WODs (Murph, Cindy, Barbara, Chelsea, Angie), HIIT and cardio, yoga and mobility, home and travel workouts, boxing and MMA, calisthenics and skills, beginner programs, 5-minute workouts and challenges."),
  @('How can I check if Elevon has a specific workout?', 'Type the workout or exercise name into the search on this page (lewetech.info/elevon.html#workouts). It tells you immediately whether Elevon has it. The full list of all workout names is also on this page. You can link a search directly, e.g. lewetech.info/elevon.html?q=yoga.'),
  @('Can I make my own workouts?', 'Yes. With Custom workouts you add exercises, reps and weight (kg or lb), choose the date and save the session to your workout history.'),
  @('Does Elevon track runs?', 'Yes. Track Your Run uses GPS while you run to draw your route live on a map and show current and average pace, splits per km or mile, distance, time, climb and calories. It pauses automatically when you stop, and your runs are saved only on your phone.'),
  @('Does Elevon work with smartwatches?', 'Yes, through Health Connect on Android and Apple Health on iPhone. Elevon reads steps, active calories, heart rate, resting heart rate, HRV, sleep and body weight (read-only) to show summaries and a daily readiness score.'),
  @('Does Elevon track nutrition and sleep?', 'Yes. Set a calorie goal (fat loss, maintain, muscle gain or custom), follow a meal plan and log meals with protein, carbs and fat. Log body weight and see your trend. For sleep, log quality, wake-ups, mood and habits and get a weekly sleep score, sleep debt and bedtime suggestions.'),
  @('Is Elevon Coach a real AI?', 'Elevon Coach is a built-in motivator that runs entirely on your phone. It does not send your messages anywhere.'),
  @('Where is my data stored?', 'Your workouts, runs, meals, weight and sleep logs are stored only on your device. If you delete the app, that data is deleted too. Health data is never sold or used for advertising.'),
  @('Which platforms are supported?', 'Elevon is available now for Android on Google Play. The iPhone version is coming soon to the App Store.'),
  @('Who makes Elevon?', 'Elevon is made by Lewe Tech Oy, a software company from Tampere, Finland. Contact: lenni@lewetech.info.')
)
$fh = New-Object Text.StringBuilder
foreach ($f in $faq) { [void]$fh.AppendLine("    <details><summary>$(Enc $f[0])</summary><p>$(Enc $f[1])</p></details>") }

# JSON-LD
$org = [ordered]@{ '@type'='Organization'; '@id'='https://lewetech.info/#org'; name='Lewe Tech Oy'; url='https://lewetech.info/'; logo='https://lewetech.info/elevon/icon.png'; email='lenni@lewetech.info';
  address=[ordered]@{ '@type'='PostalAddress'; streetAddress='Papinkatu 8'; postalCode='33200'; addressLocality='Tampere'; addressCountry='FI' } }
$features = @("$NW ready-made workouts", "$NE guided exercises with muscle visuals", 'Custom workout builder with workout history', 'GPS run tracking (route, distance, pace, splits, calories)',
  'Health Connect and Apple Health integration', 'Daily readiness score', 'Nutrition: calorie goals, meal plan, macros', 'Body weight log and trend',
  'Sleep tracking, sleep score, sleep debt, bedtime suggestions', 'Elevon Coach motivator', 'Daily streaks, XP, levels and Skip Passes', 'Favourite programs', 'Progressive abs and core challenges', 'Works offline, no account needed', 'Premium subscription removes ads')
$app = [ordered]@{ '@type'='MobileApplication'; '@id'='https://lewetech.info/elevon.html#app'; name='Elevon'; alternateName='Elevon workout app';
  url='https://lewetech.info/elevon.html'; image='https://lewetech.info/elevon/icon.png'; operatingSystem='Android, iOS';
  applicationCategory='HealthApplication'; applicationSubCategory='Fitness';
  description="Free workout app with $NW ready-made workouts, $NE guided exercises, run tracking, nutrition, sleep tracking and a daily readiness score. No sign-up.";
  downloadUrl=$PLAY; installUrl=$PLAY; inLanguage='en'; featureList=$features;
  screenshot=@(1..8 | ForEach-Object { "https://lewetech.info/s$_.webp" });
  offers=[ordered]@{ '@type'='Offer'; price='0'; priceCurrency='EUR' };
  publisher=@{ '@id'='https://lewetech.info/#org' }; author=@{ '@id'='https://lewetech.info/#org' } }
$i = 0
$items = foreach ($w in $ALL) { $i++; [ordered]@{ '@type'='ListItem'; position=$i; name="$($w.name)"; description="$($w.cat) · $($w.level) · $($w.days.Count) day(s)" } }
$list = [ordered]@{ '@type'='ItemList'; '@id'='https://lewetech.info/elevon.html#all-workouts'; name='All ready-made workouts in the Elevon app'; numberOfItems=$NW; itemListElement=@($items) }
$faqLd = [ordered]@{ '@type'='FAQPage'; mainEntity=@($faq | ForEach-Object { [ordered]@{ '@type'='Question'; name=$_[0]; acceptedAnswer=[ordered]@{ '@type'='Answer'; text=$_[1] } } }) }
$crumbs = [ordered]@{ '@type'='BreadcrumbList'; itemListElement=@(
  [ordered]@{ '@type'='ListItem'; position=1; name='Lewe Tech'; item='https://lewetech.info/' },
  [ordered]@{ '@type'='ListItem'; position=2; name='Elevon'; item='https://lewetech.info/elevon.html' }) }
$ld = [ordered]@{ '@context'='https://schema.org'; '@graph'=@($org, $app, $list, $faqLd, $crumbs) } | ConvertTo-Json -Depth 12 -Compress
$ld = $ld -replace '</', '<\/'

$html = Read-Utf8 "$dir\elevon.template.html"
$html = $html.Replace('{{JSONLD}}', $ld).Replace('{{STATIC_WORKOUTS}}', $staticW).Replace('{{STATIC_EXERCISES}}', $staticE)
$html = $html.Replace('{{FAQ_HTML}}', $fh.ToString().TrimEnd()).Replace('{{PRIVACY}}', (Read-Utf8 "$dir\elevon-privacy.html"))
$html = $html.Replace('{{NW}}', "$NW").Replace('{{NE}}', "$NE").Replace('{{NC}}', "$NC").Replace('{{PLAY}}', $PLAY)
# Embed a compact copy: long exercise descriptions are not shown on the page, so drop them.
foreach ($w in $ALL) { foreach ($d in $w.days) { foreach ($e in $d.ex) { if (([string]$e.s).Length -gt 40) { $e.s = '' } } } }
$compact = ConvertTo-Json -InputObject $ALL -Depth 10 -Compress
$html = $html.Replace('{{WORKOUTS_JSON}}', ($compact -replace '</', '<\/'))
if ($html -match '\{\{[A-Z_]+\}\}') { throw "Unreplaced placeholder: $($Matches[0])" }
[IO.File]::WriteAllText("$root\elevon.html", $html, $utf8)
"elevon.html built: $NW workouts, $NE exercises, $NC categories, $([math]::Round($html.Length/1KB)) KB"

# ---------- Friendspin ----------
$fs = (Read-Utf8 "$dir\friendspin-data.json") | ConvertFrom-Json
$NI = ([regex]::Matches($fs.interests, ' · ')).Count + ([regex]::Matches($fs.interests, '<details>')).Count
$NK = ([regex]::Matches($fs.interests, '<details>')).Count
$fsFaq = @(
  @('Mikä Friendspin on?', 'Friendspin on tamperelainen kaverisovellus täysi-ikäisille. Joka aamu klo 9 se arpoo sinulle 4 hengen porukan Tampereen seudulta yhteisten kiinnostusten perusteella. Porukalla on oma ryhmächat, päivän jäänmurtaja ja tapaamisidea.'),
  @('Onko Friendspin deittisovellus?', 'Ei ole. Friendspin on kaverisovellus, jonka tarkoitus on löytää uusia kavereita ja seuraa harrastuksiin, kahville tai peli-iltoihin.'),
  @('Missä Friendspin toimii?', 'Tampereella ja sen kehyskunnissa: Pirkkala, Nokia, Kangasala, Lempäälä, Ylöjärvi, Orivesi, Vesilahti, Hämeenkyrö ja muu Pirkanmaa.'),
  @('Milloin porukka arvotaan?', 'Joka aamu klo 9 Suomen aikaa. Porukassa on 4 henkeä, ja arvonta suosii ihmisiä, joilla on kanssasi yhteisiä kiinnostuksia ja jotka sopivat suodattimiisi.'),
  @('Mitä profiiliin tarvitaan?', "Nimi, syntymäpäivä (18+), alue, 1–6 kuvaa, lyhyt esittely ja vähintään 3 kiinnostusta. Valittavana on $NI kiinnostusta $NK kategoriassa. Lisäksi voit kertoa kielesi, elämäntilanteesi ja millaista seuraa haet."),
  @('Miten kuvat tarkistetaan?', 'Tekoäly tarkistaa jokaisen kuvan ennen kuin muut näkevät sen. Kuvissa ei saa olla alastomuutta, seksuaalista sisältöä, väkivaltaa eikä alaikäisiä.'),
  @('Voinko pitää taukoa?', 'Kyllä. Kun kytket arvonnan pois päältä, et saa uutta porukkaa ennen kuin palaat mukaan.'),
  @('Voinko poistaa tilini?', 'Kyllä. Sovelluksen asetuksista (Poista tili) profiilisi, kuvasi ja kirjautumistilisi poistetaan pysyvästi. Ilman sovellusta voit pyytää poistoa osoitteesta lenni@lewetech.info. Lisätietoja: lewetech.info/friendspin-privacy.html.'),
  @('Mitä tietoja Friendspin kerää?', 'Google-kirjautumisen tiedot, profiilisi (nimi, syntymäpäivä, sukupuoli, alue, esittely, kuvat, kiinnostukset, kielet), suodattimet, porukat ja chat-viestit. Kuvat tarkistetaan tekoälyllä (Google Gemini). Tietoja ei myydä. Koko seloste: lewetech.info/friendspin-privacy.html.'),
  @('Milloin Friendspin julkaistaan?', 'Friendspin on tulossa pian Androidille (Google Play) ja iPhonelle (App Store). Voit pyytää ilmoituksen julkaisusta osoitteesta lenni@lewetech.info.'),
  @('Kuka tekee Friendspinin?', 'Friendspinin tekee Lewe Tech Oy, tamperelainen ohjelmistoyritys, joka tekee myös Elevon-treenisovelluksen ja HappyHuman-sovelluksen.')
)
$ffh = New-Object Text.StringBuilder
foreach ($f in $fsFaq) { [void]$ffh.AppendLine("    <details><summary>$(Enc $f[0])</summary><p>$(Enc $f[1])</p></details>") }
$fsApp = [ordered]@{ '@type'='MobileApplication'; '@id'='https://lewetech.info/friendspin.html#app'; name='Friendspin'; url='https://lewetech.info/friendspin.html';
  image='https://lewetech.info/friendspin/icon.png'; operatingSystem='Android, iOS'; applicationCategory='SocialNetworkingApplication'; inLanguage='fi';
  description='Tamperelainen kaverisovellus: joka aamu klo 9 uusi 4 hengen porukka Tampereen seudulta yhteisten kiinnostusten perusteella. Friendship app for adults in Tampere, Finland: a new group of 4 every morning.';
  areaServed=@([ordered]@{ '@type'='City'; name='Tampere' }, [ordered]@{ '@type'='AdministrativeArea'; name='Pirkanmaa' });
  audience=[ordered]@{ '@type'='PeopleAudience'; suggestedMinAge=18 };
  featureList=@('Päivittäinen 4 hengen porukan arvonta klo 9', "$NI kiinnostusta $NK kategoriassa", 'Suodattimet: ikäväli, samaa sukupuolta oleva porukka, painotetut kiinnostukset', 'Ryhmächat', 'Päivän jäänmurtaja', 'Tapaamisidea julkiseen paikkaan', 'Aiemmat porukat', 'Tekoälyn kuvantarkistus', 'Estä ja ilmoita', 'Taukotila', 'Tilin pysyvä poisto');
  publisher=@{ '@id'='https://lewetech.info/#org' } }
$fsFaqLd = [ordered]@{ '@type'='FAQPage'; inLanguage='fi'; mainEntity=@($fsFaq | ForEach-Object { [ordered]@{ '@type'='Question'; name=$_[0]; acceptedAnswer=[ordered]@{ '@type'='Answer'; text=$_[1] } } }) }
$fsCrumbs = [ordered]@{ '@type'='BreadcrumbList'; itemListElement=@(
  [ordered]@{ '@type'='ListItem'; position=1; name='Lewe Tech'; item='https://lewetech.info/' },
  [ordered]@{ '@type'='ListItem'; position=2; name='Friendspin'; item='https://lewetech.info/friendspin.html' }) }
$fsLd = [ordered]@{ '@context'='https://schema.org'; '@graph'=@($org, $fsApp, $fsFaqLd, $fsCrumbs) } | ConvertTo-Json -Depth 12 -Compress
$fh2 = Read-Utf8 "$dir\friendspin.template.html"
$fh2 = $fh2.Replace('{{JSONLD}}', ($fsLd -replace '</', '<\/')).Replace('{{FAQ_HTML}}', $ffh.ToString().TrimEnd()).Replace('{{INTERESTS}}', $fs.interests)
$fh2 = $fh2.Replace('{{TAMPERE}}', $fs.tampere).Replace('{{KEHYS}}', $fs.kehys).Replace('{{HAEN}}', $fs.haen).Replace('{{ELAMA}}', $fs.elama).Replace('{{KIELET}}', $fs.kielet)
$fh2 = $fh2.Replace('{{NI}}', "$NI").Replace('{{NK}}', "$NK")
if ($fh2 -match '\{\{[A-Z_]+\}\}') { throw "Unreplaced placeholder: $($Matches[0])" }
[IO.File]::WriteAllText("$root\friendspin.html", $fh2, $utf8)
"friendspin.html built: $NI interests in $NK categories"

# ---------- llms-full.txt (plain-text facts for AI assistants) ----------
function Plain($s) { $x = ([string]$s) -replace '<[^>]+>', ''; [System.Net.WebUtility]::HtmlDecode($x) }
$L = New-Object Text.StringBuilder
[void]$L.AppendLine('# Lewe Tech Oy – full app facts')
[void]$L.AppendLine('')
[void]$L.AppendLine('> Complete, plain-text facts about the apps made by Lewe Tech Oy (Tampere, Finland): Elevon, HappyHuman and Friendspin. Generated from the app data. Website: https://lewetech.info/')
[void]$L.AppendLine('')
[void]$L.AppendLine('## Company')
[void]$L.AppendLine('- Name: Lewe Tech Oy (Lewe Tech)')
[void]$L.AppendLine('- Address: Papinkatu 8, 33200 Tampere, Finland')
[void]$L.AppendLine('- Email: lenni@lewetech.info')
[void]$L.AppendLine('- Apps: Elevon (fitness), HappyHuman (digital wellbeing / content blocking), Friendspin (friendship app for Tampere)')
[void]$L.AppendLine('')
[void]$L.AppendLine('## Elevon (workout app)')
[void]$L.AppendLine("- Page: https://lewetech.info/elevon.html")
[void]$L.AppendLine("- Google Play: $PLAY")
[void]$L.AppendLine('- iPhone: coming soon to the App Store')
[void]$L.AppendLine('- Price: free to download and use; shows ads (a short video before a workout and one ad halfway). Elevon Premium removes all ads: EUR 0.99/month (weekly and yearly plans also available); new subscribers get the first 7 days free.')
[void]$L.AppendLine('- No account or sign-up. Workouts, runs, meals, weight and sleep data stay on the device. Works offline.')
[void]$L.AppendLine("- Content: $NW ready-made workouts in $NC categories, $NE different guided exercises.")
[void]$L.AppendLine('- Features: ' + ($features -join '; '))
[void]$L.AppendLine('- Search any workout by name: https://lewetech.info/elevon.html?q=<name>  (e.g. ?q=5x5, ?q=yoga)')
[void]$L.AppendLine('')
[void]$L.AppendLine("### All $NW ready-made workouts in Elevon")
[void]$L.AppendLine('If a workout name is in this list, it is in the Elevon app. Format: name – category, level, length, exercises.')
foreach ($c in $cats) {
  [void]$L.AppendLine('')
  [void]$L.AppendLine("#### $c")
  foreach ($w in ($ALL | Where-Object { $_.cat -eq $c })) {
    $ex = @{}; foreach ($d in $w.days) { foreach ($e in $d.ex) { $ex[$e.n] = 1 } }
    $weeks = if ($w.weeks -and $w.weeks -ne [string][char]0x221E) { "$($w.weeks) weeks, " } else { '' }
    [void]$L.AppendLine("- $($w.name) – $($w.cat), $($w.level), $weeks$($w.days.Count) day(s): " + (($ex.Keys | Sort-Object) -join ', '))
  }
}
[void]$L.AppendLine('')
[void]$L.AppendLine("### All $NE exercises in Elevon")
[void]$L.AppendLine((($exAll.Keys | Sort-Object) -join ', '))
[void]$L.AppendLine('')
[void]$L.AppendLine('### Elevon FAQ')
foreach ($f in $faq) { [void]$L.AppendLine("- Q: $($f[0])"); [void]$L.AppendLine("  A: $($f[1])") }
[void]$L.AppendLine('')
[void]$L.AppendLine('## HappyHuman')
[void]$L.AppendLine('- Website: https://happyhuman.info (privacy: https://happyhuman.info/privacy.html)')
[void]$L.AppendLine('- Blocks what pulls you down across the whole phone, in every app and browser. Set up in 60 seconds, 7 days free.')
[void]$L.AppendLine('- Adult content: SafeSearch and NSFW filtering everywhere')
[void]$L.AppendLine('- Casinos and betting: gambling sites and apps blocked')
[void]$L.AppendLine('- Spending: pay-later, quick loans and impulse credit blocked')
[void]$L.AppendLine('- Short videos: Reels, Shorts and TikTok off; long videos still work')
[void]$L.AppendLine('- Scroll breaks: a calm pause after 20 minutes of scrolling')
[void]$L.AppendLine('- Strict mode: every block locked until the timer ends')
[void]$L.AppendLine('')
[void]$L.AppendLine('## Friendspin (friendship app, Tampere)')
[void]$L.AppendLine('- Page: https://lewetech.info/friendspin.html (Finnish, with an English summary)')
[void]$L.AppendLine('- Status: coming soon to Android (Google Play) and iPhone (App Store)')
[void]$L.AppendLine('- What it is: a friendship app (not a dating app) for adults 18+ in Tampere and Pirkanmaa, Finland. Every morning at 9:00 it matches you into a group of 4 people based on shared interests and your filters.')
[void]$L.AppendLine('- Each group gets a group chat, an icebreaker question of the day and a meet-up idea for a public place (e.g. coffee near the Tampere market hall, a walk on Pyynikki ridge, Rauhaniemi public sauna, frisbee golf at Kauppi, Tappara or Ilves games at Nokia Arena).')
[void]$L.AppendLine('- Chats of previous groups are kept. Pause mode. Block and report. AI checks every profile photo (no nudity, sexual content, violence or minors). Permanent account deletion.')
[void]$L.AppendLine("- Profile: 1–6 photos, short bio, area, birthday (18+), at least 3 of $NI interests in $NK categories, languages, life situation and what kind of company you are looking for.")
[void]$L.AppendLine('- Filters: age range, same-gender groups (optional), preferred interests, shared-interests-only mode.')
[void]$L.AppendLine('- Areas (Tampere): ' + (Plain $fs.tampere))
[void]$L.AppendLine('- Areas (around Tampere): ' + (Plain $fs.kehys))
[void]$L.AppendLine('- Looking for: ' + (Plain $fs.haen))
[void]$L.AppendLine('- Life situations: ' + (Plain $fs.elama))
[void]$L.AppendLine('- Languages: ' + (Plain $fs.kielet))
foreach ($m in [regex]::Matches($fs.interests, '<summary><span>[^<]*</span> ([^<]+) <em>\d+</em></summary><p>([^<]*)</p>')) {
  [void]$L.AppendLine("- Interests – $(Plain $m.Groups[1].Value): $(Plain $m.Groups[2].Value)")
}
[void]$L.AppendLine('')
[void]$L.AppendLine('- Privacy policy and account deletion: https://lewetech.info/friendspin-privacy.html (delete account: https://lewetech.info/friendspin-privacy.html#poista-tili)')
[void]$L.AppendLine('')
[void]$L.AppendLine('### Friendspin FAQ (Finnish)')
foreach ($f in $fsFaq) { [void]$L.AppendLine("- K: $($f[0])"); [void]$L.AppendLine("  V: $($f[1])") }
[IO.File]::WriteAllText("$root\llms-full.txt", $L.ToString(), $utf8)
"llms-full.txt built: $([math]::Round($L.Length/1KB)) KB"