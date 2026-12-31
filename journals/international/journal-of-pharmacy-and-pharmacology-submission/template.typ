#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let image-alt-values(c)=if c==none {()} else if c.func()==image {(c.at("alt",default:none),)} else {c.at("children",default:()).map(image-alt-values).flatten()+image-alt-values(c.at("body",default:none))}
  let meaningful-alt(body,title)=image-alt-values(body).filter(a=>a not in (none,"") and a!=number-text(title)).dedup()
  let alt-line(values)=block(width:100%,above:4pt,align(left,[*Alt text:* #if values.len()==0 {[Please add a description of this figure for readers who cannot see it.]} else {values.join("; ")}]))
  let alt-layout(p)=if p.kind!=image {oni-figure-layout(p)} else {
    oni-figure-layout((..p,note:none,footnotes:none))
    alt-line(meaningful-alt(p.body,p.title))
    if p.note!=none {block(above:0.35em,align(left,text(size:0.85em,p.note)))}
    p.footnotes
  }
  show: oni-figures.with(layout:alt-layout)
  let s(k)=slots.at(k,default:none)
  let has(v)=v not in (none,"",[],[ ],())
  let mode = meta.at("document_mode",default:"manuscript")
  let main=mode=="manuscript"
  let complete=mode=="complete"
  let named=not meta.is_blind and mode in ("manuscript","complete","title-page","cover")
  let authors=if named {meta.authors} else {()}
  let units(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")) {u.name_en} else {u.name}).filter(has).dedup()
  let affiliations=authors.map(units).flatten().dedup()
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:top+right)
  set text(font:latin-serif,lang:"en",region:"GB",size:12pt,top-edge:1em,bottom-edge:0pt)
  let lead=8pt
  set par(first-line-indent:0pt,justify:false,leading:lead,spacing:lead+3pt)
  set par.line(numbering:if meta.at("line_numbers",default:true) and mode in ("manuscript","complete") {"1"}else{none},numbering-scope:"document",number-clearance:9pt)
  show table:set par.line(numbering:none)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(above:lead+12pt,below:lead,sticky:true)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):set text(style:"italic",weight:"regular")
  show heading.where(level:5):set text(style:"italic",weight:"regular")
  show figure:set block(above:10pt,below:10pt)
  show figure.caption:set block(width:100%)
  show figure.caption:set align(left)
  show figure.caption.where(position:top):set block(sticky:true,below:5pt)
  set figure(gap:6pt)
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:5pt)
  let field(label,value,level:1)={
    if has(value) { heading(level:level,numbering:none,label); value; parbreak() }
  }
  let pair(label,value)={
    if has(value) { [*#label:* #value];parbreak() }
  }
  let title-top()={
    if has(meta.title) { block(width:100%,below:10pt,sticky:true,text(size:16pt,weight:"bold",meta.title)) }
  }
  let refs()={
    if has(s("bibliography")) or has(s("bib_manual")) {
      heading[References]
      if has(s("bibliography")) {render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead)}
      else { s("bib_manual") }
    }
  }
  let abstract-labs=((("abstract-objective","abstract-background",),[Objectives]),(("abstract-methods",),[Methods]),(("abstract-results",),[Key findings]),(("abstract-conclusion","abstract-conclusions",),[Conclusions]),)
  let abs-present=has(s("abstract")) or abstract-labs.any(x=>x.first().any(k=>has(s(k))))
  let abstract-block()={
    if abs-present {
      heading[Abstract]
      if has(s("abstract")) {s("abstract");parbreak()}
      for (keys,label) in abstract-labs {
        let values=keys.filter(k=>has(s(k))).map(s)
        if values.len()>0 { pair(label,values.join([ ])) }
      }
    }
    if meta.keywords_list.len()>0 {pair([Keywords],meta.keywords_list.join("; "))}
  }
  let title-page()={
    title-top()
    if named {
      for (i,a) in authors.enumerate() {
        [#a.name#if units(a).len()>0 {super(units(a).map(u=>numbering("1",affiliations.position(v=>v==u)+1)).join(","))}]
        parbreak()
      }
      for (i,u) in affiliations.enumerate() { [#super(numbering("1",i+1)) #u];parbreak() }
      let contacts=authors.filter(a=>a.at("corresponding",default:false))
      if contacts.len()==0 {contacts=authors.filter(a=>has(a.at("email",default:"")))}
      contacts=contacts.slice(0,calc.min(1,contacts.len()))
      for a in contacts {
        pair([Corresponding author],a.name)
        pair([Email],a.at("email",default:""))
        pair([Postal address],meta.at("correspondence_address",default:""))
      }
      for a in authors {pair([ORCID],if has(a.at("orcid",default:"")) {[#a.name: #a.orcid]}else{none});if has(a.at("present_address",default:"")){pair([Present address],[#a.name — #a.present_address])}}
    }
    pair([Running title],meta.at("running_title",default:""))
    pair([Article type],meta.at("article_type",default:""))
  }
  let art-number(f)=counter(figure.where(kind:f.kind)).at(f.location()).first()
  let art-anchor(kind,n)=label("submission-art-" + (if kind==table {"table"} else {"figure"}) + "-" + str(n))
  let record-art(f)=context {
    let p=oni-parts(f)
    if p==none { return f }
    pdf.artifact([#metadata((kind:f.kind,n:art-number(f),numbering:f.numbering,supplement:f.supplement,origin:f.location(),body:p.body,alt:meaningful-alt(p.body,p.title),title:p.title,translated:p.translated,note:p.note,footnotes:p.footnotes))<submission-art>])
    if mode=="manuscript" {block(above:6pt,below:6pt)[#if f.kind==table {[Insert Table #art-number(f) here.]} else {[Figure #art-number(f) is supplied separately.]}]}
}
  show ref:r=>context {
    let f=r.element
    if f!=none and f.func()==figure and query(<submission-art>).any(m=>m.value.origin==f.location()) {
      let tag=if r.supplement==auto {f.supplement} else {r.supplement}
      link(art-anchor(f.kind,art-number(f)), [#if tag!=none { [#tag ] }#numbering(f.numbering,art-number(f))])
    } else { r }
  }
  let deferred-art(kind)=context {
    for item in query(<submission-art>).map(m=>m.value).filter(v=>v.kind==kind) {
      if kind==table { pagebreak(weak:true) }
      pdf.artifact([#metadata(none)#art-anchor(kind,item.n)])
      let title=block(width:100%,above:8pt,below:5pt,sticky:kind==table,[
        #strong[#item.supplement #numbering(item.numbering,item.n).] #if item.title!=none { item.title }
      ])
      if kind==table { title; item.body } else { title }
      if kind==image {alt-line(item.alt)}
      if item.translated!=none { block(item.translated) }
      if item.note!=none { block(item.note) }
      item.footnotes
    }
  }
  let body-flow()={
    let spec=(("introduction",[Introduction],("introduction",)),("methods",[Materials and methods],("methods","materials and methods","methodology","patients and methods")),("results",[Results],("results",)),("discussion",[Discussion],("discussion","results and discussion")),("limitations",[Limitations],("limitations",)),("conclusions",[Conclusion],("conclusion","conclusions")))
    let idx(el)=if el.func()==heading and el.depth==1 {spec.position(x=>lower(el.body.at("text",default:"")) in x.at(2))}else{none}
    let methods-notes()={
      pair([Ethical approval],s(if named{"ethics"}else{"anonymous-ethics"}))
      pair([Informed consent],s(if named{"consent"}else{"anonymous-consent"}))
      pair([Trial registration],s(if named{"trial-registration"}else{"anonymous-trial-registration"}))
    }
    let needed(i)=has(s(spec.at(i).first())) or (i==1 and ("ethics","consent","trial-registration","anonymous-ethics","anonymous-consent","anonymous-trial-registration","statistical-methods").any(k=>has(s(k))))
    let contents(i)={if i==1{methods-notes();field([Statistical methods],s("statistical-methods"),level:2)};if has(s(spec.at(i).first())){s(spec.at(i).first());parbreak()}}
    let standalone(i)={if needed(i){heading(level:if i==4{2}else{1},numbering:none,spec.at(i).at(1));contents(i)}}
    let doc=s("body")
    let nodes=if has(doc){doc.at("children",default:(doc,))}else{()}
    let explicit=nodes.map(idx).filter(v=>v!=none)
    let done=()
    for node in nodes{
      let ix=idx(node)
      if ix!=none{
        for i in range(ix){if i not in done and i not in explicit{standalone(i);done.push(i)}}
        node
        if ix not in done{contents(ix);done.push(ix)}
      }else{node}
    }
    for i in range(spec.len()){if i not in done{standalone(i)}}
  }
  let print-body()={
    show figure.where(kind:table):f=>if main {record-art(f)} else {f}
    show figure.where(kind:image):f=>if main {record-art(f)} else {f}
    show table:t=>if main {pdf.artifact([#metadata(t)<submission-plain-table>#block(above:6pt)[Unnumbered table is included after the main text.]])} else {t}
    body-flow()
    field([AI disclosure],s(if named{"ai-disclosure"}else{"anonymous-ai-disclosure"}))
    field([Data availability],s(if named{"data-availability"}else{"anonymous-data-availability"}))
  }
  let supplements() = {
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    set figure(numbering:"S1")
    if has(s("appendix")) {
      counter(heading).update(0)
      set heading(numbering:"A.1",supplement:[Appendix])
      let doc=s("appendix")
      if not doc.at("children",default:(doc,)).any(e=>e.func()==heading and e.depth==1) { heading[Additional material] }
      doc
    }
    if has(s("supplementary")) { s("supplementary"); parbreak() }
    field([Supplementary references], s("supplementary-references"))
  }
  let has-supp=("appendix","supplementary","supplementary-references").any(k=>has(s(k)))
  let separate-art(kind:none, legends-only:false) = {
    let capture(f)=context {
      let p=oni-parts(f)
      let n=f.counter.at(f.location()).first()
      let data=if p==none {(body:f.body,title:if f.caption==none {none}else{f.caption.body},translated:none,note:none,footnotes:none)} else {p}
      pdf.artifact([#metadata((kind:f.kind,n:n,numbering:f.numbering,supplement:f.supplement,body:data.body,title:data.title,translated:data.translated,note:data.note,footnotes:data.footnotes))<separate-artwork-item>])
    }
    {
      show:oni-figures
      show heading:set heading(bookmarked:false,outlined:false)
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak): _=>[]
      show footnote:f=>context {pdf.artifact([#metadata(f.location())<separate-artwork-note>])}
      show figure.where(kind:image):capture
      show figure.where(kind:table):capture
      show table:t=>pdf.artifact([#metadata((kind:table,n:none,numbering:none,supplement:[Table],body:t,title:none,translated:none,note:none,footnotes:none))<separate-artwork-item>])
      body-flow()
      if has(s("figures")){s("figures")}
      if has(s("tables")){s("tables")}
    }
    context {
      let items=query(<separate-artwork-item>).map(m=>m.value).filter(v=>kind==none or v.kind==kind)
      for (index,item) in items.enumerate() {
        if index>0 and not legends-only {pagebreak(weak:true)}
        let caption=if item.n!=none and item.numbering!=none {
          block(width:100%,above:6pt,below:5pt,sticky:item.kind==table,[#strong[#item.supplement #numbering(item.numbering,item.n).] #if item.title!=none {item.title}])
        } else {item.title}
        if item.kind==table {
          if not legends-only {caption;item.body}
        } else {
          if not legends-only {align(center,item.body)}
          caption
          alt-line(meaningful-alt(item.body,item.title))
        }
        if item.translated!=none {block(item.translated)}
        if item.note!=none {block(item.note)}
        item.footnotes
      }
    }
    if kind!=table and s("figure-legends") not in (none,"",[],[ ],()) {block(above:8pt,s("figure-legends"))}
  }
  show footnote.entry:e=>context {
    if mode not in ("artwork","figures-file","tables-file","legend-file","figures","tables") or not query(<separate-artwork-note>).any(m=>m.value==e.note.location()) {e}
  }
  if mode=="cover" {title-page();field([Cover letter],s("cover-letter"))}
  else if mode=="highlights" {heading[Highlights];s("highlights")}
  else if mode=="graphical-abstract" {heading[Graphical abstract];s("graphical-abstract")}
  else if mode=="supplement" {heading[Supplementary material];supplements();refs()}
  else if mode=="artwork" {
    separate-art()
  }
  else {
    title-page()
    abstract-block()
    print-body()
    if named {
      field([Acknowledgments],s("acknowledgements"))
      field([Funding],s("funding"))
      field([Author contributions],s("author-contributions"))
      field([CRediT],s("credit"))
    }
    field([Conflict of Interest],if named{s("conflict-of-interest")}else{none})
    if named {field([Competing interests],s("competing-interests"))}
    if has(s("highlights")) {if complete {field([Highlights],s("highlights"))}else{block[Highlights are supplied separately.]}}
    if has(s("graphical-abstract")) {if complete{field([Graphical abstract],s("graphical-abstract"))}else{block[The graphical abstract is supplied separately.]}}
    if has(s("cover-letter")) and named {if complete{field([Cover letter],s("cover-letter"))}else{block[The cover letter is supplied separately.]}}
    { show figure.where(kind:image):f=>if main {record-art(f)} else {f}
      if has(s("figures")) {s("figures")}
    }
    if has(s("bibliography")) or has(s("bib_manual")) {pagebreak(weak:true)}
    refs()
    if main {
      deferred-art(table)
      context for item in query(<submission-plain-table>) {pagebreak(weak:true);item.value}
      if has(s("tables")) {pagebreak(weak:true);s("tables");parbreak()}
      context if query(<submission-art>).any(m=>m.value.kind==image) or has(s("figure-legends")) {pagebreak(weak:true);heading[Figure legends]}
      deferred-art(image)
      if has(s("figure-legends")) {s("figure-legends");parbreak()}
    } else {
      if has(s("tables")) {pagebreak(weak:true);s("tables");parbreak()}
      field([Figure legends],s("figure-legends"))
    }
    if has-supp {
      if complete {heading[Supplementary material];supplements()}
      else {block(above:8pt)[Supplementary material is supplied separately.]}
    }
  }
}
