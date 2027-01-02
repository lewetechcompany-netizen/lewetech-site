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
# Friendspin is not released yet: no public page, and it is left out of llms-full.txt.
# Its privacy policy and terms (friendspin-privacy.html, friendspin-terms.html) stay online, unlisted, for the test build.
# At launch set this to $true, add friendspin.html back to index.html and sitemap.xml, and run this script again.
$FriendspinLive = $false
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
  @('Who makes Elevon?', 'Elevon is made by Lewe Tech Oy, a software company from Tampere, Finland. Contact: support@lewetech.info.')
)
$fh = New-Object Text.StringBuilder
foreach ($f in $faq) { [void]$fh.AppendLine("    <details><summary>$(Enc $f[0])</summary><p>$(Enc $f[1])</p></details>") }

# JSON-LD
$org = [ordered]@{ '@type'='Organization'; '@id'='https://lewetech.info/#org'; name='Lewe Tech Oy'; url='https://lewetech.info/'; logo='https://lewetech.info/logo.png'; image='https://lewetech.info/logo.png'; email='support@lewetech.info'; alternateName=@('Lewe Tech','LeweTech'); sameAs=@('https://play.google.com/store/apps/developer?id=Lewe+Tech','https://www.tiktok.com/@lewetechapps','https://happyhuman.info/');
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
if ($FriendspinLive) {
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
  'Liikunta' = @('Sports & fitness', 'Cycling, Gym, Running, Yoga, Swimming, Climbing, Team sports')
  'Luonto ja koti' = @('Nature & home', 'Outdoors, Nature, Pets, Fishing, Ice swimming, Sauna, Sustainability')
  'Pelit' = @('Games', 'Board games, Gaming, Quizzes, Role-playing games, Chess, Card games, Esports')
  'Ruoka ja juoma' = @('Food & drink', 'Coffee & chats, Cooking, Eating out, Brunch, Wine & bars, Baking, Vegetarian food')
  'Musiikki' = @('Music', 'Music, Gigs & festivals, Playing music, Singing, Music production, Classical music, Hip hop')
  'Kulttuuri' = @('Culture', 'Movies & series, Books, Theatre & comedy, Museums, Anime & manga, Podcasts, Documentaries')
  'Taide ja tekeminen' = @('Art & making', 'Photography, Art, Crafts, Writing, Drawing, Painting, Video making')
  'Oppiminen ja tekniikka' = @('Learning & tech', 'Tech, Languages, Startups, Science, Coding, AI, Electronics')
  'Tyyli ja elämä' = @('Style & life', 'Wellbeing, Volunteering, Fashion, Interior design, Meditation, Thrifting, Astrology')
  'Opiskelijaelämä ja muu' = @('Student life & more', 'Parties, Student events, Exchange students, Anything goes')
}
$cb = New-Object Text.StringBuilder
$enInterestLines = @()
foreach ($m in [regex]::Matches($fsInterests, '<summary><span>([^<]*)</span> ([^<]+) <em>(\d+)</em></summary>')) {
  $fiName = [System.Net.WebUtility]::HtmlDecode($m.Groups[2].Value)
  $en = $enCats[$fiName]; if (-not $en) { $en = @($fiName, '') }
  [void]$cb.AppendLine("    <div class=""catc""><b>$(Enc $en[0]) <em>$($m.Groups[3].Value)</em></b><p>$(Enc $en[1])</p></div>")
  $enInterestLines += "$($en[0]) ($($m.Groups[3].Value)): $($en[1])"
}

$fsFaqEn = @(
  @('What is Friendspin?', 'Friendspin is a friendship app for adults made by Lewe Tech Oy. Every Monday at 8:00 it draws you a crew of up to 4 people near you, based on shared interests and your filters. The crew has a week to get to know each other in its own group chat.'),
  @('Is Friendspin a dating app?', 'No. Friendspin is a friendship app for finding new friends and company for hobbies, coffee, workouts or game nights.'),
  @('How does the weekly draw work?', 'A new round starts every Monday at 8:00 your local time. You spin the wheel in the app and see your crew of the week. The draw favours people who share your interests and fit your filters: age range, crew make-up and distance.'),
  @('What do I need for my profile?', 'A name, your date of birth (18+), your city and 3–10 of 116 interests. You take a selfie in the app and can add a short bio, an intro video and posts.'),
  @('How are photos checked?', 'AI checks every photo and video before anyone else can see it. Nudity, sexual content, violence, drugs, hate symbols and minors are rejected.'),
  @('Can I take a break?', 'Yes. Pause the draw and you will not get a new crew until you switch it back on.'),
  @('What does Friendspin cost?', 'The basic app is free. Friendspin Plus is an optional subscription with a second crew every week, a choice of weekly theme, a streak shield and a new draw if your crew goes quiet. The price is shown in the app before you buy.'),
  @('Can I delete my account?', 'Yes. In the app, open Profile, then Settings, then Delete account. Without the app, email support@lewetech.info. See lewetech.info/friendspin-privacy.html for what is deleted.'),
  @('What data does Friendspin collect?', 'Your sign-in details, profile, interests, location if you allow it, draw settings, crews, messages, posts and events. Photos, videos and published text are checked by AI (Google Gemini). Data is never sold. Full policy: lewetech.info/friendspin-privacy.html.'),
  @('What language is the app in?', 'The app is in Finnish and English.'),
  @('When does Friendspin launch?', 'Friendspin is coming soon to Android (Google Play), and later to iPhone. It launches first among students in Tampere, Finland. Email support@lewetech.info to be notified at launch.'),
  @('Who makes Friendspin?', 'Friendspin is made by Lewe Tech Oy, a Finnish software company that also makes the Elevon workout app and the HappyHuman app.')
)
$fsFaqFi = @(
  @('Mikä Friendspin on?', 'Friendspin on Lewe Tech Oy:n kaverisovellus täysi-ikäisille. Joka maanantai klo 8 se arpoo sinulle läheltäsi enintään 4 hengen porukan yhteisten kiinnostusten ja suodattimiesi perusteella. Porukalla on viikko aikaa tutustua omassa ryhmächatissa.'),
  @('Onko Friendspin deittisovellus?', 'Ei ole. Friendspin on kaverisovellus, jonka tarkoitus on löytää uusia kavereita ja seuraa harrastuksiin, kahville, treeneihin tai peli-iltoihin.'),
  @('Milloin porukka arvotaan?', 'Uusi kierros alkaa joka maanantai klo 8 omaa paikallista aikaasi. Pyöräytät pyörää sovelluksessa ja näet viikon porukkasi. Arvonta suosii ihmisiä, joilla on kanssasi yhteisiä kiinnostuksia ja jotka sopivat suodattimiisi: ikä, kokoonpano ja etäisyys.'),
  @('Mitä profiiliin tarvitaan?', 'Nimi, syntymäaika (18+), kaupunki ja 3–10 kiinnostusta 116 vaihtoehdosta. Otat selfien sovelluksessa, ja voit lisätä esittelytekstin, esittelyvideon ja postauksia.'),
  @('Miten kuvat tarkistetaan?', 'Tekoäly tarkistaa jokaisen kuvan ja videon ennen kuin muut näkevät sen. Alastomuus, seksuaalinen sisältö, väkivalta, huumeet, vihasymbolit ja alaikäiset hylätään.'),
  @('Voinko pitää taukoa?', 'Kyllä. Kun kytket arvonnan pois päältä, et saa uutta porukkaa ennen kuin palaat mukaan.'),
  @('Mitä Friendspin maksaa?', 'Perussovellus on maksuton. Friendspin Plus on vapaaehtoinen tilaus, jolla saat toisen porukan joka viikko, viikon teeman valinnan, putken suojan ja uuden arvonnan, jos porukka hiljenee. Hinta näkyy sovelluksessa ennen ostoa.'),
  @('Voinko poistaa tilini?', 'Kyllä. Avaa sovelluksessa Profiili, sitten Asetukset ja Poista tili. Ilman sovellusta voit pyytää poistoa osoitteesta support@lewetech.info. Osoitteessa lewetech.info/friendspin-privacy.html kerrotaan, mitä poistetaan.'),
  @('Mitä tietoja Friendspin kerää?', 'Kirjautumistiedot, profiilin, kiinnostukset, sijainnin jos annat luvan, arvonnan asetukset, porukat, viestit, postaukset ja tapahtumat. Kuvat, videot ja julkaistavat tekstit tarkistetaan tekoälyllä (Google Gemini). Tietoja ei myydä. Koko seloste: lewetech.info/friendspin-privacy.html.'),
  @('Millä kielellä sovellus on?', 'Sovellus on suomeksi ja englanniksi.'),
  @('Milloin Friendspin julkaistaan?', 'Friendspin on tulossa pian Androidille (Google Play) ja myöhemmin iPhonelle, ensin Tampereen opiskelijoille. Voit pyytää ilmoituksen julkaisusta osoitteesta support@lewetech.info.'),
  @('Kuka tekee Friendspinin?', 'Friendspinin tekee Lewe Tech Oy, suomalainen ohjelmistoyritys, joka tekee myös Elevon-treenisovelluksen ja HappyHuman-sovelluksen.')
)
function FaqHtml($list) { $sb = New-Object Text.StringBuilder; foreach ($f in $list) { [void]$sb.AppendLine("    <details><summary>$(Enc $f[0])</summary><p>$(Enc $f[1])</p></details>") }; $sb.ToString().TrimEnd() }
function FaqLd($list, $lang) { [ordered]@{ '@type'='FAQPage'; inLanguage=$lang; mainEntity=@($list | ForEach-Object { [ordered]@{ '@type'='Question'; name=$_[0]; acceptedAnswer=[ordered]@{ '@type'='Answer'; text=$_[1] } } }) } }
$fsApp = [ordered]@{ '@type'='MobileApplication'; '@id'='https://lewetech.info/friendspin.html#app'; name='Friendspin'; url='https://lewetech.info/friendspin.html';
  sameAs=@('https://lewetech.info/friendspin-fi.html');
  image='https://lewetech.info/friendspin/icon.png?v=2'; operatingSystem='Android, iOS'; applicationCategory='SocialNetworkingApplication'; inLanguage=@('fi','en');
  description='Friendship app for adults: every Monday a new crew of up to 4 people near you, based on shared interests, with a group chat, events and meet-ups. Not a dating app. Coming soon.';
  areaServed=[ordered]@{ '@type'='Country'; name='Finland' };
  audience=[ordered]@{ '@type'='PeopleAudience'; suggestedMinAge=18 };
  featureList=@('Weekly crew of up to 4, every Monday at 8:00', '116 interests', 'Filters: age range, crew make-up, distance', 'Group chat', 'Events feed', 'Task wheel for the crew', 'Photo and video moderation', 'Optional identity verification', 'Block and report', 'Pause mode', 'Account deletion');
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
} else { "Friendspin pages skipped (not released yet)" }

# ---------- llms-full.txt (plain-text facts for AI assistants) ----------
function Plain($s) { $x = ([string]$s) -replace '<[^>]+>', ''; [System.Net.WebUtility]::HtmlDecode($x) }
$L = New-Object Text.StringBuilder
function Add($s) { [void]$L.AppendLine($s) }
Add '# Lewe Tech Oy – full facts'
Add ''
Add '> Complete, plain-text facts about Lewe Tech Oy, a Finnish software company, and its apps HappyHuman, Detox, Elevon, Inkbeam, Sunleak, Tidyroll, Tunebird, Recallo and Glowcut. Generated from the app data. Website: https://lewetech.info/'
Add ''
Add '## Company'
Add '- Name: Lewe Tech Oy (also written Lewe Tech, LeweTech)'
Add '- What it does: designs, builds and publishes its own apps for focus, training, drawing, photos, video, music and study'
Add '- Country: Finland. Address: Papinkatu 8, 33200 Tampere, Finland'
Add '- Email: support@lewetech.info'
Add '- Website: https://lewetech.info/ · About page: https://lewetech.info/about.html'
Add '- Google Play developer page: https://play.google.com/store/apps/developer?id=Lewe+Tech'
Add '- Apps: HappyHuman (content blocker), Detox (minimalist launcher), Elevon (workout app), Inkbeam (AR drawing), Sunleak (film camera), Tidyroll (photo cleaner), Tunebird (tuner and metronome), Recallo (flashcards) and Glowcut (video editor)'
Add '- Social media: TikTok https://www.tiktok.com/@lewetechapps · YouTube https://www.youtube.com/@LeweTech · Instagram https://www.instagram.com/lewetechapps/ · Facebook https://www.facebook.com/profile.php?id=61597720544072'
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
Add '## Detox (minimalist launcher)'
Add '- Page (32 languages): https://lewetech.info/detox/'
Add '- Google Play: https://play.google.com/store/apps/details?id=info.lewetech.still'
Add '- What it is: a calm, icon-free home screen with only the apps you choose. Block distracting apps now, on a schedule or with a focus timer; a mindful pause before an app opens; daily limits; block short videos and websites; notification filter and grayscale.'
Add '- Platforms: Android, Windows, Mac and Linux. iPhone coming soon.'
Add '- Price: 7 days free with no card, then Detox Lifetime EUR 3.99 once. One purchase covers the phone and the computer (same Detox account).'
Add '- Privacy policy: https://lewetech.info/still/privacy.html'
Add ''
Add '## Inkbeam (AR drawing and tracing)'
Add '- Page: https://lewetech.info/apps/inkbeam/ · Google Play: https://play.google.com/store/apps/details?id=info.lewetech.inkbeam'
Add '- Trace any photo onto paper with your phone camera. Turn a photo into a sketch, pencil drawing or outline; 49 ready-made pictures; lettering in five font styles; opacity, flip, grid, lock, flashlight and a light-box mode.'
Add '- Price: free to download. Inkbeam Pro: EUR 2.99 a week after a 3-day free trial, or EUR 11.99 a year.'
Add '- No account, no ads, no tracking. Android. Privacy: https://lewetech.info/apps/inkbeam/privacy.html'
Add ''
Add '## Sunleak (retro film camera)'
Add '- Page: https://lewetech.info/apps/sunleak/ · Google Play: https://play.google.com/store/apps/details?id=info.lewetech.sunleak'
Add '- A film camera in your pocket: 36 films in five groups (color, night, vintage, black and white, creative), shown live before you shoot; real film grain, halation glow, vignette, light leaks and the classic orange date stamp; timer, flash and front camera; edit any shot again; full-resolution photos in your gallery.'
Add '- Price: EUR 4.49 once. No subscription.'
Add '- No account, no ads, no tracking. Android. Privacy: https://lewetech.info/apps/sunleak/privacy.html'
Add ''
Add '## Tidyroll (swipe photo cleaner)'
Add '- Page: https://lewetech.info/apps/tidyroll/ · Google Play: https://play.google.com/store/apps/details?id=info.lewetech.tidyroll'
Add '- Swipe right to keep, left to delete, month by month. Undo any swipe; nothing is deleted before you confirm the bin. Finds similar photos; screenshots and videos in their own lists; shows the space you freed. Works offline.'
Add '- Price: free to download. Tidyroll Pro: EUR 2.09 a week after a 3-day free trial, or EUR 29.99 a year.'
Add '- No account, no ads, no tracking. Android. Privacy: https://lewetech.info/apps/tidyroll/privacy.html'
Add ''
Add '## Tunebird (tuner and metronome)'
Add '- Page: https://lewetech.info/apps/tunebird/ · Google Play: https://play.google.com/store/apps/details?id=info.lewetech.tunebird'
Add '- Chromatic tuner with a needle and a bird that smiles when you are in tune; guitar, bass, ukulele, violin, viola, cello and banjo tunings; metronome with accents, subdivisions and tap tempo; tone generator; A4 from 430 to 450 Hz; works offline.'
Add '- Price: EUR 2.39 once. No subscription.'
Add '- No account, no ads, no tracking. Android. Privacy: https://lewetech.info/apps/tunebird/privacy.html'
Add ''
Add '## Recallo (flashcards with spaced repetition)'
Add '- Page: https://lewetech.info/apps/recallo/ · Google Play: https://play.google.com/store/apps/details?id=info.lewetech.recallo'
Add '- Spaced repetition with Again, Hard, Good and Easy; your own decks or CSV and Anki (.apkg) import; streak, daily goal, retention and a calendar heatmap; text-to-speech; CSV export; works offline.'
Add '- Price: EUR 8.99 once. No subscription.'
Add '- No account, no ads, no tracking. Android. Privacy: https://lewetech.info/apps/recallo/privacy.html'
Add ''
Add '## Glowcut (video editor)'
Add '- Website (22 languages): https://glowcut.lewetech.info/ · Browser version: https://glowcut.lewetech.info/app/'
Add '- A full video editor for phone and computer: timeline, titles, transitions, effects, captions and export up to 4K. No watermark.'
Add '- Platforms: in the browser, Windows and Linux now; Mac, Android and iPhone coming soon.'
Add '- Price: 3 days free with every feature (no card, no account), then EUR 7.99 once or EUR 1.50 a month. An account is created only when you buy.'
Add '- No ads, no tracking. Privacy: https://glowcut.lewetech.info/privacy.html · Terms: https://glowcut.lewetech.info/terms.html · Refunds: https://glowcut.lewetech.info/refund.html'
if ($FriendspinLive) {
Add ''
Add '## Friendspin (friendship app)'
Add '- Page (English): https://lewetech.info/friendspin.html · Finnish: https://lewetech.info/friendspin-fi.html'
Add '- Status: coming soon to Android (Google Play), later to iPhone. Launching first among students in Tampere, Finland. The app is in Finnish and English.'
Add '- What it is: a friendship app (not a dating app) for adults 18+. Every Monday at 8:00 (local time) it draws you a crew of up to 4 people near you, based on shared interests and your filters.'
Add '- Each crew gets a group chat and a task wheel. There is also an events page for casual plans.'
Add '- Sign-in: email and password, Google or Apple.'
Add '- Saved crews keep their chat. Pause mode. Block and report. AI checks photos and videos (no nudity, sexual content, violence or minors). Account deletion in the settings.'
Add '- Profile: selfie, short bio, city, date of birth (18+), 3–10 of 116 interests and posts.'
Add '- Filters: age range, crew make-up and distance.'
foreach ($line in $enInterestLines) { Add "- Interests – $line" }
Add '- Terms of use: https://lewetech.info/friendspin-terms.html'
Add '- Privacy policy and account deletion: https://lewetech.info/friendspin-privacy.html (delete account: https://lewetech.info/friendspin-privacy.html#delete-account)'
Add ''
Add '### Friendspin FAQ'
foreach ($f in $fsFaqEn) { Add "- Q: $($f[0])"; Add "  A: $($f[1])" }
}
[IO.File]::WriteAllText("$root\llms-full.txt", $L.ToString(), $utf8)
"llms-full.txt built: $([math]::Round($L.Length/1KB)) KB"
