#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let g(k,d:"") = meta.at(k, default:d)
  let s(k) = slots.at(k, default:none)
  let has(k) = s(k) not in (none, [])
  let named = not meta.is_blind
  let names = if named {meta.authors.map(x=>x.name).join(", ")} else {""}
  let doctoral = g("degree_type",d:"master") == "doctor"
  let degree = if doctoral {"DOKTORA TEZİ"} else {"YÜKSEK LİSANS TEZİ"}
  let sans = g("font_choice",d:"serif") == "sans"
  let family = if sans {("Arial",)+latin-sans} else {latin-serif}
  let size = if sans {11pt} else {12pt}
  let pitch = if sans {19pt} else {20.7pt}
  let lead = pitch - size
  let uppercase(s) = upper(s.replace("i","İ").replace("ı","I"))
  let upper-content(c) = if c.has("text") {uppercase(c.text)} else if c.has("children") {c.children.map(upper-content).join()} else {upper(c)}
  let next() = pagebreak(weak:true)
  set document(title:meta.title,author:if named {meta.authors.map(a=>a.name)} else {()})
  set page(paper:"a4",margin:(left:4cm,top:4cm,right:2.5cm,bottom:2.5cm),numbering:none)
  set text(font:family,size:size,lang:"tr",fill:black,top-edge:1em,bottom-edge:0pt)
  set par(justify:true,leading:lead,spacing:lead,first-line-indent:(amount:1.25cm,all:true))
  let front-center(c,pt:14pt,weight:"bold") = block(width:100%,{
    set par(justify:false,leading:10.15pt,spacing:10.15pt,first-line-indent:0pt)
    align(center,text(size:pt,weight:weight,c))
  })
  // Inner title page: official cover typeset natively, with flexible space for long names.
  {
    set par(justify:false,first-line-indent:0pt,leading:10.15pt,spacing:0pt)
    align(center,{
      set text(size:14pt,weight:"bold")
      [T.C.\ İSTANBUL ÜNİVERSİTESİ\ SOSYAL BİLİMLER ENSTİTÜSÜ]
      if g("department")!="" {linebreak(); uppercase(g("department")) + " ANABİLİM DALI"}
      if g("discipline")!="" {linebreak(); uppercase(g("discipline")) + " BİLİM DALI"}
    })
    v(.9fr)
    front-center(degree)
    v(.92fr)
    front-center(uppercase(meta.title),pt:18pt)
    v(.64fr)
    if names!="" {front-center(names)}
    if named and g("student_id")!="" {v(18pt); front-center(g("student_id"))}
    v(.9fr)
    if named and g("advisor")!="" {
      front-center("TEZ DANIŞMANI")
      v(17pt)
      front-center(g("advisor"))
    }
    if named and g("project_no")!="" {
      v(6pt)
      front-center([İstanbul Üniversitesi Araştırma Fonu: #g("project_no")],pt:12pt,weight:"regular")
    }
    v(.95fr)
    front-center([İSTANBUL – #g("year")])
    v(15pt)
  }
  next()
  // The 2025 official sample omits the approval sheet; the older regulation includes it.
  // Render supplied approval text only, never manufacture names, decisions or signatures.
  let approval = named and has("declaration")
  if approval {
    front-center([TEZ ONAY SAYFASI])
    v(18pt)
    s("declaration")
    next()
  }
  let folio() = context align(right,text(size:size,counter(page).display()))
  set page(numbering:"i",footer:folio(),footer-descent:12mm)
  counter(page).update(if approval {3} else {2})
  set heading(numbering:"1.1.",supplement:[Bölüm])
  show heading:set text(font:family,size:14pt,weight:"bold")
  show heading:set block(above:lead,below:lead,sticky:true)
  show heading:set par(first-line-indent:0pt)
  let plain(title,listed:true)=heading(numbering:none,outlined:listed,level:1,title)
  let front(title,c,listed:true) = {
    align(center,plain(title,listed:listed))
    c
    next()
  }
  if has("abstract") {
    front([ÖZ],{
      front-center(uppercase(meta.title),pt:size)
      if names!="" {front-center(names,pt:size)}
      v(pitch)
      s("abstract")
      if meta.keywords_list.len()>0 {block([*Anahtar Kelimeler:* #meta.keywords_list.join(", ")])}
    })
  }
  if has("abstract-en") {
    front([ABSTRACT],{
      if g("title_en")!="" {front-center(g("title_en"),pt:size)}
      if names!="" {front-center(names,pt:size)}
      v(pitch)
      s("abstract-en")
      if meta.keywords_en_list.len()>0 {block([*Keywords:* #meta.keywords_en_list.join(", ")])}
    })
  }
  if named and has("acknowledgements") {
    front([ÖNSÖZ],{
      s("acknowledgements")
      align(right,stack(dir:ttb,spacing:lead,[İSTANBUL, #g("year")],names))
    })
  }
  let unnumbered(c)=c in ([GİRİŞ],[Giriş],[Sonuç],[SONUÇ],[Sonuç ve Öneriler],[SONUÇ VE ÖNERİLER])
  let ordinal(n)=("","BİRİNCİ","İKİNCİ","ÜÇÜNCÜ","DÖRDÜNCÜ","BEŞİNCİ","ALTINCI","YEDİNCİ","SEKİZİNCİ","DOKUZUNCU","ONUNCU").at(n,default:str(n)+".")
  let chapter = state("iu-social-chapter","")
  let num(n)={
    let c=chapter.get()
    if c=="" {str(n)} else {[#c.#n]}
  }
  context if query(heading.where(outlined:true)).len()>0 {
    align(center,plain([İÇİNDEKİLER],listed:false))
    {
      set par(leading:pitch - size,spacing:lead,first-line-indent:0pt,justify:false)
      show outline.entry: it => {
        let hd=it.element
        if hd.func()==heading and hd.level==1 and hd.numbering!=none and not unnumbered(hd.body) and hd.numbering=="1.1." {
          {set par(justify:false);link(hd.location(),align(center,[
            #upper(ordinal(counter(heading).at(hd.location()).first())) BÖLÜM
            #linebreak()
            #upper-content(hd.body)
          ]))}
        } else {
          link(hd.location(),[#h((it.level - 1)*1.25cm)#if hd.func()==heading and unnumbered(hd.body) {[]} else {it.prefix()} #it.body() #box(width:1fr,repeat[.]) #it.page()])
          parbreak()
        }
      }
      outline(title:none,depth:4,indent:1.25cm)
    }
    next()
  }
  let list-page(title,target)=context if query(target).len()>0 {
    align(center,plain(title))
    {
      set par(leading:2pt,spacing:2pt,first-line-indent:0pt,justify:false)
      outline(title:none,target:target)
    }
    next()
  }
  list-page([TABLOLAR LİSTESİ],figure.where(kind:table))
  list-page([ŞEKİLLER LİSTESİ],figure.where(kind:image))
  if has("symbols") {front([KISALTMALAR LİSTESİ],s("symbols"))}
  set page(numbering:"1",footer:folio(),footer-descent:8mm)
  counter(page).update(1)
  counter(heading).update(0)
  set figure(numbering:num,gap:6pt)
  show figure.where(kind:image):set figure(supplement:[Şekil])
  show figure.where(kind:table):set figure(supplement:[Tablo])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:set figure.caption(separator:[: ])
  show figure.caption:set par(first-line-indent:0pt,leading:2pt,spacing:2pt,justify:false)
  show figure.caption:it => block(width:100%,sticky:it.position==top,align(center,it))
  show figure:set block(above:lead,below:lead)
  set math.equation(numbering:n=>[(#num(n))],supplement:[Denklem])
  set table(align:left+top)
  show table.cell:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  show table.cell:it=>align(left+top,it)
  show quote.where(block:true):set text(size:size - 1pt)
  show quote.where(block:true):set par(leading:2pt,first-line-indent:0pt)
  show quote.where(block:true):set block(inset:(left:1.25cm),above:pitch,below:pitch)
  set footnote.entry(gap:2pt,clearance:12pt,separator:line(length:30%,stroke:.5pt))
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(leading:2pt,spacing:2pt,first-line-indent:0pt)
  let start-chapter(h)={
    if h.numbering!=none {
      next()
      if unnumbered(h.body) {
        chapter.update("")
        if h.body in ([GİRİŞ],[Giriş]) {counter(heading).update(0)}
        counter(footnote).update(0)
        align(center,upper-content(h.body))
      } else {
        let n=counter(heading).at(h.location()).first()
        chapter.update(str(n))
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        counter(footnote).update(0)
        if h.numbering=="1.1." {
          align(center,[#ordinal(n) BÖLÜM#linebreak()#upper-content(h.body)])
        } else {align(center,h)}
      }
    } else {align(center,h)}
  }
  {
    show heading.where(level:1):start-chapter
    show heading.where(level:2):h=>block(inset:(left:1.25cm),h)
    show heading.where(level:3):h=>block(inset:(left:1.25cm),h)
    show heading.where(level:4):h=>block(inset:(left:1.25cm),h)
    s("body")
  }
  if has("bibliography") {
    next()
    align(center,plain([KAYNAKÇA]))
    render-bib(s("bibliography"),size:size,leading:2pt,hanging-indent:1.25cm)
  }
  if has("appendix") {
    next()
    align(center,plain([EKLER]))
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[Ek])
    let first-appendix=state("first-app",true)
    show heading.where(level:1):h=>context {
      if first-appendix.get() {
        first-appendix.update(false)
      } else {next()}
      chapter.update(numbering("A",counter(heading).at(h.location()).first()))
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      counter(footnote).update(0)
      align(center,h)
    }
    let a=s("appendix")
    let ns=if a.has("children"){a.children}else{(a,)}
    let top(x)=x.func()==heading and x.fields().at("depth",default:x.fields().at("level",default:1))==1
    if ns.any(top) {
      let first=ns.position(top)
      let prefix=ns.slice(0,first)
      if prefix.len()>0 and repr(prefix.last().func())=="context" {prefix.pop()}
      ns.at(first)
      prefix.join()
      ns.slice(first+1).join()
    } else {
      heading(level:1)[Ek]
      a
    }
  }
  if not doctoral and named and has("biography"){block(width:100%,above:6pt,below:6pt,[Öz geçmiş bölümü doktora tezi biçiminde yer alır. Uygunsa doktora derecesini seçin.])}
  if doctoral and named and has("biography") {
    next()
    align(center,plain([ÖZGEÇMİŞ]))
    s("biography")
  }
}
