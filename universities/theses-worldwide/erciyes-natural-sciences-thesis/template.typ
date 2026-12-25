#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let value(k,d:"")={let v=meta.at(k,default:d);if v==none{d}else{str(v)}}
  let get(k)=slots.at(k,default:none)
  let present(k)=get(k) not in (none,[])
  let show-name=not meta.is_blind
  let author=if show-name{meta.authors.map(a=>a.name).join(", ")}else{""}
  let doctoral=value("degree_type",d:"master")=="doctor"
  let degree=if doctoral{[Doktora Tezi]}else{[Yüksek Lisans Tezi]}
  let sans=value("body_font",d:"serif")=="sans"
  let font-size=if sans{11pt}else{12pt}
  let pitch=font-size*1.725
  let leading=pitch - font-size
  let upper-tr(s)=upper(s.replace("i","İ").replace("ı","I"))
  let flatten(c)=if c.has("text"){c.text}else if c.has("children"){c.children.map(flatten).join()}else{""}
  let named(s)=if show-name{s}else{""}
  let next()=pagebreak(weak:true)
  set document(title:meta.title,author:if show-name{meta.authors.map(a=>a.name)}else{()})
  set page(paper:"a4",margin:(left:4cm,right:2cm,top:3.5cm,bottom:2cm),numbering:none)
  set text(font:if sans{("Arial",)+latin-sans}else{latin-serif},size:font-size,lang:"tr",region:"TR",fill:black,top-edge:1em,bottom-edge:0pt)
  set par(justify:true,first-line-indent:0pt,leading:leading,spacing:leading+pitch)
  show link:set text(fill:black)
  let line-centre(c,sz:16pt,bold:true)=block(width:100%,above:0pt,below:0pt,{
    set par(first-line-indent:0pt,justify:false,leading:2pt,spacing:2pt)
    align(center,text(size:sz,weight:if bold{"bold"}else{"regular"},c))
  })
  let cover(inner:false)={
    line-centre([T.C.])
    line-centre([ERCİYES ÜNİVERSİTESİ])
    line-centre([FEN BİLİMLERİ ENSTİTÜSÜ])
    line-centre([#upper-tr(value("department")) ANABİLİM DALI],sz:14pt)
    v(1fr)
    line-centre(upper-tr(meta.title))
    if inner{line-centre([(#degree)],sz:14pt)}
    v(1fr)
    line-centre([Hazırlayan])
    line-centre(author)
    v(1fr)
    line-centre([Danışman])
    line-centre(named(value("advisor")))
    if value("coadvisor")!="" and show-name{
      v(18pt)
      line-centre([İkinci Danışman])
      line-centre(value("coadvisor"))
    }
    v(1fr)
    if inner{if show-name and value("funding")!=""{line-centre(value("funding"),sz:12pt)}}else{line-centre(degree)}
    if value("volume")!=""{line-centre([Cilt #value("volume")])}
    v(1fr)
    line-centre([#value("month") #value("year")])
    line-centre([KAYSERİ])
  }
  cover()
  pagebreak()
  pagebreak()
  cover(inner:true)
  next()
  let invisible-title(t)={
    show heading:h=>v(0pt)
    heading(numbering:none,level:1,t)
  }
  let title(t,outlined:true)={
    show heading:set block(above:0pt,below:leading+pitch,sticky:true)
    align(center,heading(level:1,numbering:none,outlined:outlined,text(size:font-size+2pt,weight:"bold",t)))
  }
  counter(page).update(2)
  set page(numbering:"i",number-align:top+right)
  title([BİLİMSEL ETİĞE UYGUNLUK])
  v(20pt)
  if show-name{
    if present("declaration"){get("declaration")}else{
      [Bu çalışmadaki tüm bilgilerin, akademik ve etik kurallara uygun bir şekilde elde edildiğini beyan ederim. Aynı zamanda bu kural ve davranışların gerektirdiği gibi, bu çalışmanın özünde olmayan tüm materyal ve sonuçları tam olarak aktardığımı ve referans gösterdiğimi belirtirim.]
    }
    v(40pt)
    [#author#linebreak() İmza]
  }else{[Bu çalışmadaki tüm bilgilerin, akademik ve etik kurallara uygun bir şekilde elde edildiğini beyan ederim.]}
  next()
  invisible-title([KILAVUZA UYGUNLUK])
  if show-name{
    [“#meta.title” adlı #degree, Erciyes Üniversitesi Fen Bilimleri Enstitüsü Lisansüstü Tez Yazım Kılavuzuna uygun olarak hazırlanmıştır.]
    v(80pt)
    grid(columns:(1fr,1fr),align:(left+top,right+top),[ *Hazırlayan* #linebreak() #author#linebreak() İmza],[*Danışman* #linebreak() #value("advisor")#linebreak() İmza])
    v(1fr)
    line-centre([#value("department") ABD Başkanı],sz:12pt)
    line-centre(value("department_chair"),sz:12pt,bold:false)
    line-centre([İmza],sz:12pt,bold:false)
    v(150pt)
  }else{[“#meta.title” adlı #degree, Erciyes Üniversitesi Fen Bilimleri Enstitüsü Lisansüstü Tez Yazım Kılavuzuna uygun olarak hazırlanmıştır.]}
  next()
  invisible-title([KABUL VE ONAY])
  if show-name{
    [#value("advisor") danışmanlığında #author tarafından hazırlanan “#meta.title” adlı bu çalışma, jürimiz tarafından Erciyes Üniversitesi Fen Bilimleri Enstitüsü #value("department") Ana Bilim Dalında #degree olarak kabul edilmiştir.]
    v(24pt)
    align(right,value("defense_date"))
    v(1fr)
    [*JÜRİ:*]
    let members=(value("advisor"),)+value("committee").split("\n").filter(x=>x!="")
    let rows=calc.max(if doctoral{5}else{3},members.len())
    grid(columns:(auto,auto,1fr,38mm),row-gutter:10pt,column-gutter:7pt,align:left+top,
      ..range(rows).map(i=>(if i==0{[Danışman]}else{[Üye]},[:],members.at(i,default:""),line(length:32mm,stroke:(paint:black,thickness:.4pt,dash:"dotted")))).flatten())
    v(1fr)
    [*ONAY:*]
    linebreak()
    [Bu tezin kabulü Enstitü Yönetim Kurulunun #value("decision_date") tarih ve #value("decision_number") sayılı kararı ile onaylanmıştır.]
    v(24pt)
    align(right,block(width:50mm,align(center,[#value("director")#linebreak() Enstitü Müdürü])))
  }else{[“#meta.title” adlı çalışma, Erciyes Üniversitesi Fen Bilimleri Enstitüsü #value("department") Ana Bilim Dalında #degree olarak sunulmuştur.]}
  next()
  if show-name and present("acknowledgements"){
    title([TEŞEKKÜR])
    get("acknowledgements")
    align(right,[#author#linebreak() #value("month") #value("year"), KAYSERİ])
    next()
  }
  let summary(en:false)={
    let tl=if en{value("title_en",d:meta.title)}else{meta.title}
    line-centre(if en{upper(tl)}else{upper-tr(tl)},sz:font-size)
    v(16pt)
    line-centre(author,sz:font-size)
    v(12pt)
    line-centre(if en{[Erciyes University, Graduate School of Natural and Applied Sciences]}else{[Erciyes Üniversitesi, Fen Bilimleri Enstitüsü]},sz:font-size)
    line-centre(if en{value("department_en")}else{value("department")},sz:font-size)
    line-centre(if en{[ #if doctoral{[Ph.D. Thesis]}else{[Master’s Thesis]}, #value("month_en") #value("year") ]}else{[#degree, #value("month") #value("year")]},sz:font-size)
    line-centre(if en{[Supervisor: #named(value("advisor_en",d:value("advisor")))]}else{[Danışman: #named(value("advisor"))]},sz:font-size)
    v(24pt)
    title(if en{[ABSTRACT]}else{[ÖZET]})
    if present(if en{"abstract-en"}else{"abstract"}){get(if en{"abstract-en"}else{"abstract"})}
    let keys=if en{meta.keywords_en_list}else{meta.keywords_list}
    if keys.len()>0{parbreak();[#strong(if en{[Keywords:]}else{[Anahtar Kelimeler:]}) #keys.join(", ")]}
  }
  summary()
  if present("abstract-en") or value("title_en")!=""{next();{set text(lang:"en");summary(en:true)}}
  next()
  title([İÇİNDEKİLER])
  line-centre(upper-tr(meta.title),sz:font-size)
  v(20pt)
  let heading-counter=counter(heading)
  let is-intro(h)=upper-tr(flatten(h)) in ("GİRİŞ","INTRODUCTİON")
  {
    set par(first-line-indent:0pt,justify:false,leading:1.8pt,spacing:1.8pt)
    show outline.entry:e=>link(e.element.location(),block(width:100%,above:0pt,below:3pt,inset:(left:(e.level - 1)*4mm),{
      let h=e.element
      if h.func()==heading and h.numbering!=none and e.level==1 and not is-intro(h.body){
        line-centre([#heading-counter.at(h.location()).first(). BÖLÜM],sz:font-size)
        grid(columns:(1fr,25pt),align:(center+top,right+top),text(weight:"bold",upper-tr(flatten(h.body))),e.page())
      }else{
        let pref=if h.func()==heading and h.numbering!=none and not is-intro(h.body) and heading-counter.at(h.location()).first()>0{e.prefix()}else{[]}
        [#pref #e.body() #box(width:1fr,repeat[.]) #e.page()]
      }
    }))
    outline(title:none,depth:4)
  }
  if present("abbreviations") or present("symbols"){
    next()
    title([KISALTMALAR VE SİMGELER])
    if present("abbreviations"){get("abbreviations")}
    if present("symbols"){get("symbols")}
  }
  context{
    if query(figure.where(kind:table,outlined:true)).len()>0{next();title([TABLOLAR LİSTESİ]);outline(title:none,target:figure.where(kind:table))}
    if query(figure.where(kind:image,outlined:true)).len()>0{next();title([ŞEKİLLER LİSTESİ]);outline(title:none,target:figure.where(kind:image))}
  }
  next()
  counter(page).update(1)
  set page(numbering:"1",header:context{
    if not query(<eru-chapter>).any(x=>x.location().page()==here().page()){align(right,counter(page).display("1"))}
  },footer:none)
  heading-counter.update(0)
  let numbering-body=n=>[#heading-counter.get().first().#n]
  set figure(numbering:numbering-body,gap:6pt)
  show figure.where(kind:table):set figure(supplement:[Tablo])
  show figure.where(kind:image):set figure(supplement:[Şekil])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:c=>block(width:100%,sticky:c.kind==table,{
    set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt,justify:false)
    align(center,[#emph[#c.supplement #c.counter.display(c.numbering).] #c.body])
  })
  show figure:set block(above:2*pitch,below:2*pitch)
  set table(align:left+top,inset:3pt)
  show table.cell:set par(first-line-indent:0pt,justify:false,leading:1.8pt,spacing:1.8pt)
  set math.equation(numbering:n=>[(#heading-counter.get().first().#n)],supplement:[Denklem])
  // Academic notes use a page-local series of stars; evaluate at the numbered note's actual location.
  let fn-star(n)=context{
    let fs=query(footnote)
    let pos=fs.at(n - 1,default:none)
    if pos==none{"*"}else{
      let p=pos.location().page()
      let count=fs.slice(0,n).filter(f=>f.location().page()==p).len()
      str("*")*count
    }
  }
  set footnote(numbering:fn-star)
  show footnote:set super(typographic:false,baseline:0pt,size:1em)
  show footnote.entry:set super(typographic:false,baseline:0pt,size:1em)
  show footnote.entry:e=>{show super:x=>x+h(.5em);e}
  show footnote.entry:set text(size:font-size - 2pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt)
  let reset-objects()={
    counter(figure.where(kind:table)).update(0)
    counter(figure.where(kind:image)).update(0)
    counter(math.equation).update(0)
  }
  {
    set heading(numbering:"1.1.")
    show heading:set text(size:font-size,weight:"bold")
    show heading:h=>{
      let n=heading-counter.at(h.location())
      if h.level==1{
        next()
        [#metadata(none)<eru-chapter>]
        reset-objects()
        if is-intro(h.body){heading-counter.update(0)}
        v(3.5cm)
        if is-intro(h.body){line-centre([GİRİŞ],sz:font-size+2pt)}
        else{
          line-centre([#n.first(). BÖLÜM],sz:font-size+2pt)
          v(12pt)
          line-centre(upper-tr(flatten(h.body)),sz:font-size+2pt)
        }
        v(pitch)
      }else{
        block(width:100%,above:1.5*pitch,below:pitch,sticky:true,{
          set par(first-line-indent:0pt,justify:false)
          strong([#if n.first()>0{numbering("1.1.",..n)} #h.body])
        })
      }
    }
    get("body")
  }
  if present("bibliography") or present("bib_manual"){
    next()
    title([KAYNAKLAR])
    if present("bibliography"){render-bib(get("bibliography"),size:font-size,leading:leading,entry-spacing:leading,hanging-indent:1cm)}else{get("bib_manual")}
  }
  if present("appendix"){
    next()
    title([EKLER])
    heading-counter.update(0)
    let app=counter("eru-appendix")
    set heading(numbering:"1",outlined:false)
    set figure(numbering:n=>[EK #app.get().first().#n])
    set math.equation(numbering:n=>[(EK #app.get().first().#n)])
    show heading.where(level:1):h=>{
      app.step()
      reset-objects()
      context block(width:100%,above:12pt,below:12pt,sticky:true,[#strong[EK #app.display(). #h.body]])
    }
    get("appendix")
  }
  if show-name and (present("vita") or present("cv")){
    next()
    title([ÖZGEÇMİŞ])
    if present("vita"){get("vita")}else{get("cv")}
  }
}
