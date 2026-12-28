#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults.with(continued:(none,"(devamı)","(devamı)"),repeat-caption:true)
  show: oni-figures
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(v)=v not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let p(k)=if named{g(k)}else{""}
  let up(v)=upper(v.replace("i","İ").replace("ı","I"))
  let hu(v)=if v.func()==text{up(v.text)}else{upper(v)}
  let author=if named and meta.authors.len()>0{meta.authors.first().name}else{""}
  let phd=g("degree",d:"master")=="doctor"
  let health=g("institute",d:"science")=="health"
  let social=g("institute",d:"science")=="social"
  let ins=if health{"Sağlık Bilimleri Enstitüsü"}else if social{"Sosyal Bilimler Enstitüsü"}else{"Fen Bilimleri Enstitüsü"}
  let insen=if health{"Graduate School of Health Sciences"}else if social{"Graduate School of Social Sciences"}else{"Graduate School of Natural and Applied Sciences"}
  let deg=if phd{"Doktora Tezi"}else{"Yüksek Lisans Tezi"}
  let degen=if phd{"Doctoral Thesis"}else{"Master’s Thesis"}
  let year=g("year")
  let advisor=p("advisor")
  let coadvisor=p("coadvisor")
  let voters=p("jury").split(";").map(str.trim).filter(has)
  let next()=pagebreak(weak:true)
  let single=1.8pt
  let lead=8.7pt
  let fs=12pt
  let font=("Times New Roman",)+latin-serif
  let line-if(v)=if has(v){v;parbreak()}
  set document(title:meta.title,author:if named and has(author){(author,)}else{()})
  set text(font:font,size:fs,top-edge:fs,bottom-edge:0pt,lang:"tr",region:"TR")
  set par(first-line-indent:0pt,leading:single,spacing:single,justify:true)
  if g("export_part",d:"thesis")=="spine"{
    let w=if has(g("spine_width")){int(g("spine_width"))*1mm}else{25mm}
    set page(width:w,height:297mm,margin:3mm,fill:if phd{rgb("#142648")}else{rgb("#235C9E")})
    set text(fill:white,weight:"bold")
    align(center+horizon,rotate(-90deg,reflow:true,block(width:275mm,grid(columns:(65mm,1fr,35mm),align:center+horizon,up(author),up(g("programme")),year))))
    return
  }
  let cover()={
    set par(first-line-indent:0pt,leading:single,spacing:single,justify:false)
    set text(weight:"bold")
    align(center,{
      image("assets/logo.png",width:20mm,height:20mm,fit:"contain",alt:"Kırıkkale Üniversitesi")
      v(9mm)
      [T.C. \ KIRIKKALE ÜNİVERSİTESİ \ #up(ins)]
      v(1fr)
      text(size:14pt,top-edge:14pt,up(meta.title))
      v(1fr)
      line-if(up(author))
      if has(g("programme")){line-if([#up(g("programme")) ANABİLİM DALI])}
      v(4mm)
      up(deg)
      v(2fr)
      if has(advisor){[DANIŞMAN \ #advisor]}
      if has(coadvisor){parbreak();coadvisor}
      v(2fr)
      if has(year){[KIRIKKALE – #year]}else{[KIRIKKALE]}
    })
  }
  set page(paper:"a4",margin:(left:40mm,right:25mm,y:25mm),numbering:none)
  cover()
  pagebreak()
  v(0pt)
  pagebreak()
  cover()
  next()
  counter(page).update(1)
  let front(c,listed:true)={
    show heading:set text(size:12pt,top-edge:12pt,weight:"bold")
    show heading:set block(width:100%,sticky:true,above:0pt,below:20pt)
    show heading:set par(first-line-indent:0pt,leading:single,spacing:single)
    show heading.where(level:1):h=>block(width:100%,sticky:true,align(center,h.body))
    heading(level:1,numbering:none,outlined:listed,c)
  }
  let signature(role,name,aff:none,explain:false)=if has(name){
    block(width:100%,breakable:false,above:8pt,below:8pt,{
      [#strong(role): #name]
      if has(aff){parbreak();aff}
      if explain{parbreak();[Bu tezin, kapsam ve nitelik bakımından tez olarak kabul edilebilir olduğunu onaylıyorum.]}
      v(8mm)
      align(right,grid(columns:(auto,43mm),column-gutter:4pt,align:(left+bottom,left+bottom),[İmza:],line(length:43mm,stroke:.5pt)))
    })
  }
  if named and (has(author) or has(advisor) or has(s("approval"))){
    front([KABUL VE ONAY],listed:health)
    [#author tarafından hazırlanan “#up(meta.title)” adlı tez çalışması, aşağıdaki jüri tarafından #if g("vote",d:"unanimous")=="majority"{[OY ÇOKLUĞU]}else{[OY BİRLİĞİ]} ile Kırıkkale Üniversitesi #ins #if has(g("programme")){[#g("programme") Anabilim Dalında ]} #up(deg) olarak kabul edilmiştir.]
    if has(s("approval")){parbreak();s("approval")}
    if health{align(center,strong[JÜRİ ÜYELERİ]);parbreak()}
    signature([Danışman],advisor,aff:p("advisor_affiliation"),explain:true)
    signature([İkinci Danışman],coadvisor,aff:p("coadvisor_affiliation"),explain:true)
    for (i,j) in voters.enumerate(){signature(if i==0{[Başkan]}else{[Üye]},j)}
    if has(p("defense_date")){[Tez Savunma Tarihi: #p("defense_date")];parbreak()}
    if has(p("director")){
      v(7mm)
      [Jüri tarafından kabul edilen bu tezin, tez olarak kabul edilmesi için gerekli şartları taşıdığını onaylıyorum.]
      v(8mm)
      align(center,[#p("director") \ #ins Müdürü \ İmza: #box(line(length:40mm,stroke:.5pt))])
    }
    next()
  }
  let dedication()=if named and has(s("dedication")){v(1fr);align(center,s("dedication"));v(2fr);next()}
  if not health{dedication()}
  if named and (has(s("declaration")) or has(author)){
    front([ETİK BEYANI],listed:health)
    if has(s("declaration")){s("declaration")}else{[Kırıkkale Üniversitesi #ins Tez Yazım Kılavuzuna uygun olarak hazırladığım bu tez çalışmasında tüm bilgi ve belgeleri bilimsel etik kurallara uygun olarak sunduğumu, kaynakları usulüne uygun biçimde gösterdiğimi ve çalışmamın özgün olduğunu beyan ederim.]}
    v(22mm)
    align(right,[#p("defense_date") \ İmza: #box(line(length:40mm,stroke:.5pt)) \ #author])
    next()
  }
  if health{dedication()}
  set page(numbering:"i",number-align:bottom+center,footer-descent:25mm - 15mm - fs)
  let abstracts(c,en,title,keys)=if has(c){
    front(if en{[ABSTRACT]}else{[ÖZET]})
    align(center,{
      set par(first-line-indent:0pt,leading:single,spacing:single)
      if has(title){strong(if en{upper(title)}else{up(title)});parbreak()}
      [#if en{[Kırıkkale University]}else{[Kırıkkale Üniversitesi]} \ #if en{insen}else{ins}]
      parbreak()
      let prog=if en{g("programme_en")}else{g("programme")}
      if has(prog){line-if(if en{[Department of #prog]}else{[#prog Anabilim Dalı]})}
      if health and has(author){line-if([#if en{[Student:]}else{[Öğrenci:]} #author])}
      line-if(if en{degen}else{deg})
      if has(advisor){line-if([#if en{[Advisor:]}else{[Danışman:]} #advisor])}
      if has(coadvisor){line-if([#if en{[Co-advisor:]}else{[Ortak Danışman:]} #coadvisor])}
      let date=if en{g("date_en")}else{g("date")}
      if has(date) or has(s("body")){context [#date#if has(date) and has(s("body")){[, ]}#if has(s("body")){str(counter(page).final().first());if en{[ pages]}else{[ sayfa]}}]}
    })
    v(15pt)
    if en{text(lang:"en",c)}else{c}
    if has(keys){parbreak();[#strong(if en{[Keywords:]}else{[Anahtar Kelimeler:]}) #keys]}
    next()
  }
  abstracts(s("abstract"),false,meta.title,meta.at("keywords_list",default:()).join(", "))
  abstracts(s("abstract-en"),true,g("title_en"),g("keywords_en"))
  if named and has(s("acknowledgements")){front([TEŞEKKÜR]);s("acknowledgements");next()}
  if has(s("body")){
    front([İÇİNDEKİLER DİZİNİ],listed:false)
    align(right,[Sayfa])
    set par(first-line-indent:0pt,leading:single,spacing:3pt)
    show outline.entry:e=>if e.element.func()==heading and e.element.supplement==[Ek]{
      context link(e.element.location(),block(width:100%,grid(columns:(1fr,auto),column-gutter:5pt,align:(left+top,right+top),[EK-#counter(heading).at(e.element.location()).first(): #e.body() #box(width:1fr,repeat[.])],e.page())))
    }else{e}
    outline(title:none)
    next()
  }
  let listing(c,target)=context if query(target).len()>0{
    front(c,listed:false)
    align(right,[Sayfa])
    set par(first-line-indent:0pt,leading:single,spacing:3pt)
    outline(title:none,target:target)
    next()
  }
  listing([ÇİZELGELER DİZİNİ],figure.where(kind:table))
  listing([ŞEKİLLER DİZİNİ],figure.where(kind:image))
  if has(s("abbreviations")) or has(s("symbols")){
    front([SİMGELER ve KISALTMALAR DİZİNİ],listed:false)
    s("symbols")
    s("abbreviations")
    next()
  }
  if has(s("body")){set page(numbering:none);pagebreak(to:"odd",weak:true)}
  counter(page).update(1)
  set page(margin:(inside:40mm,outside:25mm,y:25mm),binding:left,numbering:"1",number-align:bottom+center,footer-descent:25mm - 15mm - fs)
  set par(first-line-indent:0pt,leading:lead,spacing:lead+12pt,justify:true)
  set heading(numbering:"1.1.",supplement:[Bölüm])
  show heading:set text(weight:"bold")
  show heading:set block(width:100%,sticky:true,above:18pt,below:10pt)
  show heading:set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
  show heading.where(level:1):set text(size:16pt,top-edge:16pt)
  show heading.where(level:1):h=>block(width:100%,sticky:true,context [#if h.numbering!=none{[#counter(heading).display(h.numbering) ]}#hu(h.body)])
  show heading.where(level:2):set text(size:14pt,top-edge:14pt)
  show heading.where(level:3):set text(size:12pt,top-edge:12pt)
  show heading.where(level:4):set text(size:12pt,top-edge:12pt)
  show figure.where(kind:table):set figure(supplement:[Çizelge])
  show figure.where(kind:image):set figure(supplement:[Şekil])
  set figure(numbering:n=>[#counter(heading).get().first().#n],gap:6pt)
  show figure.caption:set text(size:10pt,top-edge:10pt)
  show figure.caption:set par(first-line-indent:0pt,leading:1.5pt,spacing:1.5pt)
  show figure.caption:set align(center)
  show figure.caption:c=>block(width:100%,sticky:c.kind==table,below:if c.kind==table{6pt}else{0pt},align(center,[#c.supplement #c.counter.display(c.numbering). #c.body]))
  show figure:set block(above:6pt,below:12pt)
  set table(align:left+top)
  show table.cell:set text(size:10pt,top-edge:10pt)
  show table.cell:set par(first-line-indent:0pt,leading:1.5pt,spacing:1.5pt)
  show footnote.entry:set text(size:8pt,top-edge:8pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:1.2pt,spacing:3pt)
  set math.equation(numbering:n=>[(#counter(heading).get().first().#n)])
  let reset()={counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)}
  let chapters(b) = {
    let out = ()
    let h = none
    let pre = ()
    let rest = ()
    let blank(x) = x in ([], [ ]) or x.func() == parbreak
    for x in b.at("children", default: (b,)) {
      if x.func() == heading and x.fields().at("depth", default: x.fields().at("level", default: 1)) == 1 {
        let last = rest.enumerate().filter(q => not blank(q.last())).last(default: none)
        let marks = if last != none and last.last().func() == (context []).func() { rest.slice(last.first()) } else { () }
        if marks.len() > 0 { rest = rest.slice(0, last.first()) }
        if h != none or rest.any(x => not blank(x)) { out.push((h, pre, rest)) }
        h = x
        pre = marks
        rest = ()
      } else { rest.push(x) }
    }
    if h != none or rest.len() > 0 { out.push((h, pre, rest)) }
    out
  }
  let emit-chapters(c)={
    for (i,(h,pre,rest)) in chapters(c).enumerate(){
      if h!=none{
        if i>0{next()}
        reset()
        pre.join()
        h
      }
      rest.join()
    }
  }
  if has(s("body")){emit-chapters(s("body"))}
  s("figures")
  s("tables")
  if has(s("bibliography")) or has(s("bib_manual")){
    next()
    front([KAYNAKLAR])
    set par(first-line-indent:0pt,leading:single,spacing:single)
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:single,entry-spacing:13.8pt,hanging-indent:12.7mm)}else{s("bib_manual")}
  }
  if has(s("appendix")){
    next()
    set page(margin:(left:40mm,right:25mm,y:25mm))
    if health{set page(numbering:none);align(center+horizon,strong[EKLER]);next()}
    else{align(center+horizon,strong[EKLER]);next()}
    set page(numbering:"1")
    counter(heading).update(0)
    set heading(numbering:"1.1",supplement:[Ek])
    show heading.where(level:1):h=>block(width:100%,sticky:true,context text(size:12pt,top-edge:12pt,weight:"regular",[EK-#counter(heading).display(h.numbering): #h.body]))
    set figure(numbering:n=>[EK-#counter(heading).get().first().#n])
    set math.equation(numbering:n=>[(EK-#counter(heading).get().first().#n)])
    set par(first-line-indent:0pt,leading:single,spacing:single)
    emit-chapters(s("appendix"))
  }
  if named and has(s("biography")){next();front([ÖZGEÇMİŞ]);s("biography")}
}
