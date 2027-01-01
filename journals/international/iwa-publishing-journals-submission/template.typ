#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let bgs=lower(meta.at("journal_name",default:""))=="blue-green systems"
  let slots={
    let out=slots
    for (k,safe) in (("data-availability","data-availability-blind"),) {
      let v=slots.at(safe,default:none)
      if meta.is_blind {out.insert(k,v)}
      else if not bgs and slots.at(k,default:none) in (none,[],[ ]) and v not in (none,[],[ ]) {out.insert(k,v)}
    }
    if bgs and meta.is_blind{for k in ("funding","competing-interests","author-contributions","ethics","ai-research","ai-disclosure"){out.insert(k,slots.at(k+"-blind",default:none))}}
    out
  }
  show: oni-academic-defaults
  let get(k, default: "") = meta.at(k, default: default)
  let slot(k) = slots.at(k, default: none)
  let has(k) = slot(k) not in (none, [], [ ])
  let filled(v) = v not in ("", none, [], [ ])
  let requested = get("document_mode", default: "auto")
  let mode = if requested=="auto"{if bgs{"main"}else{"review-copy"}}else{requested}
  let keywords=if bgs{meta.keywords_list.sorted(key:lower)}else{meta.keywords_list}
  let named = not meta.is_blind and mode != "anonymous-main"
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
  set par(first-line-indent: 0pt, leading: 15.6pt, spacing: 18.6pt, justify: false)
  set heading(numbering: none)
  show heading: set text(size: 12pt, weight: "bold")
  show heading: set block(above: 24.6pt, below: 15.6pt, sticky: true)
  show heading: set par(first-line-indent: 0pt)
  show heading.where(level: 2): set text(size: 12pt, weight: "bold")
  show heading.where(level: 3): set text(size: 12pt, style: "italic")
  show heading.where(level: 4): set text(size: 12pt, weight: "regular", style: "italic")
  show heading.where(level: 5): set text(size: 12pt, weight: "regular")
  show heading.where(level: 6): set text(size: 12pt, weight: "regular", style: "italic")
  set par.line(numbering: n => text(size: 9pt, str(n)), numbering-scope: "document", number-margin: left, number-align: right, number-clearance: 10pt) if get("line_numbers", default: true) and (not bgs or mode in ("main","review-copy"))
  show raw: set par.line(numbering: none)
  show figure: set par.line(numbering: none)
  show footnote.entry: set par.line(numbering: none)
  set figure(numbering: "1", gap: 6pt)
  set figure.caption(separator: [. ])
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.caption: it => block(width: 100%, sticky: it.position == top, align(left, it))
  show figure: set block(above: 18.6pt, below: 18.6pt)
  set table(align: left+top, inset: (x: 4pt, y: 5pt))
  show table.cell: set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt, justify: false)
  set math.equation(numbering: "(1)", number-align: right)
  show math.equation.where(block: true): set block(above: 10pt, below: 10pt)
  show footnote.entry: set text(size: 9pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt)
  set footnote.entry(clearance: 12pt, gap: 5pt)
  show footnote.entry:f=>context{if not (bgs and mode in ("figures-file","tables-file","legends-file")) or not query(<independent-note>).any(m=>m.value==f.note.location()){f}}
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
        for k in (("abstract", "introduction", "methods", "results", "body", "discussion", "conclusion", "tables", "figures") + (if bgs{("appendix",)}else{()})) {if has(k){slot(k)}}
      })
    }
    if bgs{counter(footnote).update(0)}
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
  if mode == "graphical-abstract" {
    set figure(numbering:none)
    if has("graphical-abstract"){slot("graphical-abstract")}
  } else if mode == "supplement" {
    if filled(meta.title) {block(below: 12pt, text(size: 14pt, weight: "bold", meta.title))}
    part("supporting-information", "Supporting information")
    part("appendix", "Appendix")
    if (has("supporting-information") or has("appendix")) and (has("bibliography") or has("bib_manual")){
      heading(numbering:none)[References]
      if has("bibliography"){render-bib(slots.bibliography,size:12pt,leading:15.6pt,entry-spacing:16.6pt)}else{slot("bib_manual")}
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
    if named {
      set par(first-line-indent: 0pt, justify: false)
      field("journal_name", "Journal:")
      field("orcid_list", "Author ORCIDs:")
      if has("correspondence") {slot("correspondence"); parbreak()}
    }
    if mode == "title-page" {
      if keywords.len() > 0 {[*Keywords:* #keywords.join(", ")]; parbreak()}
    } else {
      if has("abstract") {
        heading(numbering: none)[Abstract]
        if has("abstract") {slot("abstract"); parbreak()}
      }
      if keywords.len() > 0 {[*Keywords:* #keywords.join(", ")];parbreak()}
      part("highlights", "Highlights")
      if not bgs or mode!="main"{{set figure(numbering:none);part("graphical-abstract", "Graphical abstract")}}
      else if has("graphical-abstract"){[The graphical abstract is supplied separately.];parbreak()}
      part("introduction", "Introduction")
      part("methods", "Materials and Methods")
      let extra()=if bgs{
        if has("ethics"){heading(level:2,numbering:none,[Ethical statement]);slot("ethics")}
        if has("ai-research"){heading(level:2,numbering:none,[Use of AI in research]);slot("ai-research")}
      }
      if has("methods"){extra()}
      part("results", "Results")
      if has("body"){
        let doc=slot("body")
        if bgs and not has("methods") and (has("ethics") or has("ai-research")){
          let nodes=doc.at("children",default:(doc,))
          let method=nodes.position(e=>e.func()==heading and e.depth==1 and lower(number-text(e.body)) in ("methods","materials and methods","methodology"))
          let stop=if method==none{nodes.len()}else{let n=nodes.slice(method+1).position(e=>e.func()==heading and e.depth==1);if n==none{nodes.len()}else{method+1+n}}
          for (i,e) in nodes.enumerate(){if i==stop{extra()};e}
          if stop==nodes.len(){if method==none{heading(numbering:none,[Materials and Methods])};extra()}
        }else{doc}
        parbreak()
      }else if bgs and not has("methods") and (has("ethics") or has("ai-research")){heading(numbering:none,[Materials and Methods]);extra()}
      part("discussion", "Discussion")
      part("conclusion", "Conclusion")
      part("data-availability", "Data availability")
      if named or bgs {part("funding", "Funding")}
      if named {part("acknowledgements", "Acknowledgements")}
      if named or bgs {part("competing-interests", "Conflict of interest")}
      if bgs{part("author-contributions","Author Contributions");part("ai-disclosure","Declaration of generative AI and AI-assisted technologies in the manuscript preparation process")}
      if has("bibliography") or bgs and has("bib_manual") {
        heading(numbering: none)[References]
        if has("bibliography"){render-bib(slots.bibliography,size:12pt,leading:15.6pt,entry-spacing:16.6pt)}else{slot("bib_manual")}
      }
      part("tables", "Tables")
      part("figures", "Figures")
      part("figure-legends", "Figure legends")
      part("appendix", "Appendix")
      part("supporting-information", "Supporting information")
    }
  }
}
