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
  let s(k) = slots.at(if meta.is_blind and k in ("consent","ethics","funding-role","data-availability","competing-interests","conflict-of-interest","consent-publication","ai-disclosure") {k+"-blind"} else {k}, default: none)
  let has(v) = v not in (none, "", [], [ ], ())
  let mode=meta.at("document_mode", default:"manuscript")
  let named= not meta.is_blind and mode in ("complete","manuscript","title-page","cover")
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
  set footnote.entry(separator:none)
  show footnote.entry: entry=>none
  let field(label,value,level:1) = if has(value) {
    heading(level:level,numbering:none,label)
    value
    parbreak()
  }
  let pair(label,value) = if has(value) {
    [*#label:* #value]
    parbreak()
  }
  let refs() = if has(s("bibliography")) or has(s("bib_manual")) {
    heading[References]
    if has(s("bibliography")) { render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:0.5in) }
    else { s("bib_manual") }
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
      field([Conflict of Interest], (s("conflict-of-interest"),s("competing-interests")).filter(has).join([#parbreak()]))
      field([Data Availability], s("data-availability"))
      field([Acknowledgments], s("acknowledgements"))
      field([Author Contributions], s("author-contributions"))
      field([CRediT], s("credit"))
      field([Previous presentation], s("previous-presentation"))
      field([Preprint], s("preprint"))
    } else if mode!="title-page" {field([Data Availability],s("data-availability"));field([Conflict of Interest],(s("conflict-of-interest"),s("competing-interests")).filter(has).join([#parbreak()]))}
  }
  let abs-keys=("abstract","abstract-background","abstract-objective","abstract-methods","abstract-results","abstract-conclusion","abstract-conclusions")
  let abs-present=abs-keys.any(k=>has(s(k))) or meta.keywords_list.len()>0 or has(meta.at("trial_registration",default:""))
  let beyond-abs=("body","introduction","methods","results","discussion","conclusions","bibliography","bib_manual","appendix","supplementary","supplementary-references","figures","tables","figure-legends","graphical-abstract","graphical-abstract-text","ai-disclosure").any(k=>has(s(k)))
  let abstract-block() = {
    set par(first-line-indent:0pt)
    if abs-keys.any(k=>has(s(k))) {
      heading[Abstract]
      if has(s("abstract")) { s("abstract");parbreak() }
      let groups=(("abstract-objective",[Objectives]),("abstract-methods",[Methods]),("abstract-results",[Results]),("abstract-conclusions",[Discussion]),)
      let used=groups.map(a=>a.first())
      for (k,l) in groups {
        let keys=if k=="abstract-objective" { ("abstract-background",k) } else if k=="abstract-conclusions" { ("abstract-conclusion",k) } else { (k,) }
        let pieces=keys.filter(k=>has(s(k))).map(s)
        if pieces.len()>0 { pair(l,pieces.join([ ])) }
      }
      for k in abs-keys.filter(k=>k not in used and k not in ("abstract","abstract-background","abstract-conclusion")) {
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
  let art-number(f)=f.counter.at(f.location()).first()
  let art-anchor(kind,n)=label("submission-art-" + (if kind==table {"table"} else {"figure"}) + "-" + str(n))
  let supp-nums=meta.at("supplementary_table_numbers",default:"").split(regex("[,;\\s]+")).filter(v=>v.match(regex("^[1-9][0-9]*$"))!=none).map(int).dedup().sorted()
  let supp-table(kind,n)=kind==table and n!=none and n in supp-nums
  let display-num(kind,n)=if kind!=table {n} else if supp-table(kind,n) {supp-nums.position(v=>v==n)+1} else {n - supp-nums.filter(v=>v < n).len()}
  let record-art(f)=context {
    let p=oni-parts(f)
    let d=if p==none {(body:f.body,title:if f.caption==none {none}else{f.caption.body},translated:none,note:none,footnotes:none)} else {p}
    pdf.artifact([#metadata((kind:f.kind,n:art-number(f),numbering:f.numbering,supplement:f.supplement,origin:f.location(),body:d.body,title:d.title,translated:d.translated,note:d.note,footnotes:d.footnotes))<submission-art>])
  }
  let raw-art(t)=pdf.artifact([#metadata((kind:table,n:none,numbering:none,supplement:[Table],origin:none,body:t,title:none,translated:none,note:none,footnotes:none))<submission-art>])
  show ref:r=>context {
    let f=r.element
    if f!=none and f.func()==figure and query(<submission-art>).any(m=>m.value.origin==f.location()) {
      let n=art-number(f)
      let tag=if r.supplement==auto {if supp-table(f.kind,n) {[Supplementary Table]} else {f.supplement}} else {r.supplement}
      link(art-anchor(f.kind,n), [#if tag!=none { [#tag ] }#numbering(f.numbering,display-num(f.kind,n))])
    } else { r }
  }
  let deferred-art(kind,supplemental:false,legend:false)=context {
    let items=query(<submission-art>).map(m=>m.value).filter(v=>v.kind==kind and supp-table(kind,v.n)==supplemental)
    for (idx,item) in items.enumerate() {
      let note-key=(kind,supplemental,idx)
      if kind==table and (idx>0 or (mode!="artwork" and not supplemental) or (mode=="artwork" and supplemental)) {pagebreak(weak:true)}
      if item.n!=none{pdf.artifact([#metadata(none)#art-anchor(kind,item.n)])}
      let title=if item.n!=none {block(width:100%,above:8pt,below:5pt,sticky:kind==table,[
        #strong[#if supplemental {[Supplementary Table]} else {item.supplement} #numbering(item.numbering,display-num(kind,item.n)).] #if item.title!=none {item.title}
      ])} else {item.title}
      if kind==table {
        title
        {
          counter("gsa-table-note").update(0)
          show footnote:f=>context {
            let i=counter("gsa-table-note").get().first()+1
            counter("gsa-table-note").step()
            super(numbering("a",i))
            pdf.artifact([#metadata((key:note-key,n:i,body:f.body))<gsa-table-note>])
          }
          item.body
        }
      } else {if not legend {align(center,item.body)};title;alt-line(item.body,item.title)}
      if item.translated!=none {block(item.translated)}
      if item.note!=none {block(if kind==table and alt-plain(item.note).match(regex("^[Nn]ote[.: ]"))==none {[*Note.* #item.note]} else {item.note})}
      item.footnotes
      if kind==table {for v in query(<gsa-table-note>).map(x=>x.value).filter(v=>v.key==note-key) {block([#super(numbering("a",v.n)) #v.body])}}
    }
  }
  let print-body() = {
    let body=s("body")
    let items=if has(body) {body.at("children",default:(body,))} else {()}
    let defs=(([Introduction],"introduction",([Introduction],[INTRODUCTION])),([Methods],"methods",([Methods],[METHODS],[Method],[Materials and Methods],[Materials and methods],[Design and Methods],[Research Design and Methods],[Research Methods],[Methodology])),([Results],"results",([Results],[RESULTS])),([Discussion],"discussion",([Discussion],[DISCUSSION])),([Limitations],"limitations",([Limitations],[LIMITATIONS])),([Conclusion],"conclusions",([Conclusion],[Conclusions],[CONCLUSION])))
    let indices=defs.map(d=>items.position(e=>e.func()==heading and e.depth==1 and e.body in d.at(2)))
    let content-of(i)={s(defs.at(i).at(1));if i==1 {methods-extra()};parbreak()}
    for i in range(2) {
      if indices.at(i)==none and has(s(defs.at(i).at(1))) {heading(defs.at(i).first());content-of(i)}
    }
    for (i,el) in items.enumerate() {
      el
      if i in indices {content-of(indices.position(v=>v==i))}
    }
    if indices.at(1)==none and not has(s("methods")) {methods-extra(ai-level:1)}
    for i in range(2,defs.len()) {
      if indices.at(i)==none and has(s(defs.at(i).at(1))) {heading(defs.at(i).first());content-of(i)}
    }
    field([Consent for publication], s("consent-publication"))
    field([Author Notes], s("author-notes"))
  }
  let capture-only() = {
    show figure.where(kind:image).or(figure.where(kind:table)):record-art
    show table:raw-art
    show selector(text).or(heading,ref,math.equation,footnote,list,enum,parbreak):none
    for k in ("introduction","methods","body","results","discussion","limitations","conclusions","tables","figures") {s(k)}
  }
  let supplements() = context {
    show footnote:f=>[(#f.body)]
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(query(<submission-art>).map(m=>m.value).filter(v=>supp-table(v.kind,v.n)).len())
    show figure.where(kind:image):set figure(supplement:[Supplementary Figure],numbering:"1")
    show figure.where(kind:table):set figure(supplement:[Supplementary Table],numbering:"1")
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
    capture-only()
    deferred-art(table)
    deferred-art(table,supplemental:true)
    deferred-art(image)
    field([Figure legends],s("figure-legends"))
  }
  if mode=="title-page" { title-page() }
  else if mode=="cover" { title-page(); field([Cover letter], s("cover-letter")) }
  else if mode=="supplement" {
    capture-only()
    heading[Supplementary material]
    deferred-art(table,supplemental:true)
    supplements()
    refs()
  } else if mode=="artwork" { artwork() }
  else if mode=="graphical" {
    {show figure.where(kind:image):set figure(numbering:none);field([Graphical abstract],s("graphical-abstract"))}
    if has(s("graphical-abstract-text")) { s("graphical-abstract-text") }
  } else {
    title-page()
    if abs-present or beyond-abs { pagebreak(weak:true) }
    abstract-block()
    if abs-present and beyond-abs { pagebreak(weak:true) }
    {
      show footnote:f=>[(#f.body)]
      show figure.where(kind:image).or(figure.where(kind:table)):record-art
      show table:raw-art
      print-body()
      s("tables")
      s("figures")
    }
    refs()
    deferred-art(table)
    context if query(<submission-art>).any(m=>m.value.kind==image) or has(s("figure-legends")) {pagebreak(weak:true);heading[Figure legends]}
    deferred-art(image,legend:mode!="complete")
    if has(s("figure-legends")) {s("figure-legends");parbreak()}
    if ("appendix","supplementary","supplementary-references").any(k=>has(s(k))) or supp-nums.len()>0 {
      heading[Supplementary material]
      deferred-art(table,supplemental:true)
      supplements()
    }
    if has(s("graphical-abstract")) or has(s("graphical-abstract-text")) {
      if mode=="complete" { {show figure.where(kind:image):set figure(numbering:none);field([Graphical abstract],s("graphical-abstract"))}; s("graphical-abstract-text") }
      else { block(above:8pt)[Graphical abstract is supplied separately.] }
    }
    if named and has(s("cover-letter")) {block(above:8pt)[Cover letter is supplied separately.]}
  }
}
