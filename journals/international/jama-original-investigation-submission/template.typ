#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let review-anonymous = meta.is_blind
  let slots = if review-anonymous {
    let result = slots
    for (original, safe) in (("data-availability", "data-availability-blind"), ("ethics", "ethics-blind"),) {
      if original in result { let _ = result.remove(original) }
      if safe in result { result.insert(original, result.at(safe)) }
    }
    result
  } else { slots }
  let oni-export-notice(en, cn, tw) = {
    let lang = meta.at("lang", default: "en")
    if lang in ("zh-TW", "zh-HK", "zh-Hant") { text(tw) }
    else if meta.at("lang_code", default: "en") == "zh" { text(cn) }
    else { text(en) }
  }
  show: oni-academic-defaults
  show: oni-figures
  let mode = meta.at("document_mode", default: "review-copy")
  let has(v)=v not in (none,[],[ ],"",())
  let lead=15.6pt
  let authors = if meta.is_blind { () } else { meta.authors }
  let units-raw = meta.at("affiliations", default: ()).map(x =>
    if repr(x).starts-with("\"") { x } else { x.name })
  let expand(u) = {
    if u == "" { () }
    else if u in units-raw { (u,) }
    else {
      let k = units-raw.sorted(key: x => 0 - x.len()).find(x => u.starts-with(x + ", "))
      if k == none { u.split(regex(";\\s*")).filter(x => x != "") }
      else { (k,) + expand(u.slice(k.len() + 2)) }
    }
  }
  let affiliations(a) = expand(a.at("affiliation", default: "")).dedup()
  let units = authors.map(affiliations).flatten().dedup()
  let n(u) = str(units.position(x => x == u) + 1)
  let contacts = authors.filter(a => a.at("corresponding", default: false))
  let m(k) = meta.at(k, default: "")
  let degrees = m("author_degrees").split(";")
  let selected = if contacts.len() > 0 { contacts.first() } else { none }
  let show-part(k, title) = {
    if k in slots { let intro-content=slots.at(k)
    let intro-nodes=if intro-content.has("children"){intro-content.children}else{(intro-content,)}
    let intro-titled=intro-nodes.any(it=>it.func()==heading and (it.fields().at("level",default:auto)==1 or (it.fields().at("level",default:auto)==auto and it.fields().at("depth",default:1)==1)))
    if intro-titled{for it in intro-nodes{
      if it.func()==heading and it.depth==1{{set heading(outlined:false);it}}else{it}
    }}else{heading(outlined: false, title);intro-content} }
  }
  let parts = (("abstract-importance", "Importance"), ("abstract-objective", "Objective"), ("abstract-design", "Design"), ("abstract-setting", "Setting"), ("abstract-participants", "Participants"), ("abstract-interventions", "Interventions"), ("abstract-exposures", "Exposures"), ("abstract-outcomes", "Main Outcomes and Measures"), ("abstract-results", "Results"), ("abstract-conclusions", "Conclusions and Relevance"))
  let summary = (("synopsis-question", "Question"), ("synopsis-findings", "Findings"), ("synopsis-meaning", "Meaning"))
  let show-summary() = {
    if summary.any(((k, name)) => k in slots) {
      heading(outlined: false)[Key Points]
      for (k, name) in summary { if k in slots { block(above: 8pt)[#strong(name) #slots.at(k)] } }
    }
  }
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "us-letter", margin: 1in, numbering: "1", number-align: bottom + center)
  set text(font: latin-serif, size: 12pt, lang: "en", region: "US", top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 0pt, all: false), justify: false, leading: 15.6pt, spacing: 15.6pt)
  set heading(numbering: none)
  show heading: set block(sticky: true, above: 12pt, below: 6pt)
  show heading: set text(size: 12pt, weight: "bold")
  show heading.where(level: 3): set text(style: "italic")
  show figure.where(kind: table): set figure.caption(position: top)
  set figure.caption(separator: [. ])
  show figure.caption: set align(left)
  show figure.caption: set par(first-line-indent: 0pt)
  set table(inset: (x: 2pt, y: 3pt))
  show table: set text(size: 10.5pt)
  show table: set par(leading: 15.6pt, first-line-indent: 0pt)
  set math.equation(numbering: "(1)")
  show regex("[!-~]{56,}"): s => s.text.clusters().chunks(10).map(x => x.join("")).join(sym.zws)
  let art-data(f)=context{
    let p=oni-parts(f)
    if p==none{return}
    let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
    pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:p.body,title:p.title,translated:p.translated,note:p.note,footnotes:p.footnotes))<art-item>])
  }
  let destination(k)=if k==table{[is presented after the reference list.]}else{[is supplied separately.]}
  let capture(content,source-only:false)={
    show figure.where(kind:image).or(figure.where(kind:table)):f=>context{
      art-data(f)
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      if not source-only{block(width:100%,above:6pt,below:6pt,[#f.supplement #n #destination(f.kind)])}
    }
    show table:t=>pdf.artifact([
      #metadata((kind:table,n:none,supplement:[Table],body:t,title:none,translated:none,note:none,footnotes:none))<art-item>
      #if not source-only{block(width:100%,above:6pt,[[Unnumbered table] #destination(table)])}
    ])
    if source-only{
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<source-note>])}
      pdf.artifact(content)
    }else{content}
  }
  show footnote.entry:e=>context if not query(<table-note>).any(m=>m.value.loc==e.note.location()) and (mode!="figures" or not query(<source-note>).any(m=>m.value==e.note.location())){e}
  let table-with-notes(body,i,note:none)={
    counter("local-table-note").update(0)
    context {
      {show footnote:f=>{
        counter("local-table-note").step()
        context {
          let index=counter("local-table-note").get().first()
          let mark=numbering("a",index)
          [#super(mark)#metadata((table:i,mark:mark,loc:f.location(),body:f.body))<table-note>]
        }
      };body}
      if note!=none{block(note)}
      context for item in query(<table-note>).filter(m=>m.value.table==i){block(width:100%,above:4pt,[#super(item.value.mark) #item.value.body])}
    }
  }
  let replay(kind,legends:false,caption-only:false)=context{
    set par(leading:lead,spacing:lead,first-line-indent:0pt)
    for (i,p) in query(<art-item>).map(m=>m.value).filter(x=>x.kind==kind).enumerate(){
      if i>0 and not legends{pagebreak(weak:true)}
      let cap=if p.n!=none{block(width:100%,above:6pt,below:7pt,sticky:kind==table and not caption-only or p.translated!=none or p.note!=none,[*#p.supplement #p.n.* #p.title])}else{p.title}
      if kind==table{
        cap
        if p.translated!=none{block(sticky:true,p.translated)}
        if not caption-only{table-with-notes(p.body,i,note:p.note)}
      }else{
        if not legends{align(center,p.body)}
        cap
        if p.translated!=none{block(sticky:p.note!=none,p.translated)}
        if p.note!=none{block(p.note)}
        p.footnotes
      }
    }
  }
  let body-parts()={
    show-part("introduction",[Introduction])
    show-part("methods",[Methods])
    show-part("results",[Results])
    slots.body
    show-part("discussion",[Discussion])
  }
  let all-art-source()={body-parts();slots.at("tables",default:[]);slots.at("figures",default:[])}
  if mode=="figures" {capture(all-art-source(),source-only:true);replay(image)}
  else if mode == "supplement" {
    set text(font: ("Arial",) + latin-sans, size: 10pt)
    set par(leading: 2pt, spacing: 4pt)
    show heading: set text(size: 12pt, weight: "bold")
    show heading.where(level: 2): set text(size: 10pt, weight: "bold")
    show heading.where(level: 3): set text(size: 10pt, weight: "bold", style: "normal")
    show table: set text(size: 10pt)
    show table: set par(leading: 2pt)
    show figure.where(kind: image): set figure(supplement: [eFigure], numbering: "1")
    show figure.where(kind: table): set figure(supplement: [eTable], numbering: "1")
    show figure.caption: set text(size: 12pt, weight: "bold")
    show footnote.entry: set text(size: 8pt)
    if meta.title != "" { block(below: 12pt, text(size: 12pt, weight: "bold", meta.title)) }
    if slots.at("appendix", default: none) not in (none, [], [ ], "") {
      outline(title: [Supplement Contents], depth: 2)
      context {
        if query(figure.where(kind: image)).len() > 0 {
          outline(title: none, target: figure.where(kind: image))
        }
        if query(figure.where(kind: table)).len() > 0 {
          outline(title: none, target: figure.where(kind: table))
        }
      }
      pagebreak(weak: true)
    }
    let appendix = slots.at("appendix", default: none)
    if appendix not in (none, [], [ ], "") {
      let nodes = appendix.fields().at("children", default: (appendix,))
      if not nodes.any(x => x.func() == heading and x.fields().at("depth", default: 0) == 1) {
        heading(outlined: true)[Supplementary Appendix]
      }
      appendix
    }
    if appendix not in (none, [], [ ], "") and slots.at("bibliography", default: none) not in (none, [], [ ], "") {
      heading(numbering: none)[References]
      render-bib(slots.bibliography, size: 10pt, leading: 2pt, entry-spacing: 4pt)
    }
  } else {
  if meta.title != "" { block(sticky: true, below: 12pt, text(size: 15pt, weight: "bold", meta.title)) }
  if authors.len() > 0 {
    block(below: 9pt, authors.enumerate().map(((i, a)) => {
      let degree = degrees.at(i, default: "")
      let aff = affiliations(a).map(n)
      [#a.name#if degree != "" { [, #degree] }#if aff.len() > 0 { super(aff.join(",")) }]
    }).join("; "))
    for u in units { block(below: 7pt)[#super(n(u))#u] }
    if selected != none {
      let mail = selected.at("email", default: "")
      let addr = selected.at("address", default: "")
      block(above: 13pt)[#strong[Correspondence:] #selected.name#if addr != "" [; #addr]#if mail != "" [; #link("mailto:" + mail, mail)]]
    }
    slots.at("correspondence", default: [])
    if m("word_count") != "" { block(above: 12pt)[Word count: #m("word_count")] }
  }
  if not meta.is_blind and authors.len()==0 { slots.at("correspondence", default: []) }
  if (authors.len() > 0 or (not meta.is_blind and slots.at("correspondence", default: []) not in (none, [], [ ]))) and ("abstract" in slots or parts.any(((k, name)) => k in slots) or slots.body != []) { pagebreak(weak: true) }
  show-summary()
  if "abstract" in slots or parts.any(((k, name)) => k in slots) {
    heading(outlined: false)[Abstract]
    if has(slots.at("abstract",default:none)){slots.abstract;parbreak()}
    if parts.any(((k, name)) => k in slots) {
      for (k, name) in parts {
        if k in slots { block(above: 9pt)[#strong(name) #slots.at(k)] }
      }
    }
    if m("trial_registration") != "" and "abstract-registration" not in slots { block[Trial registration: #m("trial_registration")] }
  }
  if (slots.body != [] or "introduction" in slots) and ("abstract" in slots or parts.any(((k, name)) => k in slots)) { pagebreak(weak: true) }
  set par(spacing: 18pt)
  show heading: set block(sticky: true, above: 18pt, below: 12pt)
  if mode=="manuscript"{capture(all-art-source())}else{body-parts()}
  show-part("ethics", [Ethics approval])
  show-part("data-availability", [Data availability])
  if not meta.is_blind {
    show-part("author-contributions", [Author Contributions])
    show-part("funding", [Funding])
    show-part("acknowledgements", [Acknowledgments])
    show-part("competing-interests", [Disclosure])
  }
  if (slots.at("bibliography",default:none) not in (none,[],[ ])) {
    pagebreak(weak: true)
    heading(outlined: false)[References]
    render-bib(slots.bibliography, size: 12pt, leading: 15.6pt, entry-spacing: 15.6pt)
  }
  if mode=="manuscript"{
    context if query(<art-item>).any(x=>x.value.kind==image) or has(slots.at("figure-legends",default:none)){
      pagebreak(weak:true);heading(numbering:none,[Figure Legends]);replay(image,legends:true)
      if has(slots.at("figure-legends",default:none)){slots.at("figure-legends")}
    }
    context if query(<art-item>).any(x=>x.value.kind==table){
      pagebreak(weak:true);heading(numbering:none,[Tables]);replay(table)
    }
  }else{
    if "figure-legends" in slots { pagebreak(weak: true); show-part("figure-legends", [Figure Legends]) }
    if "tables" in slots { pagebreak(weak: true); show-part("tables", [Tables]) }
    if "figures" in slots { pagebreak(weak:true);show-part("figures",[Figures]) }
  }
  if mode != "manuscript" and "appendix" in slots { pagebreak(weak: true); show-part("appendix", [Supplementary Appendix]) } else if mode == "manuscript" and slots.at("appendix", default: none) not in (none, [], [ ]) {
    oni-export-notice("Supplementary appendix is supplied separately.", "补充附录另行提交。", "補充附錄另行提交。")
  }
  }
}
