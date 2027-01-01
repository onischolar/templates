#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind {
    ("ai-disclosure","ethics","consent","consent-publication","data-availability").fold(slots,(out,key)=>out + ((key):slots.at(key+"-blind",default:none)))
  } else {slots}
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
  set page(paper:"us-letter",margin:1in,header: context {
    let short=meta.at("running_title",default:"")
    grid(columns:(1fr,32pt),column-gutter:8pt,align:(left,right),text(size:10pt,short),counter(page).display("1"))
  })
  set text(font: latin-serif, lang: "en", size: 12pt, top-edge: 0.85em, bottom-edge: -0.15em)
  set par(justify: false, first-line-indent: 0pt, leading: 15.6pt, spacing: 15.6pt)
  set par.line(numbering:n => text(size: 8pt, str(n)),numbering-scope:"document") if main and meta.at("line_numbers",default:true)
  set heading(numbering: none)
  show heading: set text(size: 12pt, weight: "bold")
  show heading: set block(above: 17pt, below: 10pt, sticky: true)
  show heading.where(level: 1): set align(center)
  show heading.where(level: 2): set text(style: "italic")
  show heading.where(level: 3): set text(style: "italic", weight: "regular")
  show heading.where(level: 4): set text(style: "italic", weight: "regular")
  set figure(gap: 6pt)
  show figure: set block(above: 10pt, below: 10pt)
  show figure.caption: set align(left)
  show figure.caption: set block(width: 100%)
  show figure.caption.where(position: top): set block(sticky: true, below: 5pt)
  set table(align: left + top, inset: (x: 5pt, y: 4pt))
  show table.cell: set par(justify: false, leading: 15.6pt, first-line-indent: 0pt)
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
  let pair(label, value) = {
    if has(value) { [*#label:* #value]; parbreak() }
  }
  let refs() = {
    if has(s("bibliography")) or has(s("bib_manual")) {
      pagebreak(weak:true)
      heading(numbering: none, outlined: false)[References]
      if has(s("bibliography")) { render-bib(s("bibliography"), size: 12pt, leading: 15.6pt, entry-spacing: 15.6pt) }
      else { s("bib_manual") }
    }
  }
  let title-page() = {
    if has(meta.title) { block(width: 100%, sticky: true, below: 12pt, text(size: 16pt, weight: "bold", meta.title)) }
    let degrees = meta.at("author_degrees", default: "").split(";")
    let jobtitles = meta.at("author_titles", default: "").split(";")
    if authors.len() > 0 {
      for (i, a) in authors.enumerate() {
        let tags = units(a).map(u => str(orgs.position(v => v == u) + 1)).join(",")
        let degree = degrees.at(i, default: "")
        [#a.name#if has(degree) { [, #degree] }#if has(tags) { super(tags) }]
        let job = jobtitles.at(i, default: "")
        if has(job) { [, #job] }
        parbreak()
      }
      for (i,u) in orgs.enumerate() { [#super(str(i + 1)) #u]; parbreak() }
      for a in authors.filter(a => a.at("corresponding", default:false)) {
        pair([Correspondence], [#a.name#if has(a.at("email", default:"")) { [, #a.email] }])
      }
      if authors.any(a => has(a.at("orcid", default:""))) {
        pair([ORCID], authors.filter(a => has(a.at("orcid", default:""))).map(a => [#a.name: #a.orcid]).join([; ]))
      }
    }
    if named {
      for (k,l) in (("correspondence_address",[Address]),("correspondence_phone",[Telephone]),("running_title",[Running title]),("word_count",[Word count]),("abstract_word_count",[Abstract word count]),("figure_table_count",[Figures and tables])) {
        pair(l, meta.at(k, default:""))
      }
      pair([Acknowledgments], s("acknowledgements"))
      pair([Author contributions], s("author-contributions"))
      pair([CRediT], s("credit"))
      pair([Declaration of competing interests], s("conflict-of-interest"))
      pair([Funding], s("funding"))
    }
  }
  let abstract-block() = {
    let parts = (
      (("abstract-objective",), [Objective]),
      (("abstract-design",), [Design]),
      (("abstract-setting",), [Setting]),
      (("abstract-participants",), [Participants]),
      (("abstract-methods",), [Methods]),
      (("abstract-results",), [Results]),
      (("abstract-conclusions","abstract-conclusion",), [Conclusion]),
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
    field([Ethical considerations],s("ethics"),level:level)
    field([Informed consent],s("consent"),level:level)
  }
  let print-body() = {
    let contents = s("body")
    let titles = ([Methods], [METHODS], [Method], [Materials and Methods], [Materials and methods], [Design and methods], [Methods/Methodology], [Methodology])
    let is-method(el) = el.func() == heading and el.at("body", default: none) in titles
    let in-body = has(contents) and contents.at("children", default: (contents,)).any(is-method)
    field([Introduction], s("introduction"))
    field([Literature Review],s("literature-review"))
    field([Methods], s("methods"))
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
    field([Results], s("results"))
    field([Discussion], s("discussion"))
    field([Conclusion], s("conclusions"))
  }
  let supplement-content() = {
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
    show figure.where(kind:image): set figure(numbering:"S1")
    show figure.where(kind:table): set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    field([Appendix], s("appendix"))
    if has(s("supplementary")) { s("supplementary"); parbreak() }
    field([Supplementary references], s("supplementary-references"))
  }
  let capture-displays(content,hidden:false) = {
    show figure.where(kind:image).or(figure.where(kind:table)):f=>context {
      let p=oni-parts(f)
      if p!=none {
        let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
        pdf.artifact([#metadata((kind:f.kind,num:n,supplement:f.supplement,body:p.body,title:p.title,translated:p.translated,note:p.note,footnotes:p.footnotes))<jognn-display>])
      }
    }
    show table:t=>pdf.artifact([#metadata((kind:table,num:none,supplement:none,body:t,title:none,translated:none,note:none,footnotes:[]))<jognn-display>])
    if hidden{
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,pagebreak): none
      show footnote: none
      pdf.artifact(content)
    }else{content}
  }
  show footnote.entry:e=>context if not query(<jognn-table-note>).any(m=>m.value.loc==e.note.location()){e}
  let display-body(body)=context {
    let start=here()
    counter("jognn-table-note").update(0)
    {
      show footnote:f=>{
        counter("jognn-table-note").step()
        context{
          let mark=numbering("a",counter("jognn-table-note").get().first())
          [#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<jognn-table-note>]
        }
      }
      body
    }
    context {
      for m in query(selector(<jognn-table-note>).after(start).before(here())){
        block(width:100%,above:4pt,[#super(m.value.mark) #m.value.body])
      }
    }
  }
  let print-displays(artwork:false)=context {
    let items=query(<jognn-display>).map(m=>m.value)
    for (i,x) in (items.filter(v=>v.kind==table)+items.filter(v=>v.kind==image)).enumerate(){
      if not artwork or i>0{pagebreak(weak:true)}
      let caption=if has(x.num) or has(x.title){block(width:100%,sticky:x.kind==table,below:5pt,above:5pt)[#if has(x.supplement){strong([#x.supplement #x.num])}#if has(x.title){linebreak();emph(x.title)}]}
      if x.kind==table{caption;display-body(x.body)}else{align(center,x.body);caption}
      if has(x.translated){x.translated}
      if has(x.note){x.note}
      if has(x.footnotes){x.footnotes}
    }
  }
  let supplement-present = ("appendix","supplementary","supplementary-references").any(k => has(s(k)))
  if mode == "supplement" {
    heading(numbering: none, outlined:false)[Supplementary material]
    if has(meta.title) { strong(meta.title); parbreak() }
    supplement-content()
    refs()
  } else if mode == "artwork" {
    show footnote.entry: none
    if has(meta.title){strong(meta.title);parbreak()}
    capture-displays({print-body();s("tables");s("figures")},hidden:true)
    print-displays(artwork:true)
    if has(s("figure-legends")){parbreak();s("figure-legends")}
  } else if mode == "cover" {
    title-page()
    field([Cover letter], s("cover-letter"))
  } else if mode == "title-page" {
    title-page()
  } else {
    if named { 
      title-page()
      if has(s("abstract")) or has(s("body")) or has(s("abstract-background")) or has(s("abstract-objective")) { pagebreak(weak:true) }
    } else if has(meta.title) { block(width:100%, sticky:true, below:12pt,text(size:16pt, weight:"bold", meta.title)) }
    abstract-block()
    pair([Précis],s("precis"))
    let callouts=(("callout-problem",[Problem or issue]),("callout-known",[What is known]),("callout-adds",[What this study adds]))
    if callouts.any(((k,l))=>has(s(k))) {
      pagebreak(weak:true)
      heading(numbering:none,outlined:false)[Callouts]
      for (k,l) in callouts { pair(l,s(k)) }
    }
    if has(s("body")) { pagebreak(weak:true) }
    capture-displays({print-body();s("tables");s("figures")})
    field([Consent for publication],s("consent-publication"))
    field([Data availability],s("data-availability"))
    field([Declaration of generative AI and AI-assisted technologies in the manuscript preparation process],s("ai-disclosure"))
    refs()
    print-displays()
    field([Figure legends],s("figure-legends"))
    if supplement-present {
      if complete {
        heading(numbering:none, outlined:false)[Supplementary material]
        supplement-content()
      } else { block(above:8pt)[Supplementary material is supplied separately.] }
    }
    if named and has(s("cover-letter")) {
      if complete { field([Cover letter], s("cover-letter")) }
      else { block(above:8pt)[The cover letter is supplied separately.] }
    }
  }
}
