$ErrorActionPreference='Stop'
$ErrorActionPreference = "Stop"
$root=$PWD.Path
$zip=Join-Path $root 'seed.zip'
if(!(Test-Path $zip)){
 $stream=[IO.File]::Create($zip)
 try{
  foreach($n in 0..66){
   $p=Join-Path $root ('seed/{0:d3}.bin' -f $n)
   $s=[IO.File]::OpenRead($p)
   try{$s.CopyTo($stream)}finally{$s.Dispose()}
  }
 }finally{$stream.Dispose()}
}
if((Get-FileHash $zip).Hash -ne 'a490d1ed1482cee4f350434fb0b9d0cb3d89cebe63d571dac63850e654bcd6c4'){throw 'Seed integrity failed'}
$work=Join-Path $root 'build'
if(Test-Path -LiteralPath $work){Remove-Item -LiteralPath $work -Recurse -Force}
[IO.Compression.ZipFile]::ExtractToDirectory($zip,$work)
Set-Location $work
$stable='MOMENT_Update_1.7.2.exe'
Invoke-WebRequest -Uri "https://github.com/aaronlee09-max/MOMENT-Studio-Updates/releases/download/v1.7.2/$stable" -OutFile $stable
if((Get-FileHash $stable).Hash -ne 'edebe61e6da5404e19f4b577729bc77031c9891591877d61cffee6f98fe82506'){throw 'Stable hash mismatch'}
$a=[Reflection.Assembly]::LoadFile((Resolve-Path $stable).Path)
foreach($bits in 32,64){
 $s=$a.GetManifestResourceStream("app$bits")
 $out=[IO.File]::Create("$work\frames$bits.zip")
 try{$s.CopyTo($out)}finally{$s.Dispose();$out.Dispose()}
 $z=[IO.Compression.ZipFile]::OpenRead("$work\frames$bits.zip")
 try{
  if(!$z.GetEntry('MOMENT_Studio_Supabase.py') -or $z.GetEntry('moment.dat') -or $z.GetEntry('key.tmp')){throw 'Invalid public package'}
  foreach($e in $z.Entries){if($e.FullName -match '(^/|\\|:|\.\.)'){throw 'Invalid archive entry'}}
 }finally{$z.Dispose()}
}
& .\public.ps1
$day=[DateTime]::UtcNow.AddHours(9).ToString('yyMMdd')
$ver='2.2.2'
if($env:MOMENT_VARIANT){
 if($env:MOMENT_VARIANT -notin '2.0.0','2.0.1','2.0.2','2.0.3','2.0.4','2.2.1','2.2.2'){throw 'Unknown variant'}
 $ver=$env:MOMENT_VARIANT
}
$env:BUILD_VERSION=$ver
$ver | Set-Content -Encoding ascii version.txt
New-Item -Type Directory -Path daily |Out-Null
$iconSource=@'
using System; using System.Drawing; using System.Drawing.Drawing2D; using System.Drawing.Imaging; using System.IO;
public static class MomentIcon {
static GraphicsPath Round(Rectangle r,int q){var p=new GraphicsPath();int d=q*2;p.AddArc(r.X,r.Y,d,d,180,90);p.AddArc(r.Right-d,r.Y,d,d,270,90);p.AddArc(r.Right-d,r.Bottom-d,d,d,0,90);p.AddArc(r.X,r.Bottom-d,d,d,90,90);p.CloseFigure();return p;}
public static byte[] Create(){using(var b=new Bitmap(256,256,PixelFormat.Format32bppArgb))using(var g=Graphics.FromImage(b)){g.SmoothingMode=SmoothingMode.AntiAlias;g.Clear(Color.Transparent);using(var bg=Round(new Rectangle(3,3,250,250),54)){var z=new ColorBlend();z.Colors=new[]{Color.FromArgb(64,93,230),Color.FromArgb(131,58,180),Color.FromArgb(225,48,108),Color.FromArgb(253,121,43),Color.FromArgb(255,196,74)};z.Positions=new[]{0f,.27f,.55f,.78f,1f};using(var br=new LinearGradientBrush(new Rectangle(0,0,256,256),Color.Blue,Color.Orange,42f)){br.InterpolationColors=z;g.FillPath(br,bg);}}using(var white=new Pen(Color.White,9f))using(var thin=new Pen(Color.FromArgb(245,255,255,255),5f))using(var strip=Round(new Rectangle(73,25,110,206),24)){g.DrawPath(white,strip);for(int i=0;i<4;i++){int y=38+i*47;using(var cell=Round(new Rectangle(86,y,84,36),8)){g.DrawPath(thin,cell);g.DrawEllipse(thin,112,y+6,32,24);}}}using(var p=new Pen(Color.White,7f)){g.DrawEllipse(p,42,48,24,24);g.FillEllipse(Brushes.White,47,53,14,14);}using(var m=new MemoryStream()){b.Save(m,ImageFormat.Png);byte[] png=m.ToArray();using(var output=new MemoryStream())using(var w=new BinaryWriter(output)){w.Write((ushort)0);w.Write((ushort)1);w.Write((ushort)1);w.Write((byte)0);w.Write((byte)0);w.Write((byte)0);w.Write((byte)0);w.Write((ushort)1);w.Write((ushort)32);w.Write(png.Length);w.Write(22);w.Write(png);return output.ToArray();}}}}
}
'@
$iconPath=Join-Path $work 'MOMENT.ico'
$child=@"
Add-Type -AssemblyName System.Drawing
Add-Type -TypeDefinition @'
$iconSource
'@ -ReferencedAssemblies System.Drawing
[IO.File]::WriteAllBytes('$iconPath',[MomentIcon]::Create())
"@
$encoded=[Convert]::ToBase64String([Text.Encoding]::Unicode.GetBytes($child))
& "$env:WINDIR\System32\WindowsPowerShell\v1.0\powershell.exe" -NoLogo -NoProfile -NonInteractive -ExecutionPolicy Bypass -EncodedCommand $encoded
if($LASTEXITCODE -ne 0 -or !(Test-Path $iconPath)){throw 'Windows PowerShell icon generation failed'}
$momentIconBytes=[IO.File]::ReadAllBytes($iconPath)
foreach($bits in 32,64){
 $f=[IO.Compression.ZipFile]::Open("$work\frames$bits.zip",'Update')
 try{
  $entry=$f.GetEntry("MOMENT_Studio_Supabase.py")
  $r=[IO.StreamReader]::new($entry.Open());$code=$r.ReadToEnd();$r.Dispose()
  if($ver -in '2.0.0','2.0.1','2.0.2','2.0.3','2.0.4','2.2.1','2.2.2'){
   $boys=@('BTS','ATEEZ','BIGBANG','CORTIS','SEVENTEEN','XLOV','TWS','GOT7','ENHYPEN','Stray Kids','SHINee','NCT','ALPHA DRIVE ONE','MONSTA X','TXT','SUPER JUNIOR','EXO','TREASURE','THE BOYZ','BTOB','Wanna One','ASTRO','RIIZE','2PM','TVXQ!','INFINITE','HIGHLIGHT','ZEROBASEONE','KickFlip','idntt','BOYNEXTDOOR','NCT DREAM','NCT 127','2AM','BEAST','U-KISS','FTISLAND','CNBLUE','Block B','B1A4','ZE:A','TEEN TOP','VIXX','iKON','WINNER','CRAVITY','P1Harmony','SF9','CIX','ONEUS','EVNNE','xikers','82MAJOR','LUN8','ALL(H)OURS','DAY6','PLAVE','Xdinary Heroes','AHOF','LNGSHOT','8TURN','AMPERS&ONE','The Wind','NEXZ','ONE PACT','JUST B','YOUNITE','TEMPEST','DRIPPIN','EPEX','ATBO','MIRAE','DKZ','VERIVERY','Golden Child','ONF','PENTAGON','H.O.T.','젝스키스','god','SHINHWA')
   $girls=@('RESCENE','IVE','BLACKPINK','ILLIT','NewJeans','aespa','Red Velvet','TWICE','Hearts2Hearts','KiiiKiii','tripleS','i-dle','OH MY GIRL','FIFTY FIFTY','NMIXX','ITZY','izna','MAMAMOO','LE SSERAFIM','BABYMONSTER',"Girls' Generation",'Apink','H1-KEY','WJSN','TUIDE','STAYC',"Girl's Day",'MEOVV','fromis_9','KISS OF LIFE','A2O LITE','2NE1','Wonder Girls','KARA','Brown Eyed Girls','After School','SISTAR','miss A','f(x)','T-ARA','SECRET','AOA','EXID','GFRIEND','MOMOLAND','Dreamcatcher','Kep1er','Billlie','EVERGLOW','Weeekly','Rocket Punch','UNIS','BADVILLAIN','ARTMS','NiziU','XG','KATSEYE','QWER','AtHeart','SAY MY NAME','LIMELIGHT','LIGHTSUM','PURPLE KISS','woo!ah!','CSR',"ICHILLIN'",'FAVORITE','PRISTIN','APRIL','CLC','Lovelyz','DIA','GWSN','LOONA')
   $boysJson=ConvertTo-Json -InputObject $boys -Compress
   $girlsJson=ConvertTo-Json -InputObject $girls -Compress
   foreach($item in @(@('BOYS',$boysJson),@('GIRLS',$girlsJson))){
    $rx=[regex]::new('(?m)^'+$item[0]+'=\[[^\r\n]*\]\r?$')
    if($rx.Matches($code).Count -ne 1){throw "Expected exactly one $($item[0]) idol list for 2.0.x"}
    $code=$rx.Replace($code,$item[0]+'='+$item[1],1)
   }
  }
  $keyModulus='rLvuOoo7zeoGzPLDR2USmipz9DcSqAmLWuuS1hypy7ShA9g2gTRlS0/f9N7Mk1vIJdHthMp4bKD81EdBNjOINC50WQO5dJ7sITRl8D7VJqYmQh0oGT8EWVv/oKqLDPWkYYYq5ofcoXouINWKLpbPvpP3DH1lvBKrDxqX5SEeKHavHj6Xw8llF3xblhx8epw/VTBw5fHrjLsTWHDYn9pUFheidKN9p4zKiMpvMCBVO1Vx+rEyCqdaLDVBulwv6BgmMYB5ksXhhUS7S2TuNOi0/L25nU72sPSDQHRylpsx5PlWmsD5SURE2GMtQ0YsZjHuA77mv51hnoU/2WUFd0LykG504U+VyxjFHZ1nmJG0Ccjw6Bgd83lvWBbm9R5vgI9fEWw2zTi7xp26OWdsTvb00OoZDiUYFNPf5ucJpp6oodUjxl+7kVFUYR3nHIgN1eU/143cemyPZalFR/9y3XnOQSMcAy23QVC5/ZKuCODna6F9PiFQwJ19ZI/lfWy0vWCh'
  $themeAnchor='CLASSIC=dict(THEMES)'
  if($ver -in '2.0.2','2.0.3','2.0.4','2.2.1','2.2.2'){
   if(([regex]::Matches($code,[regex]::Escape($themeAnchor))).Count -ne 1){throw 'Aston Martin theme insertion point missing or ambiguous'}
   $code=$code.Replace($themeAnchor,"THEMES['Aston Martin']=('#00665e','#007f77','#d8eee7','aston')`n"+$themeAnchor)
   $astonPattern=@'
    if pattern=='aston':
        step=600 if kind==2 else w
        for base in range(0,w,step):
            span=step
            for offset in (17,24,span-25,span-18):
                col='#c5e5dc' if offset%2 else '#004d46'
                d.line((base+offset,0,base+offset,h),fill=col,width=3)
            cx=base+span//2
            y=78 if kind<3 else 132
            d.line([(cx-62,y+5),(cx-34,y-1),(cx-12,y+4),(cx,y-2),(cx+12,y+4),(cx+34,y-1),(cx+62,y+5)],fill='#d8eee7',width=3)
            for j in range(5):
                dx=18+j*9
                d.line([(cx-dx,y+4),(cx-dx+7,y+11),(cx+dx-7,y+11),(cx+dx,y+4)],fill='#a8d4c8',width=2)
            plaque_y=75 if kind<3 else 124
            d.line([(cx-96,plaque_y),(cx-73,plaque_y-7),(cx-24,plaque_y-3),(cx,plaque_y-8),(cx+24,plaque_y-3),(cx+73,plaque_y-7),(cx+96,plaque_y)],fill='#d8eee7',width=2)
            d.rounded_rectangle((cx-69,plaque_y-12,cx+69,plaque_y+12),radius=4,fill='#004d46',outline='#d8eee7',width=2)
            d.text((cx,plaque_y),'ASTON MARTIN',font=font(12,True),fill='white',anchor='mm')
            d.text((cx,h-24),'FORMULA ONE TEAM',font=font(11,True),fill='#d8eee7',anchor='mm')
            for car_x in (base+18,base+span-18):
                for car_y in range(190,h-150,245):
                    d.ellipse((car_x-7,car_y-18,car_x-3,car_y-9),fill='#111b19')
                    d.ellipse((car_x+3,car_y-18,car_x+7,car_y-9),fill='#111b19')
                    d.ellipse((car_x-7,car_y+8,car_x-3,car_y+17),fill='#111b19')
                    d.ellipse((car_x+3,car_y+8,car_x+7,car_y+17),fill='#111b19')
                    d.polygon([(car_x,car_y-23),(car_x-3,car_y-10),(car_x-3,car_y+9),(car_x-6,car_y+15),(car_x-6,car_y+22),(car_x+6,car_y+22),(car_x+6,car_y+15),(car_x+3,car_y+9),(car_x+3,car_y-10)],fill='#00877d',outline='#d8eee7')
                    d.ellipse((car_x-2,car_y-7,car_x+2,car_y+3),fill='#d8eee7')
'@
   $patternRx="(?m)    if pattern=='waves':\r?\n        for y in range\(0,h,65\):d\.line\(\[\(x,y\+12\*math\.sin\(x/45\)\) for x in range\(0,w,5\)\],fill=a,width=3\)"
   $patternMatch=[regex]::Match($code,$patternRx)
   if(!$patternMatch.Success){throw 'Aston Martin art insertion point missing or ambiguous'}
   $lineEnding=if($patternMatch.Value.Contains("`r`n")){"`r`n"}else{"`n"}
   $addition=$patternMatch.Value+$lineEnding+$astonPattern.TrimEnd()
   $code=$code.Substring(0,$patternMatch.Index)+$addition+$code.Substring($patternMatch.Index+$patternMatch.Length)
  }
  $paletteAnchor="color='#'+PALETTE[index]"
  if(([regex]::Matches($code,[regex]::Escape($paletteAnchor))).Count -ne 1){throw 'Group palette index patch point missing or ambiguous'}
  $code=$code.Replace($paletteAnchor,"color='#'+PALETTE[index%len(PALETTE)]")
  $matches=[regex]::Matches($code,'<Modulus>[^<]+</Modulus>')
  if($matches.Count -ne 1){throw 'Expected exactly one embedded updater verification key'}
  $code=([regex]::new('<Modulus>[^<]+</Modulus>')).Replace($code,'<Modulus>'+$keyModulus+'</Modulus>',1)
   $headerAnchor="tk.Label(top,text='MOMENT  /  PHOTO BOOTH',font=('Arial',18,'bold'),bg='#f7f1f5',fg='#35263d').pack(side='left');tk.Button(top,text='전체 화면'"
   if(!$code.Contains($headerAnchor)){throw 'Visible app header version insertion point missing'}
   if(!$code.Contains("self.r=r;r.title('MOMENT / PHOTO BOOTH')")){throw 'Version title insertion point missing'}
$headerVersion="tk.Label(top,text='MOMENT  /  PHOTO BOOTH',font=('Arial',18,'bold'),bg='#f7f1f5',fg='#35263d').pack(side='left');tk.Label(top,text='Version '+VERSION,bg='#eee5f3',fg='#642691',font=('Arial',10,'bold'),padx=9,pady=4).pack(side='left',padx=12);tk.Button(top,text='전체 화면'"
   $code=$code.Replace($headerAnchor,$headerVersion)
   $code=$code.Replace("self.r=r;r.title('MOMENT / PHOTO BOOTH')","self.r=r;r.title('MOMENT / PHOTO BOOTH · '+VERSION)")
   $footerAnchor="footer.pack(side='bottom',pady=(0,4))"
   if(!$code.Contains($footerAnchor)){throw 'App footer version insertion point missing'}
   $footerVersion="footer.pack(side='bottom',pady=(0,4));tk.Label(footer,text='Version '+VERSION,bg='#f7f1f5',fg='#642691',font=('Arial',10,'bold')).pack(side='left',padx=(0,12))"
   $code=$code.Replace($footerAnchor,$footerVersion)
  $art=[IO.File]::ReadAllText("$root/assets/wordmarks.json").Trim()
  if(($art|ConvertFrom-Json).PSObject.Properties.Name.Count -ne 41){throw 'Missing wordmarks'}
  $start=$code.IndexOf('        logo.thumbnail((430,74')
  $end=$code.IndexOf('    label={',$start)
  if($start -lt 0 -or $end -le $start){throw 'Missing logo renderer'}
  $render=@'
        from PIL import ImageFilter, ImageOps
        cap=80 if small else 110
        scale=min(448/logo.width,cap/logo.height,1.8)
        logo=logo.resize((max(1,round(logo.width*scale)),max(1,round(logo.height*scale))),Image.Resampling.LANCZOS)
        logo=ImageOps.expand(logo,border=4,fill=(0,0,0,0))
        alpha=logo.getchannel('A')
        pixels=np.asarray(logo)
        dark=np.mean(pixels[:,:, :3][pixels[:,:,3]>90])<155
        out=Image.new('RGBA',logo.size,'#fffdfb' if dark else '#181424')
        out.putalpha(alpha.filter(ImageFilter.MaxFilter(7)).filter(ImageFilter.GaussianBlur(0.6)))
        out.alpha_composite(logo)
        return out
'@
  $code=$code.Substring(0,$start)+$render+"`n"+$code.Substring($end)
  $anchor='@functools.lru_cache(48)'
  if(!$code.Contains($anchor)){throw 'Missing mark cache'}
  $code=$code.Replace($anchor,"MARKS.update("+$art+")`n@functools.lru_cache(200)")
  $styles=@'
DEFAULT_IDOL_STYLE={'2.0.2':'Logo','2.0.3':'Logo','2.0.4':'Logo','2.2.1':'Logo','2.2.2':'Logo','2.0.1':'Logo','2.0.0':'Logo','1.9.2':'Logo','1.8.5':'Theme','1.8.6':'Clear'}.get(VERSION,'Clear')

@functools.lru_cache(200)
def full_mark(group,num,small):
    art=wordmark(group,num,small)
    # Keep the original artwork and add a readable credit below symbol marks.
    name={'동방신기':'TVXQ!','소녀시대':"Girls’ Generation",'TXT':'TOMORROW X TOGETHER'}.get(group,group)
    if group not in MARKS:
        art.thumbnail((448,78 if small else 100),Image.Resampling.LANCZOS)
        return art
    art=art.copy()
    art.thumbnail((425,58 if small else 80),Image.Resampling.LANCZOS)
    f=font(18 if small else 24,True)
    left,top,right,bottom=f.getbbox(name)
    w=max(art.width,right-left+14)
    badge=Image.new('RGBA',(w,art.height+bottom-top+10))
    badge.alpha_composite(art,((w-art.width)//2,0))
    ImageDraw.Draw(badge).text(((w-right+left)//2-left,art.height+5-top),name,font=f,fill='#181424',stroke_width=2,stroke_fill='white')
    return badge

'@
  $code=$code.Replace('def render(photos,',$styles+"`n"+'def render(photos,').Replace('transparent=False,transparency=0):','transparent=False,transparency=0,idol_style=DEFAULT_IDOL_STYLE):')
  $code=$code.Replace('        if group in ARTMAP:',@'
        if idol_style=='Clear' and transparency==0:
            transparency=100
            alpha=0
        if idol_style=='Logo':
            bg=Image.new('RGB',(span,h),'#faf8f5')
        elif group in ARTMAP:
'@)
  $code=$code.Replace('            if group not in ARTMAP:',"            if idol_style=='Theme' and group not in ARTMAP:").Replace('mark=wordmark(group,num,kind<3)','mark=full_mark(group,num,kind<3)')
  if(!$code.Contains('    if transparent:')){throw 'Photo frame transparency anchor missing'}
  $filmEdge=@'
    if concept and kind in (1,2):
        name={'동방신기':'TVXQ!','소녀시대':"Girls’ Generation",'TXT':'TOMORROW X TOGETHER'}.get(group,group)
        rail_font=font(13 if len(name)<=9 else 10,True)
        left,top,right,bottom=rail_font.getbbox(name)
        label=Image.new('RGBA',(max(1,right-left+8),max(1,bottom-top+8)),(0,0,0,0))
        ImageDraw.Draw(label).text((4-left,4-top),name,font=rail_font,fill='#fffdfb',stroke_width=2,stroke_fill='#30243b')
        left_label=label.rotate(90,expand=True,resample=Image.Resampling.BICUBIC)
        right_label=label.rotate(-90,expand=True,resample=Image.Resampling.BICUBIC)
        step=max(155,left_label.height+34)
        for base in range(0,w,span):
            for x in (base+4,base+span-12):
                for y in range(100,h-60,62):
                    d.rounded_rectangle((x,y,x+8,y+14),radius=2,fill=ink)
            for cx,stamp in ((base+19,left_label),(base+span-19,right_label)):
                for cy in range(120,h-80,step):
                    im.paste(stamp,(cx-stamp.width//2,cy-stamp.height//2),stamp)
'@
  $code=$code.Replace('    if transparent:',$filmEdge+[Environment]::NewLine+'    if transparent:')
  $code=$code.Replace("        slider=tk.Scale(dialog,",@'
        if self.theme.get() in CONCEPTS:
            styles=tk.Frame(dialog,bg='white');styles.pack(fill='x',pady=5)
            def style(name):
                self.idol_style=name
                adjust(100 if name=='Clear' else 0)
            for title,name in [('로고','Logo'),('그룹 배경','Theme'),('투명 테두리','Clear')]:
                tk.Button(styles,text=title,command=lambda n=name:style(n),bg='#ede4ff',relief='flat',pady=6).pack(side='left',fill='x',expand=True,padx=2)
        slider=tk.Scale(dialog,
'@)
  $code=$code.Replace('self.transparency=tk.IntVar(value=0)','self.idol_style=DEFAULT_IDOL_STYLE;self.transparency=tk.IntVar(value=0)').Replace("self.border.set('white');self.transparency.set(0)","self.idol_style=DEFAULT_IDOL_STYLE;self.border.set('white');self.transparency.set(0)")
  $code=$code.Replace('transparency=self.transparency.get()', 'transparency=self.transparency.get(),idol_style=self.idol_style')
  $code=$code.Replace('            self.transparency.set(int(float(v)))',"            if int(float(v))==0 and self.idol_style=='Clear':self.idol_style='Theme'`n            self.transparency.set(int(float(v)))")
  $oldLaunch="            try:subprocess.Popen([value]+(['--auto'] if known else []),cwd=os.path.dirname(value))"
  $newLaunch=@'
            try:
                ps=os.path.join(os.environ['SystemRoot'],'System32','WindowsPowerShell','v1.0','powershell.exe')
                script="$ErrorActionPreference='Stop'\n$log=Join-Path $env:TEMP 'MOMENT-update.log'\ntry {\n Add-Content -LiteralPath $log -Value \"$(Get-Date -Format o) Waiting for MOMENT to close.\"\n $p=Get-Process -Id $env:MOMENT_PARENT_PID -ErrorAction SilentlyContinue\n if($p -and !$p.WaitForExit(90000)){throw '앱 종료를 기다리는 시간이 초과되었습니다.'}\n $u=Start-Process -FilePath $env:MOMENT_UPDATE_EXE -ArgumentList '--auto' -WorkingDirectory $env:MOMENT_UPDATE_DIR -PassThru\n $u.WaitForExit()\n if($u.ExitCode -ne 0){throw \"업데이트 프로그램 종료 코드: $($u.ExitCode)\"}\n Add-Content -LiteralPath $log -Value \"$(Get-Date -Format o) Update completed.\"\n} catch {\n Add-Content -LiteralPath $log -Value \"$(Get-Date -Format o) $($_.Exception.Message)\"\n Add-Type -AssemblyName System.Windows.Forms\n [System.Windows.Forms.MessageBox]::Show(\"업데이트를 완료하지 못했습니다. 로그: $log\",'MOMENT Studio') | Out-Null\n exit 1\n}"
                env=dict(os.environ,MOMENT_PARENT_PID=str(os.getpid()),MOMENT_UPDATE_EXE=value,MOMENT_UPDATE_DIR=os.path.dirname(value),MOMENT_UPDATE_AUTO='1')
                subprocess.Popen([ps,'-NoProfile','-NonInteractive','-WindowStyle','Hidden','-Command',script],env=env,cwd=os.path.dirname(value),creationflags=0x08000000)
'@
  if(!$code.Contains($oldLaunch)){throw 'Updater launch patch point missing'}
  $code=$code.Replace($oldLaunch,$newLaunch.TrimEnd())
  if(!$code.Contains("VERSION='1.7.2'")){throw 'Wrong app version'}
  $orderAnchor="THEMES={**{n:v[:4] for n,v in FRAMES.items()},**CLASSIC}"
  if(!$code.Contains($orderAnchor)){throw 'Theme order insertion point missing'}
  if($ver -in '2.2.1','2.2.2'){
   $brandFrames=@'
collection('브랜드 프레임','''`nAston Martin F1|racing|004d46 00665e 00877d c5e5dc|ASTON MARTIN`nMercedes-Benz|orbit|11151a 343b43 aeb7c0 e8edf0|MERCEDES-BENZ`nBMW|grid|071d49 145bb7 5eb9e8 f1f4f7|BMW`nPorsche|racing|161616 403b35 c8a978 f2ead6|PORSCHE`nFerrari|racing|710d18 d31e30 f4bd40 f8eee3|FERRARI`nLamborghini|grid|111111 2c2b25 c9ad48 f2df8c|LAMBORGHINI`nAudi|orbit|131519 3b424b b60f1b e9ecef|AUDI`nLexus|light|10181d 34444a b8c8c5 eaf1ee|LEXUS`nRolls-Royce|seal|151515 292521 c4ad78 f7f1e6|ROLLS-ROYCE`nGoogle|grid|f8f9fa 4285f4 34a853 fbbc05|Google`nYouTube|post|171717 292929 ff0033 ffffff|YouTube`nApple|fruit|101010 353535 a7a9ac f5f5f7|Apple`nSamsung|orbit|061a49 1428a0 4788e8 f4f7ff|SAMSUNG`nMicrosoft|grid|252423 7fba00 00a4ef f3f3f3|Microsoft`nNetflix|stripe|13090a 2d1113 e50914 f7f1ed|NETFLIX`nSpotify|vinyl|101b17 142f27 1ed760 b0ffd2|Spotify
Dior|flower|d8cdbd e7ddcf f5f1eb c4aa83|DIOR
Chanel|ticket|111111 292929 e6e2da ffffff|CHANEL`n''')
'@
   $brandFrames=$brandFrames.Replace('`n',[Environment]::NewLine)
   $code=$code.Replace($orderAnchor,$brandFrames+"`n"+$orderAnchor)
  }
  $code=$code.Replace($orderAnchor,$orderAnchor+"`nTHEMES={'Aston Martin':THEMES['Aston Martin'],**{k:v for k,v in THEMES.items() if k!='Aston Martin'}}")
  if($ver -in '2.2.1','2.2.2'){
   $groupAnchor="GROUPS['기존']=list(CLASSIC)"
   if(!$code.Contains($groupAnchor)){throw 'Basic frames tab insertion point missing'}
   $code=$code.Replace($groupAnchor,$groupAnchor+"`nGROUPS['기본 프레임']=['Instagram Sunset','Classic White','Aston Martin','Aston Martin F1','Mercedes-Benz','BMW','Dior','Chanel','Google','YouTube','Apple','Samsung','Cherry Love','Lavender','Matcha','Blue Hour']")
   $oldDefault="self.switch_tab(next((g for g in GROUPS if self.theme.get() in GROUPS[g]),'아이돌 무대'))"
   if(!$code.Contains($oldDefault)){throw 'Design default tab insertion point missing'}
   $code=$code.Replace($oldDefault,"self.switch_tab('기본 프레임')")
  }
  if($env:MOMENT_COMPACT -eq '1'){
   $compact=@'
COMPACT_NAMES=['Instagram Sunset','Story Pastel','Cream Diary','Black Studio','Cherry Love','Blue Hour','Matcha','Lavender','Butter','Ocean','Peach Soda','Rose Gold','Snow Day','Classic White']
_picks={'IVE','BTS','aespa','TWICE','BLACKPINK','SEVENTEEN','NewJeans','Stray Kids','LE SSERAFIM','fromis_9','Red Velvet','NMIXX','ITZY','ILLIT','RESCENE','Hearts2Hearts','KiiiKiii','tripleS','i-dle','KISS OF LIFE','BOYNEXTDOOR','ZEROBASEONE','ENHYPEN','TXT','RIIZE'}
_selected={k:v for k,v in CONCEPTS.items() if v[0] in _picks and not v[1] and v[2]==0}
_idolthemes={k:THEMES[k] for k in _selected}
THEMES={name:CLASSIC[name] for name in COMPACT_NAMES}
THEMES.update(_idolthemes)
THEMES.update({'IU':('#d5c0f0','#e8d5ed','#fff4e6','stars'),'AURORA':('#163b50','#40a69a','#c5e6dc','stars'),'10CM':('#e8c4a2','#c78970','#fff0d8','stars')})
GROUPS.clear()
CONCEPTS=_selected
FRAMES.clear()
_palettes=[
('Aurora Prism','36d1dc','a76bff'),('Rose Quartz','ff75a0','ffdbad'),
('Lavender Mist','b28cff','f5c2ff'),('Ocean Glass','1586cc','83f3df'),
('Peach Moon','ff9676','ffe7b0'),('Cherry Disco','d82b67','ff9cbf'),
('Mint Pearl','59c9ae','dcfff2'),('Blue Velvet','314aab','9abfff'),
('Galaxy Dust','332067','c27bff'),('Sunset Glow','ff665c','ffce64'),
('Lilac Sky','a69bff','ffcbeb'),('Lemon Cream','f7c54d','fff4c2'),
('Coral Reef','f97777','ffc6a2'),('Ice Crystal','80cafa','e1faff'),
('Berry Soda','a73791','ff8bc9'),('Emerald Night','00755e','82dfbc'),
('Pink Champagne','e49aaf','ffe4d5'),('Twilight Wave','555acb','e0a1ff'),
('Citrus Pop','ffad35','e9f87c'),('Rose Smoke','bd809e','edd4df'),
('Neon Lagoon','00a5bc','8effd9'),('Grape Soda','7046ac','dcb4ff'),
('Silver Moon','8795b6','e4efff'),('Mango Milk','ffb567','fff0ce'),
('Candy Floss','ff84c0','c4afff'),('Spring Leaf','83c878','e2f5a7'),
('Indigo Silk','3e489a','b5b6ff'),('Copper Sand','c77a55','f7d6ad'),
('Starlight Pink','9955cb','ff9eb5')]
_added=[]
for _name,_a,_b in _palettes:
    for _finish,_lo,_hi in [('Shimmer',_a,_b),('Sparkle',_b,_a)]:
        _key=_name+' '+_finish
        THEMES[_key]=('#'+_lo,'#'+_hi,'#fff8ec','glitter')
        _added.append(_key)
GROUPS['Basic Color']=list(THEMES)
assert len(_selected)==25 and len(THEMES)==100, (len(_selected),len(THEMES))
'@
   $code=$code.Replace('class Studio:',$compact+"`n"+'class Studio:')
   $code=$code.Replace("self.switch_tab('기본 프레임')","self.switch_tab('Basic Color')")
   $code=$code.Replace("RELEASE+'latest/download/latest.txt'","RELEASE+'latest/download/compact-latest.txt'")
   $code=$code.Replace("filename='MOMENT_Update_'+v+'.exe'","filename='MOMENT_Compact_Update_'+v+'.exe'")
  }
  $artists=@'
ARTIST_COLORS={
 'IU':('#d5c0f0','#e8d5ed','#fff4e6','stars'),
 'AURORA':('#163b50','#40a69a','#c5e6dc','waves'),
 '10CM':('#e8c4a2','#c78970','#fff0d8','dots')
}
THEMES.update(ARTIST_COLORS)
if 'Basic Color' in GROUPS:
    GROUPS['Basic Color'].extend(ARTIST_COLORS)
else:
    GROUPS['솔로 아티스트']=list(ARTIST_COLORS)
'@
  if($env:MOMENT_COMPACT -ne '1'){$code=$code.Replace('class Studio:',$artists+"`n"+'class Studio:')}
  else {
   $code=$code.Replace("if pattern=='stars':d.line", "if pattern in ('stars','glitter'):d.line")
   $code=$code.Replace("d.line((x,y-r,x,y+r),fill=ink,width=2)", "d.line((x,y-r,x,y+r),fill=ink,width=2);d.polygon([(x,y-r),(x+2,y-2),(x+r,y),(x+2,y+2),(x,y+r),(x-2,y+2),(x-r,y),(x-2,y-2)],fill='white') if pattern=='glitter' else None")
  }
  $code=$code.Replace("RELEASE+'latest/download/latest.txt'","RELEASE+'latest/download/latest.txt?t='+str(__import__('time').time_ns())")
  $code=$code.Replace("RELEASE+'latest/download/compact-latest.txt'","RELEASE+'latest/download/compact-latest.txt?t='+str(__import__('time').time_ns())")
  $logOld="        except Exception:state.append(('error',None))"
  $logNew=@'
        except Exception:
            import logging
            logging.basicConfig(filename=os.path.join(tempfile.gettempdir(),'MOMENT-update.log'),level=logging.ERROR,encoding='utf-8')
            logging.exception('Update check or download failed')
            state.append(('error',None))
'@
  if(!$code.Contains($logOld)){throw 'Update logging patch point missing'}
  $code=$code.Replace($logOld,$logNew.TrimEnd())
  if($env:MOMENT_COMPACT -eq '1'){
   if($code -match 'download/compact-v[0-9]') {throw 'Compact updater uses a pinned release URL'}
   if(([regex]::Matches($code,'latest/download/compact-latest\.txt')).Count -lt 2){throw 'Compact update checks must use the latest manifest'}
  } else {
   if(([regex]::Matches($code,'latest/download/latest\.txt')).Count -lt 2){throw 'Full update checks must use the latest manifest'}
  }
  $check=Join-Path $work 'check_app.py'
  [IO.File]::WriteAllText($check,$code,[Text.UTF8Encoding]::new($false))
  python -m py_compile $check
  if($LASTEXITCODE){throw 'Python compilation failed'}
  Remove-Item $check
  $entry.Delete()
  $new=$f.CreateEntry("MOMENT_Studio_Supabase.py")
  $w=[IO.StreamWriter]::new($new.Open());$w.Write($code.Replace("VERSION='1.7.2'","VERSION='$ver'"));$w.Dispose()
  $entry=$f.GetEntry('MOMENT.ico')
  if(!$entry){throw 'MOMENT.ico is missing from app package'}
  $entry.Delete()
  $iconEntry=$f.CreateEntry('MOMENT.ico')
  $iconStream=$iconEntry.Open()
  try{$iconStream.Write($momentIconBytes,0,$momentIconBytes.Length)}finally{$iconStream.Dispose()}
 }finally{$f.Dispose()}
}
[IO.File]::WriteAllBytes("$work/wizard151.cs",[Convert]::FromBase64String('77u/dXNpbmcgU3lzdGVtOw0KdXNpbmcgU3lzdGVtLkRyYXdpbmc7DQp1c2luZyBTeXN0ZW0uRHJhd2luZy5EcmF3aW5nMkQ7DQp1c2luZyBTeXN0ZW0uV2luZG93cy5Gb3JtczsNCmNsYXNzIFdpemFyZDpGb3JtIHsNCiBwdWJsaWMgc3RyaW5nIGhlYWRpbmc9Ik1PTUVOVCBTdHVkaW8g7JeF642w7J207Yq4ICAxLjcuMCIsZGV0YWlsPSLslbHsnYQg66i87KCAIOyiheujjO2VtCDso7zshLjsmpQuIOqwnOuwnOyekCDsoJXrs7TsmYAg7ZSE66Gc7KCd7Yq4IOyggOyepeyGjCDrp4HtgazqsIAg7LaU6rCA65Cp64uI64ukLiI7DQogcHVibGljIGludCBwZXJjZW50PS0xOw0KIHB1YmxpYyBib29sIGJ1c3k9ZmFsc2U7DQogcHVibGljIEJ1dHRvbiBuZXh0LGJhY2s7DQogcHVibGljIFdpemFyZCgpew0KICBUZXh0PSJNT01FTlQgU3R1ZGlvIjsgSWNvbj1JY29uLkV4dHJhY3RBc3NvY2lhdGVkSWNvbihBcHBsaWNhdGlvbi5FeGVjdXRhYmxlUGF0aCk7DQogIENsaWVudFNpemU9bmV3IFNpemUoOTk2LDQ3NCk7IEZvcm1Cb3JkZXJTdHlsZT1Gb3JtQm9yZGVyU3R5bGUuRml4ZWRTaW5nbGU7DQogIFN0YXJ0UG9zaXRpb249Rm9ybVN0YXJ0UG9zaXRpb24uQ2VudGVyU2NyZWVuOyBNYXhpbWl6ZUJveD1mYWxzZTtEb3VibGVCdWZmZXJlZD10cnVlOw0KICBCYWNrQ29sb3I9Q29sb3IuV2hpdGU7DQogIG5leHQ9TWFrZSgi7JeF642w7J207Yq4Iiw0NzQsMTUwLCIjQzYxNjc0IixDb2xvci5XaGl0ZSxEaWFsb2dSZXN1bHQuT0spOw0KICBiYWNrPU1ha2UoIuy3qOyGjCIsMzcyLDkyLCIjRjRFRkY5IixDb2xvci5Gcm9tQXJnYig2OCw0Niw4OCksRGlhbG9nUmVzdWx0LkNhbmNlbCk7DQogIFByb2ZpbGUoIkdpdEh1YiAgICAgIGFhcm9ubGVlMDktbWF4IiwiaHR0cHM6Ly9naXRodWIuY29tL2Fhcm9ubGVlMDktbWF4IiwzNzgsIiM2NDMyQkUiKTsNCiAgUHJvZmlsZSgiTWFkZSBieSBAYWFyb25zaGxlZWtyODIyNTk2IiwiaHR0cHM6Ly93d3cuaW5zdGFncmFtLmNvbS9hYXJvbnNobGVla3I4MjI1OTYvIiw0MDYsIiNCNzIxNjciKTsNCiAgUHJvZmlsZSgiTWFkZSBieSBAZ3dhY2hlb24yMDI2aGFwcHlkYXk2IiwiaHR0cHM6Ly93d3cuaW5zdGFncmFtLmNvbS9nd2FjaGVvbjIwMjZoYXBweWRheTYvIiw0MzQsIiM4NDI2OTUiKTsNCiAgUHJvZmlsZSgi7ZSE66Gc7KCd7Yq4IOyggOyepeyGjCAg4oaXIiwiaHR0cHM6Ly9naXRodWIuY29tL2Fhcm9ubGVlMDktbWF4L01PTUVOVC1TdHVkaW8tVXBkYXRlcyIsNDM1LCIjNjQzMkJFIik7DQogIHZhciBwcm9qZWN0PUNvbnRyb2xzW0NvbnRyb2xzLkNvdW50LTFdO3Byb2plY3QuTGVmdD03MDg7cHJvamVjdC5Ub3A9MzY0O3Byb2plY3QuV2lkdGg9MjY1Ow0KICBBY2NlcHRCdXR0b249bmV4dDsgQ2FuY2VsQnV0dG9uPWJhY2s7DQogIEZvcm1DbG9zaW5nKz0obyxlKT0+e2lmKGJ1c3kpZS5DYW5jZWw9dHJ1ZTt9Ow0KIH0NCiB2b2lkIFByb2ZpbGUoc3RyaW5nIGNhcHRpb24sc3RyaW5nIHVybCxpbnQgeSxzdHJpbmcgY29sb3Ipew0KICB2YXIgbGluaz1uZXcgTGlua0xhYmVse1RleHQ9Y2FwdGlvbixMZWZ0PTM3MixUb3A9eSxXaWR0aD0zMjgsSGVpZ2h0PTI2LExpbmtDb2xvcj1Db2xvclRyYW5zbGF0b3IuRnJvbUh0bWwoY29sb3IpLExpbmtCZWhhdmlvcj1MaW5rQmVoYXZpb3IuSG92ZXJVbmRlcmxpbmUsRm9udD1uZXcgRm9udCgiU2Vnb2UgVUkiLDE1LEZvbnRTdHlsZS5Cb2xkLEdyYXBoaWNzVW5pdC5QaXhlbCl9Ow0KICBsaW5rLkxpbmtDbGlja2VkKz0obyxlKT0+e3RyeXtTeXN0ZW0uRGlhZ25vc3RpY3MuUHJvY2Vzcy5TdGFydChuZXcgU3lzdGVtLkRpYWdub3N0aWNzLlByb2Nlc3NTdGFydEluZm8odXJsKXtVc2VTaGVsbEV4ZWN1dGU9dHJ1ZX0pO31jYXRjaHt0cnl7U3lzdGVtLkRpYWdub3N0aWNzLlByb2Nlc3MuU3RhcnQoImV4cGxvcmVyLmV4ZSIsdXJsKTt9Y2F0Y2h7dHJ5e1N5c3RlbS5XaW5kb3dzLkZvcm1zLkNsaXBib2FyZC5TZXRUZXh0KHVybCk7fWNhdGNoe30gTWVzc2FnZUJveC5TaG93KCLrp4Htgazrpbwg7Je0IOyImCDsl4bslrQg7KO87IaM66W8IOuzteyCrO2WiOyKteuLiOuLpC5cbiIrdXJsKTt9fX07DQogIENvbnRyb2xzLkFkZChsaW5rKTsNCiB9DQogQnV0dG9uIE1ha2Uoc3RyaW5nIHMsaW50IHgsaW50IHcsc3RyaW5nIGJnLENvbG9yIGZnLERpYWxvZ1Jlc3VsdCByKXsNCiAgQnV0dG9uIGI9bmV3IEJ1dHRvbntUZXh0PXMsTGVmdD14KzMzNixUb3A9Mzk3LFdpZHRoPXcsSGVpZ2h0PTQ2LEJhY2tDb2xvcj1Db2xvclRyYW5zbGF0b3IuRnJvbUh0bWwoYmcpLEZvcmVDb2xvcj1mZyxGbGF0U3R5bGU9RmxhdFN0eWxlLkZsYXQsRGlhbG9nUmVzdWx0PXIsRm9udD1uZXcgRm9udCgiTWFsZ3VuIEdvdGhpYyIsMTEsRm9udFN0eWxlLkJvbGQpLEN1cnNvcj1DdXJzb3JzLkhhbmR9Ow0KICBiLkZsYXRBcHBlYXJhbmNlLkJvcmRlclNpemU9MDtDb250cm9scy5BZGQoYik7cmV0dXJuIGI7DQogfQ0KIHZvaWQgVHh0KEdyYXBoaWNzIGcsc3RyaW5nIHMsaW50IHgsaW50IHksaW50IHcsaW50IGgsZmxvYXQgc2l6ZSxzdHJpbmcgYyxib29sIGJvbGQpew0KICB1c2luZyhGb250IGY9bmV3IEZvbnQoIk1hbGd1biBHb3RoaWMiLHNpemUsYm9sZD9Gb250U3R5bGUuQm9sZDpGb250U3R5bGUuUmVndWxhcixHcmFwaGljc1VuaXQuUGl4ZWwpKQ0KICB1c2luZyhCcnVzaCBiPW5ldyBTb2xpZEJydXNoKENvbG9yVHJhbnNsYXRvci5Gcm9tSHRtbChjKSkpDQogIHVzaW5nKFN0cmluZ0Zvcm1hdCBmbXQ9bmV3IFN0cmluZ0Zvcm1hdHtUcmltbWluZz1TdHJpbmdUcmltbWluZy5FbGxpcHNpc0NoYXJhY3RlcixMaW5lQWxpZ25tZW50PVN0cmluZ0FsaWdubWVudC5DZW50ZXJ9KQ0KICBnLkRyYXdTdHJpbmcocyxmLGIsbmV3IFJlY3RhbmdsZUYoeCx5LHcsaCksZm10KTsNCiB9DQogcHJvdGVjdGVkIG92ZXJyaWRlIHZvaWQgT25QYWludChQYWludEV2ZW50QXJncyBlKXsNCiAgYmFzZS5PblBhaW50KGUpO0dyYXBoaWNzIGc9ZS5HcmFwaGljcztnLlNtb290aGluZ01vZGU9U21vb3RoaW5nTW9kZS5BbnRpQWxpYXM7DQogIHVzaW5nKHZhciBmaWxlPVN5c3RlbS5SZWZsZWN0aW9uLkFzc2VtYmx5LkdldEV4ZWN1dGluZ0Fzc2VtYmx5KCkuR2V0TWFuaWZlc3RSZXNvdXJjZVN0cmVhbSgicG9zdGVyIikpDQogIHVzaW5nKHZhciBhcnQ9bmV3IEJpdG1hcChmaWxlKSl7DQogICBnLkludGVycG9sYXRpb25Nb2RlPUludGVycG9sYXRpb25Nb2RlLkhpZ2hRdWFsaXR5QmljdWJpYzsNCiAgIGcuRHJhd0ltYWdlKGFydCxuZXcgUmVjdGFuZ2xlKDAsMCwzMzYsNDc0KSk7DQogIH0NCiAgZy5UcmFuc2xhdGVUcmFuc2Zvcm0oMzM2LDApOw0KICB2YXIgcmVjdD1uZXcgUmVjdGFuZ2xlKDAsMCw2NjAsMTY2KTsNCiAgdXNpbmcodmFyIGJydXNoPW5ldyBMaW5lYXJHcmFkaWVudEJydXNoKHJlY3QsQ29sb3IuUHVycGxlLENvbG9yLk9yYW5nZSwyMmYpKXsNCiAgIGJydXNoLkludGVycG9sYXRpb25Db2xvcnM9bmV3IENvbG9yQmxlbmR7Q29sb3JzPW5ld1tde0NvbG9yLkZyb21BcmdiKDcwLDQ5LDIxMSksQ29sb3IuRnJvbUFyZ2IoMTU4LDE2LDE5OCksQ29sb3IuRnJvbUFyZ2IoMjQ2LDE2LDEwNSksQ29sb3IuRnJvbUFyZ2IoMjU1LDE2MiwzMCl9LFBvc2l0aW9ucz1uZXdbXXswZiwuMzlmLC43MmYsMWZ9fTsNCiAgIGcuRmlsbFJlY3RhbmdsZShicnVzaCxyZWN0KTsNCiAgfQ0KICB1c2luZyh2YXIgcGVuPW5ldyBQZW4oQ29sb3IuRnJvbUFyZ2IoNjAsMjU1LDI1NSwyNTUpLDIpKQ0KICBmb3IoaW50IGk9MDtpPDQ7aSsrKWcuRHJhd0VsbGlwc2UocGVuLDQzOS1pKjE1LC02MS1pKjE1LDI2MCtpKjMwLDI2MCtpKjMwKTsNCiAgVHh0KGcsIlAgSCBPIFQgTyAgICBCIE8gTyBUIEggICAgIC8gICAgIDAgNCIsMzUsMjYsMzkwLDIyLDEzLCIjRkZFREZGIix0cnVlKTsNCiAgVHh0KGcsIk1PTUVOVCBTdHVkaW8iLDMxLDQ1LDQ3MCw3MCw0OCwiI0ZGRkZGRiIsdHJ1ZSk7DQogIFR4dChnLCLsmKTripjsnZgg7Iic6rCE7J2EIOuEpCDsu7fsl5Ag64u07JWE7JqULiIsMzYsMTE0LDQyNSwyOCwxNiwiI0ZGRkZGRiIsZmFsc2UpOw0KICB1c2luZyh2YXIgc3RyZWFtPVN5c3RlbS5SZWZsZWN0aW9uLkFzc2VtYmx5LkdldEV4ZWN1dGluZ0Fzc2VtYmx5KCkuR2V0TWFuaWZlc3RSZXNvdXJjZVN0cmVhbSgibG9nbyIpKQ0KICANCiAgdXNpbmcodmFyIGJtcD1uZXcgQml0bWFwKHN0cmVhbSkpew0KICAgdXNpbmcodmFyIGNsaXA9bmV3IEdyYXBoaWNzUGF0aCgpKXsNCiAgICBjbGlwLkFkZEFyYyg1MjEsMzUsNDQsNDQsMTgwLDkwKTtjbGlwLkFkZEFyYyg1NzMsMzUsNDQsNDQsMjcwLDkwKTtjbGlwLkFkZEFyYyg1NzMsODcsNDQsNDQsMCw5MCk7Y2xpcC5BZGRBcmMoNTIxLDg3LDQ0LDQ0LDkwLDkwKTtjbGlwLkNsb3NlRmlndXJlKCk7DQogICAgZy5TZXRDbGlwKGNsaXApO2cuRHJhd0ltYWdlKGJtcCw1MjEsMzUsOTYsOTYpO2cuUmVzZXRDbGlwKCk7DQogICB9DQogIH0NCiAgVHh0KGcsaGVhZGluZywzMiwxODQsNjA1LDQwLDI1LCIjMjkxODM4Iix0cnVlKTsNCiAgVHh0KGcsZGV0YWlsLDM0LDIyOCw1OTgsNDYsMTYsIiM1MTNFNjIiLGZhbHNlKTsNCiAgaWYocGVyY2VudDwwKVR4dChnLCLsnYzslYUg67CPIOq4sOyhtCDsnbjspp3tgqQg7Jyg7KeAICDCtyAgV2luZG93cyAzMiAvIDY067mE7Yq4IiwzNCwyODEsNTk5LDMyLDE1LCIjOUIyNzcyIix0cnVlKTsNCiAgZWxzZXsNCiAgIGcuRmlsbFJlY3RhbmdsZShCcnVzaGVzLkxhdmVuZGVyLDM2LDI5NCw1MjAsOSk7DQogICB1c2luZyh2YXIgZmlsbD1uZXcgTGluZWFyR3JhZGllbnRCcnVzaChuZXcgUmVjdGFuZ2xlKDM2LDI5NCw1MjAsOSksQ29sb3IuQmx1ZVZpb2xldCxDb2xvci5EZWVwUGluaywwZikpZy5GaWxsUmVjdGFuZ2xlKGZpbGwsMzYsMjk0LDUyMCpwZXJjZW50LzEwMCw5KTsNCiAgIFR4dChnLHBlcmNlbnQrIiUiLDU2OCwyODEsODAsMzIsMTYsIiM3OTJCQzUiLHRydWUpOw0KICB9DQogIFR4dChnLCLslbEg7IKs7JqpIOykkSDqtoHquIjtlZwg7KCQ7J2AIOqwnOuwnOyekCDsnbjsiqTtg4Dqt7jrnqjsnLzroZwgRE0g7KO87IS47JqULiIsMzQsMzQ0LDYwNCwzNCwxNiwiIzY1MjE1NSIsdHJ1ZSk7DQogIGcuRHJhd0xpbmUoUGVucy5MYXZlbmRlciwzNSwzMzUsNjI0LDMzNSk7DQogfQ0KfQ0KDQo='))
$ms=$a.GetManifestResourceStream('keepmsi')
$out=[IO.File]::Create("$work/1b32a610.msi")
try{$ms.CopyTo($out)}finally{$out.Dispose();$ms.Dispose()}
$cfg=[IO.File]::ReadAllText("$work/fullauto.ps1").Replace('/resource:moment_auth.py,auth','/resource:moment_auth.py,auth /resource:1b32a610.msi,keepmsi')
[IO.File]::WriteAllText("$work/fullauto.ps1",$cfg,[Text.UTF8Encoding]::new($true))
[IO.File]::WriteAllBytes("$work/public.cs",[Convert]::FromBase64String('77u/dXNpbmcgU3lzdGVtOw0KdXNpbmcgU3lzdGVtLklPOw0KdXNpbmcgU3lzdGVtLklPLkNvbXByZXNzaW9uOw0KdXNpbmcgU3lzdGVtLkRpYWdub3N0aWNzOw0KdXNpbmcgU3lzdGVtLlJlZmxlY3Rpb247DQp1c2luZyBTeXN0ZW0uV2luZG93cy5Gb3JtczsNCmNsYXNzIFNldHVwIHsNCiBbU1RBVGhyZWFkXSBzdGF0aWMgaW50IE1haW4oc3RyaW5nW10gYXJncyl7DQogYm9vbCB0ZXN0PWFyZ3MuTGVuZ3RoPT0xICYmIChhcmdzWzBdPT0iLS12ZXJpZnkiIHx8IGFyZ3NbMF09PSItLXZlcmlmeTMyIik7DQogYm9vbCB1c2U2ND1FbnZpcm9ubWVudC5JczY0Qml0T3BlcmF0aW5nU3lzdGVtICYmICEodGVzdCAmJiBhcmdzWzBdPT0iLS12ZXJpZnkzMiIpOw0KIHN0cmluZyB0YWc9dGVzdD8odXNlNjQ/InRlc3Q2NCI6InRlc3QzMiIpOiIxYjMyYTYxMCI7DQogc3RyaW5nIGRpcj1QYXRoLkNvbWJpbmUoRW52aXJvbm1lbnQuR2V0Rm9sZGVyUGF0aChFbnZpcm9ubWVudC5TcGVjaWFsRm9sZGVyLkxvY2FsQXBwbGljYXRpb25EYXRhKSwiTU9NRU5UIFN0dWRpbyIsImFwcC0iK3RhZyk7DQogdHJ5IHsNCiANCg0KIFdpemFyZC5TZXRQcm9jZXNzRFBJQXdhcmUoKTsgQXBwbGljYXRpb24uRW5hYmxlVmlzdWFsU3R5bGVzKCk7DQogdmFyIGZvcm09bmV3IFdpemFyZCgpOw0KIGlmKGFyZ3MuTGVuZ3RoPT0xICYmIGFyZ3NbMF09PSItLXByZXZpZXciKXsNCiAgdXNpbmcodmFyIGI9bmV3IFN5c3RlbS5EcmF3aW5nLkJpdG1hcChmb3JtLkNsaWVudFNpemUuV2lkdGgsZm9ybS5DbGllbnRTaXplLkhlaWdodCkpew0KICAgZm9ybS5TaG93KCk7QXBwbGljYXRpb24uRG9FdmVudHMoKTsNCiAgIHVzaW5nKHZhciBmdWxsPW5ldyBTeXN0ZW0uRHJhd2luZy5CaXRtYXAoZm9ybS5XaWR0aCxmb3JtLkhlaWdodCkpew0KICAgIGZvcm0uRHJhd1RvQml0bWFwKGZ1bGwsbmV3IFN5c3RlbS5EcmF3aW5nLlJlY3RhbmdsZSgwLDAsZm9ybS5XaWR0aCxmb3JtLkhlaWdodCkpOw0KICAgIGZ1bGwuU2F2ZSgicHJldmlldy5wbmciLFN5c3RlbS5EcmF3aW5nLkltYWdpbmcuSW1hZ2VGb3JtYXQuUG5nKTsNCiAgIH0NCiAgfQ0KICByZXR1cm4gMDsNCiB9DQogaWYoIXRlc3QgJiYgZm9ybS5TaG93RGlhbG9nKCkhPURpYWxvZ1Jlc3VsdC5PSylyZXR1cm4gMDsNCiBmb3JtLkRpYWxvZ1Jlc3VsdD1EaWFsb2dSZXN1bHQuTm9uZTtmb3JtLmJ1c3k9dHJ1ZTsNCiBmb3JtLmhlYWRpbmc9IuyEpOy5mCDspJHsnoXri4jri6QiO2Zvcm0uZGV0YWlsPSLstKzsmIHqs7wg7IKs7KeEIOyggOyepeyXkCDtlYTsmpTtlZwg7YyM7J287J2EIOykgOu5hO2VmOqzoCDsnojslrTsmpQuIjsNCiBmb3JtLnBlcmNlbnQ9MDtmb3JtLm5leHQuRW5hYmxlZD1mYWxzZTtmb3JtLm5leHQuVGV4dD0i7ISk7LmYIOykkSI7Zm9ybS5iYWNrLlZpc2libGU9ZmFsc2U7DQogaWYoIXRlc3Qpe2Zvcm0uU2hvdygpO2Zvcm0uUmVmcmVzaCgpO30NCiAgYm9vbCByZXN1bWU9RGlyZWN0b3J5LkV4aXN0cyhkaXIpJiZGaWxlLkV4aXN0cyhQYXRoLkNvbWJpbmUoZGlyLCJNT01FTlQucnVudGltZSIpKSYmIUZpbGUuRXhpc3RzKFBhdGguQ29tYmluZShkaXIsInN0YXJ0LnB5IikpJiYhRmlsZS5FeGlzdHMoUGF0aC5Db21iaW5lKGRpciwiTU9NRU5UX1N0dWRpb19TdXBhYmFzZS5weSIpKSYmIUZpbGUuRXhpc3RzKFBhdGguQ29tYmluZShkaXIsIm1vbWVudC5kYXQiKSk7DQogIGlmKERpcmVjdG9yeS5FeGlzdHMoZGlyKSYmIXJlc3VtZSl7dGhyb3cgbmV3IEV4Y2VwdGlvbigi7ISk7LmYIO2PtOuNlOqwgCDsnbTrr7gg7J6I7Iq164uI64ukLiDshKTsoJUgPiDslbEgPiDshKTsuZjrkJwg7JWx7JeQ7IScIOq4sOyhtCBNT01FTlQgU3R1ZGlv66W8IOygnOqxsO2VnCDtm4Qg64uk7IucIOyEpOy5mO2VmOyEuOyalC4iKTt9DQogIERpcmVjdG9yeS5DcmVhdGVEaXJlY3RvcnkoZGlyKTsNCiB1c2luZyh2YXIgZGF0YT1Bc3NlbWJseS5HZXRFeGVjdXRpbmdBc3NlbWJseSgpLkdldE1hbmlmZXN0UmVzb3VyY2VTdHJlYW0odXNlNjQ/ImFwcDY0IjoiYXBwMzIiKSkNCiB1c2luZyh2YXIgemlwPW5ldyBaaXBBcmNoaXZlKGRhdGEsWmlwQXJjaGl2ZU1vZGUuUmVhZCkpew0KIGludCBpPTA7DQogZm9yZWFjaCh2YXIgZSBpbiB6aXAuRW50cmllcyl7DQogc3RyaW5nIGRlc3Q9UGF0aC5HZXRGdWxsUGF0aChQYXRoLkNvbWJpbmUoZGlyLGUuRnVsbE5hbWUpKTsNCiBpZighZGVzdC5TdGFydHNXaXRoKGRpcitQYXRoLkRpcmVjdG9yeVNlcGFyYXRvckNoYXIsU3RyaW5nQ29tcGFyaXNvbi5PcmRpbmFsSWdub3JlQ2FzZSkpdGhyb3cgbmV3IElPRXhjZXB0aW9uKCk7DQogRGlyZWN0b3J5LkNyZWF0ZURpcmVjdG9yeShQYXRoLkdldERpcmVjdG9yeU5hbWUoZGVzdCkpOw0KIGZvcihzdHJpbmcgeD1kZXN0O3ghPVBhdGguR2V0RGlyZWN0b3J5TmFtZShkaXIpO3g9UGF0aC5HZXREaXJlY3RvcnlOYW1lKHgpKXsNCiBpZigoRGlyZWN0b3J5LkV4aXN0cyh4KXx8RmlsZS5FeGlzdHMoeCkpJiYoRmlsZS5HZXRBdHRyaWJ1dGVzKHgpJkZpbGVBdHRyaWJ1dGVzLlJlcGFyc2VQb2ludCkhPTApdGhyb3cgbmV3IElPRXhjZXB0aW9uKCLsl7DqsrAg6rK966Gc66W8IOyCrOyaqe2VoCDsiJgg7JeG7Iq164uI64ukLiIpO30NCiBlLkV4dHJhY3RUb0ZpbGUoZGVzdCxyZXN1bWUpOw0KIGlmKCsraSUyMD09MCAmJiAhdGVzdCl7Zm9ybS5wZXJjZW50PWkqNjIvemlwLkVudHJpZXMuQ291bnQ7Zm9ybS5JbnZhbGlkYXRlKCk7QXBwbGljYXRpb24uRG9FdmVudHMoKTt9DQogfX0NCg0KZm9ybS5wZXJjZW50PTk3O2Zvcm0uZGV0YWlsPSLsubTrqZTrnbwg65287J2067iM65+s66as66W8IO2ZleyduO2VmOqzoCDsnojslrTsmpQuIjtmb3JtLlJlZnJlc2goKTsNCiB2YXIgaW5mbz1uZXcgUHJvY2Vzc1N0YXJ0SW5mbyhQYXRoLkNvbWJpbmUoZGlyLCJweXRob24uZXhlIiksIi1CIC1jIFwiaW1wb3J0IGN2MixudW1weSxxcmNvZGUsUElMLkltYWdlVGssdGtpbnRlcixNT01FTlRfU3R1ZGlvX1N1cGFiYXNlOyByPXRraW50ZXIuVGsoKTtyLndpdGhkcmF3KCk7ci5kZXN0cm95KClcIiIpe1dvcmtpbmdEaXJlY3Rvcnk9ZGlyLFVzZVNoZWxsRXhlY3V0ZT1mYWxzZSxDcmVhdGVOb1dpbmRvdz10cnVlLFJlZGlyZWN0U3RhbmRhcmRFcnJvcj10cnVlfTsNCiB1c2luZyh2YXIgcD1Qcm9jZXNzLlN0YXJ0KGluZm8pKXtzdHJpbmcgZXJyb3I9cC5TdGFuZGFyZEVycm9yLlJlYWRUb0VuZCgpO3AuV2FpdEZvckV4aXQoKTtpZihwLkV4aXRDb2RlIT0wKXRocm93IG5ldyBFeGNlcHRpb24oZXJyb3IpO30NCg0KIEZpbGUuV3JpdGVBbGxUZXh0KFBhdGguQ29tYmluZShkaXIsIk1PTUVOVC5ydW50aW1lIiksIk1PTUVOVCBTdHVkaW8gUHl0aG9uIHJ1bnRpbWUiKTsNCiBmb3JtLmRldGFpbD0iV2luZG93cyDshKTsoJXsl5Ag7JWx7J2EIOuTseuhne2VmOqzoCDsnojslrTsmpQuIjtmb3JtLnBlcmNlbnQ9OTk7Zm9ybS5SZWZyZXNoKCk7DQogdmFyIGNhY2hlPVBhdGguQ29tYmluZShQYXRoLkdldFRlbXBQYXRoKCksIk1vbWVudFNldHVwLSIrR3VpZC5OZXdHdWlkKCkuVG9TdHJpbmcoIk4iKSsiLm1zaSIpOw0KIHRyeXsNCiB1c2luZyh2YXIgcmVzPUFzc2VtYmx5LkdldEV4ZWN1dGluZ0Fzc2VtYmx5KCkuR2V0TWFuaWZlc3RSZXNvdXJjZVN0cmVhbSgibXNpIit0YWcpKQ0KIHVzaW5nKHZhciBkc3Q9RmlsZS5DcmVhdGUoY2FjaGUpKXJlcy5Db3B5VG8oZHN0KTsNCiB2YXIgbXNpPW5ldyBQcm9jZXNzU3RhcnRJbmZvKFBhdGguQ29tYmluZShFbnZpcm9ubWVudC5TeXN0ZW1EaXJlY3RvcnksIm1zaWV4ZWMuZXhlIiksIi9pIFwiIitjYWNoZSsiXCIgL3FuIC9ub3Jlc3RhcnQgUkVJTlNUQUxMTU9ERT1hbXVzIil7VXNlU2hlbGxFeGVjdXRlPWZhbHNlLENyZWF0ZU5vV2luZG93PXRydWV9Ow0KIHVzaW5nKHZhciBwPVByb2Nlc3MuU3RhcnQobXNpKSl7DQogIHdoaWxlKCFwLldhaXRGb3JFeGl0KDEwMCkpaWYoIXRlc3QpQXBwbGljYXRpb24uRG9FdmVudHMoKTsNCiAgaWYocC5FeGl0Q29kZSE9MCAmJiBwLkV4aXRDb2RlIT0zMDEwKXRocm93IG5ldyBFeGNlcHRpb24oIldpbmRvd3MgSW5zdGFsbGVyIOyYpOulmCAiK3AuRXhpdENvZGUpOw0KIH0NCiB9ZmluYWxseXtpZihGaWxlLkV4aXN0cyhjYWNoZSkpRmlsZS5EZWxldGUoY2FjaGUpO30NCiBzdHJpbmcgbGluaz1QYXRoLkNvbWJpbmUoRW52aXJvbm1lbnQuR2V0Rm9sZGVyUGF0aChFbnZpcm9ubWVudC5TcGVjaWFsRm9sZGVyLkRlc2t0b3BEaXJlY3RvcnkpLCJNT01FTlQgU3R1ZGlvLmxuayIpOw0KIGZvcm0uYnVzeT1mYWxzZTtmb3JtLkhpZGUoKTsNCiBpZih0ZXN0KXtGaWxlLldyaXRlQWxsVGV4dCh1c2U2ND8ib2s2NC50eHQiOiJvazMyLnR4dCIsZGlyKTtyZXR1cm4gMDt9DQogZm9ybS5wZXJjZW50PTEwMDtmb3JtLmhlYWRpbmc9IuyEpOy5mOqwgCDsmYTro4zrkJDslrTsmpQiO2Zvcm0uZGV0YWlsPSLrsJTtg5Ug7ZmU66m07J2YIE1PTUVOVCBTdHVkaW8g67CU66Gc6rCA6riw66GcIOyWuOygnOuToCDsi5zsnpHtlaAg7IiYIOyeiOyWtOyalC4iOw0KIGZvcm0ubmV4dC5UZXh0PSLsp4DquIgg7Iuk7ZaJIjtmb3JtLm5leHQuRW5hYmxlZD10cnVlO2Zvcm0uYmFjay5UZXh0PSLri6vquLAiO2Zvcm0uYmFjay5WaXNpYmxlPXRydWU7DQogZm9ybS5EaWFsb2dSZXN1bHQ9RGlhbG9nUmVzdWx0Lk5vbmU7DQogaWYoZm9ybS5TaG93RGlhbG9nKCk9PURpYWxvZ1Jlc3VsdC5PSylQcm9jZXNzLlN0YXJ0KGxpbmspOw0KIHJldHVybiAwOw0KIH1jYXRjaChFeGNlcHRpb24gZSl7aWYodGVzdClGaWxlLldyaXRlQWxsVGV4dCgiZmFpbGVkLnR4dCIsZS5Ub1N0cmluZygpKTtlbHNlIE1lc3NhZ2VCb3guU2hvdyhlLk1lc3NhZ2UsIk1PTUVOVCDshKTsuZgg7Jik66WYIik7cmV0dXJuIDE7fQ0KIH0NCn0NCg=='))
[IO.File]::WriteAllBytes("$work/fullauto.cs",[Convert]::FromBase64String('77u/dXNpbmcgU3lzdGVtOw0KdXNpbmcgU3lzdGVtLklPOw0KdXNpbmcgU3lzdGVtLklPLkNvbXByZXNzaW9uOw0KdXNpbmcgU3lzdGVtLlJlZmxlY3Rpb247DQp1c2luZyBTeXN0ZW0uRGlhZ25vc3RpY3M7DQp1c2luZyBTeXN0ZW0uVGhyZWFkaW5nLlRhc2tzOw0KdXNpbmcgU3lzdGVtLkNvbGxlY3Rpb25zLkdlbmVyaWM7DQp1c2luZyBTeXN0ZW0uV2luZG93cy5Gb3JtczsNCnVzaW5nIFN5c3RlbS5TZWN1cml0eS5DcnlwdG9ncmFwaHk7DQpjbGFzcyBGdWxsVXBkYXRlIHsNCiBzdGF0aWMgV2l6YXJkIHc7c3RhdGljIGJvb2wgdGVzdDsNCiBzdGF0aWMgc3RyaW5nIGhhc2goc3RyaW5nIHApe3VzaW5nKHZhciBoPVNIQTI1Ni5DcmVhdGUoKSl1c2luZyh2YXIgZj1GaWxlLk9wZW5SZWFkKHApKXJldHVybiBDb252ZXJ0LlRvQmFzZTY0U3RyaW5nKGguQ29tcHV0ZUhhc2goZikpO30NCiBzdGF0aWMgdm9pZCBwcm9ncmVzcyhpbnQgbixzdHJpbmcgdGV4dCl7DQogaWYodGVzdClyZXR1cm47dy5wZXJjZW50PW47dy5kZXRhaWw9dGV4dDt3LlJlZnJlc2goKTtBcHBsaWNhdGlvbi5Eb0V2ZW50cygpO1N5c3RlbS5UaHJlYWRpbmcuVGhyZWFkLlNsZWVwKDkwKTt9DQogW1NUQVRocmVhZF1zdGF0aWMgaW50IE1haW4oc3RyaW5nW10gYXJncyl7DQogV2l6YXJkLlNldFByb2Nlc3NEUElBd2FyZSgpOyBBcHBsaWNhdGlvbi5FbmFibGVWaXN1YWxTdHlsZXMoKTtib29sIGF1dG89YXJncy5MZW5ndGg9PTEmJmFyZ3NbMF09PSItLWF1dG8iOw0KIHRlc3Q9YXJncy5MZW5ndGg9PTEmJihhcmdzWzBdPT0iLS12ZXJpZnkifHxhcmdzWzBdPT0iLS12ZXJpZnkzMiIpOw0KIGJvb2wgeDY0PUVudmlyb25tZW50LklzNjRCaXRPcGVyYXRpbmdTeXN0ZW0mJighdGVzdHx8YXJnc1swXSE9Ii0tdmVyaWZ5MzIiKTsNCiBzdHJpbmcgcm9vdD1QYXRoLkNvbWJpbmUoRW52aXJvbm1lbnQuR2V0Rm9sZGVyUGF0aChFbnZpcm9ubWVudC5TcGVjaWFsRm9sZGVyLkxvY2FsQXBwbGljYXRpb25EYXRhKSwiTU9NRU5UIFN0dWRpbyIpOw0KIHN0cmluZyBkaXI9dGVzdD9QYXRoLkNvbWJpbmUoRW52aXJvbm1lbnQuQ3VycmVudERpcmVjdG9yeSx4NjQ/ImNoZWNrNjQiOiJjaGVjazMyIik6UGF0aC5Db21iaW5lKHJvb3QsImFwcC0xYjMyYTYxMCIpOw0KIHRyeXsNCiBpZighdGVzdCl7DQogdz1uZXcgV2l6YXJkKCk7dy5oZWFkaW5nPSJNT01FTlQgU3R1ZGlvIOyXheuNsOydtO2KuCAgMS43LjMiO3cuZGV0YWlsPSLslbHsnYQg7JeF642w7J207Yq47ZWY6rOgIOq4sOyhtCDsnbjspp3tgqTsmYAg7J2M7JWF7J2AIOycoOyngO2VqeuLiOuLpC4iOw0KIGlmKCFhdXRvJiZ3LlNob3dEaWFsb2coKSE9RGlhbG9nUmVzdWx0Lk9LKXJldHVybiAwOw0KIGlmKGF1dG8mJiFEaXJlY3RvcnkuRXhpc3RzKGRpcikpdGhyb3cgbmV3IEV4Y2VwdGlvbigi7ISk7LmYIOqyveuhnCDtmZXsnbgg7Iuk7YyoIik7DQogaWYoIURpcmVjdG9yeS5FeGlzdHMoZGlyKSl1c2luZyh2YXIgZD1uZXcgRm9sZGVyQnJvd3NlckRpYWxvZ3tEZXNjcmlwdGlvbj0i7ISk7LmY65CcIE1PTUVOVCBTdHVkaW/snZggYXBwLSDtj7TrjZTrpbwg7ISg7YOd7ZWY7IS47JqULiIsU2VsZWN0ZWRQYXRoPXJvb3QsU2hvd05ld0ZvbGRlckJ1dHRvbj1mYWxzZX0pe2lmKGQuU2hvd0RpYWxvZygpIT1EaWFsb2dSZXN1bHQuT0spcmV0dXJuIDA7ZGlyPWQuU2VsZWN0ZWRQYXRoO30NCiB3LmJ1c3k9dHJ1ZTt3Lm5leHQuRW5hYmxlZD1mYWxzZTt3Lm5leHQuVGV4dD0i7JeF642w7J207Yq4IOykkSI7dy5iYWNrLlZpc2libGU9ZmFsc2U7dy5oZWFkaW5nPSLsoITssrQg7JeF642w7J207Yq4IOykkSI7dy5TaG93KCk7fQ0KIHByb2dyZXNzKDEsIuq4sOyhtCDshKTsuZjrpbwg7ZmV7J247ZWY6rOgIOyeiOyWtOyalC4iKTsNCiBzdHJpbmcgYXBwPSJNT01FTlRfU3R1ZGlvX1N1cGFiYXNlLnB5IjsNCiBpZighRmlsZS5FeGlzdHMoUGF0aC5Db21iaW5lKGRpcixhcHApKXx8IUZpbGUuRXhpc3RzKFBhdGguQ29tYmluZShkaXIsInB5dGhvbncuZXhlIikpfHwhRmlsZS5FeGlzdHMoUGF0aC5Db21iaW5lKGRpciwic3RhcnQucHkiKSl8fCFGaWxlLlJlYWRBbGxUZXh0KFBhdGguQ29tYmluZShkaXIsYXBwKSkuQ29udGFpbnMoImNsYXNzIFN0dWRpbzoiKXx8KEZpbGUuR2V0QXR0cmlidXRlcyhkaXIpJkZpbGVBdHRyaWJ1dGVzLlJlcGFyc2VQb2ludCkhPTApdGhyb3cgbmV3IEV4Y2VwdGlvbigi7ISk7LmY65CcIE1PTUVOVCBTdHVkaW/rpbwg7ZmV7J247ZWY7IS47JqULiIpOw0KIGlmKGF1dG8pU3lzdGVtLlRocmVhZGluZy5UaHJlYWQuU2xlZXAoMTYwMCk7Zm9yZWFjaChzdHJpbmcgbiBpbiBuZXdbXXsicHl0aG9uIiwicHl0aG9udyJ9KWZvcmVhY2godmFyIHAgaW4gUHJvY2Vzcy5HZXRQcm9jZXNzZXNCeU5hbWUobikpew0KIHN0cmluZyBmaWxlPW51bGw7dHJ5e2ZpbGU9cC5NYWluTW9kdWxlLkZpbGVOYW1lO31jYXRjaHt9DQogaWYoZmlsZSE9bnVsbCYmU3RyaW5nLkVxdWFscyhQYXRoLkdldERpcmVjdG9yeU5hbWUoZmlsZSksZGlyLFN0cmluZ0NvbXBhcmlzb24uT3JkaW5hbElnbm9yZUNhc2UpKXRocm93IG5ldyBFeGNlcHRpb24oIuyVseydhCDrqLzsoIAg7KKF66OM7ZW0IOyjvOyEuOyalC4iKTt9DQogc3RyaW5nIHN0YWdlPWRpcisiLnN0YWdlLSIrR3VpZC5OZXdHdWlkKCkuVG9TdHJpbmcoIk4iKSxiYWs9c3RhZ2UrIi5iYWNrdXAiOw0KIERpcmVjdG9yeS5DcmVhdGVEaXJlY3Rvcnkoc3RhZ2UpO0RpcmVjdG9yeS5DcmVhdGVEaXJlY3RvcnkoYmFrKTsNCiB2YXIgbGlzdD1uZXcgTGlzdDxzdHJpbmc+KCk7dmFyIGRvbmU9bmV3IExpc3Q8c3RyaW5nPigpO3ZhciBoYXNoZXM9bmV3IERpY3Rpb25hcnk8c3RyaW5nLHN0cmluZz4oKTsNCiBib29sIGNsZWFuPXRydWU7DQogdHJ5ew0KIHVzaW5nKHZhciBkYXRhPUFzc2VtYmx5LkdldEV4ZWN1dGluZ0Fzc2VtYmx5KCkuR2V0TWFuaWZlc3RSZXNvdXJjZVN0cmVhbSh4NjQ/ImFwcDY0IjoiYXBwMzIiKSkNCiB1c2luZyh2YXIgemlwPW5ldyBaaXBBcmNoaXZlKGRhdGEsWmlwQXJjaGl2ZU1vZGUuUmVhZCkpew0KIGxvbmcgdG90YWxCeXRlcz0wO2ZvcmVhY2godmFyIGl0ZW0gaW4gemlwLkVudHJpZXMpdG90YWxCeXRlcys9aXRlbS5MZW5ndGg7CiBsb25nIGNvcGllZEJ5dGVzPTAsbGFzdFVpQnl0ZXM9MDtieXRlW10gYnVmZmVyPW5ldyBieXRlWzEwMjQqMTAyNF07CiBmb3JlYWNoKHZhciBlbnRyeSBpbiB6aXAuRW50cmllcyl7CiB2YXIgbmFtZT1lbnRyeS5GdWxsTmFtZTt2YXIgcGF0aD1QYXRoLkdldEZ1bGxQYXRoKFBhdGguQ29tYmluZShzdGFnZSxuYW1lKSk7CiBpZighcGF0aC5TdGFydHNXaXRoKHN0YWdlK1BhdGguRGlyZWN0b3J5U2VwYXJhdG9yQ2hhcixTdHJpbmdDb21wYXJpc29uLk9yZGluYWxJZ25vcmVDYXNlKSl0aHJvdyBuZXcgSU9FeGNlcHRpb24oKTsKIERpcmVjdG9yeS5DcmVhdGVEaXJlY3RvcnkoUGF0aC5HZXREaXJlY3RvcnlOYW1lKHBhdGgpKTsKIHVzaW5nKHZhciBpbnB1dD1lbnRyeS5PcGVuKCkpdXNpbmcodmFyIG91dHB1dD1uZXcgRmlsZVN0cmVhbShwYXRoLEZpbGVNb2RlLkNyZWF0ZU5ldyxGaWxlQWNjZXNzLldyaXRlLEZpbGVTaGFyZS5Ob25lKSl7CiBpbnQgcmVhZDt3aGlsZSgocmVhZD1pbnB1dC5SZWFkKGJ1ZmZlciwwLGJ1ZmZlci5MZW5ndGgpKT4wKXtvdXRwdXQuV3JpdGUoYnVmZmVyLDAscmVhZCk7Y29waWVkQnl0ZXMrPXJlYWQ7CiBpZighdGVzdCYmY29waWVkQnl0ZXMtbGFzdFVpQnl0ZXM+PTQqMTAyNCoxMDI0KXtwcm9ncmVzcygzKyhpbnQpKGNvcGllZEJ5dGVzKjM1L01hdGguTWF4KDFMLHRvdGFsQnl0ZXMpKSwiUHJlcGFyaW5nIHJ1bnRpbWUgYW5kIGZyYW1lcy4uLiIpO2xhc3RVaUJ5dGVzPWNvcGllZEJ5dGVzO30KIH19CiBsaXN0LkFkZChuYW1lKTsKIH0KIGlmKCF0ZXN0KXByb2dyZXNzKDM4LCJSdW50aW1lIGFuZCBmcmFtZSBwcmVwYXJhdGlvbiBjb21wbGV0ZS4iKTt9CiBpZihGaWxlLkV4aXN0cyhQYXRoLkNvbWJpbmUoZGlyLCJtb21lbnQuZGF0IikpKXsNCiB1c2luZyh2YXIgZj1GaWxlLkNyZWF0ZShQYXRoLkNvbWJpbmUoc3RhZ2UsIm1vbWVudF9hdXRoLnB5IikpKXVzaW5nKHZhciBhPUFzc2VtYmx5LkdldEV4ZWN1dGluZ0Fzc2VtYmx5KCkuR2V0TWFuaWZlc3RSZXNvdXJjZVN0cmVhbSgiYXV0aCIpKWEuQ29weVRvKGYpOw0KIGxpc3QuQWRkKCJtb21lbnRfYXV0aC5weSIpO3N0cmluZyBzdGFydD1QYXRoLkNvbWJpbmUoc3RhZ2UsInN0YXJ0LnB5Iik7DQogRmlsZS5Xcml0ZUFsbFRleHQoc3RhcnQsRmlsZS5SZWFkQWxsVGV4dChzdGFydCkuUmVwbGFjZSgiIGltcG9ydCBNT01FTlRfU3R1ZGlvX1N1cGFiYXNlIGFzIG0iLCIgZnJvbSBtb21lbnRfYXV0aCBpbXBvcnQgbG9hZF9rZXlcbiBvcy5lbnZpcm9uWydNT01FTlRfVVBMT0FEX0tFWSddPWxvYWRfa2V5KClcbiBpbXBvcnQgTU9NRU5UX1N0dWRpb19TdXBhYmFzZSBhcyBtIikpO30NCiBmb3JlYWNoKHN0cmluZyBuIGluIGxpc3Qpew0KIHZhciBkZXN0PVBhdGguQ29tYmluZShkaXIsbik7DQogZm9yKHZhciB4PWRlc3Q7eCE9ZGlyO3g9UGF0aC5HZXREaXJlY3RvcnlOYW1lKHgpKWlmKChGaWxlLkV4aXN0cyh4KXx8RGlyZWN0b3J5LkV4aXN0cyh4KSkmJihGaWxlLkdldEF0dHJpYnV0ZXMoeCkmRmlsZUF0dHJpYnV0ZXMuUmVwYXJzZVBvaW50KSE9MCl0aHJvdyBuZXcgSU9FeGNlcHRpb24oIuyXsOqysCDtj7TrjZTsl5DripQg7ISk7LmY7ZWgIOyImCDsl4bsirXri4jri6QuIik7DQogaGFzaGVzW25dPWhhc2goUGF0aC5Db21iaW5lKHN0YWdlLG4pKTt9DQogcHJvZ3Jlc3MoNDAsIuq4sOyhtCDtjIzsnbzsnYQg67Cx7JeF7ZWY6rOgIOyeiOyWtOyalC4iKTsKICB0cnl7CiAgaW50IHJlcGxhY2VkPTAsdmVyaWZpZWQ9MDtzdHJpbmcgY3VycmVudEZpbGU9IiI7b2JqZWN0IHN0YXR1c0xvY2s9bmV3IG9iamVjdCgpOwogIHZhciByZXBsYWNlQ2xvY2s9U3RvcHdhdGNoLlN0YXJ0TmV3KCk7CiAgdmFyIHJlcGxhY2VUYXNrPVRhc2suUnVuKCgpID0+IHsKICAgZm9yZWFjaChzdHJpbmcgbiBpbiBsaXN0KXsKICAgIGxvY2soc3RhdHVzTG9jayl7Y3VycmVudEZpbGU9bjt9CiAgICB2YXIgZGVzdD1QYXRoLkNvbWJpbmUoZGlyLG4pO3ZhciBiYWNrdXA9UGF0aC5Db21iaW5lKGJhayxuKTsKICAgIERpcmVjdG9yeS5DcmVhdGVEaXJlY3RvcnkoUGF0aC5HZXREaXJlY3RvcnlOYW1lKGRlc3QpKTtEaXJlY3RvcnkuQ3JlYXRlRGlyZWN0b3J5KFBhdGguR2V0RGlyZWN0b3J5TmFtZShiYWNrdXApKTsKICAgIGlmKEZpbGUuRXhpc3RzKGRlc3QpKUZpbGUuUmVwbGFjZShQYXRoLkNvbWJpbmUoc3RhZ2UsbiksZGVzdCxiYWNrdXApO2Vsc2UgRmlsZS5Nb3ZlKFBhdGguQ29tYmluZShzdGFnZSxuKSxkZXN0KTsKICAgIGRvbmUuQWRkKG4pO1N5c3RlbS5UaHJlYWRpbmcuSW50ZXJsb2NrZWQuSW5jcmVtZW50KHJlZiByZXBsYWNlZCk7CiAgIH0KICB9KTsKICB3aGlsZSghcmVwbGFjZVRhc2suV2FpdCgyNTApKXsKICAgaW50IGNvdW50PVN5c3RlbS5UaHJlYWRpbmcuVm9sYXRpbGUuUmVhZChyZWYgcmVwbGFjZWQpO3N0cmluZyBmaWxlOwogICBsb2NrKHN0YXR1c0xvY2spe2ZpbGU9Y3VycmVudEZpbGU7fQogICBwcm9ncmVzcyg0MCsoaW50KShjb3VudCo0MC4wL01hdGguTWF4KDEsbGlzdC5Db3VudCkpLAogICAgIkJhY2tpbmcgdXAvcmVwbGFjaW5nICIrY291bnQrIiAvICIrbGlzdC5Db3VudCsiICgiKyhyZXBsYWNlQ2xvY2suRWxhcHNlZE1pbGxpc2Vjb25kcy8xMDAwKSsicykgIitmaWxlKTsKICB9CiAgcmVwbGFjZVRhc2suR2V0QXdhaXRlcigpLkdldFJlc3VsdCgpOwogIHByb2dyZXNzKDgwLCJGaWxlIHJlcGxhY2VtZW50IGNvbXBsZXRlLiIpOwogIHZhciB2ZXJpZnlDbG9jaz1TdG9wd2F0Y2guU3RhcnROZXcoKTsKICB2YXIgdmVyaWZ5VGFzaz1UYXNrLlJ1bigoKSA9PiB7CiAgIGZvcmVhY2goc3RyaW5nIG4gaW4gbGlzdCl7CiAgICBsb2NrKHN0YXR1c0xvY2spe2N1cnJlbnRGaWxlPW47fQogICAgaWYoaGFzaChQYXRoLkNvbWJpbmUoZGlyLG4pKSE9aGFzaGVzW25dKXRocm93IG5ldyBJT0V4Y2VwdGlvbigiRmlsZSB2ZXJpZmljYXRpb24gZmFpbGVkIik7CiAgICBTeXN0ZW0uVGhyZWFkaW5nLkludGVybG9ja2VkLkluY3JlbWVudChyZWYgdmVyaWZpZWQpOwogICB9CiAgfSk7CiAgd2hpbGUoIXZlcmlmeVRhc2suV2FpdCgyNTApKXsKICAgaW50IGNvdW50PVN5c3RlbS5UaHJlYWRpbmcuVm9sYXRpbGUuUmVhZChyZWYgdmVyaWZpZWQpO3N0cmluZyBmaWxlOwogICBsb2NrKHN0YXR1c0xvY2spe2ZpbGU9Y3VycmVudEZpbGU7fQogICBwcm9ncmVzcyg4MCsoaW50KShjb3VudCoxOS4wL01hdGguTWF4KDEsbGlzdC5Db3VudCkpLAogICAgIlZlcmlmeWluZyAiK2NvdW50KyIgLyAiK2xpc3QuQ291bnQrIiAoIisodmVyaWZ5Q2xvY2suRWxhcHNlZE1pbGxpc2Vjb25kcy8xMDAwKSsicykgIitmaWxlKTsKICB9CiAgdmVyaWZ5VGFzay5HZXRBd2FpdGVyKCkuR2V0UmVzdWx0KCk7CiAgcHJvZ3Jlc3MoOTksIkZpbGUgdmVyaWZpY2F0aW9uIGNvbXBsZXRlLiIpOwogIGlmKCF0ZXN0JiYhRmlsZS5FeGlzdHMoUGF0aC5Db21iaW5lKGRpciwiTU9NRU5ULnJ1bnRpbWUiKSkpew0KIHByb2dyZXNzKDk5LCLsoJzqsbAg7ZuE7JeQ64+EIFB5dGhvbuqzvCDrnbzsnbTruIzrn6zrpqzrpbwg7Jyg7KeA7ZWY64+E66GdIOyEpOygle2VmOqzoCDsnojslrTsmpQuIik7DQogc3RyaW5nIHBrZz1QYXRoLkNvbWJpbmUoc3RhZ2UsInJlZ2lzdGVyLm1zaSIpOw0KIHVzaW5nKHZhciBtcz1Bc3NlbWJseS5HZXRFeGVjdXRpbmdBc3NlbWJseSgpLkdldE1hbmlmZXN0UmVzb3VyY2VTdHJlYW0oImtlZXBtc2kiKSkNCiB1c2luZyh2YXIgb3V0cHV0PUZpbGUuQ3JlYXRlKHBrZykpbXMuQ29weVRvKG91dHB1dCk7DQogdmFyIHBhcm1zPW5ldyBQcm9jZXNzU3RhcnRJbmZvKFBhdGguQ29tYmluZShFbnZpcm9ubWVudC5TeXN0ZW1EaXJlY3RvcnksIm1zaWV4ZWMuZXhlIiksIi9pIFwiIitwa2crIlwiIC9xYiAvbm9yZXN0YXJ0IFJFSU5TVEFMTD1BTEwgUkVJTlNUQUxMTU9ERT12b211cyIpe1VzZVNoZWxsRXhlY3V0ZT1mYWxzZSxDcmVhdGVOb1dpbmRvdz10cnVlfTsNCg0KIHVzaW5nKHZhciBwcm9jPVByb2Nlc3MuU3RhcnQocGFybXMpKXsNCiB3aGlsZSghcHJvYy5XYWl0Rm9yRXhpdCgxMDApKUFwcGxpY2F0aW9uLkRvRXZlbnRzKCk7DQogaWYocHJvYy5FeGl0Q29kZSE9MCYmcHJvYy5FeGl0Q29kZSE9MzAxMCl0aHJvdyBuZXcgRXhjZXB0aW9uKCJXaW5kb3dzIOygnOqxsCDshKTsoJXsnYQg6rCx7Iug7ZWY7KeAIOuqu+2WiOyKteuLiOuLpC4gIitwcm9jLkV4aXRDb2RlKTt9DQogRmlsZS5Xcml0ZUFsbFRleHQoUGF0aC5Db21iaW5lKGRpciwiTU9NRU5ULnJ1bnRpbWUiKSwiTU9NRU5UIFN0dWRpbyBQeXRob24gcnVudGltZSIpOw0KIH0NCiB9Y2F0Y2h7Y2xlYW49ZmFsc2U7ZG9uZS5SZXZlcnNlKCk7Zm9yZWFjaChzdHJpbmcgbiBpbiBkb25lKXsNCiBzdHJpbmcgYmFja3VwPVBhdGguQ29tYmluZShiYWssbiksZGVzdD1QYXRoLkNvbWJpbmUoZGlyLG4pO2lmKEZpbGUuRXhpc3RzKGJhY2t1cCkpRmlsZS5SZXBsYWNlKGJhY2t1cCxkZXN0LG51bGwpO2Vsc2UgRmlsZS5EZWxldGUoZGVzdCk7fQ0KIGNsZWFuPXRydWU7dGhyb3c7fQ0KIH1maW5hbGx5e2lmKGNsZWFuKXtEaXJlY3RvcnkuRGVsZXRlKHN0YWdlLHRydWUpO0RpcmVjdG9yeS5EZWxldGUoYmFrLHRydWUpO319DQogaWYoIXRlc3Qpe3Byb2dyZXNzKDEwMCwi6riw7KG0IOuwlOuhnOqwgOq4sOuhnCDsi6TtlontlbQg7KO87IS47JqULiIpO3cuSGlkZSgpO3cuaGVhZGluZz0i7JeF642w7J207Yq4IOyZhOujjCI7dy5idXN5PWZhbHNlO3cubmV4dC5UZXh0PSLri6vquLAiO3cubmV4dC5FbmFibGVkPXRydWU7dy5EaWFsb2dSZXN1bHQ9RGlhbG9nUmVzdWx0Lk5vbmU7DQogaWYoYXV0byl7UHJvY2Vzcy5TdGFydChuZXcgUHJvY2Vzc1N0YXJ0SW5mbyhQYXRoLkNvbWJpbmUoZGlyLCJweXRob253LmV4ZSIpLCJzdGFydC5weSIpe1dvcmtpbmdEaXJlY3Rvcnk9ZGlyfSk7fWVsc2Ugdy5TaG93RGlhbG9nKCk7fQ0KIHJldHVybiAwOw0KIH1jYXRjaChFeGNlcHRpb24gZXgpe2lmKHRlc3QpRmlsZS5Xcml0ZUFsbFRleHQoImZhaWxlZDE2LnR4dCIsZXguVG9TdHJpbmcoKSk7ZWxzZSBNZXNzYWdlQm94LlNob3coZXguTWVzc2FnZSwi7JeF642w7J207Yq4IOyYpOulmCIpO3JldHVybiAxO30NCiB9fQ0K'))
[IO.File]::WriteAllBytes("$work/publicwiz.cs",[Convert]::FromBase64String('77u/dXNpbmcgU3lzdGVtOw0KdXNpbmcgU3lzdGVtLkRyYXdpbmc7DQp1c2luZyBTeXN0ZW0uRHJhd2luZy5EcmF3aW5nMkQ7DQp1c2luZyBTeXN0ZW0uV2luZG93cy5Gb3JtczsNCmNsYXNzIFdpemFyZDpGb3JtIHsNCiBwdWJsaWMgc3RyaW5nIGhlYWRpbmc9Ik1PTUVOVCBTdHVkaW8g7ISk7LmYICAxLjcuMiIsZGV0YWlsPSLslbHsnYQg7KCc6rGw7ZW064+EIFB5dGhvbuqzvCDrnbzsnbTruIzrn6zrpqzripQg7Jyg7KeA65Cp64uI64ukLiI7DQogcHVibGljIGludCBwZXJjZW50PS0xOw0KIHB1YmxpYyBib29sIGJ1c3k9ZmFsc2U7DQogcHVibGljIEJ1dHRvbiBuZXh0LGJhY2s7DQogcHVibGljIFdpemFyZCgpew0KICBUZXh0PSJNT01FTlQgU3R1ZGlvIjsgSWNvbj1JY29uLkV4dHJhY3RBc3NvY2lhdGVkSWNvbihBcHBsaWNhdGlvbi5FeGVjdXRhYmxlUGF0aCk7DQogIEF1dG9TY2FsZU1vZGU9QXV0b1NjYWxlTW9kZS5Ob25lOyBDbGllbnRTaXplPW5ldyBTaXplKDk5Niw1MjgpOyBGb3JtQm9yZGVyU3R5bGU9Rm9ybUJvcmRlclN0eWxlLkZpeGVkU2luZ2xlOw0KICBTdGFydFBvc2l0aW9uPUZvcm1TdGFydFBvc2l0aW9uLkNlbnRlclNjcmVlbjsgTWF4aW1pemVCb3g9ZmFsc2U7RG91YmxlQnVmZmVyZWQ9dHJ1ZTsNCiAgQmFja0NvbG9yPUNvbG9yLldoaXRlOw0KICBuZXh0PU1ha2UoIuyEpOy5mO2VmOq4sCIsNDc0LDE1MCwiI0M2MTY3NCIsQ29sb3IuV2hpdGUsRGlhbG9nUmVzdWx0Lk9LKTsNCiAgYmFjaz1NYWtlKCLst6jshowiLDM3Miw5MiwiI0Y0RUZGOSIsQ29sb3IuRnJvbUFyZ2IoNjgsNDYsODgpLERpYWxvZ1Jlc3VsdC5DYW5jZWwpOw0KICBQcm9maWxlKCJHaXRIdWIgIMK3ICBhYXJvbmxlZTA5LW1heCIsImh0dHBzOi8vZ2l0aHViLmNvbS9hYXJvbmxlZTA5LW1heCIsMzc4LCIjNjQzMkJFIik7DQogIFByb2ZpbGUoIk1hZGUgYnkgQGFhcm9uc2hsZWVrcjgyMjU5NiIsImh0dHBzOi8vd3d3Lmluc3RhZ3JhbS5jb20vYWFyb25zaGxlZWtyODIyNTk2LyIsNDA2LCIjQjcyMTY3Iik7DQogIFByb2ZpbGUoIkBnd2FjaGVvbjIwMjZoYXBweWRheTYiLCJodHRwczovL3d3dy5pbnN0YWdyYW0uY29tL2d3YWNoZW9uMjAyNmhhcHB5ZGF5Ni8iLDQzNCwiIzg0MjY5NSIpOw0KICBQcm9maWxlKCJHaXRIdWIg7ZSE66Gc7KCd7Yq4IOyggOyepeyGjCIsImh0dHBzOi8vZ2l0aHViLmNvbS9hYXJvbmxlZTA5LW1heC9NT01FTlQtU3R1ZGlvLVVwZGF0ZXMiLDQzNSwiIzY0MzJCRSIpOw0KICB2YXIgcHJvamVjdD1Db250cm9sc1tDb250cm9scy5Db3VudC0xXTtwcm9qZWN0LkxlZnQ9NzA4O3Byb2plY3QuVG9wPTM2NDtwcm9qZWN0LldpZHRoPTI2NTsNCiAgQWNjZXB0QnV0dG9uPW5leHQ7IENhbmNlbEJ1dHRvbj1iYWNrOw0KICBSZXNpemVSZWRyYXc9dHJ1ZTsNCiAgdmFyIGFyZWE9U2NyZWVuLlByaW1hcnlTY3JlZW4uV29ya2luZ0FyZWE7DQogIGZsb2F0IHNjYWxlOw0KICB1c2luZyh2YXIgZ3JhcGhpY3M9Q3JlYXRlR3JhcGhpY3MoKSlzY2FsZT1ncmFwaGljcy5EcGlYLzk2ZjsNCiAgc2NhbGU9TWF0aC5NaW4oc2NhbGUsTWF0aC5NaW4oKGFyZWEuV2lkdGgtMzIpLzk5NmYsKGFyZWEuSGVpZ2h0LTY0KS81MjhmKSk7DQogIENsaWVudFNpemU9bmV3IFNpemUoKGludCkoOTk2KnNjYWxlKSwoaW50KSg1Mjgqc2NhbGUpKTtGaXQoKTtTaXplQ2hhbmdlZCs9KG8sZSk9PkZpdCgpOw0KICBGb3JtQ2xvc2luZys9KG8sZSk9PntpZihidXN5KWUuQ2FuY2VsPXRydWU7fTsNCiB9DQogW1N5c3RlbS5SdW50aW1lLkludGVyb3BTZXJ2aWNlcy5EbGxJbXBvcnQoInVzZXIzMi5kbGwiKV1wdWJsaWMgc3RhdGljIGV4dGVybiBib29sIFNldFByb2Nlc3NEUElBd2FyZSgpOw0KIHZvaWQgRml0KCl7DQogIGZsb2F0IHN4PUNsaWVudFNpemUuV2lkdGgvOTk2ZixzeT1DbGllbnRTaXplLkhlaWdodC81MjhmOw0KICBpbnRbLF0gYm94ZXM9e3s4MTAsNDU1LDE1MCw0Nn0sezcwOCw0NTUsOTIsNDZ9LHszNzIsNDAwLDMxNCwzM30sezM3Miw0MzUsMzIzLDMzfSx7MzcyLDQ3MCwzMjMsMzN9LHs3MDgsNDAwLDI1MiwzM319Ow0KICBmb3IoaW50IGk9MDtpPDY7aSsrKXsNCiAgIENvbnRyb2wgYz1Db250cm9sc1tpXTsNCiAgIGMuU2V0Qm91bmRzKChpbnQpKGJveGVzW2ksMF0qc3gpLChpbnQpKGJveGVzW2ksMV0qc3kpLChpbnQpKGJveGVzW2ksMl0qc3gpLChpbnQpKGJveGVzW2ksM10qc3kpKTsNCiAgIGZsb2F0IHNpemU9KGk8Mj8xNjoxNSkqTWF0aC5NaW4oc3gsc3kpOw0KICAgYy5Gb250PW5ldyBGb250KCJNYWxndW4gR290aGljIixzaXplLEZvbnRTdHlsZS5Cb2xkLEdyYXBoaWNzVW5pdC5QaXhlbCk7DQogICB3aGlsZShzaXplPjggJiYgKFRleHRSZW5kZXJlci5NZWFzdXJlVGV4dChjLlRleHQsYy5Gb250KS5XaWR0aD5jLldpZHRoLTh8fFRleHRSZW5kZXJlci5NZWFzdXJlVGV4dChjLlRleHQsYy5Gb250KS5IZWlnaHQ+Yy5IZWlnaHQtMikpew0KICAgIHNpemUtPTAuNWY7Yy5Gb250PW5ldyBGb250KCJNYWxndW4gR290aGljIixzaXplLEZvbnRTdHlsZS5Cb2xkLEdyYXBoaWNzVW5pdC5QaXhlbCk7DQogICB9DQogICB2YXIgbD1jIGFzIExpbmtMYWJlbDtpZihsIT1udWxsKXtsLlRleHRBbGlnbj1Db250ZW50QWxpZ25tZW50Lk1pZGRsZUxlZnQ7bC5BdXRvU2l6ZT1mYWxzZTtsLlVzZUNvbXBhdGlibGVUZXh0UmVuZGVyaW5nPWZhbHNlO30NCiAgfQ0KIH0NCiB2b2lkIFByb2ZpbGUoc3RyaW5nIGNhcHRpb24sc3RyaW5nIHVybCxpbnQgeSxzdHJpbmcgY29sb3Ipew0KICB2YXIgbGluaz1uZXcgTGlua0xhYmVse1RleHQ9Y2FwdGlvbixMZWZ0PTM3MixUb3A9eSxXaWR0aD0zMjgsSGVpZ2h0PTI2LExpbmtDb2xvcj1Db2xvclRyYW5zbGF0b3IuRnJvbUh0bWwoY29sb3IpLExpbmtCZWhhdmlvcj1MaW5rQmVoYXZpb3IuSG92ZXJVbmRlcmxpbmUsRm9udD1uZXcgRm9udCgiU2Vnb2UgVUkiLDE1LEZvbnRTdHlsZS5Cb2xkLEdyYXBoaWNzVW5pdC5QaXhlbCl9Ow0KICBsaW5rLkxpbmtDbGlja2VkKz0obyxlKT0+e3RyeXtTeXN0ZW0uRGlhZ25vc3RpY3MuUHJvY2Vzcy5TdGFydChuZXcgU3lzdGVtLkRpYWdub3N0aWNzLlByb2Nlc3NTdGFydEluZm8odXJsKXtVc2VTaGVsbEV4ZWN1dGU9dHJ1ZX0pO31jYXRjaHt0cnl7U3lzdGVtLkRpYWdub3N0aWNzLlByb2Nlc3MuU3RhcnQoImV4cGxvcmVyLmV4ZSIsdXJsKTt9Y2F0Y2h7dHJ5e1N5c3RlbS5XaW5kb3dzLkZvcm1zLkNsaXBib2FyZC5TZXRUZXh0KHVybCk7fWNhdGNoe30gTWVzc2FnZUJveC5TaG93KCLrp4Htgazrpbwg7Je0IOyImCDsl4bslrQg7KO87IaM66W8IOuzteyCrO2WiOyKteuLiOuLpC5cbiIrdXJsKTt9fX07DQogIENvbnRyb2xzLkFkZChsaW5rKTsNCiB9DQogQnV0dG9uIE1ha2Uoc3RyaW5nIHMsaW50IHgsaW50IHcsc3RyaW5nIGJnLENvbG9yIGZnLERpYWxvZ1Jlc3VsdCByKXsNCiAgQnV0dG9uIGI9bmV3IEJ1dHRvbntUZXh0PXMsTGVmdD14KzMzNixUb3A9Mzk3LFdpZHRoPXcsSGVpZ2h0PTQ2LEJhY2tDb2xvcj1Db2xvclRyYW5zbGF0b3IuRnJvbUh0bWwoYmcpLEZvcmVDb2xvcj1mZyxGbGF0U3R5bGU9RmxhdFN0eWxlLkZsYXQsRGlhbG9nUmVzdWx0PXIsRm9udD1uZXcgRm9udCgiTWFsZ3VuIEdvdGhpYyIsMTEsRm9udFN0eWxlLkJvbGQpLEN1cnNvcj1DdXJzb3JzLkhhbmR9Ow0KICBiLkZsYXRBcHBlYXJhbmNlLkJvcmRlclNpemU9MDtDb250cm9scy5BZGQoYik7cmV0dXJuIGI7DQogfQ0KIHZvaWQgVHh0KEdyYXBoaWNzIGcsc3RyaW5nIHMsaW50IHgsaW50IHksaW50IHcsaW50IGgsZmxvYXQgc2l6ZSxzdHJpbmcgYyxib29sIGJvbGQpew0KICB1c2luZyhGb250IGY9bmV3IEZvbnQoIk1hbGd1biBHb3RoaWMiLHNpemUsYm9sZD9Gb250U3R5bGUuQm9sZDpGb250U3R5bGUuUmVndWxhcixHcmFwaGljc1VuaXQuUGl4ZWwpKQ0KICB1c2luZyhCcnVzaCBiPW5ldyBTb2xpZEJydXNoKENvbG9yVHJhbnNsYXRvci5Gcm9tSHRtbChjKSkpDQogIHVzaW5nKFN0cmluZ0Zvcm1hdCBmbXQ9bmV3IFN0cmluZ0Zvcm1hdHtUcmltbWluZz1TdHJpbmdUcmltbWluZy5FbGxpcHNpc0NoYXJhY3RlcixMaW5lQWxpZ25tZW50PVN0cmluZ0FsaWdubWVudC5DZW50ZXJ9KQ0KICBnLkRyYXdTdHJpbmcocyxmLGIsbmV3IFJlY3RhbmdsZUYoeCx5LHcsaCksZm10KTsNCiB9DQogcHJvdGVjdGVkIG92ZXJyaWRlIHZvaWQgT25QYWludChQYWludEV2ZW50QXJncyBlKXsNCiAgYmFzZS5PblBhaW50KGUpO0dyYXBoaWNzIGc9ZS5HcmFwaGljcztnLlNtb290aGluZ01vZGU9U21vb3RoaW5nTW9kZS5BbnRpQWxpYXM7Zy5UZXh0UmVuZGVyaW5nSGludD1TeXN0ZW0uRHJhd2luZy5UZXh0LlRleHRSZW5kZXJpbmdIaW50LkFudGlBbGlhc0dyaWRGaXQ7Zy5TY2FsZVRyYW5zZm9ybShDbGllbnRTaXplLldpZHRoLzk5NmYsQ2xpZW50U2l6ZS5IZWlnaHQvNTI4Zik7DQogIHVzaW5nKHZhciBmaWxlPVN5c3RlbS5SZWZsZWN0aW9uLkFzc2VtYmx5LkdldEV4ZWN1dGluZ0Fzc2VtYmx5KCkuR2V0TWFuaWZlc3RSZXNvdXJjZVN0cmVhbSgicG9zdGVyIikpDQogIHVzaW5nKHZhciBhcnQ9bmV3IEJpdG1hcChmaWxlKSl7DQogICBnLkludGVycG9sYXRpb25Nb2RlPUludGVycG9sYXRpb25Nb2RlLkhpZ2hRdWFsaXR5QmljdWJpYzsNCiAgIGcuRmlsbFJlY3RhbmdsZShCcnVzaGVzLldoaXRlU21va2UsMCwwLDMzNiw1MjgpO2cuRHJhd0ltYWdlKGFydCxuZXcgUmVjdGFuZ2xlKDAsMjcsMzM2LDQ3NCkpOw0KICB9DQogIGcuVHJhbnNsYXRlVHJhbnNmb3JtKDMzNiwwKTsNCiAgdmFyIHJlY3Q9bmV3IFJlY3RhbmdsZSgwLDAsNjYwLDE2Nik7DQogIHVzaW5nKHZhciBicnVzaD1uZXcgTGluZWFyR3JhZGllbnRCcnVzaChyZWN0LENvbG9yLlB1cnBsZSxDb2xvci5PcmFuZ2UsMjJmKSl7DQogICBicnVzaC5JbnRlcnBvbGF0aW9uQ29sb3JzPW5ldyBDb2xvckJsZW5ke0NvbG9ycz1uZXdbXXtDb2xvci5Gcm9tQXJnYig3MCw0OSwyMTEpLENvbG9yLkZyb21BcmdiKDE1OCwxNiwxOTgpLENvbG9yLkZyb21BcmdiKDI0NiwxNiwxMDUpLENvbG9yLkZyb21BcmdiKDI1NSwxNjIsMzApfSxQb3NpdGlvbnM9bmV3W117MGYsLjM5ZiwuNzJmLDFmfX07DQogICBnLkZpbGxSZWN0YW5nbGUoYnJ1c2gscmVjdCk7DQogIH0NCiAgdXNpbmcodmFyIHBlbj1uZXcgUGVuKENvbG9yLkZyb21BcmdiKDYwLDI1NSwyNTUsMjU1KSwyKSkNCiAgZm9yKGludCBpPTA7aTw0O2krKylnLkRyYXdFbGxpcHNlKHBlbiw0MzktaSoxNSwtNjEtaSoxNSwyNjAraSozMCwyNjAraSozMCk7DQogIFR4dChnLCJQIEggTyBUIE8gICAgQiBPIE8gVCBIICAgICAvICAgICAwIDQiLDM1LDI2LDM5MCwyMiwxMywiI0ZGRURGRiIsdHJ1ZSk7DQogIFR4dChnLCJNT01FTlQgU3R1ZGlvIiwzMSw0NSw0NzAsNzAsNDgsIiNGRkZGRkYiLHRydWUpOw0KICBUeHQoZywi7Jik64qY7J2YIOyInOqwhOydhCDrhKQg7Lu37JeQIOuLtOyVhOyalC4iLDM2LDExNCw0MjUsMjgsMTYsIiNGRkZGRkYiLGZhbHNlKTsNCiAgdXNpbmcodmFyIHN0cmVhbT1TeXN0ZW0uUmVmbGVjdGlvbi5Bc3NlbWJseS5HZXRFeGVjdXRpbmdBc3NlbWJseSgpLkdldE1hbmlmZXN0UmVzb3VyY2VTdHJlYW0oImxvZ28iKSkNCiAgDQogIHVzaW5nKHZhciBibXA9bmV3IEJpdG1hcChzdHJlYW0pKXsNCiAgIHVzaW5nKHZhciBjbGlwPW5ldyBHcmFwaGljc1BhdGgoKSl7DQogICAgY2xpcC5BZGRBcmMoNTIxLDM1LDQ0LDQ0LDE4MCw5MCk7Y2xpcC5BZGRBcmMoNTczLDM1LDQ0LDQ0LDI3MCw5MCk7Y2xpcC5BZGRBcmMoNTczLDg3LDQ0LDQ0LDAsOTApO2NsaXAuQWRkQXJjKDUyMSw4Nyw0NCw0NCw5MCw5MCk7Y2xpcC5DbG9zZUZpZ3VyZSgpOw0KICAgIGcuU2V0Q2xpcChjbGlwKTtnLkRyYXdJbWFnZShibXAsNTIxLDM1LDk2LDk2KTtnLlJlc2V0Q2xpcCgpOw0KICAgfQ0KICB9DQogIFR4dChnLGhlYWRpbmcsMzIsMTg0LDYwNSw0MCwyNSwiIzI5MTgzOCIsdHJ1ZSk7DQogIFR4dChnLGRldGFpbCwzNCwyMjksNjA1LDQ4LDE1LCIjNTEzRTYyIixmYWxzZSk7DQogIGlmKHBlcmNlbnQ8MClUeHQoZywi7J247Kad7YKkIOuvuO2PrO2VqCAgwrcgIFFSIOqzteycoCDsi5wg7YKkIOyeheugpSAgwrcgIFdpbmRvd3MgMzIgLyA2NOu5hO2KuCIsMzQsMjgxLDU5OSwzMiwxNSwiIzlCMjc3MiIsdHJ1ZSk7DQogIGVsc2V7DQogICBnLkZpbGxSZWN0YW5nbGUoQnJ1c2hlcy5MYXZlbmRlciwzNiwyOTQsNTIwLDkpOw0KICAgdXNpbmcodmFyIGZpbGw9bmV3IExpbmVhckdyYWRpZW50QnJ1c2gobmV3IFJlY3RhbmdsZSgzNiwyOTQsNTIwLDkpLENvbG9yLkJsdWVWaW9sZXQsQ29sb3IuRGVlcFBpbmssMGYpKWcuRmlsbFJlY3RhbmdsZShmaWxsLDM2LDI5NCw1MjAqcGVyY2VudC8xMDAsOSk7DQogICBUeHQoZyxwZXJjZW50KyIlIiw1NjgsMjgxLDgwLDMyLDE2LCIjNzkyQkM1Iix0cnVlKTsNCiAgfQ0KICBUeHQoZywi66y47J2Y64qUIOqwnOuwnOyekCDsnbjsiqTtg4Dqt7jrnqjsnLzroZwgRE0g7KO87IS47JqULiIsMzQsMzQ5LDYwNCwzOCwxNiwiIzY1MjE1NSIsdHJ1ZSk7DQogIGcuRHJhd0xpbmUoUGVucy5MYXZlbmRlciwzNSwzMzUsNjI0LDMzNSk7DQogfQ0KfQ0KDQo='))
[IO.File]::WriteAllBytes("$work/wizard151.cs",[Convert]::FromBase64String('77u/dXNpbmcgU3lzdGVtOw0KdXNpbmcgU3lzdGVtLkRyYXdpbmc7DQp1c2luZyBTeXN0ZW0uRHJhd2luZy5EcmF3aW5nMkQ7DQp1c2luZyBTeXN0ZW0uV2luZG93cy5Gb3JtczsNCmNsYXNzIFdpemFyZDpGb3JtIHsNCiBwdWJsaWMgc3RyaW5nIGhlYWRpbmc9Ik1PTUVOVCBTdHVkaW8g7JeF642w7J207Yq4ICAxLjcuMiIsZGV0YWlsPSLsl4XrjbDsnbTtirgg7KCE7JeQIOyCrOyaqSDspJHsnbgg7JWx7J2EIOuLq+yVhCDso7zshLjsmpQuIjsNCiBwdWJsaWMgaW50IHBlcmNlbnQ9LTE7DQogcHVibGljIGJvb2wgYnVzeT1mYWxzZTsNCiBwdWJsaWMgQnV0dG9uIG5leHQsYmFjazsNCiBwdWJsaWMgV2l6YXJkKCl7DQogIFRleHQ9Ik1PTUVOVCBTdHVkaW8iOyBJY29uPUljb24uRXh0cmFjdEFzc29jaWF0ZWRJY29uKEFwcGxpY2F0aW9uLkV4ZWN1dGFibGVQYXRoKTsNCiAgQXV0b1NjYWxlTW9kZT1BdXRvU2NhbGVNb2RlLk5vbmU7IENsaWVudFNpemU9bmV3IFNpemUoOTk2LDUyOCk7IEZvcm1Cb3JkZXJTdHlsZT1Gb3JtQm9yZGVyU3R5bGUuRml4ZWRTaW5nbGU7DQogIFN0YXJ0UG9zaXRpb249Rm9ybVN0YXJ0UG9zaXRpb24uQ2VudGVyU2NyZWVuOyBNYXhpbWl6ZUJveD1mYWxzZTtEb3VibGVCdWZmZXJlZD10cnVlOw0KICBCYWNrQ29sb3I9Q29sb3IuV2hpdGU7DQogIG5leHQ9TWFrZSgi7JeF642w7J207Yq4Iiw0NzQsMTUwLCIjQzYxNjc0IixDb2xvci5XaGl0ZSxEaWFsb2dSZXN1bHQuT0spOw0KICBiYWNrPU1ha2UoIuy3qOyGjCIsMzcyLDkyLCIjRjRFRkY5IixDb2xvci5Gcm9tQXJnYig2OCw0Niw4OCksRGlhbG9nUmVzdWx0LkNhbmNlbCk7DQogIFByb2ZpbGUoIkdpdEh1YiAgwrcgIGFhcm9ubGVlMDktbWF4IiwiaHR0cHM6Ly9naXRodWIuY29tL2Fhcm9ubGVlMDktbWF4IiwzNzgsIiM2NDMyQkUiKTsNCiAgUHJvZmlsZSgiTWFkZSBieSBAYWFyb25zaGxlZWtyODIyNTk2IiwiaHR0cHM6Ly93d3cuaW5zdGFncmFtLmNvbS9hYXJvbnNobGVla3I4MjI1OTYvIiw0MDYsIiNCNzIxNjciKTsNCiAgUHJvZmlsZSgiQGd3YWNoZW9uMjAyNmhhcHB5ZGF5NiIsImh0dHBzOi8vd3d3Lmluc3RhZ3JhbS5jb20vZ3dhY2hlb24yMDI2aGFwcHlkYXk2LyIsNDM0LCIjODQyNjk1Iik7DQogIFByb2ZpbGUoIkdpdEh1YiDtlITroZzsoJ3tirgg7KCA7J6l7IaMIiwiaHR0cHM6Ly9naXRodWIuY29tL2Fhcm9ubGVlMDktbWF4L01PTUVOVC1TdHVkaW8tVXBkYXRlcyIsNDM1LCIjNjQzMkJFIik7DQogIHZhciBwcm9qZWN0PUNvbnRyb2xzW0NvbnRyb2xzLkNvdW50LTFdO3Byb2plY3QuTGVmdD03MDg7cHJvamVjdC5Ub3A9MzY0O3Byb2plY3QuV2lkdGg9MjY1Ow0KICBBY2NlcHRCdXR0b249bmV4dDsgQ2FuY2VsQnV0dG9uPWJhY2s7DQogIFJlc2l6ZVJlZHJhdz10cnVlOw0KICB2YXIgYXJlYT1TY3JlZW4uUHJpbWFyeVNjcmVlbi5Xb3JraW5nQXJlYTsNCiAgZmxvYXQgc2NhbGU7DQogIHVzaW5nKHZhciBncmFwaGljcz1DcmVhdGVHcmFwaGljcygpKXNjYWxlPWdyYXBoaWNzLkRwaVgvOTZmOw0KICBzY2FsZT1NYXRoLk1pbihzY2FsZSxNYXRoLk1pbigoYXJlYS5XaWR0aC0zMikvOTk2ZiwoYXJlYS5IZWlnaHQtNjQpLzUyOGYpKTsNCiAgQ2xpZW50U2l6ZT1uZXcgU2l6ZSgoaW50KSg5OTYqc2NhbGUpLChpbnQpKDUyOCpzY2FsZSkpO0ZpdCgpO1NpemVDaGFuZ2VkKz0obyxlKT0+Rml0KCk7DQogIEZvcm1DbG9zaW5nKz0obyxlKT0+e2lmKGJ1c3kpZS5DYW5jZWw9dHJ1ZTt9Ow0KIH0NCiBbU3lzdGVtLlJ1bnRpbWUuSW50ZXJvcFNlcnZpY2VzLkRsbEltcG9ydCgidXNlcjMyLmRsbCIpXXB1YmxpYyBzdGF0aWMgZXh0ZXJuIGJvb2wgU2V0UHJvY2Vzc0RQSUF3YXJlKCk7DQogdm9pZCBGaXQoKXsNCiAgZmxvYXQgc3g9Q2xpZW50U2l6ZS5XaWR0aC85OTZmLHN5PUNsaWVudFNpemUuSGVpZ2h0LzUyOGY7DQogIGludFssXSBib3hlcz17ezgxMCw0NTUsMTUwLDQ2fSx7NzA4LDQ1NSw5Miw0Nn0sezM3Miw0MDAsMzE0LDMzfSx7MzcyLDQzNSwzMjMsMzN9LHszNzIsNDcwLDMyMywzM30sezcwOCw0MDAsMjUyLDMzfX07DQogIGZvcihpbnQgaT0wO2k8NjtpKyspew0KICAgQ29udHJvbCBjPUNvbnRyb2xzW2ldOw0KICAgYy5TZXRCb3VuZHMoKGludCkoYm94ZXNbaSwwXSpzeCksKGludCkoYm94ZXNbaSwxXSpzeSksKGludCkoYm94ZXNbaSwyXSpzeCksKGludCkoYm94ZXNbaSwzXSpzeSkpOw0KICAgZmxvYXQgc2l6ZT0oaTwyPzE2OjE1KSpNYXRoLk1pbihzeCxzeSk7DQogICBjLkZvbnQ9bmV3IEZvbnQoIk1hbGd1biBHb3RoaWMiLHNpemUsRm9udFN0eWxlLkJvbGQsR3JhcGhpY3NVbml0LlBpeGVsKTsNCiAgIHdoaWxlKHNpemU+OCAmJiAoVGV4dFJlbmRlcmVyLk1lYXN1cmVUZXh0KGMuVGV4dCxjLkZvbnQpLldpZHRoPmMuV2lkdGgtOHx8VGV4dFJlbmRlcmVyLk1lYXN1cmVUZXh0KGMuVGV4dCxjLkZvbnQpLkhlaWdodD5jLkhlaWdodC0yKSl7DQogICAgc2l6ZS09MC41ZjtjLkZvbnQ9bmV3IEZvbnQoIk1hbGd1biBHb3RoaWMiLHNpemUsRm9udFN0eWxlLkJvbGQsR3JhcGhpY3NVbml0LlBpeGVsKTsNCiAgIH0NCiAgIHZhciBsPWMgYXMgTGlua0xhYmVsO2lmKGwhPW51bGwpe2wuVGV4dEFsaWduPUNvbnRlbnRBbGlnbm1lbnQuTWlkZGxlTGVmdDtsLkF1dG9TaXplPWZhbHNlO2wuVXNlQ29tcGF0aWJsZVRleHRSZW5kZXJpbmc9ZmFsc2U7fQ0KICB9DQogfQ0KIHZvaWQgUHJvZmlsZShzdHJpbmcgY2FwdGlvbixzdHJpbmcgdXJsLGludCB5LHN0cmluZyBjb2xvcil7DQogIHZhciBsaW5rPW5ldyBMaW5rTGFiZWx7VGV4dD1jYXB0aW9uLExlZnQ9MzcyLFRvcD15LFdpZHRoPTMyOCxIZWlnaHQ9MjYsTGlua0NvbG9yPUNvbG9yVHJhbnNsYXRvci5Gcm9tSHRtbChjb2xvciksTGlua0JlaGF2aW9yPUxpbmtCZWhhdmlvci5Ib3ZlclVuZGVybGluZSxGb250PW5ldyBGb250KCJTZWdvZSBVSSIsMTUsRm9udFN0eWxlLkJvbGQsR3JhcGhpY3NVbml0LlBpeGVsKX07DQogIGxpbmsuTGlua0NsaWNrZWQrPShvLGUpPT57dHJ5e1N5c3RlbS5EaWFnbm9zdGljcy5Qcm9jZXNzLlN0YXJ0KG5ldyBTeXN0ZW0uRGlhZ25vc3RpY3MuUHJvY2Vzc1N0YXJ0SW5mbyh1cmwpe1VzZVNoZWxsRXhlY3V0ZT10cnVlfSk7fWNhdGNoe3RyeXtTeXN0ZW0uRGlhZ25vc3RpY3MuUHJvY2Vzcy5TdGFydCgiZXhwbG9yZXIuZXhlIix1cmwpO31jYXRjaHt0cnl7U3lzdGVtLldpbmRvd3MuRm9ybXMuQ2xpcGJvYXJkLlNldFRleHQodXJsKTt9Y2F0Y2h7fSBNZXNzYWdlQm94LlNob3coIlx1QjlDMVx1RDA2Q1x1Qjk3QyBcdUM1RjQgXHVDMjE4IFx1QzVDNlx1QzVCNCBcdUM4RkNcdUMxOENcdUI5N0MgXHVCQ0Y1XHVDMEFDXHVENTg4XHVDMkI1XHVCMkM4XHVCMkU0LlxcbiIrdXJsKTt9fX07DQogIENvbnRyb2xzLkFkZChsaW5rKTsNCiB9DQogQnV0dG9uIE1ha2Uoc3RyaW5nIHMsaW50IHgsaW50IHcsc3RyaW5nIGJnLENvbG9yIGZnLERpYWxvZ1Jlc3VsdCByKXsNCiAgQnV0dG9uIGI9bmV3IEJ1dHRvbntUZXh0PXMsTGVmdD14KzMzNixUb3A9Mzk3LFdpZHRoPXcsSGVpZ2h0PTQ2LEJhY2tDb2xvcj1Db2xvclRyYW5zbGF0b3IuRnJvbUh0bWwoYmcpLEZvcmVDb2xvcj1mZyxGbGF0U3R5bGU9RmxhdFN0eWxlLkZsYXQsRGlhbG9nUmVzdWx0PXIsRm9udD1uZXcgRm9udCgiTWFsZ3VuIEdvdGhpYyIsMTEsRm9udFN0eWxlLkJvbGQpLEN1cnNvcj1DdXJzb3JzLkhhbmR9Ow0KICBiLkZsYXRBcHBlYXJhbmNlLkJvcmRlclNpemU9MDtDb250cm9scy5BZGQoYik7cmV0dXJuIGI7DQogfQ0KIHZvaWQgVHh0KEdyYXBoaWNzIGcsc3RyaW5nIHMsaW50IHgsaW50IHksaW50IHcsaW50IGgsZmxvYXQgc2l6ZSxzdHJpbmcgYyxib29sIGJvbGQpew0KICB1c2luZyhGb250IGY9bmV3IEZvbnQoIk1hbGd1biBHb3RoaWMiLHNpemUsYm9sZD9Gb250U3R5bGUuQm9sZDpGb250U3R5bGUuUmVndWxhcixHcmFwaGljc1VuaXQuUGl4ZWwpKQ0KICB1c2luZyhCcnVzaCBiPW5ldyBTb2xpZEJydXNoKENvbG9yVHJhbnNsYXRvci5Gcm9tSHRtbChjKSkpDQogIHVzaW5nKFN0cmluZ0Zvcm1hdCBmbXQ9bmV3IFN0cmluZ0Zvcm1hdHtUcmltbWluZz1TdHJpbmdUcmltbWluZy5FbGxpcHNpc0NoYXJhY3RlcixMaW5lQWxpZ25tZW50PVN0cmluZ0FsaWdubWVudC5DZW50ZXJ9KQ0KICBnLkRyYXdTdHJpbmcocyxmLGIsbmV3IFJlY3RhbmdsZUYoeCx5LHcsaCksZm10KTsNCiB9DQogcHJvdGVjdGVkIG92ZXJyaWRlIHZvaWQgT25QYWludChQYWludEV2ZW50QXJncyBlKXsNCiAgYmFzZS5PblBhaW50KGUpO0dyYXBoaWNzIGc9ZS5HcmFwaGljcztnLlNtb290aGluZ01vZGU9U21vb3RoaW5nTW9kZS5BbnRpQWxpYXM7Zy5UZXh0UmVuZGVyaW5nSGludD1TeXN0ZW0uRHJhd2luZy5UZXh0LlRleHRSZW5kZXJpbmdIaW50LkFudGlBbGlhc0dyaWRGaXQ7Zy5TY2FsZVRyYW5zZm9ybShDbGllbnRTaXplLldpZHRoLzk5NmYsQ2xpZW50U2l6ZS5IZWlnaHQvNTI4Zik7DQogIHVzaW5nKHZhciBmaWxlPVN5c3RlbS5SZWZsZWN0aW9uLkFzc2VtYmx5LkdldEV4ZWN1dGluZ0Fzc2VtYmx5KCkuR2V0TWFuaWZlc3RSZXNvdXJjZVN0cmVhbSgicG9zdGVyIikpDQogIHVzaW5nKHZhciBhcnQ9bmV3IEJpdG1hcChmaWxlKSl7DQogICBnLkludGVycG9sYXRpb25Nb2RlPUludGVycG9sYXRpb25Nb2RlLkhpZ2hRdWFsaXR5QmljdWJpYzsNCiAgIGcuRmlsbFJlY3RhbmdsZShCcnVzaGVzLldoaXRlU21va2UsMCwwLDMzNiw1MjgpO2cuRHJhd0ltYWdlKGFydCxuZXcgUmVjdGFuZ2xlKDAsMjcsMzM2LDQ3NCkpOw0KICB9DQogIGcuVHJhbnNsYXRlVHJhbnNmb3JtKDMzNiwwKTsNCiAgdmFyIHJlY3Q9bmV3IFJlY3RhbmdsZSgwLDAsNjYwLDE2Nik7DQogIHVzaW5nKHZhciBicnVzaD1uZXcgTGluZWFyR3JhZGllbnRCcnVzaChyZWN0LENvbG9yLlB1cnBsZSxDb2xvci5PcmFuZ2UsMjJmKSl7DQogICBicnVzaC5JbnRlcnBvbGF0aW9uQ29sb3JzPW5ldyBDb2xvckJsZW5ke0NvbG9ycz1uZXdbXXtDb2xvci5Gcm9tQXJnYig3MCw0OSwyMTEpLENvbG9yLkZyb21BcmdiKDE1OCwxNiwxOTgpLENvbG9yLkZyb21BcmdiKDI0NiwxNiwxMDUpLENvbG9yLkZyb21BcmdiKDI1NSwxNjIsMzApfSxQb3NpdGlvbnM9bmV3W117MGYsLjM5ZiwuNzJmLDFmfX07DQogICBnLkZpbGxSZWN0YW5nbGUoYnJ1c2gscmVjdCk7DQogIH0NCiAgdXNpbmcodmFyIHBlbj1uZXcgUGVuKENvbG9yLkZyb21BcmdiKDYwLDI1NSwyNTUsMjU1KSwyKSkNCiAgZm9yKGludCBpPTA7aTw0O2krKylnLkRyYXdFbGxpcHNlKHBlbiw0MzktaSoxNSwtNjEtaSoxNSwyNjAraSozMCwyNjAraSozMCk7DQogIFR4dChnLCJQIEggTyBUIE8gICAgQiBPIE8gVCBIICAgICAvICAgICAwIDQiLDM1LDI2LDM5MCwyMiwxMywiI0ZGRURGRiIsdHJ1ZSk7DQogIFR4dChnLCJNT01FTlQgU3R1ZGlvIiwzMSw0NSw0NzAsNzAsNDgsIiNGRkZGRkYiLHRydWUpOw0KICBUeHQoZywi7Jik64qY7J2YIOyInOqwhOydhCDrhKQg7Lu37JeQIOuLtOyVhOyalC4iLDM2LDExNCw0MjUsMjgsMTYsIiNGRkZGRkYiLGZhbHNlKTsNCiAgdXNpbmcodmFyIHN0cmVhbT1TeXN0ZW0uUmVmbGVjdGlvbi5Bc3NlbWJseS5HZXRFeGVjdXRpbmdBc3NlbWJseSgpLkdldE1hbmlmZXN0UmVzb3VyY2VTdHJlYW0oImxvZ28iKSkNCiAgDQogIHVzaW5nKHZhciBibXA9bmV3IEJpdG1hcChzdHJlYW0pKXsNCiAgIHVzaW5nKHZhciBjbGlwPW5ldyBHcmFwaGljc1BhdGgoKSl7DQogICAgY2xpcC5BZGRBcmMoNTIxLDM1LDQ0LDQ0LDE4MCw5MCk7Y2xpcC5BZGRBcmMoNTczLDM1LDQ0LDQ0LDI3MCw5MCk7Y2xpcC5BZGRBcmMoNTczLDg3LDQ0LDQ0LDAsOTApO2NsaXAuQWRkQXJjKDUyMSw4Nyw0NCw0NCw5MCw5MCk7Y2xpcC5DbG9zZUZpZ3VyZSgpOw0KICAgIGcuU2V0Q2xpcChjbGlwKTtnLkRyYXdJbWFnZShibXAsNTIxLDM1LDk2LDk2KTtnLlJlc2V0Q2xpcCgpOw0KICAgfQ0KICB9DQogIFR4dChnLGhlYWRpbmcsMzIsMTg0LDYwNSw0MCwyNSwiIzI5MTgzOCIsdHJ1ZSk7DQogIFR4dChnLGRldGFpbCwzNCwyMjksNjA1LDQ4LDE1LCIjNTEzRTYyIixmYWxzZSk7DQogIGlmKHBlcmNlbnQ8MClUeHQoZywi7J2M7JWFIOuwjyDquLDsobQg7J247Kad7YKkIOycoOyngCAgwrcgIFdpbmRvd3MgMzIgLyA2NOu5hO2KuCIsMzQsMjgxLDU5OSwzMiwxNSwiIzlCMjc3MiIsdHJ1ZSk7DQogIGVsc2V7DQogICBnLkZpbGxSZWN0YW5nbGUoQnJ1c2hlcy5MYXZlbmRlciwzNiwyOTQsNTIwLDkpOw0KICAgdXNpbmcodmFyIGZpbGw9bmV3IExpbmVhckdyYWRpZW50QnJ1c2gobmV3IFJlY3RhbmdsZSgzNiwyOTQsNTIwLDkpLENvbG9yLkJsdWVWaW9sZXQsQ29sb3IuRGVlcFBpbmssMGYpKWcuRmlsbFJlY3RhbmdsZShmaWxsLDM2LDI5NCw1MjAqcGVyY2VudC8xMDAsOSk7DQogICBUeHQoZyxwZXJjZW50KyIlIiw1NjgsMjgxLDgwLDMyLDE2LCIjNzkyQkM1Iix0cnVlKTsNCiAgfQ0KICBUeHQoZywi66y47J2Y64qUIOqwnOuwnOyekCDsnbjsiqTtg4Dqt7jrnqjsnLzroZwgRE0g7KO87IS47JqULiIsMzQsMzQ5LDYwNCwzOCwxNiwiIzY1MjE1NSIsdHJ1ZSk7DQogIGcuRHJhd0xpbmUoUGVucy5MYXZlbmRlciwzNSwzMzUsNjI0LDMzNSk7DQogfQ0KfQ0KDQo='))
foreach($p in 'public.ps1','fullauto.ps1','fullauto.cs','wizard151.cs','publicwiz.cs'){
 $s=[IO.File]::ReadAllText("$work\$p").Replace('..\outputs\Public\','').Replace('1.6.0',$ver).Replace('1.7.2',$ver).Replace('1.7.3',$ver).Replace('1.5.1',$ver)
 [IO.File]::WriteAllText("$work\$p",$s,[Text.UTF8Encoding]::new($true))
}
foreach($wizardFile in 'wizard151.cs','publicwiz.cs'){
 $wizardPath=Join-Path $work $wizardFile
 $wizard=[IO.File]::ReadAllText($wizardPath)
 $oldScale='float sx=ClientSize.Width/996f,sy=ClientSize.Height/528f;'
 $newScale='float sx=Math.Max(0.05f,ClientSize.Width/996f),sy=Math.Max(0.05f,ClientSize.Height/528f);'
 $oldSize='float size=(i<2?16:15)*Math.Min(sx,sy);'
 $newSize='float size=Math.Max(8f,(i<2?16:15)*Math.Min(sx,sy));'
 if(!$wizard.Contains($oldScale) -or !$wizard.Contains($oldSize)){throw "Wizard font-scaling patch point missing: $wizardFile"}
 $wizard=$wizard.Replace($oldScale,$newScale).Replace($oldSize,$newSize)
 [IO.File]::WriteAllText($wizardPath,$wizard,[Text.UTF8Encoding]::new($true))
}
$csPath=Join-Path $work 'fullauto.cs'
$cs=[IO.File]::ReadAllText($csPath)
$begin=$cs.IndexOf(' if(auto)System.Threading.Thread.Sleep(1600);foreach')
$end=$cs.IndexOf(' string stage=',$begin)
if($begin -lt 0 -or $end -lt 0){throw 'Updater process wait patch point missing'}
$wait=@'
 var deadline=DateTime.UtcNow.AddSeconds(auto?90:0);
 while(true){
  bool running=false;
  foreach(string n in new[]{"python","pythonw"})foreach(var proc in Process.GetProcessesByName(n)){
   using(proc){string file=null;try{file=proc.MainModule.FileName;}catch{}
    if(file!=null&&String.Equals(Path.GetDirectoryName(file),dir,StringComparison.OrdinalIgnoreCase))running=true;}
  }
  if(!running)break;
  if(DateTime.UtcNow>=deadline)throw new Exception("앱을 먼저 종료해 주세요.");
  progress(1,"앱 종료를 기다리고 있어요.");System.Threading.Thread.Sleep(300);
 }
'@
$cs=$cs.Substring(0,$begin)+$wait+"`r`n"+$cs.Substring($end)
[IO.File]::WriteAllText($csPath,$cs,[Text.UTF8Encoding]::new($true))
& .\public.ps1
& .\fullauto.ps1
foreach($n in "MOMENT_Update_$ver.exe","MOMENT_Setup_$ver.exe"){
 $asm=[Reflection.Assembly]::Load([IO.File]::ReadAllBytes("$work\$n"))
 if($asm.GetManifestResourceNames() -contains 'secret'){throw 'Private payload'}
 foreach($bit in 32,64){
  $stream=$asm.GetManifestResourceStream("app$bit")
  $sha=[Security.Cryptography.SHA256]::Create()
  $sum=[BitConverter]::ToString($sha.ComputeHash($stream)).Replace('-','')
  $stream.Dispose();$sha.Dispose()
  if($sum -ne (Get-FileHash "frames$bit.zip").Hash){throw 'Package mismatch'}
 }
 Copy-Item $n daily
}
Get-ChildItem daily/*.exe | ForEach-Object { "$((Get-FileHash $_.FullName).Hash)  $($_.Name)" } | Set-Content daily/SHA256SUMS.txt -Encoding ascii
Set-Location $root
