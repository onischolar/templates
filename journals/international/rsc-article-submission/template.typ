#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let value(k) = meta.at(k, default: "")
  let journal = value("journal_name")
  let authors = if meta.is_blind { () } else { meta.authors }
  let author-units(a)=a.at("affiliation_list",default:()).map(u=>{let en=u.at("name_en",default:"");if en!=""{en}else{u.name}}).filter(u=>u!="").dedup()
  let units=authors.map(author-units).flatten().dedup()
  let present = authors.filter(a => a.at("present_address", default: "") not in (none,""))
  let address-mark(i) = ("†","‡","§","¶","‖").at(calc.rem(i,5)) * (calc.floor(i/5)+1)
  let corresponding = authors.filter(a => a.at("corresponding", default: false) and a.at("email", default: "") != "")
  let gap = 18.4pt
  let wide = 527pt
  let odd(n) = calc.odd(n)
  let sn = numbering.with("a")
  let lead = 5.05pt
  let part=value("document_part")
  let has(v)=v not in (none,"",[],[ ])
  let si=slots.at("supplementary-information",default:none)
  let cover=if meta.is_blind{none}else{slots.at("cover-letter",default:none)}
  let refs()={
    let b=slots.at("bibliography",default:none)
    let manual=slots.at("bib_manual",default:none)
    if has(b) or has(manual){
      heading(numbering:none)[Notes and references]
      if has(b){render-bib(b,size:9pt,leading:5pt,entry-spacing:5pt,hanging-indent:11pt)}else{manual}
    }
  }
  set document(title: if meta.title == "" { "Untitled manuscript" } else { meta.title }, author: authors.map(a => a.name))
  set text(font: latin-serif, size: 9pt, lang: meta.lang_code, top-edge: 0.8em, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 9pt, all: true), leading: lead, spacing: lead, justify: true)
  set page(paper: "us-letter", margin: (x: 42.5pt, top: 53pt, bottom: 49pt), columns: 2,
    footer: context {
      let pn = counter(page).get().first()
      set text(font: latin-sans, size: 7pt)
      set par(first-line-indent: 0pt)
      if odd(pn) { align(right, [#if journal != "" [#journal #h(3pt) | #h(3pt)] #pn]) }
      else { align(left, [#pn #if journal != "" [#h(3pt) | #h(3pt) #journal]]) }
    })
  set columns(gutter: gap)
  let cover-file()={
    set page(columns:1,footer:none)
    set text(size:12pt)
    set par(first-line-indent:0pt,leading:6pt,spacing:8pt,justify:false)
    heading(numbering:none)[Cover letter]
    if has(cover){cover}
  }
  if part=="cover"{if has(cover){cover-file()};return}
  if part=="supporting"{
    set page(columns:1,footer:context align(right,text(size:7pt,[S#counter(page).display()])))
    set text(size:11pt)
    set par(leading:5pt,spacing:5pt,first-line-indent:0pt,justify:false)
    if has(si){
      heading(numbering:none)[Supplementary Information]
      if has(meta.title){align(center,text(size:14pt,weight:"bold",meta.title))}
      if authors.len()>0{align(center,authors.map(a=>a.name).join(", "))}
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      show figure.where(kind:image):set figure(supplement:[Fig.],numbering:n=>"S"+str(n))
      show figure.where(kind:table):set figure(numbering:n=>"S"+str(n))
      show figure.where(kind:table):set figure.caption(position:top)
      set math.equation(numbering:n=>[(S#n)])
      si
      refs()
    }
    return
  }
  let front = block(width: wide, {
    set par(first-line-indent: 0pt, justify: false, leading: 5pt, spacing: 5pt)
    if journal != "" { text(font: latin-sans, weight: "bold", size: 23.8pt, journal) }
    v(if journal == "" { 67pt } else { 44pt })
    pad(left: 145.5pt, {
      block(sticky: true, below: 13pt, text(font: latin-sans, size: 14.3pt, weight: "bold", meta.title))
      if authors.len() > 0 {
        text(font: latin-sans, size: 10pt, authors.map(a => {
          let mark=author-units(a).map(u=>sn(units.position(x=>x==u)+1)).join(",")
          let star = if a.at("corresponding", default: false) { "*" } else { "" }
          let current = present.position(u=>u==a)
          [#a.name#super(star + mark + if current!=none {address-mark(current)} else {""})]
        }).join([, ], last: [ and ]))
      }
      if "abstract" in slots { v(24pt); slots.abstract }
    })
    v(13pt)
  })
  context {
    if measure(front, width: wide).height < 460pt {
      place(top, scope: "parent", float: true, clearance: 0pt, front)
    } else {
      set page(columns: 1)
      front
    }
  }
  if units.len() > 0 or corresponding.len() > 0 or present.len() > 0 {
    place(bottom + left, scope: "parent", float: true, clearance: 8pt, block(width: 254pt, {
      set text(size: 7pt, style: "italic")
      set par(first-line-indent: 0pt, leading: 3pt, spacing: 3pt, justify: false)
      line(length: 100%, stroke: 0.3pt)
      for (i, u) in units.enumerate() { [#super(sn(i + 1)) #u]; parbreak() }
      for a in corresponding { [#super(text("*")) #a.name; E-mail: #link("mailto:" + a.email, a.email)]; parbreak() }
      for (i,a) in present.enumerate(){ [#super(address-mark(i)) Present address (#a.name): #a.present_address];parbreak() }
    }))
  }
  set heading(numbering: "1.1")
  show heading: set text(font: latin-sans, weight: "bold", size: 9pt)
  show heading.where(level: 1): set text(size: 12pt)
  show heading.where(level: 3): set text(style: "italic")
  show heading.where(level: 4): set text(style: "italic", weight: "regular")
  show heading: set block(above: 8pt, below: 5pt)
  show heading: set par(first-line-indent: 0pt, justify: false, leading: 4pt)
  show figure.where(kind: image): set figure(supplement: [Fig.])
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.caption: set figure.caption(separator: h(0.5em))
  show figure.caption: set text(font: latin-sans, size: 8pt)
  show figure.caption: set par(first-line-indent: 0pt, justify: false, leading: 4pt)
  show table: set text(font: latin-sans, size: 8pt)
  show footnote.entry: set text(size: 7pt)
  show footnote.entry: set par(first-line-indent: 0pt)
  let statement(label, v) = if v != "" { heading(numbering: none, label); v }
  let supplied(k, label) = if k in slots { statement(label, slots.at(k)) }
  slots.body
  if not meta.is_blind {
    statement([Author contributions], value("contributions"))
    statement([Funding], value("funding"))
  }
  statement([Conflicts of interest], value(if meta.is_blind { "anonymous_conflicts" } else { "conflicts" }))
  statement([Data availability], value(if meta.is_blind { "anonymous_data" } else { "data" }))
  if not meta.is_blind { supplied("acknowledgements", [Acknowledgements]) }
  refs()
  if has(slots.at("appendix",default:none)) {
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    show heading.where(level:1): h => {
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      context {
        let n=counter(heading).at(h.location()).first()
        block(width:100%,sticky:true,[Appendix #numbering("A",n)#if h.body != [Appendix]{[. #h.body]}])
      }
    }
    let appendix-number(n)=[#numbering("A",counter(heading).get().first()).#n]
    set figure(numbering:appendix-number)
    set math.equation(numbering:n=>[(#appendix-number(n))])
    let contents=slots.at("appendix",default:none)
    let nodes=contents.fields().at("children",default:(contents,))
    if not nodes.any(h=>h.func()==heading and (h.fields().at("level",default:auto)==1 or (h.fields().at("level",default:auto)==auto and h.fields().at("depth",default:1)==1))) {
      heading[Appendix]
    }
    contents
  }
  if has(si){
    if part=="preview"{
      pagebreak(weak:true)
      heading(numbering:none)[Supplementary Information]
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      show figure.where(kind:image):set figure(supplement:[Fig.],numbering:n=>"S"+str(n))
      show figure.where(kind:table):set figure(numbering:n=>"S"+str(n))
      show figure.where(kind:table):set figure.caption(position:top)
      set math.equation(numbering:n=>[(S#n)])
      si
    }else{
      block(width:100%,above:6pt,below:6pt,text(style:"italic",[Supplementary information is supplied as a separate file.]))
    }
  }
  if has(cover){
    if part=="preview"{pagebreak(weak:true);cover-file()}
    else{block(width:100%,above:6pt,below:6pt,text(style:"italic",[Cover letter is supplied separately.]))}
  }
}
