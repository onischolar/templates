#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={

  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(v)=v not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let priv(k)=if named{g(k)}else{""}
  let a=if named and meta.authors.len()>0{meta.authors.first().name}else{""}
  let author=if named and has(priv("cover_author")){priv("cover_author")}else{a}
  let doctor=g("degree",d:"master")=="doctor"
  let deg=if doctor{[Doktora Tezi]}else{[Yüksek Lisans Tezi]}
  let upperdeg=if doctor{[DOKTORA TEZİ]}else{[YÜKSEK LİSANS TEZİ]}
  let dep=g("department")
  let adv=priv("advisor")
  let co=priv("coadvisor")
  let date=g("date")
  let jury=priv("jury").split(";").map(str.trim).filter(has)
  let up(v)=upper(v.replace("i","İ").replace("ı","I"))
  let next()=pagebreak(weak:true)
  let lead=8.7pt
  let single=1.8pt
  let tr=meta.lang_code=="tr"
  let foot(style)=context align(center,counter(page).display(style))
  set document(title:meta.title,author:if has(a){(a,)}else{()})
  show: oni-academic-defaults.with(continued:(none,"(Devam)","(Devam)"),repeat-caption:true)
  show: oni-figures
  set page(paper:"a4",margin:(left:35mm,right:25mm,top:35mm,bottom:25mm),numbering:none)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,top-edge:12pt,bottom-edge:0pt,hyphenate:false)
  set par(first-line-indent:0pt,leading:single,spacing:single,justify:false)
  let row(v)=if has(v){v;parbreak()}
  let front(t,outlined:true,left:false)={
    show heading:set text(size:12pt,top-edge:12pt,weight:"bold")
    show heading:set block(width:100%,sticky:true,above:0pt,below:12pt)
    show heading.where(level:1):it=>align(if left{start}else{center},it.body)
    heading(level:1,numbering:none,outlined:outlined,t)
  }

  let mode=g("export_mode",d:"deposit")
  let cover()=align(center,{
    image("assets/emblem.png",width:30mm,height:30mm,fit:"contain",alt:"Tokat Gaziosmanpaşa Üniversitesi")
    v(3pt)
    set par(leading:lead,spacing:11.7pt)
    strong[T.C. \ TOKAT GAZİOSMANPAŞA ÜNİVERSİTESİ \ LİSANSÜSTÜ EĞİTİM ENSTİTÜSÜ]
    if has(dep){parbreak();strong([#up(dep) ANABİLİM DALI])}
    if has(g("program")){parbreak();strong(up(g("program")))}
    v(1fr)
    text(size:14pt,top-edge:14pt,weight:"bold",up(meta.title))
    v(1fr)
    row(strong(upperdeg))
    row(if has(author){strong(author)}else{none})
    if has(adv){row(strong([Birinci Danışman: #adv]))}
    if has(co){row(strong([İkinci Danışman: #co]))}
    v(1fr)
    strong(if has(date){[TOKAT- #date]}else{[TOKAT]})
  })
  cover()
  if mode!="outer-cover"{
    next()
    if named and has(priv("funding")){
      v(1fr)
      align(center,[Bu tez çalışması #priv("funding") tarafından #if has(priv("funding_number")){[#priv("funding_number") numaralı proje kapsamında]} desteklenmiştir.])
      next()
    }
    counter(page).update(1)
    set page(numbering:"i",footer:foot("i"),footer-descent:1mm)
    if named and (has(author) or has(s("declaration"))){
      front([ETİK SÖZLEŞME])
      set par(leading:lead,spacing:20.7pt,justify:true)
      [Tokat Gaziosmanpaşa Üniversitesi Lisansüstü Eğitim Enstitüsü tez yazım kılavuzuna göre, #adv danışmanlığında hazırlamış olduğum “#meta.title” adlı #deg bilimsel etik değerlere ve kurallara uygun, özgün bir çalışma olduğunu, aksinin tespit edilmesi halinde her türlü yasal yaptırımı kabul edeceğimi beyan ederim.]
      if has(s("declaration")){parbreak();s("declaration")}
      v(14mm)
      align(right,[#priv("defense_date") \ #author \ Tez Yazarı (İmza)])
      next()
    }
    if named and (has(author) or has(s("approval"))){
      set page(margin:(left:35mm,right:25mm,y:40mm),footer:none)
      front([JÜRİ KABUL VE ONAY])
      set par(leading:single,spacing:6pt,justify:true)
      [#strong(author) tarafından hazırlanan “#strong(meta.title)” adlı tez çalışmasının savunma sınavı #priv("defense_date") tarihinde yapılmış olup aşağıda verilen Jüri tarafından #if has(priv("decision")){[#priv("decision") ile]} Tokat Gaziosmanpaşa Üniversitesi Lisansüstü Eğitim Enstitüsü #dep Anabilim Dalında #deg olarak kabul edilmiştir.]
      if has(s("approval")){parbreak();s("approval")}
      grid(columns:(1fr,40mm),align:left+top,strong[Jüri Üyeleri (Unvanı, Adı Soyadı)],strong[İmzası])
      let sig(role,name)=if has(name){v(7mm);grid(columns:(1fr,40mm),align:left+bottom,[#role #name],line(length:40mm))}
      sig([Üye (Danışman):],adv)
      sig([Üye (Başkan):],priv("jury_chair"))
      for j in jury{sig([Üye:],j)}
      if has(co){sig([İkinci Danışman:],co)}
      v(1fr)
      align(center,strong[ONAY])
      v(14mm)
      align(right,[#priv("defense_date") \ #priv("director") \ Lisansüstü Eğitim Enstitüsü Müdürü])
      next()
    }
    set page(margin:(left:35mm,right:25mm,top:35mm,bottom:25mm),footer:foot("i"))
    if named and (has(s("preface")) or has(s("acknowledgements")) or has(priv("funding"))){
      front([ÖNSÖZ / TEŞEKKÜR])
      s("preface")
      if has(s("acknowledgements")){parbreak();s("acknowledgements")}
      if has(priv("funding")){parbreak();[#priv("funding") #priv("funding_number")]}
      next()
    }
    if named and has(s("dedication")){front([İTHAF]);v(1fr);align(center,s("dedication"));v(1fr);next()}

  let main=s("abstract")
  let local=s("abstract-tr")
  let eng=s("abstract-en")
  let abs-tr=if tr and has(main){if has(local) and local!=main{main+parbreak()+local}else{main}}else{local}
  let abs-en=if not tr and has(main){if has(eng) and eng!=main{main+parbreak()+eng}else{main}}else{eng}
  let abstract(c,ist)=if has(c){
    set text(lang:if ist{"tr"}else{"en"})
    front(if ist{[ÖZET]}else{[ABSTRACT]})
    align(center,{
      let ti=if ist==tr{meta.title}else{g("title_other")}
      if has(ti){row(strong(if ist{up(ti)}else{upper(ti)}))}
      row(author)
      let dp=if ist==tr{dep}else{g("department_other")}
      row([#if ist{deg}else if doctor{[PhD Dissertation]}else{[MSc Thesis]} #if has(dp){[, #dp]}])
      if has(adv){row([#if ist{[Tez Danışmanı:]}else{[Thesis Advisor:]} #adv])}
      if has(co){row([#if ist{[İkinci Danışman:]}else{[Co-supervisor:]} #co])}
      let dt=if ist==tr{date}else{g("date_other")}
      if has(dt) or has(g("page_count")){row([#dt #if has(g("page_count")){[, #g("page_count") #if ist{[sayfa]}else{[pages]}]}])}
    })
    v(12pt)
    set par(justify:true,leading:single,spacing:7.8pt,first-line-indent:0pt)
    c
    let k=if ist==tr{g("keywords_list",d:()).join(", ")}else{g("keywords_other")}
    if has(k){parbreak();[#strong(if ist{[Anahtar Kelimeler:]}else{[Keywords:]}) #k]}
    
    next()
  }
  if tr{abstract(abs-tr,true);abstract(abs-en,false)}else{abstract(abs-en,false);abstract(abs-tr,true)}
  if has(s("body")){
    front([İÇİNDEKİLER])
    align(right,underline[Sayfa]);v(12pt)
    set par(leading:lead,spacing:lead)
    show outline.entry.where(level:1):set text(weight:"bold")
    show outline.entry.where(level:1):it=>context {
      let el=it.element
      let loc=el.location()
      if el.numbering!=none and el.supplement==[Ek]{
        link(loc,it.indented([Ek #numbering("1",counter(heading).at(loc).first()).],[#it.body() #box(width:1fr,repeat[.]) #it.page()]))
      }else{link(loc,it.indented(it.prefix(),[#if el.body.func()==text{up(el.body.text)}else{upper(it.body())} #box(width:1fr,repeat[.]) #it.page()]))}
    }
    outline(title:none,depth:3,indent:8mm)
    next()
  }
  let listing(t,target)=context if query(target).len()>0{front(t);set par(leading:lead,spacing:lead);outline(title:none,target:target);next()}
  listing([ÇİZELGELER LİSTESİ],figure.where(kind:table))
  listing([ŞEKİLLER DİZİNİ],figure.where(kind:image))
  if has(s("symbols")) or has(s("abbreviations")){
    front([KISALTMALAR VE SİMGELER DİZİNİ])
    s("symbols")
    if has(s("abbreviations")){parbreak();s("abbreviations")}
    next()
  }
  counter(page).update(1)
  set page(numbering:"1",footer:foot("1"))
  set par(first-line-indent:0pt,leading:lead,spacing:29.4pt,justify:true)
  set heading(numbering:"1.1",supplement:[Bölüm])
  show heading:set text(size:12pt,top-edge:12pt,weight:"bold")
  show heading:set block(width:100%,sticky:true,above:29.4pt,below:29.4pt)
  show heading:set par(first-line-indent:0pt,leading:single,spacing:single)
  show heading.where(level:1):it=>{
    next()
    counter(figure.where(kind:table)).update(0);counter(figure.where(kind:image)).update(0);counter(math.equation).update(0)
    context [#if it.numbering!=none{counter(heading).display(it.numbering);[ ]} #if it.body.func()==text{up(it.body.text)}else{upper(it.body)}]
  }
  show heading.where(level:4):set heading(numbering:none)
  show heading.where(level:4):set text(weight:"regular")
  show heading.where(level:4):it=>underline(it.body)
  show heading.where(level:5):set heading(numbering:none)
  show heading.where(level:5):set text(weight:"regular",style:"italic")
  show heading.where(level:6):set heading(numbering:none)
  show heading.where(level:6):set text(weight:"regular",style:"italic")
  show heading.where(level:6):it=>underline(it.body)
  set figure(numbering:n=>numbering("1.1",calc.max(counter(heading).get().first(),1),n),gap:13.8pt)
  show figure.where(kind:table):set figure(supplement:[Çizelge])
  show figure.where(kind:image):set figure(supplement:[Şekil])
  show figure:set block(above:12pt,below:12pt)
  show figure.caption:set text(size:12pt,top-edge:12pt)
  show figure.caption:set par(leading:single,spacing:single,first-line-indent:0pt,justify:false)
  show figure.caption:it=>context block(width:100%,sticky:it.kind==table,align(center,[#it.supplement #it.counter.display(it.numbering). #it.body]))
  set table(inset:(x:3pt,y:4pt),align:left+top)
  show table.cell:set text(size:12pt,top-edge:12pt)
  show table.cell:set par(leading:single,spacing:single,first-line-indent:0pt,justify:false)
  set math.equation(numbering:n=>[(#numbering("1.1",calc.max(counter(heading).get().first(),1),n))])
  show math.equation.where(block:true):set align(left)
  show math.equation.where(block:true):set block(above:20.7pt,below:20.7pt)
  set math.equation(number-align:right+horizon)
  show footnote.entry:set text(size:10pt,top-edge:10pt)
  show footnote.entry:set par(leading:1.5pt,spacing:1.5pt,first-line-indent:0pt,justify:true)
  if has(s("introduction")){heading(level:1,[GİRİŞ]);s("introduction")}
  s("body")
  s("figures")
  s("tables")
  if has(s("conclusion")){heading(level:1,[SONUÇ VE ÖNERİLER]);s("conclusion")}
  if has(s("bibliography")) or has(s("bib_manual")){
    next();front([KAYNAKLAR],left:true)
    set par(first-line-indent:0pt,leading:single,spacing:single)
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:single,entry-spacing:single,hanging-indent:12.5mm)}else{s("bib_manual")}
  }
  if has(s("appendix")){
    next()
    front([EKLER],left:true)
    counter(heading).update(0)
    set heading(numbering:"1.1",supplement:[Ek])
    show heading.where(level:1):it=>{
      context if counter(heading).get().first()>1{next()}
      counter(figure.where(kind:table)).update(0);counter(figure.where(kind:image)).update(0)
      context [Ek #counter(heading).display("1"). #it.body]
    }
    set figure(numbering:n=>numbering("1.1",calc.max(counter(heading).get().first(),1),n))
    counter(math.equation).update(0)
    set math.equation(numbering:n=>[(E.#n)])
    s("appendix")
  }
  if named and has(s("ethics-decision")){next();front([ETİK KURUL ONAYI]);s("ethics-decision")}
  if named and has(s("publications")){next();front([TEZDEN ÜRETİLMİŞ ESERLER]);s("publications")}
  if named and has(s("vita")){next();front([ÖZGEÇMİŞ]);s("vita")}
  }
}
