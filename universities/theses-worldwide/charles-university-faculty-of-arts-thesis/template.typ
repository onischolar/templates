#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  let val(k) = meta.at(k, default: "")
  let filled(k) = val(k) not in (none, "", [])
  let s(k) = slots.at(k, default: none)
  let has(k) = s(k) not in (none, [], [ ])
  let cs = val("document_language") != "en"
  let tr(c,e) = if cs { c } else { e }
  let named = not meta.is_blind
  let names = if named { meta.authors.map(a => a.name).filter(x => x not in ("", none)) } else { () }
  let title-ok = meta.title not in (none, "", [])
  let title-cs = if cs { meta.title } else { val("translated_title") }
  let title-en = if cs { val("translated_title") } else { meta.title }
  let degree = if val("degree") == "bachelor" { [Bakalářská práce] } else { [Diplomová práce] }
  let work = ("acknowledgements", "declaration", "abstract", "abstract-cs", "abstract-en", "body", "bibliography", "data-availability", "appendix", "abbreviations").any(has)
  let lead = if val("line_spacing") == "1.2" { 2.4pt } else { 6pt }
  show: oni-academic-defaults
  show: oni-figures
  set document(title: if title-ok { meta.title } else { degree }, author: names)
  set page(paper: "a4", margin: (x: 30mm, top: 25mm, bottom: 20mm), numbering: none)
  set text(font: ("Times New Roman",) + latin-serif, size: 14pt, lang: "cs", top-edge: 1em, bottom-edge: 0pt)
  set par(leading: 6pt, spacing: 6pt, justify: false)
  {
    align(center, {
      block([Univerzita Karlova])
      block(above: 11pt, [Filozofická fakulta])
      if filled("department") {
        v(27pt)
        block(val("department"))
      }
      v(80pt)
      block(text(size:24pt, degree))
      if names.len() > 0 {
        v(36pt)
        block(names.join(", "))
      }
      v(36pt)
      if title-cs not in (none, "", []) { block(title-cs) }
      if title-en not in (none, "", []) { block(above: 11pt, title-en) }
    })
    if named and (filled("supervisor") or filled("program") or filled("year")) {
      v(1fr)
      grid(columns: (37%, 1fr), align: left + top, column-gutter: 9pt,
        if filled("year") { [Praha #val("year")] } else { [] },
        {
          if filled("program") { [Studijní program: #val("program")]; parbreak() }
          if filled("supervisor") { [Vedoucí práce: #val("supervisor")] }
        }
      )
      v(90pt)
    }
  }
  if work {
    set page(margin: (left: 35mm, right: 15mm, top: 25mm, bottom: 20mm))
    pagebreak(weak: true)
    set text(size: 12pt, lang: tr("cs", "en"))
    set par(leading: lead, spacing: lead, first-line-indent: (amount: 12.5mm, all: true), justify: true)
    show heading: set par(first-line-indent: 0pt)
    show heading: set block(above: 12pt, below: lead, sticky: true)
    show heading: set text(weight: "bold", size: 12pt)
    show heading.where(level: 1): set text(size: 14pt)
    show heading.where(level: 3): set text(weight: "regular", style: "italic")
    set heading(numbering: "1.1", supplement: tr([Kapitola], [Chapter]))
    let front(k,t) = if has(k) {
      heading(level: 1, numbering: none, outlined: false, t)
      s(k)
      pagebreak(weak: true)
    }
    if named {
      front("acknowledgements", tr([Poděkování], [Acknowledgements]))
      if has("declaration") {
        v(1fr)
        heading(level: 1, numbering: none, outlined: false, [Prohlášení])
        s("declaration")
        v(18pt)
        if filled("declaration_date") { block(val("declaration_date")) }
        if names.len() > 0 { align(right, names.join(", ")) }
        v(54pt)
        pagebreak(weak: true)
      }
    }
    if filled("keywords_cs") or filled("keywords_en") or meta.keywords_list.len() > 0 {
      set par(first-line-indent:0pt,justify:false)
      if filled("keywords_cs") or (cs and meta.keywords_list.len() > 0) {
        heading(level:1,numbering:none,outlined:false,[Klíčová slova (česky)])
        if filled("keywords_cs") { val("keywords_cs") } else { meta.keywords_list.join(", ") }
      }
      if filled("keywords_en") or (not cs and meta.keywords_list.len() > 0) {
        v(45pt)
        heading(level:1,numbering:none,outlined:false,[Klíčová slova (anglicky)])
        if filled("keywords_en") { val("keywords_en") } else { meta.keywords_list.join(", ") }
      }
      pagebreak(weak:true)
    }
    if has("abstract") or has("abstract-cs") or has("abstract-en") {
      if has("abstract-cs") or (cs and has("abstract")) {
        heading(level:1,numbering:none,outlined:false,[Abstrakt (česky)])
        s(if has("abstract-cs") {"abstract-cs"} else {"abstract"})
      }
      if has("abstract-en") or (not cs and has("abstract")) {
        v(25pt)
        heading(level:1,numbering:none,outlined:false,[Abstract (in English)])
        s(if has("abstract-en") {"abstract-en"} else {"abstract"})
      }
      pagebreak(weak:true)
    }
    context if query(heading.where(outlined:true)).len()>0 {
      heading(level:1,numbering:none,outlined:false,tr([Obsah],[Contents]))
      set par(first-line-indent:0pt,spacing:lead,justify:false)
      outline(title:none,depth:3,indent:1em)
      pagebreak(weak:true)
    }
    front("abbreviations",tr([Seznam zkratek],[List of Abbreviations]))
    set page(numbering:"1",number-align:right+bottom,
      header:if filled("running_title") {align(right,text(size:10pt,style:"italic",val("running_title")))} else {none})
    if has("body") or has("bibliography") or has("data-availability") or has("appendix") {
      set figure(gap:5pt)
      set figure.caption(separator:[ ])
      show figure.where(kind:image):set figure(supplement:tr([Obrázek],[Figure]))
      show figure.where(kind:table):set figure(supplement:tr([Tabulka],[Table]))
      show figure.where(kind:image):set figure.caption(position:bottom)
      show figure.where(kind:table):set figure.caption(position:bottom)
      show figure.caption:set text(size:10pt)
      show figure.caption:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
      show figure.caption:set block(width:100%,sticky:true)
      show figure.caption:set align(left)
      set table(align:left+top,inset:4pt)
      show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
      show footnote.entry:set text(size:10pt)
      show footnote.entry:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
      set math.equation(numbering:"(1)")
      show heading.where(level:1,body:[Úvod]):set heading(numbering:none)
      show heading.where(level:1,body:[Závěr]):set heading(numbering:none)
      show heading.where(level:1,body:[Introduction]):set heading(numbering:none)
      show heading.where(level:1,body:[Conclusion]):set heading(numbering:none)
      show heading.where(level:1):h=>{
        pagebreak(weak:true)
        h
      }
      if has("body") { s("body") }
      if has("bibliography") {
        heading(level:1,numbering:none,tr([Seznam použité literatury a dalších zdrojů],[References]))
        render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead,hanging-indent:12.5mm)
      }
      if has("data-availability") {
        heading(level:1,numbering:none,tr([Dostupnost výzkumných dat],[Research Data Availability]))
        s("data-availability")
      }
      context if query(figure.where(kind:image,outlined:true)).len() > 0 {
        heading(level:1,numbering:none,tr([Seznam obrázků],[List of Figures]))
        outline(title:none,target:figure.where(kind:image,outlined:true))
      }
      context if query(figure.where(kind:table,outlined:true)).len() > 0 {
        heading(level:1,numbering:none,tr([Seznam tabulek],[List of Tables]))
        outline(title:none,target:figure.where(kind:table,outlined:true))
      }
      if has("appendix") {
        counter(heading).update(0)
        set heading(numbering:(..nums)=>[#tr([Příloha],[Appendix]) #numbering("1.1",..nums.pos())],supplement:none)
        s("appendix")
      }
    }
  }
}
