#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let oni-export-notice(en, cn, tw) = {
    let lang = meta.at("lang", default: "en")
    if lang in ("zh-TW", "zh-HK", "zh-Hant") { text(tw) }
    else if meta.at("lang_code", default: "en") == "zh" { text(cn) }
    else { text(en) }
  }
  show: oni-academic-defaults
  let get(k, default: "") = meta.at(k, default: default)
  let micro=get("journal_profile",default:"general")=="micro"
  let slot(k) = slots.at(if meta.is_blind and (k in ("consent","ethics") or (micro and k in ("ai-research","ai-writing"))) {k+"-blind"} else {k}, default: none)
  let has(k) = slot(k) not in (none, [], [ ])
  let filled(v) = v not in ("", none, [], [ ])
  let selected=get("document_mode", default:"submission-default")
  let mode=if selected=="submission-default"{if micro{"manuscript"}else{"review-copy"}}else{selected}
  let named = not meta.is_blind
  let jgv = get("journal_profile", default: "general") == "jgv"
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
  set par.line(numbering: n => text(size: 9pt, str(n)), numbering-scope: "document", number-margin: left, number-align: right, number-clearance: 10pt) if get("line_numbers", default: true) and (not micro or mode in ("manuscript","review-copy"))
  show raw: set par.line(numbering: none)
  show figure: set par.line(numbering: none)
  show footnote.entry: set par.line(numbering: none)
  set figure(numbering: "1", gap: 6pt)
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
          if micro and p==none{pdf.artifact([#metadata((kind:f.kind,number:if f.numbering==none{none}else{[#f.supplement #f.counter.display(f.numbering)]},body:f.body,title:if f.caption==none{none}else{f.caption.body},translated:none,note:none,separator:[. ]))<independent-object>])}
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
        for k in ("abstract", "abstract-introduction", "abstract-hypothesis-or-gap-statement", "abstract-aim", "abstract-methodology", "abstract-results", "abstract-conclusion", "lay-summary", "data-summary", "impact-statement", "introduction", "methods", "results", "body", "discussion", "conclusion", "tables", "figures") {if has(k){slot(k)}}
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
    if micro{part("supporting-information","Supporting information")}
    else if has("supporting-information") or has("appendix") {
      part("supporting-information", "Supporting information")
      part("appendix", "Appendix")
    } else {
      if has("body") { slot("body"); parbreak() }
      part("tables", "Tables")
      part("figures", "Figures")
    }
    if has("bibliography") {
      heading(numbering: none)[References]
      render-bib(slots.bibliography, size: 12pt, leading: 8.7pt, entry-spacing: 9.7pt)
    } else if has("bib_manual") {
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
    if named {
      set par(first-line-indent: 0pt, justify: false)
      if jgv and not filled(get("journal_name")) {[*Journal:* Journal of General Virology];parbreak()} else {field("journal_name", "Journal:")}
      field("correspondence_address", "Correspondence address:")
      field("orcid_list", "Author ORCIDs:")
      if has("correspondence") {slot("correspondence"); parbreak()}
    }
    if mode == "title-page" {
      if meta.keywords_list.len() > 0 {[*Keywords:* #meta.keywords_list.join(", ")]; parbreak()}
    } else {
      if has("abstract") or has("abstract-introduction") or has("abstract-hypothesis-or-gap-statement") or has("abstract-aim") or has("abstract-methodology") or has("abstract-results") or has("abstract-conclusion") {
        heading(numbering: none)[Abstract]
        if has("abstract") {slot("abstract"); parbreak()}
        if has("abstract-introduction") {[#strong("Introduction:") #slot("abstract-introduction")];parbreak()}
        if has("abstract-hypothesis-or-gap-statement") {[#strong("Hypothesis or Gap Statement:") #slot("abstract-hypothesis-or-gap-statement")];parbreak()}
        if has("abstract-aim") {[#strong("Aim:") #slot("abstract-aim")];parbreak()}
        if has("abstract-methodology") {[#strong("Methodology:") #slot("abstract-methodology")];parbreak()}
        if has("abstract-results") {[#strong("Results:") #slot("abstract-results")];parbreak()}
        if has("abstract-conclusion") {[#strong("Conclusion:") #slot("abstract-conclusion")];parbreak()}
      }
      if meta.keywords_list.len() > 0 {[*Keywords:* #meta.keywords_list.join(", ")];parbreak()}
      part("lay-summary", "Lay summary")
      part("data-summary", "Data summary")
      part("impact-statement", "Impact statement")
      part("introduction", "Introduction")
      part("methods", "Materials and Methods")
      let body=slot("body")
      let nodes=if filled(body){body.at("children",default:(body,))}else{()}
      let meth=nodes.position(e=>e.func()==heading and e.depth==1 and lower(number-text(e.body)) in ("methods","materials and methods","methodology"))
      let before-results=if meth==none{none}else{nodes.slice(meth+1).position(e=>e.func()==heading and e.depth==1)}
      if micro and meth==none and has("ai-research"){heading(level:2,numbering:none)[Use of artificial intelligence in research];slot("ai-research");parbreak()}

      part("results", "Results")
      if micro and meth!=none and has("ai-research"){
        let cut=if before-results==none{nodes.len()}else{meth+1+before-results}
        nodes.slice(0,cut).join()
        heading(level:2,numbering:none)[Use of artificial intelligence in research]
        slot("ai-research");parbreak();nodes.slice(cut).join()
      }else if has("body"){slot("body");parbreak()}
      part("discussion", "Discussion")
      part("conclusion", "Conclusion")
      if jgv or micro {
        heading(numbering: none)[Funding]
        let v=slot(if named {"funding"} else {"funding-blind"})
        if filled(v) {v;parbreak()} else if (if micro{named and get("micro_no_funding",default:false)}else{get("jgv_no_funding",default:false)}) {if micro{[This work received no specific grant from any funding agency.]}else{[This research received no specific grant from any funding agency.]};parbreak()}
      } else if named {part("funding", "Funding")}
      if micro and has("ai-writing"){
        heading(numbering:none)[Acknowledgements]
        if named and has("acknowledgements"){slot("acknowledgements");parbreak()}
        heading(level:2,numbering:none)[AI-assisted writing]
        slot("ai-writing");parbreak()
      }else if named{part("acknowledgements","Acknowledgements")}
      if named {part("author-contributions", "Author contributions")}
      if jgv or micro {
        heading(numbering: none)[Conflict of interest]
        let v=slot(if named {"competing-interests"} else {"competing-interests-blind"})
        if filled(v) {v;parbreak()} else if (if micro{named and get("micro_no_conflict",default:false)}else{get("jgv_no_conflict",default:false)}) {if micro{[The authors declare that there are no conflicts of interest.]}else{[The authors declare no conflicts of interest.]};parbreak()}
      } else if named {part("competing-interests", "Conflict of interest")}
      part("ethics", "Ethical statement")
      if jgv or micro {
        part(if named {"consent-participation"} else {"consent-participation-blind"}, "Consent to participate")
        let legacy=slot("consent")
        let specific=slot(if named {"consent-publication"} else {"consent-publication-blind"})
        if filled(legacy) or filled(specific) {
          heading(numbering:none)[Consent to publish]
          if filled(legacy) {legacy;parbreak()}
          if filled(specific) and specific!=legacy {specific;parbreak()}
        }
      } else {part("consent", "Consent to publish")}
      if has("bibliography") {
        heading(numbering: none)[References]
        render-bib(slots.bibliography, size: 12pt, leading: 8.7pt, entry-spacing: 9.7pt)
      }
      part("tables", "Tables")
      part("figure-legends", "Figure legends")
      part("figures", "Figures")
      if mode == "manuscript" {
        if micro{part("appendix","Appendix")}
        if (not micro and has("appendix")) or has("supporting-information") {
          block(width: 100%, above: 8pt, oni-export-notice(if micro{"Supporting information is supplied separately."}else{"Supporting information and appendix material are submitted separately."}, "支持材料及附录需另交。", "支援材料及附錄須另行提交。"))
        }
      } else {
        part("appendix", "Appendix")
        part("supporting-information", "Supporting information")
      }
    }
  }
}
