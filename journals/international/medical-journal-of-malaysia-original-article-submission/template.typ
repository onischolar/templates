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
  let named=not meta.is_blind and mode in ("main","complete","title-page","cover")
  let authors=if named {meta.authors}else{()}
  let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:bottom+right)
  set text(font:latin-serif,size:12pt,lang:"en",region:"GB",top-edge:1em,bottom-edge:0pt)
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
  show figure.where(kind:table):set figure(supplement:[Table],numbering:"I")
  show figure.caption:set block(width:100%)
  show figure.caption:set align(left)
  show figure.caption.where(position:top):set block(sticky:true,below:5pt)
  show figure:set block(above:10pt,below:10pt)
  set table(align:left+top,inset:(x:5pt,y:6pt))
  show table.cell:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  show footnote:f=>{h(.25em,weak:true);[(#f.body)]}
  show footnote.entry:none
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
    heading[REFERENCES]
    if has(s("bibliography")) {render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt)}
    else {s("bib_manual")}
  }
  let format-name(a,i)={
    let surname=g("author_surnames").replace("; ",";").split(";").at(i,default:"")
    if has(surname) and a.name.contains(surname){
      let parts=a.name.split(surname)
      if parts.len()==2{[#parts.first()#strong(surname)#parts.last()]}else{a.name}
    }else{a.name}
  }
  let title-page()={
    title-line()
    if named {
      let degrees=g("author_degrees").split(";")
      for (i,a) in authors.enumerate() {
        [#format-name(a,i)#if has(degrees.at(i,default:"")) {[, #degrees.at(i)]}#if units(a).len()>0 {super(units(a).map(u=>str(orgs.position(v=>v==u)+1)).join(","))}]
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
      pair([Text word count],g("word_count"))
      pair([Abstract word count],g("abstract_word_count"))
      pair([Preferred abbreviated author names],g("index_names"))
      pair([Trial registration],g("trial_registration"))
    }
    pair([Article type],g("article_type"))
  }
  let abstracts()={
    let objective=(s("abstract-background"),s("abstract-objective")).filter(has).join([ ])
    let conclusion=(s("abstract-conclusion"),s("abstract-conclusions")).filter(has).join([ ])
    let groups=(([Introduction],objective),([Materials and Methods],s("abstract-methods")),([Results],s("abstract-results")),([Conclusion],conclusion))
    if has(s("abstract")) or groups.any(v=>has(v.last())){
      heading[ABSTRACT]
      if has(s("abstract")){s("abstract");parbreak()}
      for (label,value) in groups{pair(label,value)}
    }
    if meta.keywords_list.len()>0 {pair([Keywords],meta.keywords_list.join(", "))}
  }
  let declarations()={
    if named {
      if has(s("acknowledgements")) {pagebreak(weak:true);field([ACKNOWLEDGEMENTS],s("acknowledgements"))}
      if has(s("competing-interests")){field([DECLARATION OF CONFLICTING INTEREST],s("competing-interests"))}
      else if g("conflict_status")=="none"{field([DECLARATION OF CONFLICTING INTEREST],[The authors declare no competing interests.])}
      if has(s("funding")) {field([FUNDING],s("funding"))}
      else if g("funding_status")=="none"{field([FUNDING],[No funding received.])}
      field([Author contributions],s("author-contributions"))
      field([Data availability statement],s("data-availability"))
    }else{
      if has(s("competing-interests-blind")){field([DECLARATION OF CONFLICTING INTEREST],s("competing-interests-blind"))}
      else if g("conflict_status")=="none"{field([DECLARATION OF CONFLICTING INTEREST],[The authors declare no competing interests.])}
      if g("funding_status")=="none"{field([FUNDING],[No funding received.])}
      field([Data availability statement],s("data-availability-blind"))
    }
  }
  let method-disclosure()={
    field([AI disclosure],s("ai-disclosure"),level:2)
    field([Ethics approval],s(if meta.is_blind {"ethics-blind"} else {"ethics"}),level:2)
    field([Informed consent],s(if meta.is_blind {"consent-blind"} else {"consent"}),level:2)
  }
  let narrative()={
    let body=s("body")
    let nodes=if has(body) {body.at("children",default:(body,))}else{()}
    let groups=(([INTRODUCTION],"introduction",([Introduction],[INTRODUCTION])),([MATERIALS AND METHODS],"methods",([Methods],[Materials and Methods],[Patients and Methods])),([RESULTS],"results",([Results],[RESULTS])),([DISCUSSION],"discussion",([Discussion],[DISCUSSION])),([Limitations],"limitations",([Limitations],[LIMITATIONS])),([CONCLUSION],"conclusions",([Conclusion],[Conclusions],[CONCLUSION])))
    let idx=groups.map(d=>nodes.position(e=>e.func()==heading and e.at("depth",default:e.at("level",default:1))==1 and e.body in d.at(2)))
    let emit(i)={
      field(groups.at(i).first(),s(groups.at(i).at(1)))
      if i==1 {method-disclosure()}
    }
    for i in range(2) {
      if idx.at(i)==none and has(s(groups.at(i).at(1))) {emit(i)}
    }
    let method-end=if idx.at(1)!=none{
      range(idx.at(1)+1,nodes.len()).find(j=>nodes.at(j).func()==heading and nodes.at(j).at("depth",default:nodes.at(j).at("level",default:1))==1)
    }else{none}
    for (i,e) in nodes.enumerate() {
      if method-end==i{method-disclosure()}
      e
      if i in idx {
        let n=idx.position(v=>v==i)
        s(groups.at(n).at(1))
        parbreak()
      }
    }
    if (idx.at(1)!=none and method-end==none) or (idx.at(1)==none and not has(s("methods"))) {method-disclosure()}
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
      if not source-only {block(above:6pt,below:6pt,[#f.supplement #num #if f.kind==table {[is presented after this section.]}else{[is presented after this section.]}])}
    }
    show table:t=>{raw-data(t,group);if not source-only{pdf.artifact(block(above:6pt,below:6pt,[Unnumbered table is presented after this section.]))}}
    if source-only {
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show footnote:f=>context {pdf.artifact([#metadata(f.location())<source-note>])}
      pdf.artifact(c)
    }else{c}
  }
  set footnote.entry(separator:none)
  show footnote.entry:e=>context if mode not in ("artwork","tables") or not query(<source-note>).any(m=>m.value==e.note.location()) {e}
  let replay(kind:none,legend:false,fresh:true,group:none)=context {
    for (i,item) in query(<art-item>).map(m=>m.value).filter(v=>(kind==none or v.kind==kind) and (group==none or v.group==group)).enumerate() {
      if fresh and (i>0 or (not legend and mode not in ("artwork","tables"))) {pagebreak(weak:true)}
      let caption-label=if item.kind==image{[Fig.]}else{[Table]}
      let title=if item.numbering!=none and item.n!=none {block(width:100%,below:5pt,sticky:kind==table or item.kind==table,[#strong[#caption-label #numbering(item.numbering,item.n):] #if item.title!=none {item.title}])} else {item.title}
      if item.kind==table {title}
      if not legend {if item.kind==table {item.body} else {align(center,item.body)}}
      if item.kind==image {title}
      if item.translated!=none {block(item.translated)}
      if item.note!=none {block(item.note)}
      item.footnotes
    }
  }
  let main-sections(c,source-only:false)=context {
    let chunks=("tables","figures").map(s).filter(has).map(v=>paragraphs(v,art:true)).flatten().enumerate().map(((i,c))=>art-chunk(i,c))
    let labels=query(<source-art-position>).map(m=>m.value)
    let doc=if has(c){c}else{[]}
    let pieces=doc.at("children",default:(doc,))
    let cuts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:pieces.at(i).at("level",default:1))==1)
    let groups=if cuts.len()==0{(doc,)}else{range(cuts.len()).map(i=>pieces.slice(if i==0{0}else{cuts.at(i)},cuts.at(i+1,default:pieces.len())).join())}
    let used=()
    for (j,part) in groups.enumerate(){
      if not source-only and j>0{pagebreak(weak:true)}
      capture(part,source-only:source-only,group:j)
      let next=references(part).map(t=>labels.filter(m=>m.last()==t).map(m=>m.first()).dedup().filter(i=>labels.filter(m=>m.last()==t).map(m=>m.first()).dedup().len()==1)).flatten().dedup().filter(i=>i not in used)
      for i in next{capture(chunks.at(i),source-only:source-only,group:j)}
      used+=next
      if j==groups.len()-1{for (i,chunk) in chunks.enumerate().filter(((i,c))=>i not in used){capture(chunk,source-only:source-only,group:j)}}
      if not source-only{replay(group:j)}
    }
  }
  if mode=="title-page"{title-page()}
  else if mode=="cover"{title-line();if named{field([Cover letter],s("cover-letter"))}}
  else if mode=="supplement"{title-line();[The journal does not accept appendices or supplementary text with a standard submission. This is a checking copy.];parbreak();supplementary();refs()}
  else if mode in ("artwork","tables"){main-sections(narrative(),source-only:true);replay(kind:if mode=="tables"{table}else{image})}
  else{
    if named{title-page();pagebreak(weak:true)}else{title-line()}
    abstracts()
    if has(s("abstract")) or meta.keywords_list.len()>0{pagebreak(weak:true)}
    main-sections(narrative())
    declarations()
    refs()
    if has(s("figure-legends")){field([Figure legends],s("figure-legends"))}
    if supplied{
      if complete{pagebreak(weak:true);supplementary()}
      else{[The journal does not accept appendices or supplementary text with a standard submission. Review your supplied content in Complete checking copy before submission.]}
    }
    if named and has(s("cover-letter")){if complete{field([Cover letter],s("cover-letter"))}else{[Choose Cover letter to export the supplied letter separately.]}}
  }
}
