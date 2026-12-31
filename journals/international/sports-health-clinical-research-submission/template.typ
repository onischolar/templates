#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind {slots + ("ai-disclosure": slots.at("ai-disclosure-blind", default: none))} else {slots}
  show: oni-academic-defaults
  show: oni-figures
  let s(k)=slots.at(k,default:none)
  let has(v)=v not in (none,"",[],[ ],())
  let g(k)=meta.at(k,default:"")
  let mode=g("document_mode")
  let complete=mode=="complete"
  let named=not meta.is_blind and mode in ("main","complete","title-page","cover","disclosure")
  let authors=if named {meta.authors} else {()}
  let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:bottom+right)
  set text(font:latin-serif,size:12pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,justify:false,leading:15.6pt,spacing:15.6pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(above:20pt,below:15.6pt,sticky:true)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  show heading.where(level:4).or(heading.where(level:5)).or(heading.where(level:6)):set text(weight:"regular")
  set figure(gap:6pt)
  show figure.caption:set block(width:100%)
  show figure.caption:set align(left)
  show figure.caption.where(position:top):set block(sticky:true,below:5pt)
  show figure:set block(above:10pt,below:10pt)
  set table(align:left+top,inset:4pt)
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
  let title-line()=if has(meta.title) {block(width:100%,below:12pt,sticky:true,text(size:14pt,weight:"bold",meta.title))}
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
      let author-entry(i,a)={
        [#a.name#if has(degrees.at(i,default:"")) {[, #degrees.at(i)]}#if units(a).len()>0 {super(units(a).map(u=>str(orgs.position(v=>v==u)+1)).join(","))}]
        parbreak()
      }
      if authors.len()>7 {
        heading(numbering:none)[Byline]
        for (i,a) in authors.slice(0,7).enumerate() {author-entry(i,a)}
        heading(numbering:none)[Authors Section]
      }
      for (i,a) in authors.enumerate() {author-entry(i,a)}
      for (i,u) in orgs.enumerate() { [#super(str(i+1)) #u];parbreak() }
      let corresponding=authors.filter(a=>a.at("corresponding",default:false))
      if corresponding.len()==0 {let eligible=authors.filter(a=>has(a.at("email",default:"")));corresponding=if eligible.len()>0 {(eligible.first(),)} else {()}}
      for a in corresponding {
        pair([Corresponding author],a.name)
        pair([E-mail],a.at("email",default:""))
        pair([Postal address],a.at("address",default:""))
      }
      for (label,key) in (([Correspondence address],"correspondence_address"),([Telephone],"correspondence_phone"),([Running head],"short_title"),([Text word count],"word_count")) {pair(label,g(key))}
      for (label,key) in (([Acknowledgments],"acknowledgements"),([Author contributions],"author-contributions"),([Funding],"funding"),) {field(label,s(key))}
      if mode=="title-page" {for (label,key) in (([Ethics approval],"ethics"),([Informed consent],"consent"),([Data availability],"data-availability")) {field(label,s(key))}}
      field([Competing interests],s("competing-interests"))
      if meta.keywords_list.len()>0 {pair([Keywords],meta.keywords_list.join("; "))}
    }
  }
  let abstract-block()={
    if has(s("abstract")) or has(s("abstract-conclusions")) or has(s("abstract-objective")) or has(s("abstract-background")) or (([Background],"abstract-background"),([Hypothesis],"abstract-hypothesis-purpose"),([Study Design],"abstract-study-design"),([Level of Evidence],"abstract-level-of-evidence"),([Methods],"abstract-methods"),([Results],"abstract-results"),([Conclusions],"abstract-conclusion"),([Clinical Relevance],"abstract-clinical-relevance")).any(x=>has(s(x.last()))) {
      heading[Abstract]
      if has(s("abstract")) {s("abstract");parbreak()}
      pair([Background],s("abstract-background"))
      pair([Hypothesis],(s("abstract-hypothesis-purpose"),s("abstract-objective")).filter(has).join([ ]))
      for (label,key) in (([Study Design],"abstract-study-design"),([Level of Evidence],"abstract-level-of-evidence"),([Methods],"abstract-methods"),([Results],"abstract-results")) {pair(label,s(key))}
      pair([Conclusions],(s("abstract-conclusion"),s("abstract-conclusions")).filter(has).join([ ]))
      pair([Clinical Relevance],s("abstract-clinical-relevance"))
    }
    if meta.keywords_list.len()>0 {pair([Key Terms],meta.keywords_list.join("; "))}
  }
  let notes()={
    field([Ethics approval],s(if meta.is_blind {"ethics-blind"} else {"ethics"}),level:2)
    field([Informed consent],s(if meta.is_blind {"consent-blind"} else {"consent"}),level:2)
    field([AI disclosure],s("ai-disclosure"),level:2)
    pair([Trial registration],g("trial_registration"))
  }
  let narrative()={
    let body=s("body")
    let nodes=if has(body) {body.at("children",default:(body,))} else {()}
    let groups=(([Introduction],"introduction",([Introduction],[INTRODUCTION])),([Methods],"methods",([Methods],[Materials and Methods],[Patients and Methods])),([Results],"results",([Results],[RESULTS])),([Discussion],"discussion",([Discussion],[DISCUSSION])),([Limitations],"limitations",([Limitations],[LIMITATIONS])),([Conclusions],"conclusions",([Conclusion],[Conclusions],[CONCLUSION])))
    let idx=groups.map(d=>nodes.position(e=>e.func()==heading and e.depth==1 and e.body in d.at(2)))
    let emit(i)={
      if i==0 and false {s(groups.at(i).at(1))}
      else {field(groups.at(i).first(),s(groups.at(i).at(1)))}
      if i==1 {notes()}
    }
    for i in range(2) {
      if idx.at(i)==none and has(s(groups.at(i).at(1))) {emit(i)}
    }
    for (i,e) in nodes.enumerate() {
      if not (false and e.func()==heading and e.depth==1 and e.body in ([Introduction],[INTRODUCTION])) {e}
      if i in idx {
        let n=idx.position(v=>v==i)
        s(groups.at(n).at(1))
        if n==1 {notes()}
        parbreak()
      }
    }
    if idx.at(1)==none and not has(s("methods")) {notes()}
    for i in range(2,groups.len()) {
      if idx.at(i)==none and has(s(groups.at(i).at(1))) {emit(i)}
    }
  }
  let supplementary()={
    let doc=s("appendix")
    if has(doc) {
      set heading(numbering:"A.1",supplement:[Appendix])
      counter(heading).update(0)
      let nodes=doc.at("children",default:(doc,))
      let arm=0
      if not nodes.any(e=>e.func()==heading and e.depth==1) {heading[Appendix]}
      for e in nodes {
        if e.func()==heading and e.depth==1 {
          arm+=1
          for c in (counter(figure.where(kind:image)),counter(figure.where(kind:table)),counter(math.equation)) {c.update(0)}
          e
        } else {
          let n=calc.max(arm,1)
          set figure(numbering:i=>numbering("A.1",n,i))
          set math.equation(numbering:i=>[(#numbering("A.1",n,i))])
          e
        }
      }
    }
    for c in (counter(figure.where(kind:image)),counter(figure.where(kind:table)),counter(math.equation)) {c.update(0)}
    set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    field([Supplementary material],s("supplementary"))
    field([Supplementary references],s("supplementary-references"))
  }
  let supplied=("appendix","supplementary","supplementary-references").any(k=>has(s(k)))
  let paragraphs(c,art:false)=if not has(c) {()} else {c.at("children",default:(c,)).fold(([],),(out,el)=>if el.func()==parbreak {out+([],)} else if art and ((el.has("child") and el.child.func()==(context none).func()) or el.func() in (figure,table)) {out.slice(0,-1)+(out.last()+el,[],)} else {out.slice(0,-1)+(out.last()+el,)}).filter(c=>c!=[])}
  let references(c)={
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
  let art-data(f)=context {
    let p=oni-parts(f)
    let data=if p==none {(body:f.body,title:if f.caption==none {none}else{f.caption.body},translated:none,note:none,footnotes:none)} else {p}
    pdf.artifact([#metadata((kind:f.kind,n:f.counter.at(f.location()).first(),numbering:f.numbering,supplement:f.supplement,body:data.body,title:data.title,translated:data.translated,note:data.note,footnotes:data.footnotes))<art-item>])
  }
  let raw-data(t)=pdf.artifact([#metadata((kind:table,n:none,numbering:none,supplement:[Table],body:t,title:none,translated:none,note:none,footnotes:none))<art-item>])
  let capture(c,source-only:false)={
    show figure.where(kind:image).or(figure.where(kind:table)):f=>context {
      art-data(f)
      let num=if f.numbering!=none {numbering(f.numbering,f.counter.at(f.location()).first())} else {[]}
      if not source-only {block(above:6pt,below:6pt,[#f.supplement #num #if f.kind==table {[follows the references.]} else {[is supplied in Separate artwork.]}])}
    }
    show table:t=>{raw-data(t)}
    if source-only {
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show footnote:f=>context {pdf.artifact([#metadata(f.location())<source-note>])}
      pdf.artifact(c)
    } else {c}
  }
  set footnote.entry(separator:none) if mode in ("artwork","tables")
  show footnote.entry:e=>context if mode not in ("artwork","tables") or not query(<source-note>).any(m=>m.value==e.note.location()) {e}
  let replay(kind,legend:false,fresh:true)=context {
    for (i,item) in query(<art-item>).map(m=>m.value).filter(v=>v.kind==kind).enumerate() {
      if fresh and (i>0 or not legend) {pagebreak(weak:true)}
      let title=if item.numbering!=none and item.n!=none {block(width:100%,below:5pt,sticky:kind==table,[#strong[#item.supplement #numbering(item.numbering,item.n).] #if item.title!=none {item.title}])} else {item.title}
      if kind==table {title}
      if not legend {if kind==table {item.body} else {align(center,item.body)}}
      if kind==image {title}
      if item.translated!=none {block(item.translated)}
      if item.note!=none {block(item.note)}
      item.footnotes
    }
  }
  let figure-legends()=context {
    if query(<art-item>).any(m=>m.value.kind==image) or has(s("figure-legends")) {
      pagebreak(weak:true)
      heading[Figure legends]
      replay(image,legend:true,fresh:false)
      if has(s("figure-legends")) {s("figure-legends")}
    }
  }
  if mode=="title-page" {title-page()}
  else if mode=="cover" {title-line();field([Cover letter],s("cover-letter"))}
  else if mode=="supplement" {title-line();supplementary();refs()}
  else if mode in ("artwork","tables") {
    capture(place-art(narrative()),source-only:true)
    replay(if mode=="tables" {table}else{image})
  } else {
    if named {title-page();pagebreak(weak:true)} else {title-line()}
    {
      set par.line(numbering:if g("line_numbers")!=false {n=>text(size:8pt,str(n))} else {none},numbering-scope:"document")
      abstract-block()
      capture(place-art(narrative()))
      field([Clinical Recommendations],s("clinical-recommendations"))
      field([Data availability],s(if meta.is_blind {"data-availability-blind"} else {"data-availability"}))
    if meta.is_blind {field([Competing interests],s("competing-interests-blind"))}
      refs()
      replay(table)
      figure-legends()
    }
    if complete {context for item in query(<art-item>).map(m=>m.value).filter(v=>v.kind==image) {pagebreak(weak:true);align(center,item.body)}}
    if supplied {
      if complete {pagebreak(weak:true);supplementary()}
      else {[Supplementary material is supplied separately. Choose Export mode → Supplementary material.]}
    }
    if named and has(s("cover-letter")) {
      if complete {field([Cover letter],s("cover-letter"))}
      else {[The cover letter is supplied separately. Choose Export mode → Cover letter.]}
    }
  }
}
