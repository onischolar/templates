#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let valid-alt(a,t)=a not in (none,"") and a.replace(regex("[[:space:]]+")," ")!="" and a.replace(regex("[[:space:]]+")," ")!=number-text(t).replace(regex("[[:space:]]+")," ")
  show: oni-academic-defaults
  show: oni-figures
  let s(k)=slots.at(k,default:none)
  let g(k)=meta.at(k,default:"")
  let has(v)=v not in (none,"",[],[ ],())
  let mode=meta.at("document_mode",default:"initial")
  let complete=mode=="complete"
  let named=not meta.is_blind and mode in ("initial","revision","complete","title-page","cover-letter")
  let authors=if named {meta.authors} else {()}
  let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:top+right)
  set text(font:latin-serif,size:12pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,justify:false,leading:8.7pt,spacing:8.7pt+3pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(above:8.7pt+12pt,below:8.7pt,sticky:true)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4).or(heading.where(level:5)):set text(weight:"regular",style:"italic")
  show figure:set block(above:10pt,below:10pt)
  show figure.caption:set block(width:100%)
  show figure.caption:set align(left)
  show figure.caption.where(position:top):set block(sticky:true,below:5pt)
  set figure(gap:6pt)
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:8.7pt)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  set math.equation(numbering:"(1)")
  let field(label,value,level:1)=if has(value) {
    heading(level:level,numbering:none,label)
    value
    parbreak()
  }
  let pair(label,value)=if has(value) {[*#label:* #value];parbreak()}
  let title-top()=if has(meta.title) {block(width:100%,below:12pt,sticky:true,text(size:14pt,weight:"bold",meta.title))}
  let refs()=if has(s("bibliography")) or has(s("bib_manual")) {
    pagebreak(weak:true)
    heading(numbering:none)[References]
    if has(s("bibliography")) {render-bib(s("bibliography"),size:12pt,leading:8.7pt,entry-spacing:8.7pt)}
    else {s("bib_manual")}
  }
  let appendices()=if has(s("appendix")) {
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    let doc=s("appendix")
    if not doc.at("children",default:(doc,)).any(e=>e.func()==heading and e.depth==1) {heading[Additional material]}
    doc
  }
  let title-page()={
    title-top()
    if named {
      for (i,a) in authors.enumerate() {
        [#if g("co_first").split(regex("[, ]+")).contains(str(i+1)) {super("*")}#if g("co_last").split(regex("[, ]+")).contains(str(i+1)) {super("#")}#a.name#if units(a).len()>0 {super(units(a).map(u=>str(orgs.position(v=>v==u)+1)).join(","))}]
        parbreak()
      }
      if has(g("group_name")) {pair([Study group],g("group_name"));if has(s("study-group-members")) {block[Study group members are listed in the Appendix.]} }
      for (i,u) in orgs.enumerate() {
        [#super(str(i+1)) #u]
        parbreak()
      }
      for a in authors.filter(a=>a.at("corresponding",default:false)) {
        pair([Corresponding author],a.name)
        pair([Email],a.at("email",default:""))
      }
      for (label,k) in (([Main text word count],"word_count"), ([Abstract word count],"abstract_word_count"), ([Figures and tables],"figure_table_count"), ([Supplemental files],"supplement_count"), ([Running head],"running_title"), ([Trial registration],"trial_registration"),) {pair(label,g(k))}
      for (label,k) in (([Equal contribution],"equal-contribution"), ([Conflict of interest],"conflict-of-interest"), ([Competing interests],"competing-interests"), ([Acknowledgments],"acknowledgements"), ([Funding],"funding"), ([Artificial Intelligence],"ai-disclosure"),) {field(label,s(k))}
      if has(s("ai-methods")) and not has(s("ai-disclosure")) {field([Artificial Intelligence],[See Methods for a description of AI use.])}
    }
  }
  let abs-labs=((("abstract-background", "abstract-objective",),[Objective]), (("abstract-methods",),[Methods]), (("abstract-results",),[Results]), (("abstract-conclusion", "abstract-conclusions",),[Conclusions]),)
  let abstract-block()={
    if has(s("abstract")) or abs-labs.any(x=>x.first().any(k=>has(s(k)))) {
      heading(numbering:none)[Abstract]
      if has(s("abstract")) {s("abstract");parbreak()}
      for (keys,label) in abs-labs {let v=keys.map(s).filter(has);if v.len()>0 {v.join([ ]);parbreak()}}
    }
    pair([Trial registration],g("trial_registration"))
    if meta.keywords_list.len()>0 {pair([Keywords],meta.keywords_list.join("; "))}
  }
  let image-alts(c)=if c==none {()} else if c.func()==image {(c.at("alt",default:none),).filter(has)} else {
    c.at("children",default:()).map(image-alts).flatten()+image-alts(c.at("body",default:none))
  }
  let art-data(f)=context {
    let p=oni-parts(f)
    let data=if p==none {(body:f.body,title:if f.caption==none {none}else{f.caption.body},translated:none,note:none,footnotes:none)} else {p}
    pdf.artifact([#metadata((kind:f.kind,n:f.counter.at(f.location()).first(),numbering:f.numbering,supplement:f.supplement,body:data.body,title:data.title,translated:data.translated,note:data.note,footnotes:data.footnotes,alt:image-alts(data.body).filter(a=>valid-alt(a,data.title))))<art-item>])
  }
  let raw-data(t)=pdf.artifact([#metadata((kind:table,n:none,numbering:none,supplement:[Table],body:t,title:none,translated:none,note:none,footnotes:none,alt:()))<art-item>])
  let draw(item,legend:false,proof:false)={
    set footnote(numbering:"a") if item.kind==table
    if item.kind==table {counter(footnote).update(0)}
    let title=if item.n!=none and item.numbering!=none {block(width:100%,above:6pt,below:5pt,sticky:item.kind==table,strong([#item.supplement #numbering(item.numbering,item.n). #if item.title!=none {item.title}]))} else {item.title}
    if item.kind==table {title}
    if not legend {if item.kind==table {item.body} else {align(center,item.body)}}
    if item.kind==image and not proof {title}
    if item.kind==image and proof and item.n!=none {block(width:100%,below:5pt,[#item.supplement #numbering(item.numbering,item.n)])}
    if item.kind==image and true and not proof and item.alt.len()>0 {block(above:4pt,align(left,[Alt text: #item.alt.dedup().join("; ")]))}
    if item.translated!=none and not proof {block(item.translated)}
    if item.note!=none and not proof {block(item.note)}
    if not proof {item.footnotes}
  }
  let separate-art(kind)={
    set footnote(numbering:"a") if kind==table
    {
      show:oni-figures
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak):_=>[]
      show footnote:f=>context {pdf.artifact([#metadata(f.location())<art-source-note>])}
      show figure.where(kind:image).or(figure.where(kind:table)):art-data
      show table:raw-data
      for v in ("introduction","methods","body","results","discussion","limitations","conclusions").map(s).filter(has) {v}
      for v in ("tables","figures").map(s).filter(has) {v}
    }
    context for (i,item) in query(<art-item>).map(m=>m.value).filter(v=>v.kind==kind).enumerate() {
      if i>0 {pagebreak(weak:true)}
      draw(item)
    }
    if kind==image and has(s("figure-legends")) {block(above:8pt,s("figure-legends"))}
  }
  show footnote.entry:e=>context if (mode not in ("figures-file","tables-file") or not query(<art-source-note>).any(m=>m.value==e.note.location())) {e}
  let record(f)=context {
    art-data(f)
    let number=if f.numbering!=none {numbering(f.numbering,f.counter.at(f.location()).first())} else {[]}
    block(width:100%,above:6pt,below:6pt,align(left,[#f.supplement #number #if f.kind==image {if mode=="initial" {[is included after the figure legends.]} else {[is included automatically in Export mode → Separate figures; the legend follows the references.]}} else {[follows the references in this manuscript.]}]))
  }
  let raw-record(t)=pdf.artifact([#metadata((kind:table,n:none,numbering:none,supplement:[Table],body:t,title:none,translated:none,note:none,footnotes:none,alt:()))<art-item>#block(above:6pt)[Unnumbered table follows the references.]])
  let body-art(kind,legend:false,proof:false)=context {
    let items=query(<art-item>).map(m=>m.value).filter(v=>v.kind==kind)
    if items.len()>0 or (legend and has(s("figure-legends"))) {
      pagebreak(weak:true)
      if legend {heading(numbering:none)[Figure legends]}
      for (i,item) in items.enumerate() {
        if not legend and i>0 {pagebreak(weak:true)}
        set par(leading:8.7pt) if legend
        draw(item,legend:legend,proof:proof)
      }
      if legend and has(s("figure-legends")) {s("figure-legends")}
    }
  }
  let methods-notes()={
    if named {field([Ethics approval],s("ethics"),level:2);field([Informed consent],s("consent"),level:2)}
    field([Artificial Intelligence in methods],s("ai-methods"),level:2)
  }
  let text-body()={
    let body=s("body")
    let parts=if has(body) {body.at("children",default:(body,))} else {()}
    let defs=(
      ([Introduction],"introduction",([Introduction],[INTRODUCTION])),
      ([Methods],"methods",([Methods],[Materials and Methods],[Materials and methods],[Patients and Methods])),
      ([Results],"results",([Results],[RESULTS])),
      ([Discussion],"discussion",([Discussion],[DISCUSSION])),
      ([Limitations],"limitations",([Limitations],[LIMITATIONS])),
      ([Conclusions],"conclusions",([Conclusion],[Conclusions],[CONCLUSION])),
    )
    let indices=defs.map(d=>parts.position(e=>e.func()==heading and e.depth==1 and e.body in d.at(2)))
    let content-of(i)={
      s(defs.at(i).at(1))
      if i==1 {methods-notes()}
      parbreak()
    }
    for i in range(2) {
      if indices.at(i)==none and has(s(defs.at(i).at(1))) {heading(defs.at(i).first());content-of(i)}
    }
    for (i,el) in parts.enumerate() {
      el
      if i in indices {content-of(indices.position(v=>v==i))}
    }
    if indices.at(1)==none and not has(s("methods")) and ((named and ("ethics","consent").any(k=>has(s(k)))) or has(s("ai-methods"))) {heading[Methods];methods-notes()}
    for i in range(2,defs.len()) {
      if indices.at(i)==none and has(s(defs.at(i).at(1))) {heading(defs.at(i).first());content-of(i)}
    }
  }
  let has-supp=("supplementary", "supplementary-references", "appendix",).any(k=>has(s(k)))
  let supplements()={
    for c in (counter(figure.where(kind:image)),counter(figure.where(kind:table)),counter(math.equation)) {c.update(0)}
    set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    appendices()
    field([Supporting information],s("supplementary"))
    field([Supplementary references],s("supplementary-references"))
  }
  if mode=="title-page" {title-page()}
  else if mode=="figures-file" {separate-art(image)}
  else if mode=="tables-file" {separate-art(table)}
  else if mode=="supplement" {title-top();supplements();refs()}
  else if mode=="cover-letter" {
    title-top()
    if named {
      for a in authors.filter(a=>a.at("corresponding",default:false)) {pair([Corresponding author],a.name);pair([Email],a.at("email",default:""))}
    }
    field([Cover letter],s("cover-letter"));field([Artificial Intelligence],s("ai-disclosure"))}
  else {
    title-page()
    if has(meta.title) and ("abstract","body","introduction","methods","results","discussion").any(k=>has(s(k))) or abs-labs.any(x=>x.first().any(k=>has(s(k)))) {pagebreak(weak:true)}
    abstract-block()
    {
      show figure.where(kind:image):f=>if complete {f} else {record(f)}
      show figure.where(kind:table):f=>if complete {f} else {record(f)}
      show table:t=>if complete {t} else {raw-record(t)}
      text-body()
    }
    if named and has(s("study-group-members")) {field([Appendix. Study group members],s("study-group-members"))}
    if named {field([Author Contributions],s("author-contributions"))}
    if named {field([CRediT],s("credit"))}
    if named {field([Data-sharing statement],s("data-availability"))}
    if not complete {
      show figure.where(kind:image).or(figure.where(kind:table)):art-data
      show table:raw-data
      for v in ("figures","tables").map(s).filter(has) {v}
    }
    refs()
    if not complete {body-art(table);body-art(image,legend:true)}
    if mode=="initial" {body-art(image,proof:true)}
    if complete {field([Figure legends],s("figure-legends"))}
    if complete {s("tables")}
    if complete {field([Figures],s("figures"))}
    if has-supp {
      if complete {supplements()}
      else {block(above:8pt)[Supplementary content is included automatically in Export mode → Supplementary material.]}
    }
    if named and has(s("cover-letter")) {
      if complete {field([Cover letter],s("cover-letter"))}
      else {block(above:8pt)[Cover letter is included automatically in Export mode → Cover letter.]}
    }
  }
}
