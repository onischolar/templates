#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let get(k,default:"")=meta.at(k,default:default)
  let slot(k)=slots.at(k,default:none)
  let has(k)=slot(k) not in (none,[])
  let named=not meta.is_blind
  let author=if named {meta.authors.map(a=>a.name).filter(x=>x!="" and x!=none).join(", ")} else {""}
  let degree=get("degree",default:"master")
  let doctor=degree=="doctor"
  let approved=get("published")=="approved"
  let type=if degree=="bachelor" {[Bachelorarbeit]} else if doctor {[Dissertation]} else {[Masterarbeit]}
  let next()=pagebreak(weak:true)
  let odd()={
    next()
    metadata("fau-blank")
    pagebreak(to:"odd",weak:true)
  }
  let blank()={
    let p=here().page()
    query(metadata.where(value:"fau-blank")).any(m=>m.location().page()==p) and not query(metadata.where(value:"fau-content")).any(m=>m.location().page()==p) and not query(heading.where(level:1)).any(h=>h.location().page()==p)
  }
  let c(body,size:12pt,bold:false)=block(width:100%,align(center,text(size:size,weight:if bold {"bold"} else {"regular"},body)))
  let h0(t,listed:false)=heading(level:1,numbering:none,outlined:listed,t)
  let field(label,value)=if value!="" and value!=none {[#label #value];parbreak()}
  let front-footer()=context {
    if not blank() {
      align(if calc.odd(here().page()) {right} else {left},counter(page).display("i"))
    }
  }
  let body-footer()=context {
    if not blank() {
      align(if calc.odd(here().page()) {right} else {left},counter(page).display("1"))
    }
  }
  let body-header()=context {
    let p=here().page()
    if not blank() and not query(heading.where(level:1)).any(h=>h.location().page()==p) and not query(metadata.where(value:"fau-content")).any(m=>m.location().page()==p) {
      let hs=query(heading.where(level:1)).filter(h=>h.location().page() < p)
      if hs.len()>0 {
        let h=hs.last()
        let title=if h.numbering==none {h.body} else {[#numbering(h.numbering,..counter(heading).at(h.location())) #h.body]}
        align(if calc.odd(p) {right} else {left},text(style:"italic",size:12pt,title))
        line(length:100%,stroke:.4pt)
      }
    }
  }
  set document(title:meta.title,author:if named {meta.authors.map(a=>a.name)} else {()})
  set page(paper:"a4",binding:left,margin:(inside:17.5mm,outside:35mm,top:38.7mm,bottom:40mm),numbering:none,header:none,footer:none)
  set text(font:latin-serif,lang:"de",region:"DE",size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(justify:true,leading:2.45pt,spacing:20pt)
  if doctor {
    if approved {
      {
        set page(margin:25mm)
        set text(font:latin-sans)
        align(right,strong[Friedrich-Alexander-Universität\ Technische Fakultät])
        v(2.8fr)
        text(size:36pt,weight:"bold")[Dissertation]
        v(.7fr)
        line(length:100%)
        v(.5fr)
        text(size:16pt,get("submission_year"))
        v(.7fr)
        line(length:100%)
        v(.5fr)
        if named {text(size:22pt,author)}
        v(.7fr)
        line(length:100%)
        v(.5fr)
        text(size:17pt,style:"italic",weight:"bold",meta.title)
        v(.4fr)
        line(length:100%)
        v(1fr)
      }
      odd()
    }
    {
      set page(margin:25mm)
      set text(font:latin-sans)
      set par(justify:false,leading:5pt,spacing:5pt)
      v(23mm)
      c(meta.title,size:14pt)
      if get("german_title")!="" {c(get("german_title"),size:14pt)}
      v(15mm)
      c([Der Technischen Fakultät],size:14pt)
      c([der Friedrich-Alexander-Universität],size:14pt)
      c([Erlangen-Nürnberg],size:14pt)
      c([zur],size:14pt)
      c([Erlangung des Doktorgrades Dr.-Ing.],size:14pt)
      c([vorgelegt von],size:14pt)
      if named {
        v(10mm)
        c(author,size:14pt)
        if get("birth_details")!="" {c([aus #get("birth_details")],size:14pt)}
      }
      if named and approved {
        next()
        v(21mm)
        text(size:14pt)[Als Dissertation genehmigt\ von der Technischen Fakultät\ der Friedrich-Alexander-Universität Erlangen-Nürnberg]
        v(10mm)
        field([Tag der mündlichen Prüfung:],get("defense_date"))
        v(10mm)
        grid(columns:(auto,1fr),column-gutter:10mm,align:left+top,[Gutachter/in:],
          {
            let first=get("first_reviewer",default:get("advisor"))
            if first!="" {first;parbreak()}
            if get("second_advisor")!="" {get("second_advisor");parbreak()}
            if get("third_reviewer")!="" {get("third_reviewer")}
          })
      }
    }
  } else {
    set par(justify:false,leading:2.45pt,spacing:2.45pt)
    v(19mm)
    line(length:100%,stroke:.4pt)
    v(1fr)
    c(meta.title,size:24.8pt,bold:true)
    v(.7fr)
    c([#type im Fach #get("program",default:"Informatik")])
    if named and author not in ("",none,[]) {
      v(1.1fr)
      grid(columns:(.4fr,.6fr),align:(right+horizon,left+top),column-gutter:12mm,
        [vorgelegt von],
        {text(size:17.2pt,weight:"bold",author);if get("birth_details")!="" {parbreak();text(size:14.3pt)[geb. #get("birth_details")]}})
    }
    v(.5fr)
    line(length:100%,stroke:.4pt)
    v(1.3fr)
    c([angefertigt am])
    v(.6fr)
    c([Department Informatik])
    c([Lehrstuhl für Informatik 2])
    c([Programmiersysteme])
    c([Friedrich-Alexander-Universität Erlangen-Nürnberg])
    if named and get("chair",default:"")!="" {c([(#get("chair"))])}
    if named and (get("advisor")!="" or get("second_advisor")!="") {
      v(1fr)
      c([Betreuung:])
      if get("advisor")!="" {c(get("advisor"))}
      if get("second_advisor")!="" {c(get("second_advisor"))}
    }
    if named {
      let dates=()
      if get("start_date")!="" {dates+=([Beginn der Arbeit:],get("start_date"))}
      if get("submission_date")!="" {dates+=([Abgabe der Arbeit:],get("submission_date"))}
      if dates.len()>0 {
        v(.7fr)
        grid(columns:(1fr,1fr),column-gutter:7mm,align:(right+top,left+top),..dates)
      }
    }
    v(1fr)
    if named {
      odd()
      metadata("fau-content")
      set par(justify:true,leading:2.45pt,spacing:2.45pt,first-line-indent:12pt)
      if has("declaration") {slot("declaration")}
      else {[Ich versichere, dass ich die Arbeit selbstständig und ohne unzulässige fremde Hilfe sowie ausschließlich mit den angegebenen Hilfsmitteln und Quellen angefertigt habe. Wörtliche oder sinngemäße Übernahmen sind als solche gekennzeichnet. Die Arbeit wurde keiner anderen Prüfungsbehörde in gleicher oder ähnlicher Form vorgelegt.]}
      if get("rights")=="granted" {
        v(36pt)
        [Der Friedrich-Alexander-Universität Erlangen-Nürnberg, vertreten durch den Lehrstuhl für Informatik 2 (Programmiersysteme), wird für Forschung und Lehre ein einfaches, kostenloses, zeitlich und örtlich unbeschränktes Nutzungsrecht an den Arbeitsergebnissen einschließlich etwaiger Schutz- und Urheberrechte eingeräumt.]
      }
      if has("ai-documentation") {
        v(36pt)
        slot("ai-documentation")
      }
      v(45pt)
      [Erlangen#if get("submission_date")!="" {[, den #get("submission_date")]}]
      v(35pt)
      author
    }
    if has("assignment") and named {
      odd()
      metadata("fau-content")
      c(type,size:24.8pt,bold:true)
      v(16pt)
      [#strong[Thema:] #meta.title]
      parbreak()
      slot("assignment")
    }
  }
  odd()
  set page(numbering:"i",footer:front-footer(),header:none,footer-descent:28%)
  counter(page).update(1)
  set heading(numbering:"1.1",supplement:[Abschnitt])
  show heading: set text(font:latin-serif,weight:"bold",size:12pt)
  show heading: set block(sticky:true,above:18pt,below:9pt)
  show heading.where(level:1): set text(size:24.8pt)
  show heading.where(level:1): set block(below:28pt)
  show heading.where(level:2): set text(size:17.2pt)
  show heading.where(level:2): set block(below:14pt)
  show heading.where(level:3):set text(size:14.3pt)
  let front(t,b)={
    metadata("fau-content")
    v(50pt)
    h0(t)
    b
    odd()
  }
  if has("abstract") {
    front([Kurzzusammenfassung],{
      slot("abstract")
      if meta.keywords.len()>0 {parbreak();[#strong[Schlüsselwörter:] #meta.keywords]}
    })
  }
  if has("abstract-en") {
    front([Abstract],{
      slot("abstract-en")
      if meta.keywords_en.len()>0 {parbreak();[#strong[Keywords:] #meta.keywords_en]}
    })
  }
  if named and has("acknowledgements") {front([Danksagung],slot("acknowledgements"))}
  context if query(heading.where(outlined:true)).len()>0 {
    front([Inhaltsverzeichnis],outline(title:none,depth:3))
  }
  context if query(figure.where(kind:image,outlined:true)).len()>0 {
    front([Abbildungsverzeichnis],outline(title:none,target:figure.where(kind:image,outlined:true)))
  }
  context if query(figure.where(kind:table,outlined:true)).len()>0 {
    front([Tabellenverzeichnis],outline(title:none,target:figure.where(kind:table,outlined:true)))
  }
  if has("symbols") {front([Abkürzungsverzeichnis],slot("symbols"))}
  set page(numbering:"1",footer:body-footer(),header:body-header(),header-ascent:24%)
  counter(page).update(1)
  counter(heading).update(0)
  metadata("fau-content")
  let chapter=state("fau-chapter","")
  let figure-num(n)={
    let chapter-title=chapter.get()
    if chapter-title=="" {str(n)} else {[#chapter-title.#n]}
  }
  let begin-number(c)={
    chapter.update(c)
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
  }
  show figure.where(kind:image):set figure(supplement:[Abbildung],numbering:figure-num)
  show figure.where(kind:table):set figure(supplement:[Tabelle],numbering:figure-num)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption: set text(size:11pt)
  show figure.caption: cap => block(width:100%,sticky:cap.position==top,align(left,cap))
  show figure:set block(above:8pt,below:8pt)
  set math.equation(numbering:n=>[(#figure-num(n))],supplement:[Gleichung])
  set table(align:left+top)
  show table.cell:set align(left+top)
  show table.cell:set par(justify:false,first-line-indent:0pt)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(leading:2pt,spacing:2pt)
  set footnote.entry(clearance:16pt)
  {
    show heading.where(level:1): h => context {
      let n=counter(heading).get().first()
      if n>1 {odd()}
      metadata("fau-content")
      v(50pt)
      begin-number(str(n))
      h
    }
    slot("body")
  }
  if has("appendix") {
    odd()
    metadata("fau-content")
    v(50pt)
    h0([Anhang],listed:true)
    counter(heading).update(0)
    {
      set heading(numbering:"A.1",supplement:[Anhang])
      show heading.where(level:1):h=>context {
        let n=counter(heading).get().first()
        if n>1 {odd();metadata("fau-content");v(50pt)}
        begin-number(numbering("A",n))
        h
      }
      slot("appendix")
    }
  }
  if has("bibliography") {
    odd()
    metadata("fau-content")
    v(50pt)
    h0([Literatur])
    render-bib(slot("bibliography"),size:12pt,leading:2.45pt,hanging-indent:15pt)
  }
  if doctor and named {
    if has("publications") {odd();metadata("fau-content");v(50pt);h0([Publikationen]);slot("publications")}
    if has("contribution") {odd();metadata("fau-content");v(50pt);h0([Erklärung zum Eigenanteil]);slot("contribution")}
    if has("biography") {odd();metadata("fau-content");v(50pt);h0([Lebenslauf]);slot("biography")}
    if has("declaration") {odd();metadata("fau-content");v(50pt);h0([Selbstständigkeitserklärung]);slot("declaration")}
  }

  if (not doctor) and not meta.is_blind and ("publications", "contribution", "biography",).any(k=>slots.at(k,default:none) not in (none,"",[],[ ],())) {
    block(width:100%,above:5pt,below:3pt,inset:5pt,stroke:.5pt,text(if meta.lang_code == "de" { "Publikationen, Erklärung zum Eigenanteil und Lebenslauf gehören zur Dissertation. Wählen Sie Doktorarbeit, um diese Abschnitte zu prüfen." } else { "These publication, contribution and biography sections belong to the doctoral format. Choose Doctorate to review them." }))
  }
}
