#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let get(k, default: "") = meta.at(k, default: default)
  let slot(k) = slots.at(k, default: none)
  let has(k) = slot(k) not in (none, [], [ ])
  let filled(v) = v not in ("", none, [], [ ])
  let selected-file=get("document_mode", default: "anonymous-main")
  let mode=selected-file
  let named = not meta.is_blind and mode in ("review-copy","title-page","anonymous-main")
  let authors = if named {meta.authors} else {()}
  let affname(u) = if u.at("name_en", default: "") != "" {u.name_en} else {u.at("name", default: "")}
  let units(a) = a.at("affiliation_list", default: ()).map(affname).filter(x => x != "").dedup()
  let all-units = authors.map(units).flatten().dedup()
  let part(k, title) = {
    if has(k) {
      let content = slot(k)
      let children = content.fields().at("children", default: (content,))
      if not children.any(x => x.func() == heading and x.fields().at("depth", default: 0) == 1) {
        heading(numbering: none, title)
      }
      content
      parbreak()
    }
  }
  let field(k, label) = {
    let value = get(k)
    if filled(value) {
      [#strong(label) #value]
      parbreak()
    }
  }
  set document(title: if filled(meta.title) {meta.title} else {"Untitled manuscript"}, author: authors.map(a => a.name))
  set page(paper: "a4", margin: 1in, numbering: "1", number-align: bottom+right)
  set text(font: latin-serif, size: 12pt, lang: "en", top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: 0pt, leading: 8.7pt, spacing: 11.7pt, justify: false)
  set heading(numbering: none)
  show heading: set text(size: 12pt, weight: "bold")
  show heading: set block(above: 17.7pt, below: 8.7pt, sticky: true)
  show heading: set par(first-line-indent: 0pt)
  show heading.where(level: 2): set text(size: 12pt, weight: "bold")
  show heading.where(level: 3): set text(size: 12pt, style: "italic")
  show heading.where(level: 4): set text(size: 12pt, weight: "regular", style: "italic")
  show heading.where(level: 5): set text(size: 12pt, weight: "regular")
  show heading.where(level: 6): set text(size: 12pt, weight: "regular", style: "italic")
  set figure(numbering: "1", gap: 8pt)
  set figure.caption(separator: [. ])
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.caption: it => block(width: 100%, sticky: it.position == top, align(left, it))
  show figure: set block(above: 11.7pt, below: 11.7pt)
  set table(align: left+top, inset: (x: 4pt, y: 5pt))
  show table.cell: set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt, justify: false)
  set math.equation(numbering: "(1)", number-align: right)
  show math.equation.where(block: true): set block(above: 10pt, below: 10pt)
  show footnote.entry: set text(size: 9pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt)
  set footnote.entry(clearance: 12pt, gap: 5pt)
  let separate(kind, legends:false, each-page:false) = {
    {
      show figure: f => context {
        if f.kind in (image,table) {
          let p=oni-parts(f)
          if p!=none {
            pdf.artifact([#metadata((kind:f.kind,number:p.number,body:p.body,title:p.title,translated:p.translated,note:p.note,
              separator:if f.caption==none{[. ]}else{f.caption.at("separator",default:[. ])}))<independent-object>])
          }
        }
      }
      show table:t=>pdf.artifact([#metadata((kind:table,number:none,body:t,title:none,translated:none,note:none,separator:[]))<independent-object>])
      show selector(text).or(raw).or(quote).or(heading).or(ref).or(math.equation):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<independent-note>])}
      show selector(list).or(enum).or(parbreak):none
      pdf.artifact({
        for k in ("abstract", "abstract-aim", "abstract-location", "abstract-taxon", "abstract-methods", "abstract-results", "abstract-main-conclusions", "introduction", "methods", "results", "body", "discussion", "tables", "figures") {if has(k){slot(k)}}
      })
    }
    context {
      let shown=false
      for p in query(<independent-object>).map(x=>x.value).filter(p=>p.kind==kind) {
        let cap=if p.number!=none or p.title!=none {[#p.number#if p.number!=none and p.title!=none{p.separator}#p.title]}else{none}
        if each-page and shown {pagebreak(weak:true)}
        shown=true
        if legends {
          if cap!=none{block(width:100%,above:8pt,below:8pt,cap)}
        }else if p.kind==table {
          if cap!=none{block(width:100%,sticky:true,above:8pt,below:5pt,cap)}
          p.body
        }else{figure(p.body,kind:p.kind,numbering:none,supplement:[],caption:cap,outlined:false)}
        if p.translated!=none{parbreak();p.translated}
        if p.note!=none{parbreak();p.note}
      }
    }
  }
  if mode == "supplement" {
    if filled(meta.title) {block(below: 12pt, text(size: 14pt, weight: "bold", meta.title))}
    if named and authors.len()>0 {authors.map(a=>a.name).join(", ");parbreak()}
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
    let pieces=(slot("supporting-information"),slot("appendix")).filter(filled).map(c=>c.fields().at("children",default:(c,))).flatten()
    let starts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:1)==1)
    for i in range(calc.max(1,starts.len())){
      let lo=if i==0{0}else{starts.at(i)}
      let hi=starts.at(i+1,default:pieces.len())
      let mark="S"+str(i+1)
      {
        set heading(numbering:(..n)=>if n.pos().len()==1{mark}else{mark+"."+n.pos().slice(1).map(str).join(".")},supplement:[Appendix])
        show heading.where(level:1):h=>block(width:100%,above:15pt,below:5pt,sticky:true,strong([Appendix #mark. #if h.body != [Appendix]{h.body}]))
        show figure.where(kind:image):set figure(numbering:n=>mark+"."+str(n))
        show figure.where(kind:table):set figure(numbering:n=>mark+"."+str(n))
        set math.equation(numbering:n=>[(#mark.#n)])
        if starts.len()==0 and pieces.len()>0{heading(level:1)[Supporting material]}
        pieces.slice(lo,hi).join()
      }
    }
    if (has("supporting-information") or has("appendix")) and has("bibliography") {
      heading(numbering: none)[References]
      render-bib(slots.bibliography, size: 12pt, leading: 8.7pt, entry-spacing: 9.7pt)
    } else if (has("supporting-information") or has("appendix")) and has("bib_manual") {
      heading(numbering: none)[References]
      slot("bib_manual")
    }
  } else if mode == "figures-file" {
    heading(numbering:none)[Figures]
    separate(image)
  } else if mode == "tables-file" {
    heading(numbering:none)[Tables]
    separate(table)
  } else if mode == "legends-file" {
    heading(numbering:none)[Figure legends]
    separate(image,legends:true)
    if has("figure-legends"){parbreak();slot("figure-legends")}
  } else {
    if filled(meta.title) {
      block(width: 100%, below: 12pt, sticky: authors.len() > 0, text(size: 14pt, weight: "bold", meta.title))
    }
    if authors.len() > 0 {
      set par(first-line-indent: 0pt, justify: false)
      block(width: 100%, below: 8pt, {
        for (i, a) in authors.enumerate() {
          if i > 0 { if i == authors.len()-1 { [ and ] } else { [, ] } }
          a.name
          let markers = units(a).map(u => str(all-units.position(x => x == u)+1))
          if markers.len() > 0 {super(markers.join(","))}
        }
      })
      for (i, u) in all-units.enumerate() {
        [#super(str(i+1)) #u]
        parbreak()
      }
      let contacts = authors.filter(a => a.at("corresponding", default: false))
      if contacts.len() == 0 {
        let eligible = authors.filter(a => filled(a.at("email", default: "")))
        contacts = if eligible.len() > 0 {(eligible.first(),)} else {()}
      }
      for a in contacts {
        [*Corresponding author:* #a.name]
        let e = a.at("email", default: "")
        if filled(e) {[, #link("mailto:" + e, e)]}
        parbreak()
      }
    }
    if not named {field("short_title","Running title:")}
    if named {
      set par(first-line-indent: 0pt, justify: false)
      field("short_title", "Running title:")
      field("correspondence_address", "Correspondence address:")
      field("correspondence_phone", "Correspondence telephone:")
      if has("correspondence") {slot("correspondence"); parbreak()}
    }
    if named {part("acknowledgements", "Acknowledgments")}
    if named {part("funding", "Funding")}
    if named {part("author-contributions", "Author contributions")}
    if mode == "title-page" {
      if meta.keywords_list.len() > 0 {[*Keywords:* #meta.keywords_list.join(", ")]; parbreak()}
    } else {
      if has("abstract") or has("abstract-aim") or has("abstract-location") or has("abstract-taxon") or has("abstract-methods") or has("abstract-results") or has("abstract-main-conclusions") {
        heading(numbering: none)[Abstract]
        if has("abstract") {slot("abstract"); parbreak()}
        if has("abstract-aim") {[#strong("Aim:") #slot("abstract-aim")];parbreak()}
        if has("abstract-location") {[#strong("Location:") #slot("abstract-location")];parbreak()}
        if has("abstract-taxon") {[#strong("Taxon:") #slot("abstract-taxon")];parbreak()}
        if has("abstract-methods") {[#strong("Methods:") #slot("abstract-methods")];parbreak()}
        if has("abstract-results") {[#strong("Results:") #slot("abstract-results")];parbreak()}
        if has("abstract-main-conclusions") {[#strong("Main Conclusions:") #slot("abstract-main-conclusions")];parbreak()}
      }
      if meta.keywords_list.len() > 0 {[*Keywords:* #meta.keywords_list.join(", ")];parbreak()}
      part("introduction", "Introduction")
      part("methods", "Materials and Methods")
      part("results", "Results")
      if has("body") {slot("body");parbreak()}
      part("discussion", "Discussion")
      if named {part("competing-interests", "Conflict of interest")}
      if has("bibliography") {
        heading(numbering: none)[References]
        render-bib(slots.bibliography, size: 12pt, leading: 8.7pt, entry-spacing: 9.7pt)
      }
      if has("data-accessibility"){part("data-accessibility","Data accessibility")}
      part("tables", "Tables")
      part("figure-legends", "Figure legends")
      part("figures", "Figures")
      part("appendix", "Appendix")
      if mode=="review-copy"{part("supporting-information","Supporting information")}
      else if has("supporting-information"){
        block(width:100%,above:6pt,below:6pt,text(style:"italic",[Supporting information: export separately using Export file → Separate supporting material.]))
      }
    }
  }
}
