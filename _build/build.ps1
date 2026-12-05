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
$org = [ordered]@{ '@type'='Organization'; '@id'='https://lewetech.info/#org'; name='Lewe Tech Oy'; url='https://lewetech.info/'; logo='https://lewetech.info/logo.png'; image='https://lewetech.info/logo.png'; email='lenni@lewetech.info'; alternateName=@('Lewe Tech','LeweTech'); sameAs=@('https://play.google.com/store/apps/developer?id=Lewe+Tech','https://www.tiktok.com/@lewetech0','https://happyhuman.info/');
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

# ---------- Friendspin (English: friendspin.html, Finnish: friendspin-fi.html) ----------
$fs = (Read-Utf8 "$dir\friendspin-data.json") | ConvertFrom-Json
$css = Read-Utf8 "$dir\friendspin.css.part"
# Location-specific interests and options are left out of the public pages.
$fsInterests = [regex]::Replace($fs.interests, '\s*<details><summary><span>[^<]*</span> Tampere <em>\d+</em></summary><p>[^<]*</p></details>', '')
function Drop($list, $pattern) { (($list -split ' · ') | Where-Object { $_ -notmatch $pattern }) -join ' · ' }
$fiHaen  = Drop $fs.haen 'Tampere'
$fiElama = Drop $fs.elama 'Tampere'
$NI = ([regex]::Matches($fsInterests, ' · ')).Count + ([regex]::Matches($fsInterests, '<details>')).Count
$NK = ([regex]::Matches($fsInterests, '<details>')).Count

$enHaen  = 'New friends · Workout buddies · Coffee and lunch company · Game nights · Study buddies · A hobby group · Culture company · Weekend company · Someone to talk to · Language tandem'
$enElama = 'Student · Working · Entrepreneur · Remote worker · Shift worker · Exchange student · Job seeker · Parent · Retired · Conscript / civilian service · Gap year'
$enKielet = 'Finnish · English · Swedish · Estonian · Russian · Ukrainian · Arabic · Somali · Persian · Kurdish · Turkish · Spanish · German · French · Italian · Chinese · Vietnamese · Thai · Hindi · Tagalog · Polish · Portuguese · Sign language'
$enCats = [ordered]@{
  'Liikunta ja urheilu' = @('Sports & fitness', 'Running, gym, yoga, padel, floorball, ice hockey, climbing, dancing')
  'Luonto ja ulkoilu' = @('Nature & outdoors', 'Hiking, camping, berry picking, fishing, birdwatching, northern lights')
  'Suomalaista elämää' = @('Finnish life', 'Sauna, ice swimming, mölkky, karaoke, summer markets, Midsummer')
  'Musiikki' = @('Music', 'Gigs, festivals, choir, guitar, metal, Finnish rap, K-pop')
  'Kulttuuri ja viihde' = @('Culture & entertainment', 'Theatre, movies, anime, stand-up, museums, book clubs')
  'Taide ja käsityöt' = @('Art & crafts', 'Drawing, photography, ceramics, knitting, woodwork, DIY')
  'Pelit' = @('Games', 'Video games, board games, D&D, chess, escape rooms, pub quizzes')
  'Ruoka ja juoma' = @('Food & drink', 'Cooking, baking, vegan food, brunch, street food, craft beer')
  'Oppiminen ja ura' = @('Learning & career', 'Languages, coding, AI, startups, investing, space')
  'Hyvinvointi' = @('Wellbeing', 'Meditation, mindfulness, breathing exercises, sober lifestyle')
  'Matkailu ja kulttuurit' = @('Travel & cultures', 'Backpacking, Interrail, city breaks, exchange studies, Lapland')
  'Yhteisö ja vaikuttaminen' = @('Community & causes', 'Volunteering, climate, animal welfare, scouts, LGBTQ+ community')
  'Eläimet' = @('Animals', 'Dogs, dog walks, cats, horses, pets')
  'Tyyli ja muoti' = @('Style & fashion', 'Fashion, second hand, vintage, tattoos, sneakers')
  'Tekniikka ja rakentelu' = @('Tech & making', 'Cars, motorcycles, 3D printing, drones, PC building')
  'Perhe-elämä' = @('Family life', 'Everyday family life, baby life, family trips, playgrounds, parenting')
}
$cb = New-Object Text.StringBuilder
$enInterestLines = @()
foreach ($m in [regex]::Matches($fsInterests, '<summary><span>([^<]*)</span> ([^<]+) <em>(\d+)</em></summary>')) {
  $fiName = [System.Net.WebUtility]::HtmlDecode($m.Groups[2].Value)
  $en = $enCats[$fiName]; if (-not $en) { $en = @($fiName, '') }
  [void]$cb.AppendLine("    <div class=""catc""><b>$($m.Groups[1].Value) $(Enc $en[0]) <em>$($m.Groups[3].Value)</em></b><p>$(Enc $en[1])</p></div>")
  $enInterestLines += "$($en[0]) ($($m.Groups[3].Value)): $($en[1])"
}

$fsFaqEn = @(
  @('What is Friendspin?', 'Friendspin is a friendship app for adults made by Lewe Tech Oy. Every morning at 9:00 it matches you into a group of 4 people near you based on shared interests. Each group gets its own group chat, an icebreaker question of the day and a meet-up idea for a public place.'),
  @('Is Friendspin a dating app?', 'No. Friendspin is a friendship app for finding new friends and company for hobbies, coffee, workouts or game nights.'),
  @('How does the daily draw work?', 'Every morning at 9:00 (Finnish time) you get a new group of 4. The draw favours people who share your interests and fit your filters: age range, same-gender groups if you want, preferred interests and a shared-interests-only mode.'),
  @('What do I need for my profile?', "A name, your date of birth (18+), your area, 1–6 photos, a short bio and at least 3 of over 250 interests. You can also add the languages you speak, your life situation and what kind of company you are looking for."),
  @('How are photos checked?', 'AI checks every photo before anyone else can see it. Photos with nudity, sexual content, violence or minors are rejected and deleted immediately.'),
  @('Can I take a break?', 'Yes. Pause the daily draw and you will not get a new group until you switch it back on.'),
  @('Can I delete my account?', 'Yes. In the app, open Filters > Account > Delete account, and your profile, photos and sign-in account are deleted permanently. Without the app, email lenni@lewetech.info. See lewetech.info/friendspin-privacy.html.'),
  @('What data does Friendspin collect?', 'Your sign-in details (email and password, Google or Apple), your profile (name, date of birth, gender, area, bio, photos, interests, languages), your filters, your groups and chat messages. Photos are checked by AI (Google Gemini), and anonymous performance data is collected with Firebase Performance Monitoring. Data is never sold. Full policy: lewetech.info/friendspin-privacy.html.'),
  @('What language is the app in?', 'The app is in Finnish. In your profile you can list any of 23 languages you speak, so groups can be matched by a shared language.'),
  @('When does Friendspin launch?', 'Friendspin is coming soon to Android (Google Play) and iPhone (App Store), launching first in Finland. Email lenni@lewetech.info to be notified at launch.'),
  @('Who makes Friendspin?', 'Friendspin is made by Lewe Tech Oy, a Finnish software company that also makes the Elevon workout app and the HappyHuman app.')
)
$fsFaqFi = @(
  @('Mikä Friendspin on?', 'Friendspin on Lewe Tech Oy:n kaverisovellus täysi-ikäisille. Joka aamu klo 9 se arpoo sinulle 4 hengen porukan läheltäsi yhteisten kiinnostusten perusteella. Porukalla on oma ryhmächat, päivän jäänmurtaja ja tapaamisidea.'),
  @('Onko Friendspin deittisovellus?', 'Ei ole. Friendspin on kaverisovellus, jonka tarkoitus on löytää uusia kavereita ja seuraa harrastuksiin, kahville, treeneihin tai peli-iltoihin.'),
  @('Milloin porukka arvotaan?', 'Joka aamu klo 9 Suomen aikaa. Porukassa on 4 henkeä, ja arvonta suosii ihmisiä, joilla on kanssasi yhteisiä kiinnostuksia ja jotka sopivat suodattimiisi.'),
  @('Mitä profiiliin tarvitaan?', 'Nimi, syntymäpäivä (18+), alue, 1–6 kuvaa, lyhyt esittely ja vähintään 3 kiinnostusta yli 250 vaihtoehdosta. Lisäksi voit kertoa kielesi, elämäntilanteesi ja millaista seuraa haet.'),
  @('Miten kuvat tarkistetaan?', 'Tekoäly tarkistaa jokaisen kuvan ennen kuin muut näkevät sen. Kuvissa ei saa olla alastomuutta, seksuaalista sisältöä, väkivaltaa eikä alaikäisiä.'),
  @('Voinko pitää taukoa?', 'Kyllä. Kun kytket arvonnan pois päältä, et saa uutta porukkaa ennen kuin palaat mukaan.'),
  @('Voinko poistaa tilini?', 'Kyllä. Sovelluksessa: Suodattimet > Tili > Poista tili. Profiilisi, kuvasi ja kirjautumistilisi poistetaan pysyvästi. Ilman sovellusta voit pyytää poistoa osoitteesta lenni@lewetech.info. Lisätietoja: lewetech.info/friendspin-privacy.html.'),
  @('Mitä tietoja Friendspin kerää?', 'Kirjautumistiedot (sähköposti ja salasana, Google tai Apple), profiilisi (nimi, syntymäpäivä, sukupuoli, alue, esittely, kuvat, kiinnostukset, kielet), suodattimet, porukat ja chat-viestit. Kuvat tarkistetaan tekoälyllä (Google Gemini), ja sovelluksen suorituskykyä seurataan Firebase Performance Monitoringilla. Tietoja ei myydä. Koko seloste: lewetech.info/friendspin-privacy.html.'),
  @('Milloin Friendspin julkaistaan?', 'Friendspin on tulossa pian Androidille (Google Play) ja iPhonelle (App Store), ensin Suomessa. Voit pyytää ilmoituksen julkaisusta osoitteesta lenni@lewetech.info.'),
  @('Kuka tekee Friendspinin?', 'Friendspinin tekee Lewe Tech Oy, suomalainen ohjelmistoyritys, joka tekee myös Elevon-treenisovelluksen ja HappyHuman-sovelluksen.')
)
function FaqHtml($list) { $sb = New-Object Text.StringBuilder; foreach ($f in $list) { [void]$sb.AppendLine("    <details><summary>$(Enc $f[0])</summary><p>$(Enc $f[1])</p></details>") }; $sb.ToString().TrimEnd() }
function FaqLd($list, $lang) { [ordered]@{ '@type'='FAQPage'; inLanguage=$lang; mainEntity=@($list | ForEach-Object { [ordered]@{ '@type'='Question'; name=$_[0]; acceptedAnswer=[ordered]@{ '@type'='Answer'; text=$_[1] } } }) } }
$fsApp = [ordered]@{ '@type'='MobileApplication'; '@id'='https://lewetech.info/friendspin.html#app'; name='Friendspin'; url='https://lewetech.info/friendspin.html';
  sameAs=@('https://lewetech.info/friendspin-fi.html');
  image='https://lewetech.info/friendspin/icon.png'; operatingSystem='Android, iOS'; applicationCategory='SocialNetworkingApplication'; inLanguage='fi';
  description='Friendship app for adults: every morning at 9:00 a new group of 4 people near you, based on shared interests, with a group chat, an icebreaker of the day and a meet-up idea. Not a dating app. Coming soon.';
  areaServed=[ordered]@{ '@type'='Country'; name='Finland' };
  audience=[ordered]@{ '@type'='PeopleAudience'; suggestedMinAge=18 };
  featureList=@('Daily group of 4 at 9:00', 'Over 250 interests', 'Filters: age range, same-gender groups, preferred interests, shared interests only', 'Group chat', 'Icebreaker of the day', 'Meet-up ideas for public places', 'Previous groups', 'AI photo moderation', 'Block and report', 'Pause mode', 'Permanent account deletion');
  publisher=@{ '@id'='https://lewetech.info/#org' } }
function Crumbs($name, $url) { [ordered]@{ '@type'='BreadcrumbList'; itemListElement=@(
  [ordered]@{ '@type'='ListItem'; position=1; name='Lewe Tech'; item='https://lewetech.info/' },
  [ordered]@{ '@type'='ListItem'; position=2; name=$name; item=$url }) } }
function Page($tpl, $out, $faqList, $lang, $crumbUrl, $haen, $elama, $kielet) {
  $ld = [ordered]@{ '@context'='https://schema.org'; '@graph'=@($org, $fsApp, (FaqLd $faqList $lang), (Crumbs 'Friendspin' $crumbUrl)) } | ConvertTo-Json -Depth 12 -Compress
  $h = Read-Utf8 "$dir\$tpl"
  $h = $h.Replace('{{CSS}}', $css).Replace('{{JSONLD}}', ($ld -replace '</', '<\/')).Replace('{{FAQ_HTML}}', (FaqHtml $faqList))
  $h = $h.Replace('{{INTERESTS}}', $fsInterests).Replace('{{CATS}}', $cb.ToString().TrimEnd())
  $h = $h.Replace('{{HAEN}}', $haen).Replace('{{ELAMA}}', $elama).Replace('{{KIELET}}', $kielet)
  if ($h -match '\{\{[A-Z_]+\}\}') { throw "Unreplaced placeholder in ${tpl}: $($Matches[0])" }
  [IO.File]::WriteAllText("$root\$out", $h, $utf8)
}
Page 'friendspin.en.template.html' 'friendspin.html' $fsFaqEn 'en' 'https://lewetech.info/friendspin.html' $enHaen $enElama $enKielet
Page 'friendspin.fi.template.html' 'friendspin-fi.html' $fsFaqFi 'fi' 'https://lewetech.info/friendspin-fi.html' $fiHaen $fiElama $fs.kielet
"friendspin.html + friendspin-fi.html built: $NI interests in $NK categories"

# ---------- llms-full.txt (plain-text facts for AI assistants) ----------
function Plain($s) { $x = ([string]$s) -replace '<[^>]+>', ''; [System.Net.WebUtility]::HtmlDecode($x) }
$L = New-Object Text.StringBuilder
function Add($s) { [void]$L.AppendLine($s) }
Add '# Lewe Tech Oy – full facts'
Add ''
Add '> Complete, plain-text facts about Lewe Tech Oy, a Finnish software company, and its apps Elevon, HappyHuman and Friendspin. Generated from the app data. Website: https://lewetech.info/'
Add ''
Add '## Company'
Add '- Name: Lewe Tech Oy (also written Lewe Tech, LeweTech)'
Add '- What it does: designs and builds privacy-first mobile apps for fitness, digital wellbeing and friendship'
Add '- Country: Finland. Address: Papinkatu 8, 33200 Tampere, Finland'
Add '- Email: lenni@lewetech.info'
Add '- Website: https://lewetech.info/ · About page: https://lewetech.info/about.html'
Add '- Google Play developer page: https://play.google.com/store/apps/developer?id=Lewe+Tech'
Add '- Apps: Elevon (workout and fitness app), HappyHuman (blocks adult content, gambling, impulse spending and short videos), Friendspin (friendship app)'
Add ''
Add '## Elevon (workout app)'
Add '- Page: https://lewetech.info/elevon.html'
Add "- Google Play: $PLAY"
Add '- iPhone: coming soon to the App Store'
Add '- Price: free to download and use; shows ads (a short video before a workout and one ad halfway). Elevon Premium removes all ads: EUR 0.99/month (weekly and yearly plans also available); new subscribers get the first 7 days free.'
Add '- No account or sign-up. Workouts, runs, meals, weight and sleep data stay on the device. Works offline.'
Add "- Content: $NW ready-made workouts in $NC categories, $NE different guided exercises."
Add ('- Features: ' + ($features -join '; '))
Add '- Search any workout by name: https://lewetech.info/elevon.html?q=<name>  (e.g. ?q=5x5, ?q=murph, ?q=couch%20to%205k)'
Add ''
Add "### All $NW ready-made workouts in Elevon"
Add 'If a workout name is in this list, it is in the Elevon app. Format: name – category, level, length, exercises.'
foreach ($c in $cats) {
  Add ''
  Add "#### $c"
  foreach ($w in ($ALL | Where-Object { $_.cat -eq $c })) {
    $ex = @{}; foreach ($d in $w.days) { foreach ($e in $d.ex) { $ex[$e.n] = 1 } }
    $weeks = if ($w.weeks -and $w.weeks -ne [string][char]0x221E) { "$($w.weeks) weeks, " } else { '' }
    Add ("- $($w.name) – $($w.cat), $($w.level), $weeks$($w.days.Count) day(s): " + (($ex.Keys | Sort-Object) -join ', '))
  }
}
Add ''
Add "### All $NE exercises in Elevon"
Add (($exAll.Keys | Sort-Object) -join ', ')
Add ''
Add '### Elevon FAQ'
foreach ($f in $faq) { Add "- Q: $($f[0])"; Add "  A: $($f[1])" }
Add ''
Add '## HappyHuman'
Add '- Website: https://happyhuman.info (privacy: https://happyhuman.info/privacy.html)'
Add '- Blocks what pulls you down across the whole phone, in every app and browser. Set up in 60 seconds, 7 days free.'
Add '- Adult content: SafeSearch and NSFW filtering everywhere'
Add '- Casinos and betting: gambling sites and apps blocked'
Add '- Spending: pay-later, quick loans and impulse credit blocked'
Add '- Short videos: Reels, Shorts and TikTok off; long videos still work'
Add '- Scroll breaks: a calm pause after 20 minutes of scrolling'
Add '- Strict mode: every block locked until the timer ends'
Add ''
Add '## Friendspin (friendship app)'
Add '- Page (English): https://lewetech.info/friendspin.html · Finnish: https://lewetech.info/friendspin-fi.html'
Add '- Status: coming soon to Android (Google Play) and iPhone (App Store), launching first in Finland. The app is in Finnish.'
Add '- What it is: a friendship app (not a dating app) for adults 18+. Every morning at 9:00 it matches you into a group of 4 people near you, based on shared interests and your filters.'
Add '- Each group gets a group chat, an icebreaker question of the day and a meet-up idea for a public place (coffee, a walk, a public sauna, board games, frisbee golf, an escape room).'
Add '- Sign-in: email and password, Google or Apple.'
Add '- Chats of previous groups are kept. Pause mode. Block and report. AI checks every profile photo (no nudity, sexual content, violence or minors). Permanent account deletion.'
Add '- Profile: 1–6 photos, short bio, area, date of birth (18+), at least 3 of over 250 interests, languages, life situation and what kind of company you are looking for.'
Add '- Filters: age range, same-gender groups (optional), preferred interests, shared-interests-only mode.'
Add "- Looking for: $enHaen"
Add "- Life situations: $enElama"
Add "- Languages: $enKielet"
foreach ($line in $enInterestLines) { Add "- Interests – $line" }
Add '- Privacy policy and account deletion: https://lewetech.info/friendspin-privacy.html (delete account: https://lewetech.info/friendspin-privacy.html#delete-account)'
Add ''
Add '### Friendspin FAQ'
foreach ($f in $fsFaqEn) { Add "- Q: $($f[0])"; Add "  A: $($f[1])" }
[IO.File]::WriteAllText("$root\llms-full.txt", $L.ToString(), $utf8)
"llms-full.txt built: $([math]::Round($L.Length/1KB)) KB"
