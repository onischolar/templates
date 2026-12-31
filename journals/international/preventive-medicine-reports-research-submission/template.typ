#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let slots={
    let out=slots
    for (k,safe) in (("consent","consent-blind"), ("consent-publication","consent-publication-blind"), ("data-availability","data-availability-blind"), ("ethics","ethics-blind"), ("ai-disclosure","ai-disclosure-blind"),) {
      let v=slots.at(safe,default:none)
      if meta.is_blind {out.insert(k,v)}
      else if slots.at(k,default:none) in (none,[],[ ]) and v not in (none,[],[ ]) {out.insert(k,v)}
    }
    out
  }
  show: oni-academic-defaults
  show: oni-figures
  let s(k) = slots.at(k, default: none)
  let has(x) = x not in (none, "", [], (), [ ])
  let mode = meta.at("document_mode", default: "manuscript")
  let main = mode in ("manuscript", "revision")
  let complete = mode == "complete"
  let named = not meta.is_blind and mode not in ("supplement", "artwork")
  let authors = if named { meta.authors } else { () }
  let units(a) = a.affiliation_list.map(u => if has(u.at("name_en", default: "")) { u.name_en } else { u.name }).filter(has).dedup()
  let orgs = authors.map(units).flatten().dedup()
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "us-letter", margin: 1in, numbering: "1", number-align: top + right)
  set text(font: latin-serif, lang: "en", size: 12pt, top-edge: 1em, bottom-edge: 0pt)
  set par(justify: false, first-line-indent: 0pt, leading: 15.6pt, spacing: 15.6pt)
  set heading(numbering: none)
  show heading: set text(size: 12pt, weight: "bold")
  show heading: set block(above: 17pt, below: 10pt, sticky: true)
  show heading.where(level: 2): set text(style: "italic")
  show heading.where(level:3).or(heading.where(level:4)):set text(style:"italic",weight:"regular")
  set figure(gap: 6pt)
  show figure: set block(above: 10pt, below: 10pt)
  show figure.caption: set align(left)
  show figure.caption: set block(width: 100%)
  show figure.caption.where(position: top): set block(sticky: true, below: 5pt)
  set table(align: left + top, inset: (x: 5pt, y: 4pt))
  show table.cell: set par(justify: false, leading: 15.6pt, first-line-indent: 0pt)
  show table.cell: c=>{show strong:x=>x.body;set text(weight:"regular");c}
  show footnote.entry: set text(size: 10pt)
  show footnote.entry: set par(leading: 4pt, first-line-indent: 0pt)
  set math.equation(numbering: "(1)")
  let field(label, value, level: 1) = {
    if has(value) {
      heading(level: level, numbering: none, outlined: false, label)
      value
      parbreak()
    }
  }
  let pair(label, value) = if has(value) { [*#label:* #value]; parbreak() }
  let refs() = {
    if has(s("bibliography")) or has(s("bib_manual")) {
      heading(numbering: none, outlined: false)[References]
      if has(s("bibliography")) { render-bib(s("bibliography"), size: 12pt, leading: 15.6pt, entry-spacing: 15.6pt) }
      else { s("bib_manual") }
    }
  }
  let title-page() = {
    if has(meta.title) { block(width: 100%, sticky: true, below: 12pt, text(size: 16pt, weight: "bold", [#meta.title#if (main or complete) and has(s("abbreviations")){footnote(s("abbreviations"))}])) }
    let degrees = meta.at("author_degrees", default: "").split(";")
    let jobtitles = meta.at("author_titles", default: "").split(";")
    if authors.len() > 0 {
      for (i, a) in authors.enumerate() {
        let tags = units(a).map(u => numbering("a",orgs.position(v => v == u) + 1)).join(",")
        let degree = degrees.at(i, default: "")
        [#a.name#if has(degree) { [, #degree] }#if has(tags) { super(tags) }#if has(a.at("present_address",default:"")){footnote([Present address: #a.present_address])}#if has(a.at("note",default:"")){footnote(a.note)}]
        let job = jobtitles.at(i, default: "")
        if has(job) { [, #job] }
        parbreak()
      }
      for (i,u) in orgs.enumerate() { [#super(numbering("a",i + 1)) #u]; parbreak() }
      let corr=authors.find(a=>a.at("corresponding",default:false))
      if corr==none{corr=authors.find(a=>has(a.at("email",default:"")))}
      for a in if corr==none{()}else{(corr,)} {
        pair([Correspondence], [#a.name#if has(a.at("email", default:"")) { [, #a.email] }])
      }
      if authors.any(a => has(a.at("orcid", default:""))) {
        pair([ORCID], authors.filter(a => has(a.at("orcid", default:""))).map(a => [#a.name: #a.orcid]).join([; ]))
      }
    }
    if named {
      pair([Collaborative author group],s("study-group"))
      for (k,l) in (("correspondence_address",[Address]),("correspondence_phone",[Telephone]),("running_title",[Running title]),("word_count",[Word count]),("abstract_word_count",[Abstract word count]),("figure_table_count",[Figures and tables]),("reference_count",[Number of references])) {
        pair(l, meta.at(k, default:""))
      }
      if mode=="title-page" { pair([Funding],s("funding")); pair([Declaration of competing interests],s("conflict-of-interest")); pair([Author contributions],s("author-contributions")); pair([CRediT],s("credit")) }
    }
  }
  let abstract-block() = {
    let parts = (
      (("abstract-objective",), [Objective]),
      (("abstract-methods",), [Methods]),
      (("abstract-results",), [Results]),
      (("abstract-conclusions","abstract-conclusion",), [Conclusions]),
    )
    let consumed = parts.map(p => p.first()).flatten()
    let fallback = ("abstract-background","abstract-objective","abstract-methods","abstract-results","abstract-conclusion","abstract-conclusions").filter(k => k not in consumed and has(s(k)))
    if has(s("abstract")) or parts.any(((keys,label)) => keys.any(k=>has(s(k)))) or fallback.len()>0 {
      heading(numbering:none,outlined:false)[Abstract]
      if has(s("abstract")) { s("abstract"); parbreak() }
      for k in fallback { s(k); parbreak() }
      for (keys,label) in parts {
        let vals=keys.filter(k=>has(s(k))).map(s)
        if vals.len()>0 { pair(label, vals.join([ ])) }
      }
    }
    pair([Trial registration], meta.at("trial_registration", default:""))
    if meta.keywords_list.len() > 0 { pair([Keywords], meta.keywords_list.join("; ")) }
  }
  let method-notes(level: 2) = {
    for (k,label) in (("data-collection-period",[Data collection period]),("ethics",[Ethical considerations]),("consent",[Informed consent])) {field(label,s(k),level:level)}
  }
  let print-body() = {
    set heading(numbering:"1.1.")
    let section(label,val) = if has(val) { heading(label); val; parbreak() }
    let contents = s("body")
    let titles = ([Methods], [METHODS], [Method], [Materials and Methods], [Materials and methods], [Design and methods], [Methods/Methodology], [Methodology])
    let is-method(el) = el.func() == heading and el.at("body", default: none) in titles
    let in-body = has(contents) and contents.at("children", default: (contents,)).any(is-method)
    for (k,label) in (("introduction",[Introduction]),("methods",[Methods])) {section(label,s(k))}
    if has(s("methods")) { method-notes() }
    if has(contents) {
      if in-body and not has(s("methods")) {
        let level = none
        let inserted = false
        for el in contents.at("children", default: (contents,)) {
          if level != none and el.func() == heading and el.depth <= level and not inserted {
            method-notes(level: level + 1)
            inserted = true
          }
          el
          if is-method(el) and level == none { level = el.depth }
        }
        if level != none and not inserted { method-notes(level: level + 1) }
      } else { contents }
      parbreak()
    }
    if not has(s("methods")) and not in-body { method-notes(level:1) }
    for (k,label) in (("results",[Results]),("discussion",[Discussion]),("conclusions",[Conclusion])) {section(label,s(k))}
  }
  let print-appendix() = context {
    let doc=s("appendix")
    if not has(doc) { return }
    let hs=counter(heading).get()
    let fs=counter(figure.where(kind:image)).get()
    let ts=counter(figure.where(kind:table)).get()
    let es=counter(math.equation).get()
    counter(heading).update(0)
    set heading(numbering:(..a)=>{
      let ns=a.pos()
      if ns.len()==1 { "Appendix "+numbering("A",ns.first()) }
      else { numbering("A.1",..ns) }
    },supplement:[Appendix])
    let reset() = for target in (figure.where(kind:image),figure.where(kind:table),math.equation) {counter(target).update(0)}
    let part(run) = if run.len()>0 { context {
      let prefix=numbering("A",calc.max(1,counter(heading).get().first()))
      let num(n)=prefix+"."+str(n)
      show figure.where(kind:image): set figure(numbering:num)
      show figure.where(kind:table): set figure(numbering:num)
      set math.equation(numbering:n=>"("+num(n)+")")
      run.join()
    }}
    let items=doc.at("children",default:(doc,))
    let run=()
    if not items.any(it=>it.func()==heading and it.depth==1) { heading[Additional details]; reset() }
    for el in items {
      if el.func()==heading and el.depth==1 {
        part(run)
        run=()
        reset()
        el
      } else { run.push(el) }
    }
    part(run)
    counter(heading).update(hs)
    counter(figure.where(kind:image)).update(fs)
    counter(figure.where(kind:table)).update(ts)
    counter(math.equation).update(es)
  }
  let supplement-content() = {
    for target in (figure.where(kind:image),figure.where(kind:table),math.equation) {counter(target).update(0)}
    show figure.where(kind:image): set figure(numbering:"S1")
    show figure.where(kind:table): set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    if has(s("supplementary")) { s("supplementary"); parbreak() }
    field([Supplementary references], s("supplementary-references"))
  }
  let supplement-present = ("supplementary","supplementary-references").any(k => has(s(k)))
  if mode == "supplement" {
    heading(numbering: none, outlined:false)[Supplementary material]
    if has(meta.title) { strong(meta.title); parbreak() }
    supplement-content()
    refs()
  } else if mode == "artwork" {
    if has(meta.title) {strong(meta.title);parbreak()}
    set footnote.entry(separator:none)
    {
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,pagebreak): none
      show footnote: f=>context {pdf.artifact([#metadata(f.location())<proof-hidden-note>])}
      show figure.where(kind:image).or(figure.where(kind:table)):f=>context {
        let p=oni-parts(f)
        let n=if f.numbering==none {none}else{numbering(f.numbering,..f.counter.at(f.location()))}
        let item=(kind:f.kind,num:n,supplement:f.supplement,body:if p==none {f.body}else{p.body},title:if p!=none {p.title}else if f.caption!=none {f.caption.body},translated:if p!=none {p.translated},note:if p!=none {p.note})
        pdf.artifact([#metadata(item)<artwork-proof>])
      }
      show table:t=>pdf.artifact([#metadata((kind:table,num:none,supplement:none,body:t,title:none,translated:none,note:none))<artwork-proof>])
      pdf.artifact({
        print-body()
        s("tables")
        s("figures")
        print-appendix()
      })
    }
    show footnote.entry:e=>context if not query(<proof-hidden-note>).any(m=>m.value==e.note.location()) {e}
    context for (i,x) in query(<artwork-proof>).map(m=>m.value).enumerate() {
      if i>0 {pagebreak(weak:true)}
      let caption=if has(x.num) or has(x.title) {block(width:100%,sticky:x.kind==table,below:5pt)[#if has(x.supplement) {x.supplement;[ ]}#if has(x.num) {x.num;[. ]}#x.title]}
      if x.kind==table {caption;x.body}else{align(center,x.body);caption}
      if has(x.translated) {x.translated}
      if has(x.note) {x.note}
    }
    if has(s("figure-legends")) {parbreak();s("figure-legends")}
  } else if mode == "highlights" {
    field([Highlights],s("highlights"))
  } else if mode == "cover" {
    field([Cover letter], s("cover-letter"))
  } else if mode == "title-page" {
    title-page()
  } else {
    title-page()
    abstract-block()
    if has(s("highlights")) {
      if complete { field([Highlights],s("highlights")) }
      else { block(above:8pt)[Research highlights are supplied separately.] }
    }
    print-body()
    field([Consent for publication],s("consent-publication"))
    field([Data availability],s("data-availability"))
    field([Declaration of generative AI and AI-assisted technologies in the manuscript preparation process],s("ai-disclosure"))
    if named {
      for (k,label) in (("funding",[Funding]),("conflict-of-interest",[Declaration of competing interests]),("author-contributions",[Author contributions]),("credit",[CRediT]),("acknowledgements",[Acknowledgments])) {field(label,s(k))}
    }
    refs()
    for k in ("tables","figures") {if has(s(k)) {s(k);parbreak()}}
    print-appendix()
    field([Figure legends],s("figure-legends"))
    if supplement-present {
      if complete {
        heading(numbering:none, outlined:false)[Supplementary material]
        supplement-content()
      } else { block(above:8pt)[Supplementary material is supplied separately.] }
    }
    if named and has(s("cover-letter")) {if complete{field([Cover letter], s("cover-letter"))}else{block(above:8pt)[Cover letter is supplied separately.]}}
  }
}
