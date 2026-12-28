#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind {
    let review-slots = slots
    for (original, anonymous) in (("data-availability", "anonymous-data-availability"),) {
      let _ = review-slots.remove(original, default: none)
      if anonymous in slots { review-slots.insert(original, slots.at(anonymous)) }
    }
    review-slots
  } else { slots }
  show: oni-academic-defaults
  let value(k) = meta.at(k, default: "")
  let venue=value("venue")
  let esem=venue=="esem"
  let blind=meta.is_blind
  let itp=venue=="itp"
  let cpm=venue=="cpm-review"
  let concur=venue=="concur"
  let part=if itp{meta.at("itp_part",default:"main")}else if concur or cpm {meta.at("concur_part",default:"proof")}else{"proof"}
  let cpm-review=cpm and part=="proof"
  let cover=venue in ("isaac-review","stacs-review","mfcs-review") or cpm-review
  let disc=venue=="disc"
  let title=if disc and value("disc_type")=="brief" and meta.title!="" and not meta.title.starts-with("Brief Announcement:"){ "Brief Announcement: "+meta.title }else if venue=="icdt-action" and meta.title!="" and not meta.title.starts-with("Database Theory in Action:"){ "Database Theory in Action: "+meta.title }else{meta.title}
  let auth = if blind { () } else { meta.authors }
  let series = [Leibniz International Proceedings in Informatics]
  let short = if value("short_title") != "" { value("short_title") } else { title }
  let nr = if blind { "" } else { value("article_number") }
  let headline(n) = if nr != "" { nr + ":" + str(n) } else { str(n) }
  set document(title: title, author: auth.map(a => a.name))
  set page(paper: "a4", margin: (inside: 90.7pt, outside: 107.7pt, top: 96pt, bottom: 115pt),
    header-ascent: 26pt, header: context {
      let pn = counter(page).get().first()
      if pn > 1 {
        set text(font: ("Latin Modern Sans",) + latin-sans, size: 10.5pt, weight: "bold")
        let head = if calc.odd(pn) {if blind {[Anonymous author(s)]} else if value("short_authors") != "" { value("short_authors") } else {auth.map(a=>a.name).join(", ")}} else { short }
        let num=headline(pn)
        let nw=measure(num).width
        if calc.odd(pn) {
          grid(columns:(1fr,auto),align:(left,right),column-gutter:0pt,head,move(dx:25pt+nw,num))
        } else {
          grid(columns:(auto,1fr),align:(left,left),column-gutter:0pt,move(dx:-42pt,num),move(dx:-nw,head))
        }
      }
    },
    footer: context {
      if counter(page).get().first() == 1 and not blind and value("conference") != "" and not cpm-review and part!="supplement" {
        set text(size: 7pt)
        [© #auth.map(a=>a.name).join(", ", last: " and "); licensed under Creative Commons License CC-BY 4.0.]
        linebreak()
        [#value("conference") #if nr != "" [· Article No. #nr]]
        if value("editors") != "" {linebreak();[Editors: #value("editors")]}
        linebreak()
        series
      }
    })
  set text(font: ("Latin Modern Roman",) + latin-serif, size: 10pt, lang: meta.lang_code, top-edge: 1em, bottom-edge: 0pt)
  set par(justify: true, leading: 3pt, spacing: 3pt, first-line-indent: 15pt)
  set heading(numbering: "1.1")
  show heading: set text(font: ("Latin Modern Sans",) + latin-sans, weight: "bold", size: 10.5pt)
  show heading.where(level: 1): set text(size: 12pt)
  show heading.where(level: 2): set text(size: 12pt)
  show heading.where(level: 3): set text(size: 12pt)
  show heading.where(level: 4): set text(size: 10.5pt)
  show heading: set block(above: 13pt, below: 8pt, sticky: true)
  show heading: set par(first-line-indent: 0pt, justify: false)
  show heading.where(level: 1): it => block(sticky:true,above:13pt,below:8pt,width:100%,context {
    if it.numbering == none {it.body}
    else {
      let n=numbering(it.numbering,..counter(heading).at(it.location()))
      box(fill:rgb("#fcc712"),inset:(x:2pt,y:0pt),n)
      h(8pt)
      it.body
    }
  })
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.caption: set text(size: 9pt)
  show figure.caption: set par(first-line-indent: 0pt)
  show table: set text(size: 9pt)
  show footnote.entry: set par.line(numbering: none)
  show footnote.entry: set text(size: 8.5pt)
  show footnote.entry: set par(first-line-indent: 0pt)
  show figure: set par.line(numbering: none)
  if part!="supplement" {
    set par(first-line-indent: 0pt, justify: false)
    v(-22pt)
    block(sticky: true, below: 10pt, text(font: ("Latin Modern Sans",) + latin-sans, weight: "bold", size: 17.2pt, title))
    if itp and value("itp_type")=="short"{block(below:8pt,text(font:("Latin Modern Sans",)+latin-sans,size:12pt,weight:"bold")[Short paper])}
    if blind and venue=="fsttcs" {
      block(above:5pt,below:3pt,text(size:12pt,weight:"bold")[Submission #if value("submission_number")!=""{value("submission_number")}else{[number]}])
    }else if blind and not cover {block(above:5pt,below:3pt,text(size:12pt,weight:"bold")[Anonymous author(s)])}
    for a in auth {
      block(above: 5pt, below: 3pt, sticky: a.at("affiliation", default: "") != "" or a.at("email", default: "") != "", text(size: 12pt, weight: "bold", a.name))
      let u = a.at("affiliation_list",default:()).map(x=>if x.at("name_en",default:"")!=""{x.name_en}else{x.name}).join("; ")
      let email = a.at("email", default: "")
      if u != "" { block(text(size: 9pt, u)) }
      if email != "" { block(text(size: 9pt, link("mailto:" + email, email))) }
      if a.at("orcid", default: "") != "" {
        let id = a.orcid
        block(text(size: 9pt, link(if id.starts-with("https://orcid.org/") { id } else {"https://orcid.org/" + id}, [ORCID: #id])))
      }
    }
    if "abstract" in slots {
      set text(size: 9pt)
      block(above: 14pt, below: 10pt, {
        grid(columns: (20pt, auto, 1fr), align: horizon,
          line(length: 100%, stroke: 0.4pt), [#h(4pt)#text(font: ("Latin Modern Sans",) + latin-sans, weight: "bold", size: 10.5pt)[Abstract]#h(4pt)], line(length: 100%, stroke: 0.4pt))
        v(4pt)
        show strong: set text(font:("Latin Modern Sans",)+latin-sans,size:10pt) if esem
        slots.abstract
      })
    }
    let meta-field(k, title) = if value(k) != "" { block(above: 5pt, text(size: 9pt, [#text(font: ("Latin Modern Sans",) + latin-sans, weight: "bold", title) #value(k)])) }
    let keywords()=if meta.keywords_list.len()>0 {
      block(above:5pt,text(size:9pt,[#text(font:("Latin Modern Sans",)+latin-sans,weight:"bold")[Keywords and phrases] #meta.keywords_list.join(", ")]))
    }
    if venue=="isaac-review" or cpm-review{keywords()}
    if cover{pagebreak(weak:true)}
    meta-field("classification", [2012 ACM Subject Classification])
    if venue!="isaac-review" and not cpm-review{keywords()}
    if not blind {
      meta-field("published_doi", [Digital Object Identifier])
      meta-field("paper_category", [Category])
      meta-field("related_version", [Related Version])
      meta-field("supplementary", [Supplementary Material])
      meta-field("funding", [Funding])
    }
    let anon-ack=if venue=="fsttcs" and blind{none}else{slots.at("anonymous-acknowledgements",default:none)}
    let named-ack=if blind{none}else{slots.at("acknowledgements",default:none)}
    if anon-ack not in (none,[],[ ]) or named-ack not in (none,[],[ ]) {
      block(above:5pt,text(size:9pt,{
        text(font: ("Latin Modern Sans",)+latin-sans,weight:"bold")[Acknowledgements]
        if named-ack not in (none,[],[ ]) {h(3pt);named-ack}
        if anon-ack not in (none,[],[ ]) {h(3pt);anon-ack}
      }))
    }
  }
  set par.line(numbering: i => text(font: ("Latin Modern Sans",) + latin-sans, fill: luma(90), size: 6pt, str(i)), number-margin: left, number-clearance: 6pt, numbering-scope: "document") if value("line_numbers") and (not esem or blind)
  if part!="supplement" {slots.body}
  let ai=slots.at("ai-use",default:none)
  if part!="supplement" and ai not in (none,[],[ ]) {
    heading(numbering:none)[AI Disclosure]
    ai
  }
  let data=slots.at("data-availability",default:none)
  if part!="supplement" and data not in (none,[],[ ]) {
    heading(numbering:none)[Data Availability]
    data
  }
  let bibliography-block() = {
  if slots.bibliography != none and slots.bibliography != [] {
    block(above:12pt,below:7pt,sticky:true,width:100%,grid(columns:(20pt,auto,1fr),align:horizon,line(length:100%,stroke:.7pt),[#h(4pt)#text(font:("Latin Modern Sans",)+latin-sans,weight:"bold",size:10.5pt)[References]#h(4pt)],line(length:100%,stroke:.7pt)))
    render-bib(slots.bibliography, size: 9pt, leading: 3pt, entry-spacing: 3pt, hanging-indent: 24pt)
  }
  else if slots.at("bib_manual",default:none) not in (none,[],[ ]) {
    heading(numbering:none)[References]
    slots.bib_manual
  }
  }
  if part!="supplement"{bibliography-block()}
  if part=="supplement"{
    block(width:100%,sticky:true,text(font:("Latin Modern Sans",)+latin-sans,size:17.2pt,weight:"bold",title))
  }
  if part!="main" and "appendix" in slots {
    if venue=="stacs-review"{pagebreak(weak:true)}
    heading(numbering: none)[Appendix]
    counter(heading).update(0)
    set heading(numbering: "A.1", supplement: [Appendix])
    slots.appendix
  }
  if part!="main" and slots.at("supplementary",default:none) not in (none,[],[ ]) {
    heading(numbering:none)[Supplementary Material]
    slots.supplementary
  }
  if part=="main" and (slots.at("appendix",default:none) not in (none,[],[ ]) or slots.at("supplementary",default:none) not in (none,[],[ ])) {
    let notice=if itp{[ITP papers do not include appendices. Export Separate supplement for additional material, or Complete proof to inspect it.]}else if cpm{[CPM proceedings exclude reviewer-only appendices. Select Separate appendix to export supporting material, or Complete review copy to inspect it.]}else{[CONCUR proceedings exclude appendices. Select Separate appendix for the supplementary file, or Complete review copy to inspect it.]}
    block(width:100%,above:6pt,text(style:"italic",notice))
  }
  if part=="supplement"{bibliography-block()}

}
