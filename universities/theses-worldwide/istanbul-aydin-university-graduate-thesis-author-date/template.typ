#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let pv(k)=if named{g(k)}else{""}
  let author=if named and meta.authors.len()>0{meta.authors.first().name}else{""}
  let deg=if g("degree",d:"master")=="doctor"{[DOKTORA TEZİ]}else if g("degree")=="art"{[SANATTA YETERLİK TEZİ]}else{[YÜKSEK LİSANS TEZİ]}
  let jury=pv("jury").split(";").map(str.trim).filter(has)
  let up(v)=upper(v.replace("i","İ").replace("ı","I"))
  let printing=g("print_mode",d:"electronic")=="print"
  let lead=8.7pt
  let single=1.8pt
  let next()=pagebreak(weak:true)
  let footer(n)=context align(right,text(size:12pt,counter(page).display(n)))
  set document(title:meta.title,author:if has(author){(author,)}else{()})
  show: oni-academic-defaults.with(continued:(none,[(devam)],[(devam)]),repeat-caption:true)
  show: oni-figures
  set page(paper:"a4",margin:(left:40mm,right:25mm,y:25mm),numbering:none)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:"tr",top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(leading:lead,spacing:lead+6pt,first-line-indent:(amount:1cm,all:true),justify:true)
  let row(x)=if has(x){x;parbreak()}
  let cover(inner:false)={
    set par(first-line-indent:0pt,leading:2pt,spacing:2pt,justify:false)
    set page(margin:(x:25mm,y:25mm))
    set text(size:14pt,weight:"bold")
    grid(columns:(1fr,),rows:(70mm,55mm,10mm,10mm,30mm,10mm,20mm,30mm,10mm),align:center+top,row-gutter:0pt,
      {v(5mm);[T.C. \ İSTANBUL AYDIN ÜNİVERSİTESİ \ LİSANSÜSTÜ EĞİTİM ENSTİTÜSÜ];v(5mm);image("assets/university-logo.png",width:28mm,alt:"İstanbul Aydın Üniversitesi logosu")},
      text(size:18pt,top-edge:1em,up(meta.title)),
      deg,
      author,
      if inner and has(pv("student_id")){[(#pv("student_id"))]}else{[]},
      if has(g("department")){[#g("department") Ana Bilim Dalı]}else{[]},
      if has(g("program")){[#g("program") Programı]}else{[]},
      if inner{if has(pv("advisor")){row([Tez Danışmanı: #pv("advisor")])};if has(pv("coadvisor")){row([Eş Danışman: #pv("coadvisor")])}}else{[]},
      g("month_year"),
    )
  }
  let substantive=has(author) or ("body","abstract","abstract-en","appendix","bibliography","bib_manual","cv").any(k=>has(s(k)))
  if printing and substantive{cover();pagebreak();pagebreak()}
  cover(inner:true)
  next()
  counter(page).update(1)
  if named and (has(author) or has(pv("advisor")) or has(s("approval"))){
    set par(first-line-indent:1cm,leading:lead,spacing:6pt,justify:true)
    [İAÜ, Lisansüstü Eğitim Enstitüsü’nün #pv("student_id") numaralı #if g("degree",d:"master")=="master"{[Yüksek Lisans]}else{[Doktora]} Öğrencisi #author, ilgili yönetmeliklerin belirlediği gerekli tüm şartları yerine getirdikten sonra hazırladığı “#meta.title” başlıklı tezini aşağıda imzaları olan jüri önünde başarı ile sunmuştur.]
    if has(s("approval")){parbreak();s("approval")}
    let sig(role,n,org)=if has(n){
      v(8mm)
      grid(columns:(35mm,1fr,32mm),column-gutter:3mm,align:(left+top,left+top,left+bottom),role,[#n#if has(org){linebreak();org}],line(length:32mm,stroke:.5pt))
    }
    sig([Tez Danışmanı:],pv("advisor"),pv("advisor_affiliation"))
    sig([Eş Danışman:],pv("coadvisor"),pv("coadvisor_affiliation"))
    for (i,j) in jury.enumerate(){
      let q=j.split("|").map(str.trim)
      sig(if i==0{[Jüri Üyeleri:]}else{[]},q.first(),q.slice(1).join(", "))
    }
    v(9mm)
    if has(pv("delivery_date")){align(center,[Teslim Tarihi : #pv("delivery_date")])}
    if has(pv("defense_date")){align(center,[Savunma Tarihi : #pv("defense_date")])}
    next()
  }
  set page(numbering:"i",footer:footer("i"))
  let front(title,outlined:true)={
    show heading:set text(size:14pt,weight:"bold")
    show heading:set block(width:100%,above:0pt,below:20.7pt,sticky:true)
    show heading.where(level:1):h=>align(center,h.body)
    heading(numbering:none,outlined:outlined,title)
  }
  if named and (has(author) or has(s("declaration"))){
    front([ONUR SÖZÜ])
    [#deg olarak sunduğum “#meta.title” adlı çalışmanın, tezin proje safhasından sonuçlanmasına kadarki bütün süreçlerde bilimsel ahlak ve geleneklere aykırı düşecek bir yardıma başvurulmaksızın yazıldığını ve yararlandığım eserlerin Kaynakça’da gösterilenlerden oluştuğunu, bunlara atıf yapılarak yararlanılmış olduğunu belirtir ve onurumla beyan ederim. #if has(pv("declaration_date")){[(#pv("declaration_date"))]}]
    if has(s("declaration")){parbreak();s("declaration")}
    v(15mm)
    align(right,[#line(length:45mm) \ Aday / İmza \ #author])
    next()
  }
  if named and (has(s("preface")) or has(s("acknowledgements"))){
    front([ÖNSÖZ])
    if has(s("preface")){s("preface");parbreak()}
    if has(s("acknowledgements")){s("acknowledgements");parbreak()}
    grid(columns:(1fr,1fr),align:(left,right),g("month_year"),author)
    next()
  }
  let abs(t,k,title,keys)=if has(s(k)) or (keys.len()>0){
    align(center,par(justify: false, first-line-indent: 0pt, text(size:14pt,weight:"bold",title)))
    front(t)
    s(k)
    if keys.len()>0{parbreak();block(width:100%,[#strong(if k=="abstract"{[Anahtar Kelimeler:]}else{[Keywords:]}) #keys.join(", ")])}
    next()
  }
  abs([ÖZET],"abstract",up(meta.title),meta.keywords_list)
  abs([ABSTRACT],"abstract-en",g("title_en"),meta.keywords_en_list)
  if substantive{
    front([İÇİNDEKİLER],outlined:false)
    show outline.entry.where(level:1):set text(weight:"bold")
    show outline.entry.where(level:1):e=>{show regex("[iı]"):t=>up(t.text);show text:upper;e}
    outline(title:none,depth:5)
    next()
  }
  for (t,k) in (([KISALTMALAR LİSTESİ],"abbreviations"),([SEMBOLLER LİSTESİ],"symbols")){
    if has(s(k)){front(t);s(k);next()}
  }
  context{
    for (t,k) in (([ŞEKİLLER LİSTESİ],image),([ÇİZELGELER LİSTESİ],table)){
      if query(figure.where(kind:k)).any(f=>f.caption!=none){front(t);outline(title:none,target:figure.where(kind:k));next()}
    }
  }
  counter(page).update(1)
  set page(numbering:"1",footer:footer("1"),binding:left,margin:if g("duplex",d:false){(inside:40mm,outside:25mm,y:25mm)}else{(left:40mm,right:25mm,y:25mm)})
  let patterns=("I.","A.","1.","a.","i.")
  set heading(numbering:(..ns)=>numbering(patterns.at(calc.min(ns.pos().len(),5)-1),ns.pos().last()))
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,sticky:true,above:6pt,below:6pt)
  show heading:set par(first-line-indent:0pt,leading:lead)
  show heading.where(level:1):set text(size:14pt)
  show heading.where(level:1):set block(above:72pt,below:18pt)
  show heading.where(level:1):h=>{show regex("[iı]"):t=>up(t.text);show text:upper;h}
  show heading.where(level:2):set block(above:18pt,below:12pt)
  show heading.where(level:3):set block(above:12pt,below:6pt)
  set figure(gap:6pt,placement:none)
  show figure.where(kind:image):set figure(supplement:[Şekil])
  show figure.where(kind:table):set figure(supplement:[Çizelge])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[ ])
  show figure.caption:set block(width:100%,above:6pt,below:6pt)
  show figure.caption:set par(first-line-indent:0pt,leading:single,spacing:single)
  show figure.caption:set align(left)
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:single,spacing:single)
  set math.equation(numbering:"(1)",number-align:right)
  show math.equation:set block(above:6pt,below:6pt)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:1.5pt,spacing:2pt)
  s("body")
  let entries=slots.at("bib_entries",default:())
  let manual=s("bib_manual")
  if entries.len()>0 or has(manual) or has(s("bibliography")){
    next()
    heading(level:1)[KAYNAKÇA]
    if has(manual){manual;parbreak()}
    let groups=((([KİTAPLAR]),("book",)),(([MAKALELER]),("article-journal","article-magazine","article-newspaper")),(([ANSİKLOPEDİLER]),("entry-encyclopedia","entry-dictionary","chapter")),(([ELEKTRONİK KAYNAKLAR]),("webpage","post-weblog","post")),(([TEZLER]),("thesis",)))
    let used=groups.map(x=>x.last()).flatten()
    for (label,kinds) in groups+((([DİĞER KAYNAKLAR]),entries.map(e=>e.type).filter(t=>t not in used).dedup()),){
      let selected=entries.filter(e=>e.type in kinds)
      if selected.len()>0{
        block(width:100%,above:6pt,below:6pt,sticky:true,strong(label))
        oni-bib-default(mode:"hanging",entries:selected,hanging-indent:1cm,leading:lead,entry-spacing:6pt)
      }
    }
    if entries.len()==0 and not has(manual) and has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:6pt)}
  }
  if has(s("appendix")){
    next()
    heading(numbering:none)[EKLER]
    counter(heading).update(0)
    for c in (counter(figure.where(kind:image)),counter(figure.where(kind:table)),counter(math.equation)){c.update(0)}
    set heading(numbering:"A.1",supplement:[Ek])
    show heading.where(level:1):h=>block(width:100%,above:12pt,below:6pt,sticky:true,strong([Ek #context counter(heading).display(h.numbering): #h.body]))
    set figure(numbering:n=>numbering("A1",calc.max(1,counter(heading).get().first()),n))
    set math.equation(numbering:n=>[(#numbering("A1",calc.max(1,counter(heading).get().first()),n))])
    show heading.where(level:1):h=>{
      for c in (counter(figure.where(kind:image)),counter(figure.where(kind:table)),counter(math.equation)){c.update(0)}
      h
    }
    s("appendix")
  }
  if named and has(s("cv")){next();front([ÖZGEÇMİŞ]);s("cv")}
  if printing and (has(s("body")) or has(s("cv"))){
    set page(numbering:none,footer:none)
    pagebreak()
    block(height:1pt)
  }
}
