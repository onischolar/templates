#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k) = slots.at(k,default:none)
  let has(k) = s(k) not in (none, [])
  let g(k,d:"") = meta.at(k,default:d)
  let named = not meta.is_blind
  let names = if named {meta.authors.map(a=>a.name).join(", ")} else {""}
  let kind = g("degree_type",d:"master")
  let degree = (master:"Tezli Yüksek Lisans Tezi",doctor:"Doktora Tezi",integrated:"Bütünleşik Doktora Tezi").at(kind,default:"Tezli Yüksek Lisans Tezi")
  let up(s) = upper(s.replace("i","İ").replace("ı","I"))
  let upc(c) = if c.has("text") {up(c.text)} else if c.has("children") {c.children.map(upc).join()} else {upper(c)}
  let next() = pagebreak(weak:true)
  set document(title:meta.title,author:if named {meta.authors.map(a=>a.name)} else {()})
  set page(paper:"a4",margin:(top:2cm,bottom:2cm,left:3cm,right:3cm),numbering:none)
  set text(font:latin-serif,lang:"tr",size:12pt,top-edge:1em,bottom-edge:0pt,fill:black)
  set par(leading:15.6pt,spacing:15.6pt,first-line-indent:(amount:1.25cm,all:true),justify:true)
  let center-line(c,size:14pt,weight:"bold") = block(width:100%,{
    set par(first-line-indent:0pt,justify:false,leading:3pt,spacing:3pt)
    align(center,text(size:size,weight:weight,c))
  })
  let institution(size:14pt)=center-line([
    TÜRKİYE CUMHURİYETİ\ ANKARA ÜNİVERSİTESİ\ SOSYAL BİLİMLER ENSTİTÜSÜ
    #if g("department")!="" {linebreak();up(g("department"));linebreak();[ANABİLİM DALI]}
  ],size:size)
  let cover(inner:false) = {
    v(70pt)
    institution()
    v(1fr)
    center-line(up(meta.title))
    v(.65fr)
    center-line(degree)
    v(.4fr)
    if names!="" {center-line(names)}
    if inner and named and g("advisor")!="" {
      v(.5fr)
      center-line(g("advisor"))
    }
    v(if inner {.55fr} else {1.25fr})
    center-line([Ankara,#if g("year")!="" {g("year")}])
    v(if inner {85pt} else {40pt})
    next()
  }
  cover()
  cover(inner:true)
  if named {
    // Approved members are supplied by the author; lines are intended for actual signatures.
    v(70pt)
    institution(size:12pt)
    if g("discipline")!="" {center-line([#up(g("discipline")) BİLİM DALI],size:12pt)}
    v(1fr)
    center-line(up(meta.title),size:16pt)
    v(.6fr)
    center-line(up(degree),size:14pt)
    v(.4fr)
    center-line([Tez Danışmanı],size:12pt)
    if g("advisor")!="" {center-line(g("advisor"),size:12pt,weight:"regular")}
    v(.75fr)
    center-line(underline([TEZ JÜRİSİ ÜYELERİ]),size:12pt)
    set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
    let members=g("committee").split("\n").filter(x=>x!="")
    let rows=range(calc.max(5,members.len())).map(i=>(
      [#(i+1)-],
      members.at(i,default:""),
      line(length:100%,stroke:.5pt),
    )).flatten()
    grid(columns:(20pt,1fr,70pt),column-gutter:10pt,row-gutter:9pt,align:left+top,
      grid.cell(colspan:2,underline([Adı ve Soyadı])), [], ..rows)
    v(16pt)
    center-line(underline([Tez Savunması Tarihi]),size:12pt)
    if g("defense_date")!="" {center-line(g("defense_date"),size:12pt,weight:"regular")}
    v(38pt)
    next()
    {
      set text(size:11pt,weight:"bold")
      set par(leading:8.1pt,spacing:8.1pt,first-line-indent:1.25cm,justify:true)
      v(130pt)
      center-line([T.C.\ ANKARA ÜNİVERSİTESİ\ Sosyal Bilimler Enstitüsü Müdürlüğü’ne,],size:11pt)
      v(85pt)
      if has("declaration") {s("declaration")} else {
        [#g("advisor") danışmanlığında hazırladığım “#meta.title (Ankara.#g("year"))” adlı #lower(degree)mdeki bütün bilgilerin akademik kurallara ve etik davranış ilkelerine uygun olarak toplanıp sunulduğunu, başka kaynaklardan aldığım bilgileri metinde ve kaynakçada eksiksiz olarak gösterdiğimi, çalışma sürecinde bilimsel araştırma ve etik kurallarına uygun olarak davrandığımı ve aksinin ortaya çıkması durumunda her türlü yasal sonucu kabul edeceğimi beyan ederim.]
      }
      v(68pt)
      align(right,stack(dir:ttb,spacing:14pt,[Tarih: #g("declaration_date")],[Adı-Soyadı: #names]))
      next()
    }
  }
  set heading(numbering:"1.1.",supplement:[Bölüm])
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt)
  show heading:set block(above:43.2pt,below:15.6pt,sticky:true)
  let plain(t,listed:true)=heading(level:1,numbering:none,outlined:listed,t)
  let special(c)=c in ([GİRİŞ],[Giriş],[SONUÇ],[Sonuç],[SONUÇ VE ÖNERİLER],[Sonuç ve Öneriler])
  let chapter=state("au-sbe-chapter","")
  let fig-num(n)={
    let c=chapter.get()
    if c=="" {str(n)} else {[#c.#n]}
  }
  set page(numbering:"i",number-align:right+bottom)
  counter(page).update(1)
  context if query(heading.where(outlined:true)).len()>0 {
    plain([İÇİNDEKİLER],listed:false)
    {
      set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt,justify:false)
      show outline.entry:it=>link(it.element.location(),it.indented(
        if it.element.func()==heading and special(it.element.body) {[]} else {it.prefix()},
        [#it.body() #box(width:1fr,repeat[.]) #it.page()]))
      outline(title:none,depth:4,indent:auto)
    }
    next()
  }
  if has("symbols") {plain([KISALTMALAR]);s("symbols");next()}
  let listings(title,target)=context if query(target).len()>0 {
    plain(title)
    {
      set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
      outline(title:none,target:target)
    }
    next()
  }
  listings([TABLOLAR LİSTESİ],figure.where(kind:table))
  listings([ŞEKİLLER LİSTESİ],figure.where(kind:image))
  if named and has("acknowledgements") {plain([TEŞEKKÜR]);s("acknowledgements");next()}
  // First leaves of introduction, chapters and conclusion are counted but their folios hidden.
  let main-footer() = context {
    let pg=here().page()
    if not query(heading.where(level:1)).any(h=>h.location().page()==pg and h.numbering!=none) {
      align(right,counter(page).display("1"))
    }
  }
  set page(numbering:"1",footer:main-footer(),footer-descent:7mm)
  counter(page).update(1)
  counter(heading).update(0)
  set figure(numbering:fig-num,gap:6pt)
  show figure.where(kind:image):set figure(supplement:[Şekil])
  show figure.where(kind:table):set figure(supplement:[Tablo])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:set figure.caption(separator:[: ])
  show figure.caption:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  show figure.caption:it=>block(width:100%,sticky:it.position==top,align(center,it))
  show figure:set block(above:15.6pt,below:15.6pt)
  set math.equation(numbering:n=>[(#fig-num(n))],supplement:[Denklem])
  set table(align:left+top)
  show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  show table.cell:it=>align(left+top,it)
  set footnote.entry(gap:5pt,clearance:14pt,separator:line(length:30%,stroke:.5pt))
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(leading:15.6pt,spacing:15.6pt,first-line-indent:0pt)
  let new-chapter(h) = {
    next()
    if special(h.body) {
      chapter.update("")
      if h.body in ([Giriş],[GİRİŞ]) {counter(heading).update(0)}
      upc(h.body)
    } else {
      chapter.update(str(counter(heading).at(h.location()).first()))
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      h
    }
  }
  {
    show heading.where(level:1):new-chapter
    s("body")
  }
  if has("bibliography") {
    next()
    plain([KAYNAKÇA])
    render-bib(s("bibliography"),size:12pt,leading:15.6pt,hanging-indent:1.25cm)
  }
  if has("appendix") {
    next()
    plain([EKLER])
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[Ek])
    let first=state("au-app-first",true)
    show heading.where(level:1):h=>context {
      if first.get() {first.update(false)} else {next()}
      chapter.update(numbering("A",counter(heading).at(h.location()).first()))
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      h
    }
    let a=s("appendix")
    let ns=if a.has("children"){a.children}else{(a,)}
    let top(x)=x.func()==heading and x.fields().at("depth",default:x.fields().at("level",default:1))==1
    if ns.any(top) {
      let index=ns.position(top)
      let prefix=ns.slice(0,index)
      if prefix.len()>0 and repr(prefix.last().func())=="context" {prefix.pop()}
      ns.at(index)
      prefix.join()
      ns.slice(index+1).join()
    } else {
      heading(level:1)[Ek]
      a
    }
  }
  if has("abstract") {
    next()
    plain([ÖZET])
    s("abstract")
    if meta.keywords_list.len()>0 {block([*Anahtar Kelimeler:* #meta.keywords_list.join(", ")])}
  }
  if has("abstract-en") {
    next()
    plain([ABSTRACT])
    s("abstract-en")
    if meta.keywords_en_list.len()>0 {block([*Keywords:* #meta.keywords_en_list.join(", ")])}
  }
}
