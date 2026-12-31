#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind { ("ai-disclosure","ethics","consent").fold(slots, (out, key) => out + ((key): slots.at(key + "-blind", default: none))) } else { slots }
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let m(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let mode=m("document_mode",d:"main")
  let complete=mode=="complete"
  let open=m("journal_profile",d:"sb")=="open"
  let named=not meta.is_blind
  let authors=if named {meta.authors} else {()}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:top+right)
  set text(font:latin-serif,size:12pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,justify:false,leading:15.6pt,spacing:18.6pt)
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
  let field(label,v)=if has(v) {heading(numbering:none,label);v;parbreak()}
  let pair(label,v)=if has(v) {[*#label:* #v];parbreak()}
  let safe(k)=if named{s(k)}else{s(k+"-blind")}
  let title-block()=if has(meta.title){block(width:100%,below:15.6pt,text(size:14pt,weight:"bold",meta.title))}
  let refs()=if has(s("bibliography")) or has(s("bib_manual")) {
    pagebreak(weak:true)
    heading[References]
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
      pair([Address],m("correspondence_address"))
      pair([Telephone],m("correspondence_phone"))
      pair([Fax],m("correspondence_fax"))
    }
    pair([Running title],m("running_title"))
    pair([Abstract word count],m("abstract_word_count"))
    pair([Main text word count],m("word_count"))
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
  show:oni-figures.with(layout:alt-layout)
  let art-data(f)=context {
    let p=oni-parts(f)
    let data=if p==none {(body:f.body,title:if f.caption==none {none}else{f.caption.body},translated:none,note:none,footnotes:none)} else {p}
    pdf.artifact([#metadata((kind:f.kind,n:f.counter.at(f.location()).first(),numbering:f.numbering,supplement:f.supplement,body:data.body,title:data.title,translated:data.translated,note:data.note,footnotes:data.footnotes,alt:meaningful-alt(data.body,data.title)))<art-item>])
  }
  let raw-data(t)=pdf.artifact([#metadata((kind:table,n:none,numbering:none,supplement:[Table],body:t,title:none,translated:none,note:none,footnotes:none,alt:()))<art-item>])
  let draw(item,legend:false)={
    let title=if item.n!=none and item.numbering!=none {block(width:100%,above:6pt,below:5pt,sticky:item.kind==table,[#strong[#item.supplement #numbering(item.numbering,item.n).] #if item.title!=none {item.title}])} else {item.title}
    if item.kind==table {title}
    if not legend {if item.kind==table{item.body}else{align(center,item.body)}}
    if item.kind==image {title;alt-line(item.alt)}
    if item.translated!=none {block(item.translated)}
    if item.note!=none {block(item.note)}
    item.footnotes
  }
  let record(f)=context {
    art-data(f)
    let n=if f.numbering==none {[] }else {numbering(f.numbering,f.counter.at(f.location()).first())}
    block(width:100%,above:6pt,below:6pt,[#f.supplement #n is supplied separately; the legend follows the references.])
  }
  let separate-art(kind)={
    {
      show:oni-figures
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak):_=>[]
      show footnote:f=>context {pdf.artifact([#metadata(f.location())<art-source-note>])}
      show figure.where(kind:image).or(figure.where(kind:table)):art-data
      show table:raw-data
      for v in ("abstract","abstract-background","abstract-study-design","abstract-study-results","abstract-conclusions","body","tables","figures").map(s).filter(has){v}
    }
    context for (i,item) in query(<art-item>).map(m=>m.value).filter(v=>v.kind==kind).enumerate() {
      if i>0{pagebreak(weak:true)}
      draw(item)
    }
    if kind==image and has(s("figure-legends")) {field([Figure legends],s("figure-legends"))}
  }
  show footnote.entry:e=>context if mode not in ("figures-file","tables-file") or not query(<art-source-note>).any(m=>m.value==e.note.location()){e}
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
    if ("abstract","abstract-background","abstract-study-design","abstract-study-results","abstract-conclusions").map(s).any(has){
      heading[Abstract]
      s("abstract")
      for (label,k) in (([Background and Hypothesis],"abstract-background"),([Study Design],"abstract-study-design"),([Study Results],"abstract-study-results"),([Conclusions],"abstract-conclusions")) {if has(s(k)){parbreak();if not open and m("article_type",d:"regular")=="regular"{[*#label:* ]};s(k);parbreak()}}
    }
    if meta.keywords_list.len()>0 {parbreak();pair([Keywords],meta.keywords_list.join("; "))}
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
  else if mode=="supplement"{title-block();appendices();refs()}
  else{
    title-page()
    if ("abstract","abstract-background","abstract-study-design","abstract-study-results","abstract-conclusions","body","bibliography","tables","figures").map(s).any(has){pagebreak(weak:true)}
    {
      show figure.where(kind:image):f=>if complete{f}else{record(f)}
      abs()
      s("body")
      field([Ethics approval],s("ethics"))
      field([Informed consent],s("consent"))
      field([Data availability],safe("data-availability"))
      field([AI disclosure],s("ai-disclosure"))
      field([Funding],safe("funding"))
      let coi=safe("conflict-of-interest")
      if has(coi){field([Conflict of interest],coi)}
      else if m("no_conflict",d:false){field([Conflict of interest],[The authors declare no conflicts of interest.])}
      else if not open and has(s("body")){heading[Conflict of interest]}
      if named{
        field([Author contributions],s("author-contributions"))
        field([Acknowledgments],s("acknowledgements"))
        field([Collaborators],s("collaborators"))
      }
    }
    if complete{refs();field([Tables],s("tables"));field([Figures],s("figures"));field([Figure legends],s("figure-legends"));appendices()}
    else{
      s("tables")
      {
        show figure.where(kind:image):art-data
        s("figures")
      }
      refs()
      legends()
      if has(s("appendix")) or has(s("supplementary")){block(above:8pt)[Supplementary data are supplied separately.]}
    }
  }
}
