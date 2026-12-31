#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind {slots + ("ai-disclosure": slots.at("ai-disclosure-blind", default: none))} else {slots}
  show: oni-academic-defaults
  show: oni-figures
  let s(k)=slots.at(k,default:none)
  let has(v)=v not in (none,"",[],[ ],())
  let g(k)=meta.at(k,default:"")
  let mode=meta.at("document_mode",default:"main")
  let complete=mode=="complete"
  let named=not meta.is_blind and mode in ("main","complete","title-page","cover","final")
  let authors=if named {meta.authors}else{()}
  let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:top+right)
  set text(font:latin-serif,size:12pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,justify:false,leading:15.6pt,spacing:15.6pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(above:20pt,below:15.6pt,sticky:true)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  show heading.where(level:4):set text(weight:"bold",style:"normal")
  show heading.where(level:5).or(heading.where(level:6)):set text(weight:"regular")
  set figure(gap:6pt)
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.caption:set block(width:100%)
  show figure.caption:set align(left)
  show figure.caption.where(position:top):set block(sticky:true,below:5pt)
  show figure:set block(above:10pt,below:10pt)
  set table(align:left+top,inset:(x:5pt,y:6pt))
  show table.cell:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  let field(label,value,level:1)=if has(value) {
    heading(level:level,numbering:none,label)
    value
    parbreak()
  }
  let pair(label,value)=if has(value) {
    [*#label:* #value]
    parbreak()
  }
  let title-line(t:meta.title)=if has(t) {block(width:100%,below:12pt,sticky:true,text(size:12pt,weight:"bold",t))}
  let refs()=if has(s("bibliography")) or has(s("bib_manual")) {
    pagebreak(weak:true)
    heading[References]
    if has(s("bibliography")) {render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt)}
    else {s("bib_manual")}
  }
  let title-page()={
    title-line()
    if named {
      let degrees=g("author_degrees").split(";")
      for (i,a) in authors.enumerate() {
        [#a.name#if has(degrees.at(i,default:"")) {[, #degrees.at(i)]}#if units(a).len()>0 {super(units(a).map(u=>str(orgs.position(v=>v==u)+1)).join(","))}]
        if has(a.at("orcid",default:"")){pair([ORCID],a.orcid)}
        parbreak()
      }
      for (i,u) in orgs.enumerate() { [#super(str(i+1)) #u];parbreak() }
      for a in authors.filter(a=>a.at("corresponding",default:false)) {
        pair([Corresponding author],a.name)
        pair([Email],a.at("email",default:""))
        pair([Postal address],a.at("address",default:""))
      }
      pair([Correspondence address],g("correspondence_address"))
      pair([Telephone],g("correspondence_phone"))
      for (label,key) in (([Word count],"word_count"),([Tables],"table_count"),([Figures],"figure_count")){pair(label,g(key))}
      if mode!="final"{
        for (label,key) in (([Acknowledgments],"acknowledgements"),([Funding],"funding"),([Conflict of interest],"competing-interests"),([Author contributions],"author-contributions")){field(label,s(key))}
        if mode=="title-page"{for (label,key) in (([Ethics approval],"ethics"),([Informed consent],"consent"),([Consent for publication],"consent-publication"),([Data availability],"data-availability")){field(label,s(key))}}
        if not has(s("funding")) and g("funding_status")=="none"{field([Funding],[The research received no specific funding.])}
        if not has(s("competing-interests")) and g("conflict_status")=="none"{field([Conflict of interest],[None declared.])}
      }
    }
  }
  let abstracts()={
    let objective=(s("abstract-background"),s("abstract-objective")).filter(has).join([ ])
    let conclusion=(s("abstract-conclusion"),s("abstract-conclusions")).filter(has).join([ ])
    let groups=(([Objective],objective),([Methods],s("abstract-methods")),([Results],s("abstract-results")),([Conclusion],conclusion))
    if has(s("abstract")) or groups.any(v=>has(v.last())){
      heading[Abstract]
      if has(s("abstract")){s("abstract");parbreak()}
      for (label,value) in groups{pair(label,value)}
    }
    pair([Trial registration],g("trial_registration"))
    pair([Dataset identifier],s("dataset-id"))
    if meta.keywords_list.len()>0 {pair([Key words],meta.keywords_list.sorted(key:x=>lower(x)).join("; "))}
  }
  let declarations()={
    if named and mode=="final"{
      for (label,key) in (([Acknowledgments],"acknowledgements"),([Funding],"funding"),([Conflict of interest],"competing-interests"),([Author contributions],"author-contributions")){field(label,s(key))}
      if not has(s("funding")) and g("funding_status")=="none"{field([Funding],[The research received no specific funding.])}
      if not has(s("competing-interests")) and g("conflict_status")=="none"{field([Conflict of interest],[None declared.])}
    }
    if not named{field([Author contributions],s("author-contributions-blind"))}
    for (label,key,safe) in (([Data availability],"data-availability","data-availability-blind"),([Ethics approval],"ethics","ethics-blind"),([Informed consent],"consent","consent-blind"),([Consent for publication],"consent-publication","consent-publication-blind")){
      field(label,s(if named{key}else{safe}))
    }
    field([Trial registration statement],s("trial-registration-statement"))
    if has(s("ai-disclosure")){field([Generative AI statement],s("ai-disclosure"))}
    else if g("ai_status")=="none"{field([Generative AI statement],[No generative AI was used.])}
  }
  let points(label,key)=if has(s(key)){
    heading(label)
    let doc=s(key)
    let parts=doc.at("children",default:(doc,))
    if doc.func() in (list,list.item) or parts.any(x=>x.func() in (list,list.item)){doc}else{list(doc)}
  }
  let narrative()={
    let body=s("body")
    let nodes=if has(body) {body.at("children",default:(body,))}else{()}
    let groups=(([Introduction],"introduction",([Introduction],[INTRODUCTION])),([Methods],"methods",([Methods],[Materials and Methods],[Patients and Methods])),([Results],"results",([Results],[RESULTS])),([Discussion],"discussion",([Discussion],[DISCUSSION])),([Limitations],"limitations",([Limitations],[LIMITATIONS])),([Conclusion],"conclusions",([Conclusion],[Conclusions],[CONCLUSION])))
    let idx=groups.map(d=>nodes.position(e=>e.func()==heading and e.at("depth",default:e.at("level",default:1))==1 and e.body in d.at(2)))
    let emit(i)={
      field(groups.at(i).first(),s(groups.at(i).at(1)))
    }
    for i in range(2) {
      if idx.at(i)==none and has(s(groups.at(i).at(1))) {emit(i)}
    }
    for (i,e) in nodes.enumerate() {
      e
      if i in idx {
        let n=idx.position(v=>v==i)
        s(groups.at(n).at(1))
        parbreak()
      }
    }
    for i in range(2,groups.len()) {
      if idx.at(i)==none and has(s(groups.at(i).at(1))) {emit(i)}
    }
  }
  let supplied=("appendix","supplementary","supplementary-references").any(k=>has(s(k)))
  let supplementary()={
    let doc=s("appendix")
    if has(doc) {
      set heading(numbering:"A.1",supplement:[Appendix])
      counter(heading).update(0)
      let nodes=doc.at("children",default:(doc,))
      let part=0
      if not nodes.any(e=>e.func()==heading and e.at("depth",default:e.at("level",default:1))==1) {heading[Appendix]}
      for e in nodes {
        if e.func()==heading and e.at("depth",default:e.at("level",default:1))==1 {
          part+=1
          counter(figure.where(kind:image)).update(0)
          counter(figure.where(kind:table)).update(0)
          counter(math.equation).update(0)
          e
        }else{
          let letter=calc.max(part,1)
          set figure(numbering:n=>numbering("A.1",letter,n))
          set math.equation(numbering:n=>[(#numbering("A.1",letter,n))])
          e
        }
      }
    }
    field([Supplementary material],s("supplementary"))
    field([Supplementary references],s("supplementary-references"))
  }
  let paragraphs(c,art:false)=if not has(c){()}else{c.at("children",default:(c,)).fold(([],),(out,el)=>if el.func()==parbreak {out+([],)} else if art and ((el.has("child") and el.child.func()==(context none).func()) or el.func() in (figure,table)){out.slice(0,-1)+(out.last()+el,[],)} else {out.slice(0,-1)+(out.last()+el,)}).filter(c=>c!=[])}
  let references(c)={
    if not has(c){return ()}
    if c.func()==ref {return (c.target,)}
    let children=c.at("children",default:())
    if c.has("body") {children.push(c.body)}
    if c.has("child") {children.push(c.child)}
    children.map(references).flatten()
  }
  let art-chunk(i,c)={
    show figure:f=>[#if f.has("label"){pdf.artifact([#metadata((i,f.label))<source-art-position>])}#f]
    c
    parbreak()
  }
  let place-art(c)=context {
    let chunks=("tables","figures").map(s).filter(has).map(v=>paragraphs(v,art:true)).flatten().enumerate().map(((i,c))=>art-chunk(i,c))
    let labels=query(<source-art-position>).map(m=>m.value)
    let used=()
    for paragraph in paragraphs(c) {
      paragraph
      parbreak()
      let next=references(paragraph).map(t=>labels.filter(m=>m.last()==t).map(m=>m.first()).dedup().filter(i=>labels.filter(m=>m.last()==t).map(m=>m.first()).dedup().len()==1)).flatten().dedup().filter(i=>i not in used)
      for i in next {chunks.at(i)}
      used+=next
    }
    for (i,chunk) in chunks.enumerate().filter(((i,c))=>i not in used) {chunk}
  }
  let art-data(f,group)=context {
    let p=oni-parts(f)
    let data=if p==none {(body:f.body,title:if f.caption==none {none}else{f.caption.body},translated:none,note:none,footnotes:none)} else {p}
    pdf.artifact([#metadata((kind:f.kind,n:f.counter.at(f.location()).first(),numbering:f.numbering,supplement:f.supplement,body:data.body,title:data.title,translated:data.translated,note:data.note,footnotes:data.footnotes,group:group))<art-item>])
  }
  let raw-data(t,group)=pdf.artifact([#metadata((kind:table,n:none,numbering:none,supplement:[Table],body:t,title:none,translated:none,note:none,footnotes:none,group:group))<art-item>])
  let capture(c,source-only:false,group:0)={
    show figure.where(kind:image).or(figure.where(kind:table)):f=>context {
      art-data(f,group)
      let num=if f.numbering!=none {numbering(f.numbering,f.counter.at(f.location()).first())} else {[]}
      if not source-only {block(above:6pt,below:6pt,[#f.supplement #num #if f.kind==table {[follows the references.]} else {[is supplied in Separate artwork.]}])}
    }
    show table:t=>{raw-data(t,group);if not source-only{pdf.artifact(block(above:6pt,below:6pt,[Unnumbered table follows the references.]))}}
    if source-only {
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show footnote:f=>context {pdf.artifact([#metadata(f.location())<source-note>])}
      pdf.artifact(c)
    }else{c}
  }
  set footnote.entry(separator:none) if mode in ("artwork","tables")
  show footnote.entry:e=>context if mode not in ("artwork","tables") or not query(<source-note>).any(m=>m.value==e.note.location()) {e}
  let replay(kind:none,legend:false,fresh:true,group:none)=context {
    for (i,item) in query(<art-item>).map(m=>m.value).filter(v=>(kind==none or v.kind==kind) and (group==none or v.group==group)).enumerate() {
      if fresh and (i>0 or (not legend and mode not in ("artwork","tables"))) {pagebreak(weak:true)}
      let caption-label=item.supplement
      let title=if item.numbering!=none and item.n!=none {block(width:100%,below:5pt,sticky:kind==table or item.kind==table,[#strong[#caption-label #numbering(item.numbering,item.n).] #if item.title!=none {item.title}])} else {item.title}
      if item.kind==table {title}
      if not legend {if item.kind==table {item.body} else {align(center,item.body)}}
      if item.kind==image {title}
      if item.translated!=none {block(item.translated)}
      if item.note!=none {block(item.note)}
      item.footnotes
    }
  }
  let figure-legends()=context {
    if query(<art-item>).any(m=>m.value.kind==image) or has(s("figure-legends")) {
      pagebreak(weak:true)
      heading[Figure legends]
      replay(kind:image,legend:true,fresh:false)
      if has(s("figure-legends")) {s("figure-legends")}
    }
  }
  if mode=="title-page"{title-page()}
  else if mode=="cover"{title-line();if named{field([Cover letter],s("cover-letter"))}}
  else if mode=="supplement"{title-line();supplementary();refs()}
  else if mode in ("artwork","tables"){capture(place-art(narrative()),source-only:true);replay(kind:if mode=="tables"{table}else{image})}
  else{
    if named{title-page();pagebreak(weak:true)}else{title-line()}
    abstracts()
    capture(place-art(narrative()))
    declarations()
    points([What is already known on this topic?],"known-topic")
    points([What does this study add on this topic?],"adds-topic")
    refs()
    replay(kind:table)
    figure-legends()
    if complete{replay(kind:image)}
    if supplied{
      if complete{pagebreak(weak:true);supplementary()}
      else{block(width:100%,above:6pt,below:6pt,[Supplementary material is supplied separately. Choose Supplementary material.])}
    }
    if named and has(s("cover-letter")){if complete{field([Cover letter],s("cover-letter"))}else{block(width:100%,above:6pt,below:6pt,[Choose Cover letter to export the supplied letter separately.])}}
  }
}
