#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let g(k,default:"")=meta.at(k,default:default)
  let s(k)=slots.at(k,default:none)
  let has(k)=s(k) not in (none,[])
  let named=not meta.is_blind
  let author=if named {meta.authors.map(a=>a.name).filter(x=>x!="" and x!=none).join(", ")} else {""}
  let degree=g("degree",default:"master")
  let doctor=degree=="doctor"
  let approved=g("published")=="approved"
  let type=if degree=="bachelor" {[Bachelorarbeit]} else if degree=="master" {[Masterarbeit]} else if doctor {[Dissertation]} else {[Diplomarbeit]}
  let next()=pagebreak(weak:true)
  let odd()={next();metadata("kit-blank");pagebreak(to:"odd",weak:true)}
  let blank()={
    let p=here().page()
    query(metadata.where(value:"kit-blank")).any(m=>m.location().page()==p) and not query(heading.where(level:1)).any(h=>h.location().page()==p) and not query(metadata.where(value:"kit-body-start")).any(m=>m.location().page()==p)
  }
  let author-title=if g("author_degree")!="" {[#g("author_degree") #author]} else {author}
  let c(body,size:12pt,bold:false)=block(width:100%,align(center,text(size:size,weight:if bold {"bold"} else {"regular"},body)))
  let field(label,value)=if value not in ("",none,[]) {[#label #value];parbreak()}
  let h0(t,listed:true)=heading(level:1,numbering:none,outlined:listed,t)
  let footer(pattern)=context {
    let n=counter(page).get().first()
    if not blank() {align(if calc.odd(n) {right} else {left},text(size:11pt,style:"italic",numbering(pattern,n)))}
  }
  let running()=context {
    let p=here().page()
    let body-start=query(metadata.where(value:"kit-body-start"))
    let n=if body-start.len()>0 {p - body-start.first().location().page() + 1} else {counter(page).get().first()}
    let hs=query(heading).filter(h=>h.location().page() <= p and h.numbering!=none and h.level <= (if calc.odd(n) {2} else {1}))
    if hs.len()>0 {
      let same=hs.filter(h=>h.location().page()==p and h.level==2)
      let h=if calc.odd(n) and same.len()>0 {same.first()} else {hs.last()}
      let v=counter(heading).at(h.location())
      align(if calc.odd(n) {right} else {left},text(size:11pt,style:"italic",[#numbering(h.numbering,..v) #h.body]))
      line(length:100%,stroke:.45pt)
    }
  }
  set document(title:meta.title,author:if named {meta.authors.map(a=>a.name)} else {()})
  set page(paper:"a4",margin:(left:25mm,right:25mm,top:25mm,bottom:20mm),numbering:none)
  set text(font:latin-serif,lang:"de",region:"DE",size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(justify:true,leading:2.05pt,spacing:8pt)
  if doctor {
    {
      set text(font:latin-sans,size:12pt)
      set par(justify:false,leading:2pt,spacing:3pt)
      v(15mm)
      c(meta.title)
      v(18mm)
      c(if g("doctor_gender")=="doctorin" {[Zur Erlangung des akademischen Grades einer]} else {[Zur Erlangung des akademischen Grades eines]})
      c(if g("doctor_gender")=="doctorin" {[DOKTORIN DER INGENIEURWISSENSCHAFTEN (Dr.-Ing.)]} else {[DOKTORS DER INGENIEURWISSENSCHAFTEN (Dr.-Ing.)]})
      v(12mm)
      c(if approved {[von der KIT-Fakultät für Maschinenbau des]} else {[bei der KIT-Fakultät für Maschinenbau des]})
      c([Karlsruher Instituts für Technologie (KIT)])
      c(if approved {[angenommene]} else {[eingereichte]})
      v(12mm)
      c([DISSERTATION])
      v(11mm)
      c([von])
      if named {
        v(10mm)
        c(author-title)
      }
      if approved and named {
        v(1fr)
        let rows=()
        if g("defense_date")!="" {rows+=([Tag der mündlichen Prüfung:],g("defense_date"))}
        if g("advisor")!="" {rows+=([Hauptreferent/Hauptreferentin:],g("advisor"))}
        if g("second_advisor")!="" {rows+=([Korreferenten/Korreferentinnen:],g("second_advisor"))}
        if g("third_advisor")!="" {rows+=([],g("third_advisor"))}
        grid(columns:(auto,1fr),align:left+top,column-gutter:9mm,row-gutter:8pt,..rows)
        v(25mm)
      }
    }
  } else {
    {
      set par(justify:false,leading:2.05pt,spacing:3pt)
      text(size:11pt)[Karlsruher Institut für Technologie]
      parbreak()
      text(size:11pt)[Institut für Fördertechnik und Logistiksysteme]
      parbreak()
      if named and g("chair")!="" {text(size:11pt,g("chair"))}
      v(36mm)
      c(type)
      v(10mm)
      c(meta.title)
      if named and author not in ("",none,[]) {
        v(10mm)
        c([Vorgelegt von:])
        c(author-title)
      }
      if g("submission_date")!="" {v(7mm);c([Karlsruhe, #g("submission_date")])}
      if named and g("advisor")!="" {
        v(40mm)
        c([Betreut von:])
        c(g("advisor"))
      }
    }
    if named {
      next()
      set par(justify:false,leading:2.05pt,spacing:8pt)
      [#type#if g("thesis_number")!="" {[ Nr. #g("thesis_number")]} am]
      parbreak()
      [Institut für Fördertechnik und Logistiksysteme]
      parbreak()
      [Karlsruher Institut für Technologie]
      parbreak()
      [Thema: #meta.title]
      parbreak()
      if author not in ("",none,[]) {[Autor/-in: #author]}
      if g("address")!="" or g("city")!="" or g("email")!="" {
        v(1fr)
        field([],author)
        field([],g("address"))
        field([],g("city"))
        field([E-Mail:],g("email"))
      }
    }
    if named and has("assignment") {
      odd()
      s("assignment")
    }
    if named {
      odd()
      v(1fr)
      set par(justify:true,leading:2.05pt,spacing:8pt)
      if has("declaration") {s("declaration")}
      else {
        [Ich versichere, die vorliegende Arbeit selbstständig und nur unter Nutzung der angegebenen Quellen und Hilfsmittel erstellt zu haben. Wörtliche oder sinngemäße Übernahmen sind als solche gekennzeichnet; die Satzung des Karlsruher Instituts für Technologie zur Sicherung guter wissenschaftlicher Praxis in ihrer geltenden Fassung wurde beachtet.]
      }
      parbreak()
      [Karlsruhe#if g("submission_date")!="" {[, den #g("submission_date")]}]
      v(8pt)
      align(right,block(width:52%,line(length:100%)))
      align(right,author)
    }
  }
  odd()
  set page(numbering:"i",footer:footer("i"),footer-descent:12%)
  counter(page).update(1)
  set heading(numbering:if doctor {"1.1"} else {(..n)=>if n.pos().len()==1 {numbering("1",..n.pos())} else {numbering("1.1.",..n.pos())}},supplement:[Abschnitt])
  show heading:set text(font:latin-sans,size:14pt,weight:"bold")
  show heading:set block(sticky:true,above:12pt,below:14pt)
  show heading.where(level:1):set text(size:24pt)
  show heading.where(level:1):set block(above:18pt,below:24pt)
  show heading.where(level:2):set text(size:18pt)
  show heading.where(level:2):set block(below:16pt)
  show heading.where(level:4).or(heading.where(level:5)).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)):set text(size:12pt)
  let f(t,body,listed:true)={h0(t,listed:listed);body;next()}
  if doctor and named and has("acknowledgements") {f([Vorwort],s("acknowledgements"))}
  if has("abstract") {
    f(if doctor {[Kurzfassung]} else {[Kurzzusammenfassung]},{
      if named and author not in ("",none,[]) {author;parbreak()}
      text(font:latin-sans,size:14pt,weight:"bold",meta.title)
      parbreak()
      s("abstract")
      if meta.keywords.len()>0 {parbreak();[#strong[Schlüsselwörter:] #meta.keywords]}
    })
  }
  if has("abstract-en") {
    f([Abstract],{
      if named and author not in ("",none,[]) {author;parbreak()}
      if g("english_title")!="" {text(font:latin-sans,size:14pt,weight:"bold",g("english_title"));parbreak()}
      s("abstract-en")
      if meta.keywords_en.len()>0 {parbreak();[#strong[Keywords:] #meta.keywords_en]}
    })
  }
  if not doctor and named and has("acknowledgements") {odd();f([Danksagung],s("acknowledgements"))}
  context if query(heading.where(outlined:true)).len()>0 {
    if not doctor {odd()}
    f([Inhaltsverzeichnis],outline(title:none,depth:3),listed:false)
  }
  context if not doctor and query(figure.where(kind:image,outlined:true)).len()>0 {
    f([Abbildungsverzeichnis],outline(title:none,target:figure.where(kind:image,outlined:true)))
  }
  context if not doctor and query(figure.where(kind:table,outlined:true)).len()>0 {
    f([Tabellenverzeichnis],outline(title:none,target:figure.where(kind:table,outlined:true)))
  }
  if not doctor and has("symbols") {f([Abkürzungsverzeichnis],s("symbols"))}
  set page(numbering:"1",footer:footer("1"),header:running(),header-ascent:22%)
  counter(page).update(1)
  counter(heading).update(0)
  metadata("kit-body-start")
  let chap=state("kit-chap","")
  let num(n)={
    let x=chap.get()
    if x=="" {str(n)} else {[#x.#n]}
  }
  let start-number(x)={
    chap.update(x)
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
  }
  show figure.where(kind:image):set figure(supplement:[Abbildung],numbering:num)
  show figure.where(kind:table):set figure(supplement:[Tabelle],numbering:num)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(size:10pt)
  show figure.caption:cap=>block(width:100%,sticky:cap.position==top,align(center,cap))
  show figure:set block(above:8pt,below:8pt)
  set math.equation(numbering:n=>[(#num(n))],supplement:[Gleichung])
  set table(align:left+top,stroke:.4pt)
  show table.cell:set table.cell(stroke:.4pt)
  show table.cell:set align(left+top)
  show table.cell:set par(justify:false,first-line-indent:0pt)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(leading:2pt,spacing:2pt)
  set footnote.entry(clearance:16pt)
  {
    show heading.where(level:1):h=>context {
      let n=counter(heading).get().first()
      if n>1 {next()}
      start-number(str(n))
      h
    }
    s("body")
  }
  next()
  set page(header:none)
  let bib()={
    h0([Literaturverzeichnis])
    render-bib(s("bibliography"),size:12pt,leading:2.05pt,hanging-indent:if doctor {12pt} else {0pt})
  }
  if not doctor and has("bibliography") {bib();next()}
  if not doctor and has("ai-documentation") {
    h0([Dokumentation der KI-Nutzung])
    s("ai-documentation")
    next()
  }
  if has("appendix") {
    h0(if doctor {[A Anhang]} else {[Anhang]})
    counter(heading).update(0)
    {
      set heading(numbering:if doctor {(..n)=>[A.#numbering("1.1",..n.pos())]} else {(..n)=>[Anhang #numbering("1.1",..n.pos())]},supplement:[Anhang],outlined:doctor)
      if doctor {start-number("A")}
      show heading.where(level:1):h=>context {
        let n=counter(heading).get().first()
        if not doctor {start-number([A#n])}
        h
      }
      s("appendix")
    }
    next()
  }
  if not doctor and named and (has("publications") or has("contribution") or has("biography")){block(width:100%,above:6pt,below:6pt,[Publikationsverzeichnis, Eigenanteil und wissenschaftlicher Werdegang gehören zur Promotionsfassung. Wählen Sie die Dissertation, falls zutreffend.])}
  if doctor {
    context if query(figure.where(kind:image,outlined:true)).len()>0 {f([Abbildungsverzeichnis],outline(title:none,target:figure.where(kind:image,outlined:true)))}
    context if query(figure.where(kind:table,outlined:true)).len()>0 {f([Tabellenverzeichnis],outline(title:none,target:figure.where(kind:table,outlined:true)))}
    if has("symbols") {f([Abkürzungen und Symbole],s("symbols"))}
    if named and has("publications") {f([Publikationsverzeichnis],s("publications"))}
    if named and has("contribution") {f([Eigenanteil an Publikationen],s("contribution"))}
    if has("bibliography") {bib();next()}
    if has("ai-documentation") {f([Dokumentation der KI-Nutzung],s("ai-documentation"))}
    if named and has("biography") {f([Wissenschaftlicher Werdegang],s("biography"))}
    if named and has("declaration") {h0([Eidesstattliche Versicherung],listed:false);s("declaration")}
  }
}
