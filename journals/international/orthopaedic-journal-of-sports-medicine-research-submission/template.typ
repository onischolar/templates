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
      for (i,a) in authors.enumerate() {
        [#a.name#if has(degrees.at(i,default:"")) {[, #degrees.at(i)]}#if units(a).len()>0 {super(units(a).map(u=>str(orgs.position(v=>v==u)+1)).join(","))}]
        parbreak()
      }
      for (i,u) in orgs.enumerate() { [#super(str(i+1)) #u];parbreak() }
      for a in authors.filter(a=>a.at("corresponding",default:false)) {
        pair([Corresponding author],a.name)
        pair([E-mail],a.at("email",default:""))
        pair([Postal address],a.at("address",default:""))
      }
      for (label,key) in (([Correspondence address],"correspondence_address"),([Telephone],"correspondence_phone"),([Running head],"short_title"),([Text word count],"word_count"),([Trial registration],"trial_registration")) {pair(label,g(key))}
      for (label,key) in (([Acknowledgments],"acknowledgements"),([Author contributions],"author-contributions"),([Funding],"funding"),) {field(label,s(key))}
      if mode=="title-page" {for (label,key) in (([Ethics approval],"ethics"),([Informed consent],"consent"),([Data availability],"data-availability")) {field(label,s(key))}}
      if has(s("competing-interests")) and mode!="complete" {[The author disclosure is supplied separately; choose Export mode → Disclosure statement text and complete the official form.]}
    }
  }
  let abstract-block()={
    if has(s("abstract")) or has(s("abstract-conclusions")) or has(s("abstract-objective")) or has(s("abstract-background")) or (([Background],"abstract-background"),([Hypothesis/Purpose],"abstract-hypothesis-purpose"),([Study Design],"abstract-study-design"),([Methods],"abstract-methods"),([Results],"abstract-results"),([Conclusion],"abstract-conclusion"),([Clinical Relevance],"abstract-clinical-relevance")).any(x=>has(s(x.last()))) {
      heading[Abstract]
      if has(s("abstract")) {s("abstract");parbreak()}
      pair([Background],s("abstract-background"))
      pair([Hypothesis/Purpose],(s("abstract-hypothesis-purpose"),s("abstract-objective")).filter(has).join([ ]))
      for (label,key) in (([Study Design],"abstract-study-design"),([Methods],"abstract-methods"),([Results],"abstract-results")) {pair(label,s(key))}
      pair([Conclusion],(s("abstract-conclusion"),s("abstract-conclusions")).filter(has).join([ ]))
      pair([Clinical Relevance],s("abstract-clinical-relevance"))
    }
    if meta.keywords_list.len()>0 {pair([Key Terms],meta.keywords_list.join("; "))}
    field([What is known about the subject],s("key-known"))
    field([What this study adds to existing knowledge],s("key-adds"))
  }
  let notes()={
    field([Ethics approval],s(if meta.is_blind {"ethics-blind"} else {"ethics"}),level:2)
    field([Informed consent],s(if meta.is_blind {"consent-blind"} else {"consent"}),level:2)
    field([AI disclosure],s("ai-disclosure"),level:2)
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
  if mode=="title-page" {title-page()}
  else if mode=="cover" {title-line();field([Cover letter],s("cover-letter"))}
  else if mode=="supplement" {title-line();supplementary();refs()}
  else if mode=="disclosure" {if named {title-line();field([Author disclosure statement],s("competing-interests"))}}
  else {
    if named {title-page();pagebreak(weak:true)} else {title-line()}
    set par.line(numbering:if g("line_numbers")!=false {n=>text(size:8pt,str(n))} else {none},numbering-scope:"document")
    abstract-block()
    place-art(narrative())
    field([Data availability],s(if meta.is_blind {"data-availability-blind"} else {"data-availability"}))
    if meta.is_blind {field([Competing interests],s("competing-interests-blind"))}
    if has(s("figure-legends")) {field([Figure legends],s("figure-legends"))}
    refs()
    if supplied {
      if complete {pagebreak(weak:true);supplementary()}
      else {[Supplementary material is supplied separately. Choose Export mode → Supplementary material.]}
    }
    if complete and named {field([Author disclosure statement],s("competing-interests"))}
    if named and has(s("cover-letter")) {
      if complete {field([Cover letter],s("cover-letter"))}
      else {[The cover letter is supplied separately. Choose Export mode → Cover letter.]}
    }
  }
}
