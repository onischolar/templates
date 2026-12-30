#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let m(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let mode=m("document_mode",d:"main")
  let complete=mode=="complete"
  let named=not meta.is_blind
  let authors=if named {meta.authors} else {()}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:top+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,justify:false,leading:15.6pt,spacing:18.6pt)
  show figure:set par.line(numbering:none)
  show footnote.entry:set par.line(numbering:none)
  set par.line(numbering:n=>text(size:8pt,str(n)),numbering-scope:"document") if m("line_numbers",d:true) and mode in ("main","complete")
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(above:20pt,below:15.6pt,sticky:true)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  show heading.where(level:4):set text(weight:"regular",style:"italic")
  show figure:set block(above:12pt,below:12pt)
  set figure(gap:8pt)
  show figure.caption:set align(left)
  show figure.caption:set block(width:100%)
  show figure.where(kind:table):set figure.caption(position:top)
  set table(inset:5pt,align:left+top)
  show table.cell:set par(leading:15.6pt,spacing:15.6pt,first-line-indent:0pt)
  set math.equation(numbering:"(1)")
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(leading:13pt)
  set footnote.entry(separator:none)
  let field(label,v)=if has(v) {heading(numbering:none,label);v;parbreak()}
  let pair(label,v)=if has(v) {[*#label:* #v];parbreak()}
  let safe(k)=if named{s(k)}else{s(k+"-blind")}
  let title-block()=if has(meta.title){block(width:100%,below:15.6pt,text(size:14pt,weight:"bold",meta.title))}
  let refs()=if has(s("bibliography")) or has(s("bib_manual")) {
    pagebreak(weak:true)
    heading[Literature Cited]
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt)}else{s("bib_manual")}
  }
  let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  let title-page()={
    title-block()
    if named {
      for (i,a) in authors.enumerate() {
        if i>0 {[, ]}
        a.name
        let marks=units(a).map(u=>str(orgs.position(x=>x==u)+1))
        if marks.len()>0 {super(marks.join(","))}
        if has(a.at("orcid",default:"")){[ (#a.orcid)]}
      }
      parbreak()
      for (i,u) in orgs.enumerate() {[#super(str(i+1)) #u];parbreak()}
      for a in authors {
        if has(a.at("present_address",default:"")) {pair([#a.name — Present address],a.present_address)}
        if has(a.at("note",default:"")) {pair([#a.name — Author note],a.note)}
      }
      let correspondents=authors.filter(a=>a.at("corresponding",default:false))
      for a in correspondents.slice(0,calc.min(1,correspondents.len())) {
        pair([Corresponding author],a.name)
        pair([Email],a.at("email",default:""))
      }
      for a in correspondents.slice(calc.min(1,correspondents.len())) {pair([#a.name — Email],a.at("email",default:""))}
    }
    pair([Article type],if m("article_type",d:"feature")=="feature" {[Feature article]} else if m("article_type")=="perspective" {[Perspective]} else {[Introduction]})
  }
  let image-alt(c)=if c==none {()} else if c.func()==image {(c.at("alt",default:none),)} else {c.at("children",default:()).map(image-alt).flatten()+image-alt(c.at("body",default:none))}
  let meaningful-alt(body,title)=image-alt(body).filter(a=>a not in (none,"") and a!=number-text(title)).dedup()
  let alt-line(values)=block(width:100%,above:4pt,align(left,[*Alt text:* #if values.len()==0 {[Please add a concise description for readers who cannot see the image.]} else {values.join("; ")}]))
  let alt-layout(p)=if p.kind!=image {oni-figure-layout(p)}else{
    oni-figure-layout((..p,note:none,footnotes:none))
    alt-line(meaningful-alt(p.body,p.title))
    if p.note!=none {block(p.note)}
    p.footnotes
  }
  show:oni-figures.with(layout:if mode=="graphical-abstract" or mode=="biographies"{oni-figure-layout}else{alt-layout})
  let art-data(f)=context {
    let p=oni-parts(f)
    let data=if p==none {(body:f.body,title:if f.caption==none {none}else{f.caption.body},translated:none,note:none,footnotes:none)} else {p}
    pdf.artifact([#metadata((kind:f.kind,n:f.counter.at(f.location()).first(),numbering:f.numbering,supplement:f.supplement,body:data.body,title:data.title,translated:data.translated,note:data.note,footnotes:data.footnotes,alt:meaningful-alt(data.body,data.title)))<art-item>])
  }
  let raw-data(t)=pdf.artifact([#metadata((kind:table,n:none,numbering:none,supplement:[Table],body:t,title:none,translated:none,note:none,footnotes:none,alt:()))<art-item>])
  let table-body(body,note:none)=context{
    let saved=counter(footnote).get()
    let start=here()
    let tc=counter("af-table-note")
    tc.update(0)
    {
      show footnote:f=>{
        tc.step()
        context{
          let mark=str(tc.get().first())
          [#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<af-table-note>]
        }
      }
      align(left,body)
    }
    if note!=none{block(width:100%,above:4pt,note)}
    context{for m in query(selector(<af-table-note>).after(start).before(here())){block(width:100%,above:4pt,[#super(m.value.mark) #m.value.body])}}
    counter(footnote).update(saved)
  }
  show footnote.entry:f=>context if not query(<af-table-note>).any(m=>m.value.loc==f.note.location()) and not query(<art-source-note>).any(m=>m.value==f.note.location()){f}
  let draw(item,legend:false)={
    let title=if item.n!=none and item.numbering!=none {block(width:100%,above:6pt,below:5pt,sticky:item.kind==table,[#strong[#item.supplement #numbering(item.numbering,item.n).] #if item.title!=none {item.title}])} else {item.title}
    if item.kind==table {title}
    if not legend {if item.kind==table{table-body(item.body,note:item.note)}else{align(center,item.body)}}
    if item.kind==image {title;alt-line(item.alt)}
    if item.translated!=none {block(item.translated)}
    if item.kind!=table and item.note!=none {block(item.note)}
    item.footnotes
  }
  let record(f)=context {
    art-data(f)
    let n=if f.numbering==none {[] }else {numbering(f.numbering,f.counter.at(f.location()).first())}
    block(width:100%,above:6pt,below:6pt,[#f.supplement #n #if f.kind==table {[follows the references.]}else{[is supplied separately; the caption follows the references.]}])
  }
  let raw-record(t)={raw-data(t);pdf.artifact([#block(above:6pt)[Unnumbered table follows the references.]])}
  let deferred-tables()=context {
    for item in query(<art-item>).map(m=>m.value).filter(v=>v.kind==table) {
      pagebreak(weak:true)
      draw(item)
    }
  }
  let separate-art(kind)={
    {
      show:oni-figures
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak):_=>[]
      show footnote:f=>context {pdf.artifact([#metadata(f.location())<art-source-note>])}
      show figure.where(kind:image).or(figure.where(kind:table)):art-data
      show table:raw-data
      for v in ("abstract","implications","body","sidebar","conclusions","tables","figures").map(s).filter(has){v}
    }
    context for (i,item) in query(<art-item>).map(m=>m.value).filter(v=>v.kind==kind).enumerate() {
      if i>0{pagebreak(weak:true)}
      draw(item)
    }
    if kind==image and has(s("figure-legends")) {field([Figure legends],s("figure-legends"))}
  }
  let legends()=context {
    let items=query(<art-item>).map(m=>m.value).filter(v=>v.kind==image)
    if items.len()>0 or has(s("figure-legends")) {
      pagebreak(weak:true)
      heading[Figure legends]
      for item in items {draw(item,legend:true)}
      s("figure-legends")
    }
  }
  let abs()={
    if has(s("abstract")) {field([Abstract],s("abstract"))}
    if meta.keywords_list.len()>0 {parbreak();pair([Keywords],meta.keywords_list.sorted(key:lower).join(", "))}
    field([Implications],s("implications"))
  }
  let biographies(with-portraits:false)=if named {
    field([About the authors],s("author-biographies"))
    if has(s("author-portraits")) {
      if with-portraits {
        show figure.where(kind:image):set figure(numbering:none)
        show figure.caption:none
        s("author-portraits")
      }else {block(above:8pt)[Author portraits are supplied separately.]}
    }
  }
  let acknowledgement()={
    if named and (has(s("acknowledgements")) or has(s("funding")) or has(m("inviting_society")) or has(s("ai-disclosure"))){
      heading[Acknowledgements]
      s("acknowledgements");parbreak()
      s("funding");parbreak()
      if has(m("inviting_society")){[This manuscript was invited by #m("inviting_society"). The views expressed are those of the authors and not necessarily those of the inviting society, journal or publisher.];parbreak()}
      if has(s("ai-disclosure")){pair([AI disclosure],s("ai-disclosure"))}
    }
  }
  let appendices()={
    if has(s("appendix")){
      pagebreak(weak:true)
      counter(heading).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      set heading(numbering:"A.1",supplement:[Appendix])
      set figure(numbering:"S1")
      s("appendix")
    }
    if has(s("supplementary")){field([Supplementary data],s("supplementary"))}
  }
  if mode=="title-page"{title-page()}
  else if mode=="figures-file"{separate-art(image)}
  else if mode=="tables-file"{separate-art(table)}
  else if mode=="biographies"{biographies(with-portraits:true)}
  else if mode=="cover-letter"{title-page();if named{field([Cover letter],s("cover-letter"));field([AI disclosure],s("ai-disclosure"))}}
  else if mode=="graphical-abstract"{
    set page(width:5in,height:2in,margin:0pt,numbering:none)
    set text(font:latin-sans,size:12pt)
    show figure:set figure(numbering:none)
    show figure.caption:none
    align(center+horizon,s("graphical-abstract"))
  }
  else{
    title-page()
    {
      show figure.where(kind:image):f=>if complete{f}else{record(f)}
      show figure.where(kind:table):f=>if complete{f}else{record(f)}
      show table:t=>if complete{t}else{raw-record(t)}
      abs()
      s("body")
      field([Sidebar],s("sidebar"))
      field([Conclusions],s("conclusions"))
    }
    field([Data availability],safe("data-availability"))
    if named{field([Author contributions],s("author-contributions"))}
    acknowledgement()
    if not named and has(s("ai-disclosure-blind")){field([AI disclosure],s("ai-disclosure-blind"))}
    let coi=safe("conflict-of-interest")
    if has(coi){field([Disclosures],coi)}
    else if m("no_conflict",d:false){field([Disclosures],[The authors declare no real or perceived conflicts of interest.])}
    else if has(s("body")){heading[Disclosures]}
    if complete{refs();field([Tables],s("tables"));field([Figures],s("figures"));field([Figure captions],s("figure-legends"));biographies(with-portraits:true);appendices();field([Graphical abstract],s("graphical-abstract"))}
    else{
      {
        show figure.where(kind:image).or(figure.where(kind:table)):art-data
        show table:raw-data
        s("tables");s("figures")
      }
      refs()
      deferred-tables()
      legends()
      biographies()
      if has(s("appendix")) or has(s("supplementary")){block(above:8pt)[Animal Frontiers does not accept supplementary material. Include any essential content in the manuscript. ]}
      if has(s("graphical-abstract")){block(above:8pt)[The graphical abstract is supplied separately.]}
    }
  }
}
