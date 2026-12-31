#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let alt-plain(c)=if c==none {""} else if c.has("text") {c.text} else if c.func() in ([ ].func(),linebreak,parbreak) {" "} else if c.has("children") {c.children.map(alt-plain).join("")} else if c.has("body") {alt-plain(c.body)} else {""}
  let image-alt-values(c)=if c==none {()} else if c.func()==image {(c.at("alt",default:none),)} else {c.at("children",default:()).map(image-alt-values).flatten()+image-alt-values(c.at("body",default:none))}
  let meaningful-alt(body,title)=image-alt-values(body).filter(a=>a not in (none,"") and a!=alt-plain(title)).dedup()
  let alt-line(body,title)=block(width:100%,above:4pt,align(left,[*Alt text:* #let values=meaningful-alt(body,title); #if values.len()==0 {[Please add a description of this figure for readers who cannot see it.]} else {values.join("; ")}]))
  let alt-layout(p)=if p.kind!=image {oni-figure-layout(p)} else {
    p.body
    p.captions
    alt-line(p.body,p.title)
    if p.note!=none {block(above:0.35em,align(left,text(size:0.85em,p.note)))}
    p.footnotes
  }
  show: oni-figures.with(layout:alt-layout)
  let s(k) = slots.at(
    if meta.is_blind and k in ("consent", "ethics", "funding-role","ai-disclosure") { k+"-blind" } else { k },
    default: none,
  )
  let has(v) = v not in (none, "", [], [ ], ())
  let mode = meta.at("document_mode", default:"manuscript")
  show footnote.entry:e=>context{if (mode!="artwork" or not query(<submission-source-footnote>).any(m=>m.value==e.note.location())) and not query(<body-inline-note>).any(m=>m.value==e.note.location()) and not query(<gero-table-note>).any(m=>m.value.origin==e.note.location()){e}}
  let named = not meta.is_blind and mode in ("title-page", "cover", "manuscript", "complete")
  let authors=if named { meta.authors } else { () }
  let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
  set document(title:meta.title, author:authors.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:top+right)
  set text(font:("Times New Roman",)+latin-serif,lang:"en",size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(justify:false, first-line-indent:0.5in,leading:15.6pt,spacing:15.6pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt)
  show heading:set block(width:100%,above:27.6pt,below:15.6pt,sticky:true)
  show heading.where(level:1):set align(center)
  show heading.where(level:2):set align(left)
  show heading.where(level:3):set text(style:"italic",weight:"bold")
  show heading.where(level:4):set text(style:"italic")
  show heading.where(level:5):set text(style:"italic",weight:"regular")
  show figure:set block(above:15.6pt,below:15.6pt)
  show figure.caption:set block(width:100%)
  show figure.caption:set align(left)
  show figure.caption:set par(first-line-indent:0pt)
  show figure.caption.where(position:top):set block(sticky:true,below:5pt)
  show table.cell:set align(left+top)
  show table.cell:set par(first-line-indent:0pt,leading:15.6pt)
  let field(label,value,level:1) = {
    if has(value) {
      heading(level:level,numbering:none,label)
      value
      parbreak()
    }
  }
  let pair(label,value) = {
    if has(value) {
      [*#label:* #value]
      parbreak()
    }
  }
  let refs() = {
    if has(s("bibliography")) or has(s("bib_manual")) {
      pagebreak(weak:true)
      heading[References]
      if has(s("bibliography")) { render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:0.5in) }
      else { s("bib_manual") }
    }
  }
  let title-page() = {
    set par(first-line-indent:0pt)
    if has(meta.title) { block(width:100%,below:15.6pt,sticky:true,align(center,text(weight:"bold",meta.title))) }
    if named {
      let degrees=meta.at("author_degrees",default:"").split(";")
      for (i,a) in authors.enumerate() {
        let degree=degrees.at(i,default:"")
        [#a.name#if has(degree) { [, #degree] }]
        parbreak()
        for u in units(a) { u; parbreak() }
        if a.at("corresponding",default:false) {
          pair([Correspondence],a.at("email",default:""))
          pair([Address], meta.at("correspondence_address", default: ""))
        }
      }
    }
    pair([Main text word count], meta.at("word_count", default: ""))
    pair([Reference count], meta.at("reference_count", default: ""))
    pair([Data elements], meta.at("figure_table_count", default: ""))
    if named {
      field([Funding], s("funding"))
      field([Conflict of Interest], s("conflict-of-interest"))
      field([Data Availability], s("data-availability"))
      field([Acknowledgments], s("acknowledgements"))
      field([Author Contributions], s("author-contributions"))
      field([CRediT], s("credit"))
      field([Previous presentation], s("previous-presentation"))
      field([Preprint], s("preprint"))
    }
  }
  let abs-keys=("abstract","abstract-background","abstract-objective","abstract-methods","abstract-results","abstract-conclusion","abstract-conclusions")
  let abs-present=abs-keys.any(k=>has(s(k))) or meta.keywords_list.len()>0 or has(meta.at("trial_registration",default:""))
  let beyond-abs=("body","introduction","methods","results","discussion","conclusions","bibliography","bib_manual","appendix","supplementary","supplementary-references","figures","tables","figure-legends","graphical-abstract","graphical-abstract-text","ai-disclosure").any(k=>has(s(k)))
  let abstract-block() = {
    set par(first-line-indent:0pt)
    if abs-keys.any(k=>has(s(k))) {
      heading[Abstract]
      if has(s("abstract")) { s("abstract");parbreak() }
      let groups=(("abstract-objective",[Background and Objectives]),("abstract-methods",[Research Design and Methods]),("abstract-results",[Results]),("abstract-conclusions",[Discussion and Implications]),)
      for (k,l) in groups {
        let keys=if k=="abstract-objective" { ("abstract-background",k) } else if k=="abstract-conclusions" { ("abstract-conclusion",k) } else { (k,) }
        let pieces=keys.filter(k=>has(s(k))).map(s)
        if pieces.len()>0 { pair(l,pieces.join([ ])) }
      }
      for k in abs-keys.filter(k=>k not in groups.map(a=>a.first()) and k not in ("abstract","abstract-background","abstract-conclusion")) {
        if has(s(k)) { s(k);parbreak() }
      }
    }
    pair([Trial registration], meta.at("trial_registration", default: ""))
    if meta.keywords_list.len()>0 { pair([Keywords],meta.keywords_list.join("; ")) }
  }
  let methods-extra(ai-level:2) = {
    field([Ethical approval], s("ethics"), level:2)
    field([Informed consent], s("consent"), level:2)
    field([Role of the Funding Source], s("funding-role"), level:2)
    field(if ai-level==1 {[AI use in research]}else{[AI disclosure]},s("ai-disclosure"),level:ai-level)
  }
  let art-number(f)=counter(figure.where(kind:f.kind)).at(f.location()).first()
  let art-anchor(kind,n)=label("submission-art-" + (if kind==table {"table"} else {"figure"}) + "-" + str(n))
  let record-art(f)=context {
    let p=oni-parts(f)
    if p==none { return f }
    pdf.artifact([#metadata((kind:f.kind,n:art-number(f),numbering:f.numbering,supplement:f.supplement,origin:f.location(),body:p.body,title:p.title,translated:p.translated,note:p.note,footnotes:p.footnotes))<submission-art>])
  }
  show ref:r=>context {
    let f=r.element
    if f!=none and f.func()==figure and query(<submission-art>).any(m=>m.value.origin==f.location()) {
      let tag=if r.supplement==auto {f.supplement} else {r.supplement}
      link(art-anchor(f.kind,art-number(f)), [#if tag!=none { [#tag ] }#numbering(f.numbering,art-number(f))])
    } else { r }
  }
  let deferred-art(kind)=context {
    for (i,item) in query(<submission-art>).map(m=>m.value).filter(v=>v.kind==kind).enumerate() {
      if item.n!=none{pdf.artifact([#metadata(none)#art-anchor(kind,item.n)])}
      let title=if item.n!=none {block(width:100%,above:8pt,below:5pt,sticky:kind==table,[
        #strong[#item.supplement #numbering(item.numbering,item.n).] #if item.title!=none { item.title }
      ])}
      if kind==table {
        title
        counter("gero-table-note").update(0)
        {show footnote:f=>context{counter("gero-table-note").step();context{let n=counter("gero-table-note").get().first();super(numbering("a",n));pdf.artifact([#metadata((i:i,n:n,body:f.body,origin:f.location()))<gero-table-note>])}};item.body}
      } else { align(center,item.body); title }
      if kind==image {alt-line(item.body,item.title)}
      if item.translated!=none { block(item.translated) }
      if item.note!=none { block(item.note) }
      item.footnotes
      if kind==table{for v in query(<gero-table-note>).map(m=>m.value).filter(v=>v.i==i){block([#super(numbering("a",v.n)) #v.body])}}
    }
  }
  let print-body() = {
    show footnote:f=>context{pdf.artifact([#metadata(f.location())<body-inline-note>]);[ (#f.body)]}
    show figure.where(kind:image): record-art
    show figure.where(kind:table): record-art
    field([Introduction], s("introduction"))
    field([Methods], s("methods"))
    let contents=s("body")
    let method-title=([Methods],[METHODS],[Method],[Materials and Methods],[Materials and methods],[Design and Methods],[Research Design and Methods],[Research Methods],[Methodology])
    let is-method(h)=h.func()==heading and h.at("body",default:none) in method-title
    let items=if has(contents) { contents.at("children",default:(contents,)) } else { () }
    let body-method=has(contents) and items.any(is-method)
    if has(s("methods")) { methods-extra() }
    if has(contents) {
      if body-method and not has(s("methods")) {
        let level=none
        let inserted=false
        for el in items {
          if level!=none and el.func()==heading and el.depth<=level and not inserted {
            methods-extra()
            inserted=true
          }
          el
          if is-method(el) and level==none { level=el.depth }
        }
        if level!=none and not inserted { methods-extra() }
      } else { contents }
      parbreak()
    }
    if not has(s("methods")) and not body-method { methods-extra(ai-level:1) }
    field([Results], s("results"))
    field([Discussion], s("discussion"))
    field([Limitations], s("limitations"))
    field([Conclusion], s("conclusions"))
    field([Consent for publication], s("consent-publication"))
    field([Author Notes], s("author-notes"))
  }
  let supplements() = {
    if has(s("appendix")) { context {
      let previous=counter(heading).get()
      counter(heading).update(0)
      set heading(numbering: (..ns) => numbering("A.1", ..ns.pos()), supplement:[Appendix])
      let doc=s("appendix")
      if not doc.at("children",default:(doc,)).any(e=>e.func()==heading and e.depth==1) { heading[Appendix] }
      doc
      counter(heading).update(previous)
    } }
    if has(s("supplementary")) { s("supplementary"); parbreak() }
    field([Supplementary references], s("supplementary-references"))
  }
  let artwork() = {
    if mode=="artwork" {
      deferred-art(table)
      deferred-art(image)
      {
        set figure(alt:"Figure or table in separate artwork.")
        show figure:f=>if f.kind in (image,table) {record-art(f)}
        show selector(text).or(raw).or(quote):none
        show heading:none
        show ref:none
        show math.equation:none
        show footnote:f=>context{pdf.artifact([#metadata(f.location())<submission-source-footnote>])}
        show table:t=>pdf.artifact([#metadata((kind:table,n:none,numbering:none,supplement:[Table],origin:none,body:t,title:none,translated:none,note:none,footnotes:none))<submission-art>])
        show list:none
        show enum:none
        show parbreak:none
        pdf.artifact({for k in ("introduction","methods","body","results","discussion","conclusions"){s(k)}})
      }
    }
    for k in ("tables","figures","figure-legends") {if has(s(k)){s(k);parbreak()}}
  }
  if mode=="title-page" { title-page() }
  else if mode=="cover" { title-page(); field([Cover letter], s("cover-letter")) }
  else if mode=="supplement" {
    heading[Supplementary material]
    supplements()
    refs()
  } else if mode=="artwork" { artwork() }
  else if mode=="graphical" {
    field([Graphical abstract], s("graphical-abstract"))
    if has(s("graphical-abstract-text")) { s("graphical-abstract-text") }
  } else {
    title-page()
    if abs-present or beyond-abs { pagebreak(weak:true) }
    abstract-block()
    if abs-present and beyond-abs { pagebreak(weak:true) }
    print-body()
    refs()
    context {
      if query(<submission-art>).len()>0 or ("tables","figures","figure-legends").any(k=>has(s(k))) { pagebreak(weak:true); heading[Tables/Figures] }
    }
    deferred-art(table)
    deferred-art(image)
    artwork()
    if ("appendix","supplementary","supplementary-references").any(k=>has(s(k))) {
      heading[Supplementary material]
      supplements()
    }
    if has(s("graphical-abstract")) or has(s("graphical-abstract-text")) {
      if mode=="complete" { field([Graphical abstract], s("graphical-abstract")); s("graphical-abstract-text") }
      else { block(above:8pt)[Graphical abstract is supplied separately.] }
    }
    if named and has(s("cover-letter")) { if mode=="complete" {pagebreak(weak:true);field([Cover letter],s("cover-letter"))} else {block(above:8pt)[Cover letter is supplied separately.]} }
  }
}