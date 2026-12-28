#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show: oni-figures.with(layout: p => {
    let title = {
      p.captions
      if p.note != none { align(center, p.note) }
    }
    if p.above {
      block(sticky: true, title)
      p.body
    } else {
      p.body
      title
    }
    p.footnotes
  })
  let get(k, d: "") = {
    let x = meta.at(k, default: d)
    if x == none { d } else { x }
  }
  let s(k) = slots.at(k, default: none)
  let has(x) = x not in (none, "", [], [ ])
  let hu = meta.lang_code != "en"
  let tr(h, e) = if hu { h } else { e }
  let deg = get("degree", d: "bsc")
  let kind = if deg == "msc" { tr("diplomamunka", "thesis") } else { tr("szakdolgozat", "thesis") }
  let named = not meta.is_blind
  let candidate = if named and meta.authors.len() > 0 { meta.authors.first().name } else { "" }
  let internal = get("archive_mode", d: "internal") != "public"
  let inline-empty(v) = if has(v) { v } else { [—] }
  let next() = pagebreak(weak: true)
  let fs = 12pt
  let lead = 8.7pt
  let pitch = fs + lead
  let single = 1.8pt
  set document(title: meta.title, author: if has(candidate) { (candidate,) } else { () })
  set text(font: latin-serif, size: fs, top-edge: fs, bottom-edge: 0pt, lang: if hu { "hu" } else { "en" }, region: "HU", fill: black)
  set par(leading: lead, spacing: lead, justify: true, first-line-indent: 0pt)
  set page(paper: "a4", margin: (left: 3cm, right: 2.5cm, y: 2.5cm), numbering: none)
  {
    set par(justify: false, leading: single, spacing: single)
    v(177pt)
    align(center, text(size: 20pt, top-edge: 20pt, weight: "bold", upper(kind)))
    v(1fr)
    align(right, text(size: 16pt, top-edge: 16pt, [#tr("Név", "Name"): #inline-empty(candidate)]))
    v(0.52fr)
    align(center, {
      text(size: 16pt, weight: "bold", [Debrecen])
      v(16pt)
      text(size: 16pt, weight: "bold", get("year"))
    })
    v(95pt)
  }
  next()
  {
    set par(justify: false, leading: lead, spacing: lead)
    align(center, {
      v(105pt)
      text(size: 20pt, top-edge: 20pt, weight: "bold", upper(kind))
      v(1fr)
      text(size: 20pt, top-edge: 20pt, weight: "bold", meta.title)
      v(1.4fr)
      text(size: 16pt, top-edge: 16pt, weight: "bold", [#tr("Készítette:", "by") #inline-empty(candidate)])
      v(12pt)
      text(size: 16pt, [#get("programme") #if hu { if deg == "msc" { [MSc szakos hallgató] } else if deg == "postgraduate" { [szakirányú továbbképzési szak] } else { [BSc szakos hallgató] } } else { if deg == "msc" { [MSc] } else if deg == "postgraduate" { [Postgraduate programme] } else { [BSc] } }])
      v(60pt)
      text(size: 16pt, [Debrecen])
      v(14pt)
      text(size: 16pt, get("year"))
      v(135pt)
    })
  }
  next()
  if internal and named and has(s("task-sheet")) {
    s("task-sheet")
    next()
  }
  if internal and named {
    set par(leading: single, spacing: 6pt, justify: true)
    v(24pt)
    align(center, {
      strong(tr([NYILATKOZAT], [DECLARATION]))
      v(6pt)
      tr([#upper(kind) KÉSZÍTÉSÉRE VONATKOZÓ SZABÁLYOK BETARTÁSÁRÓL], [ON COMPLIANCE WITH THE RULES FOR THE PREPARATION OF THE THESIS])
    })
    v(22pt)
    if has(s("declaration")) {
      s("declaration")
    } else if hu {
      [Alulírott #inline-empty(candidate) (név), #inline-empty(get("student_id")) (Neptun kód) jogi és etikai felelősségem tudatában jelen nyilatkozat aláírásával kijelentem, hogy a(z) #meta.title című #kind önálló munkám, a #kind készítése során betartottam a szerzői jogról szóló 1999. évi LXXVI. tv. szabályait, valamint az Egyetem által előírt, a #kind készítésére vonatkozó szabályokat, különösen a hivatkozások és idézések tekintetében.]
      parbreak()
      [Kijelentem továbbá, hogy a #kind készítése során az önálló munka kitétel tekintetében a témavezetőt és a konzulenst nem tévesztettem meg.]
      parbreak()
      [Kijelentem, hogy ahol nem a saját eredményeimet, szavaimat vagy gondolataimat idéztem, azt a #(if deg=="msc"{"diplomamunkában"}else{"szakdolgozatban"}) minden esetben, beazonosítható módon feltüntettem, a #(if deg=="msc"{"diplomamunkában"}else{"szakdolgozatban"}) található fotók és ábrák közlésével pedig mások szerzői jogait nem sértem.]
      parbreak()
      [Kijelentem, hogy a #kind készítése során betartottam a mesterséges intelligenciára (a továbbiakban: MI) vonatkozó kari szabályzatot.]
      parbreak()
      [Tudomásul veszem, hogy az MI által létrehozott tartalom hivatkozás vagy megjelölés nélküli felhasználása a #kind elkészítése során a plágiummal azonos elbírálás alá esik és kijelentem, hogy nem került bemutatásra saját munkaként a #(if deg=="msc"{"diplomamunkában"}else{"szakdolgozatban"}).]
      parbreak()
      [Kijelentem, hogy az elektronikusan feltöltött és a papír alapú #kind mindenben megegyezik (TVSZ 27. § (8) alapján).]
      parbreak()
      [Jelen nyilatkozat aláírásával tudomásul veszem, hogy amennyiben bizonyítható, hogy a #(if deg=="msc"{"diplomamunkát"}else{"szakdolgozatot"}) nem magam készítettem vagy a #(if deg=="msc"{"diplomamunkával"}else{"szakdolgozattal"}) kapcsolatban szerzői jogsértés ténye merül fel, a Debreceni Egyetem megtagadja a #kind befogadását és ellenem fegyelmi eljárást indíthat.]
      parbreak()
      [A #kind befogadásának megtagadása és a fegyelmi eljárás indítása nem érinti a szerzői jogsértés miatti egyéb (polgári jogi, szabálysértési jogi, büntetőjogi) jogkövetkezményeket.]
    } else {
      [Being aware of my legal and ethical responsibility, I, #inline-empty(candidate) (name), #inline-empty(get("student_id")) (Neptun code), declare by signing this declaration that the thesis titled #meta.title is my independent work, during the preparation of which I have complied with the rules of the Copyright Act LXXVI of 1999 and the rules of the University concerning the thesis writing, especially with regard to references and citations. I also declare that, with regard to the passage about working independently, I have misled neither my supervisor nor the consultant(s) during the preparation of my thesis.]
      parbreak()
      [I declare that I have indicated in the thesis in an identifiable way all parts where I have quoted results, words or ideas other than my own, and that I do not infringe the copyright of others by publishing photographs and illustrations in the thesis.]
      parbreak()
      [I declare that I have complied with the Faculty's policy on Artificial Intelligence (AI) in the preparation of this thesis.]
      parbreak()
      [I acknowledge that the use of content created by AI without reference or attribution in the thesis is considered as plagiarism and I declare that it has not been presented as my own work.]
      parbreak()
      [I declare that the electronic, uploaded version of my thesis and the bound copies are identical in all respects (according to § 27 (8) of the Rules and Regulations of the University of Debrecen).]
      parbreak()
      [By signing this declaration, I acknowledge that if it can be proven that I did not prepare the thesis myself or if there is evidence of copyright infringement in connection with the thesis, the University of Debrecen may refuse to accept the thesis and may initiate disciplinary proceedings against me.]
      parbreak()
      [The refusal to admit the thesis and the initiation of disciplinary proceedings do not affect other legal consequences (civil, criminal, misdemeanour) for copyright infringement.]
    }
    v(18pt)
    [#tr("Kelt:", "Debrecen,") #inline-empty(get("date"))]
    v(26pt)
    align(left, {
      line(length: 42%, stroke: .6pt)
      tr([Hallgató aláírása], [Student’s signature])
    })
    next()
  }
  let front-h(c, listed: false) = {
    show heading: set text(size: 16pt, top-edge: 16pt, weight: "bold")
    show heading: set block(above: 0pt, below: lead, sticky: true)
    heading(level: 1, numbering: none, outlined: listed, c)
  }
  let hungarian = if hu and has(s("abstract")) { s("abstract") } else { s("abstract-hu") }
  let english = if hu { s("abstract-en") } else { s("abstract") }
  if has(hungarian) {
    front-h([Magyar nyelvű összefoglaló])
    text(lang: "hu", hungarian)
    if hu and has(s("abstract")) and has(s("abstract-hu")){block(width:100%,above:8pt,below:8pt,text(weight:"regular",style:"normal",tr([A magyar összefoglaló már az Összefoglaló mezőből jelenik meg. Egyesítse a szöveget egyetlen összefoglalóban.],[The Hungarian summary already uses the primary Abstract field. Combine both texts into one summary.])))}
    if has(english) { v(pitch) }
  }
  if has(english) {
    front-h([Summary in English])
    text(lang: "en", english)
  }
  if has(hungarian) or has(english) { next() }
  set page(numbering: "1", footer-descent: 1.25cm - 12pt, footer: context align(center, move(dx: -2.5mm, counter(page).display("1"))))
  counter(page).update(1)
  front-h(tr([Tartalomjegyzék], [Table of contents]))
  {
    show outline.entry: set text(size: 12pt, weight: "regular")
    show outline.entry: set block(above: 0pt, below: lead)
    outline(title: none, depth: 3, indent: 1.2em)
  }
  next()
  let listing(title, target) = context if query(target).len() > 0 {
    front-h(title, listed: true)
    show outline.entry: set block(above: 0pt, below: lead)
    outline(title: none, target: target)
    next()
  }
  listing(tr([Ábrajegyzék], [List of figures]), figure.where(kind: image))
  listing(tr([Táblázatok jegyzéke], [List of tables]), figure.where(kind: table))
  if has(s("abbreviations")) {
    front-h(tr([Rövidítések magyarázata], [List of Abbreviations]), listed: true)
    s("abbreviations")
    next()
  }
  if named and has(s("acknowledgements")) {
    front-h(tr([Köszönetnyilvánítás], [Acknowledgements]), listed: true)
    s("acknowledgements")
    next()
  }
  counter(heading).update(0)
  set heading(numbering: "1.1.1")
  show heading: set text(weight: "bold")
  show heading: set par(justify: false, first-line-indent: 0pt, leading: lead, spacing: lead)
  show heading: set block(above: lead, below: lead, sticky: true)
  show heading.where(level: 1): set text(size: 16pt, top-edge: 16pt)
  show heading.where(level: 2): set text(size: 14pt, top-edge: 14pt)
  show heading.where(level: 3): set text(size: 13pt, top-edge: 13pt)
  show heading.where(level: 4): set text(size: 13pt, top-edge: 13pt)
  show heading.where(level: 5): set text(size: 13pt, top-edge: 13pt)
  show figure.where(kind: table): set figure(supplement: if hu { [] } else { [Table] }, numbering: if hu { n => [#n. táblázat] } else { "1" })
  show figure.where(kind: image): set figure(supplement: if hu { [] } else { [Figure] }, numbering: if hu { n => [#n. ábra] } else { "1" })
  set figure.caption(separator: [: ])
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.caption: set text(size: 12pt)
  show figure.caption: set par(justify: false, leading: lead, spacing: lead)
  show figure.caption: c => block(width: 100%, sticky: c.position == top, align(center, c))
  show figure: set block(above: lead, below: lead)
  set table(align: left + top, stroke: .6pt)
  show table.cell: set par(justify: false, leading: single, spacing: single)
  set math.equation(numbering: "(1)", supplement: tr([egyenlet], [Equation]))
  show footnote.entry: set par(leading: single, spacing: single)
  let segments(body) = {
    let parts = ()
    let title = none
    let carry = ()
    let data = ()
    let empty(x) = x in ([], [ ]) or x.func() == parbreak
    for x in body.at("children", default: (body,)) {
      if x.func() == heading and x.fields().at("depth", default: x.fields().at("level", default: 1)) == 1 {
        let k = data.enumerate().filter(p => not empty(p.last())).last(default: none)
        let markers = if k != none and k.last().func() == (context []).func() { data.slice(k.first()) } else { () }
        if markers.len() > 0 { data = data.slice(0, k.first()) }
        if title != none or data.any(x => not empty(x)) { parts.push((title, carry, data)) }
        title = x
        carry = markers
        data = ()
      } else { data.push(x) }
    }
    if title != none or data.len() > 0 { parts.push((title, carry, data)) }
    parts
  }
  if has(s("body")) {
    set par(spacing:lead+6pt)
    show heading.where(level:2).or(heading.where(level:3)).or(heading.where(level:4)).or(heading.where(level:5)):set block(above:lead+7pt,below:lead,sticky:true)
    for (i, (h, markers, data)) in segments(s("body")).enumerate() {
      if h != none {
        if i > 0 { next() }
        markers.join()
        let unnumbered = h.body in ([Bevezetés], [Introduction], [Összefoglalás], [Summary])
        if unnumbered {
          {
            set heading(numbering: none)
            h
            data.join()
          }
          if i == 0 { counter(heading).update(0) }
        } else {
          h
          data.join()
        }
      } else { data.join() }
    }
  }
  if has(s("bibliography")) or has(s("bib_manual")) {
    next()
    front-h(tr([Irodalomjegyzék], [Bibliography]), listed: true)
    render-bib(s("bibliography"), size: fs, leading: lead, entry-spacing: lead, hanging-indent: 2em)
  }
  if has(s("appendix")) {
    next()
    set page(numbering: none, footer: [])
    set heading(numbering: none)
    front-h(tr([Mellékletek], [Appendices]), listed: true)
    set text(size: fs, top-edge: fs)
    s("appendix")
  }
}
