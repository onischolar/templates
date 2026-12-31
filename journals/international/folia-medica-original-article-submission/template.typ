#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show: oni-figures
  let s(k)=slots.at(if meta.is_blind and k=="ai-disclosure" {"ai-disclosure-blind"} else {k},default:none)
  let has(v)=v not in (none,"",[],[ ],())
  let g(k)=meta.at(k,default:"")
  let mode=meta.at("document_mode",default:"main")
  let named=not meta.is_blind and mode in ("main","complete","title-page","cover","text-only","abstract")
  let authors=if named {meta.authors}else{()}
  let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:top+right)
  set text(font:latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  let lead=15.6pt
  set par(first-line-indent:0pt,justify:false,leading:lead,spacing:43.2pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(above:43.2pt,below:lead,sticky:true)
  show heading.where(level:2).or(heading.where(level:3),heading.where(level:4),heading.where(level:5),heading.where(level:6)):set text(weight:"regular",style:"italic")
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.caption:set block(width:100%)
  show figure.caption:set align(left)
  show figure.caption.where(position:top):set block(sticky:true,below:5pt)
  show figure:set block(above:10pt,below:10pt)
  set table(align:left+top,inset:(x:5pt,y:6pt))
  show table.cell:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  set footnote.entry(separator:none)
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  let field(label,value,level:1)=if has(value) {
    heading(level:level,numbering:none,label)
    value
    parbreak()
  }
  let pair(label,value)=if has(value) {
    [*#label:* #value]
    parbreak()
  }
  let title-line(t:meta.title)=if has(t) {block(width:100%,below:12pt,sticky:true,text(size:12pt,weight:"regular",t))}
  let refs()=if has(s("bibliography")) or has(s("bib_manual")) {
    pagebreak(weak:true)
    heading(numbering:none,[References])
    if has(s("bibliography")) {render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead)}
    else {s("bib_manual")}
  }
  let author-page()={
    title-line()
    if named{
      for a in authors{
        [#a.name#if units(a).len()>0{super(units(a).map(u=>numbering("a",orgs.position(v=>v==u)+1)).join(","))}]
        parbreak()
        pair([Email],a.at("email",default:""))
        pair([ORCID],a.at("orcid",default:""))
        parbreak()
      }
      for (i,u) in orgs.enumerate(){[#super(numbering("a",i+1)) #u];parbreak()}
      for a in authors.filter(a=>a.at("corresponding",default:false)){pair([Corresponding author],a.name);pair([Email],a.at("email",default:""))}
      for (label,key) in (([Postal address],"correspondence_address"),([Telephone],"correspondence_phone"),([Fax],"correspondence_fax"),([Running head],"short_title"),([Word count],"word_count"),([Figures],"figure_count"),([Tables],"table_count")){pair(label,g(key))}
      if meta.keywords_list.len()>0{pair([Keywords],meta.keywords_list.join(", "))}
      if mode=="title-page" or mode=="cover"{field([Acknowledgements],s("acknowledgements"));field([Funding],s("funding"));field([Competing interests],s("competing-interests"));field([Author contributions],s("author-contributions"))}
    }
  }
  let abstracts()={
    let conclusion=("abstract-conclusion","abstract-conclusions").map(s).filter(has).join([ ])
    let groups=(([Introduction],"abstract-background"),([Aim],"abstract-objective"),([Materials and methods],"abstract-methods"),([Results],"abstract-results"),([Conclusions],"abstract-conclusion"))
    if has(s("abstract")) or groups.any(v=>has(s(v.last()))) or has(conclusion){
      heading(numbering:none,[Abstract])
      if has(s("abstract")){s("abstract");parbreak()}
      for (label,key) in groups{pair(label,if key=="abstract-conclusion"{conclusion}else{s(key)})}
    }
    if meta.keywords_list.len()>0{pair([Keywords],meta.keywords_list.sorted(key:lower).join(", "))}
  }
  let statement(label,key,status,none-text)={
    let value=s(key)
    if has(value){field(label,value)}
    else if g(status)=="none"{field(label,none-text)}
  }
  let declarations()={
    field([Use of AI],s("ai-disclosure"))
    if not has(s("ai-disclosure")) and g("ai_status")=="none"{field([Use of AI],[No generative AI was used.])}
    field([Ethical statements],s(if meta.is_blind{"ethical-statements-blind"}else{"ethical-statements"}))
    field([Ethical exemption],s(if meta.is_blind{"ethical-exemption-blind"}else{"ethical-exemption"}))
    if named{
      statement([Funding],"funding","funding_status",[The authors have no funding to report.])
      statement([Competing interests],"competing-interests","conflict_status",[The authors have declared that no competing interests exist.])
      statement([Acknowledgements],"acknowledgements","support_status",[The authors have no support to report.])
      field([Author contributions],s("author-contributions"))
      field([Data availability],s("data-availability"))
    }else{
      statement([Competing interests],"competing-interests-blind","conflict_status",[No competing interests have been declared.])
      field([Data availability],s("data-availability-blind"))
    }
  }
  let method-disclosure()={
    field([Ethical approval],s(if meta.is_blind{"ethics-blind"}else{"ethics"}),level:2)
    field([Informed consent],s(if meta.is_blind{"consent-blind"}else{"consent"}),level:2)
    field([Consent for publication],s(if meta.is_blind{"consent-publication-blind"}else{"consent-publication"}),level:2)
  }
  let narrative()={
    let body=s("body")
    let nodes=if has(body) {body.at("children",default:(body,))}else{()}
    let groups=(([Introduction],"introduction",([Introducción],[Introduction])),([Aim],"aim",([Aim],[Objective])),([Materials and methods],"methods",([Métodos],[Methods],[Materiales y métodos],[Material y métodos],[Pacientes y métodos],[Materials and Methods],[Patients and Methods])),([Results],"results",([Resultados],[Results])),([Discussion],"discussion",([Discusión],[Discussion])),([Limitations],"limitations",([Limitaciones],[Limitations])),([Conclusions],"conclusions",([Conclusiones],[Conclusions])))
    let idx=groups.map(d=>nodes.position(e=>e.func()==heading and e.at("depth",default:e.at("level",default:1))==1 and e.body in d.at(2)))
    let emit(i)={
      field(groups.at(i).first(),s(groups.at(i).at(1)))
      if i==2 {method-disclosure()}
    }
    if idx.at(0)==none{emit(0)}
    let intro-end=if idx.at(0)!=none{range(idx.at(0)+1,nodes.len()).find(j=>nodes.at(j).func()==heading and nodes.at(j).at("depth",default:nodes.at(j).at("level",default:1))==1)}else{none}
    if idx.at(0)==none and idx.at(1)==none{emit(1)}
    if idx.at(0)==none and idx.at(1)==none and idx.at(2)==none{emit(2)}
    let method-end=if idx.at(2)!=none{
      range(idx.at(2)+1,nodes.len()).find(j=>nodes.at(j).func()==heading and nodes.at(j).at("depth",default:nodes.at(j).at("level",default:1))==1)
    }else{none}
    for (i,e) in nodes.enumerate() {
      if intro-end==i{if idx.at(1)==none{emit(1)};if idx.at(1)==none and idx.at(2)==none{emit(2)}}
      if method-end==i{method-disclosure()}
      e
      if i in idx {
        let n=idx.position(v=>v==i)
        s(groups.at(n).at(1))
        parbreak()
      }
    }
    if idx.at(0)!=none and intro-end==none{if idx.at(1)==none{emit(1)};if idx.at(1)==none and idx.at(2)==none{emit(2)}}
    if (idx.at(2)!=none and method-end==none) or (idx.at(2)==none and not has(s("methods"))) {method-disclosure()}
    for i in range(3,groups.len()) {
      if idx.at(i)==none and has(s(groups.at(i).at(1))) {emit(i)}
    }
  }
  let supplementary()={
    let doc=s("appendix")
    if has(doc) {
      set heading(numbering:"1.1",supplement:[Appendix])
      counter(heading).update(0)
      let nodes=doc.at("children",default:(doc,))
      let part=0
      if not nodes.any(e=>e.func()==heading and e.at("depth",default:e.at("level",default:1))==1) {heading[ #[Appendix]]}
      for e in nodes {
        if e.func()==heading and e.at("depth",default:e.at("level",default:1))==1 {
          part+=1
          counter(figure.where(kind:image)).update(0)
          counter(figure.where(kind:table)).update(0)
          counter(math.equation).update(0)
          e
        }else{
          set figure(numbering:n=>numbering("1.1",calc.max(part,1),n))
          set math.equation(numbering:n=>[(#numbering("1.1",calc.max(part,1),n))])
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
  let marks=("†","‡","§","|","¶","#","††","‡‡","§§","||","¶¶","##")
  let note-mark(n)=marks.at(calc.rem(n - 1,marks.len()))*(calc.floor((n - 1)/marks.len())+1)
  set footnote(numbering:note-mark)
  let capture(c,source-only:false,group:0)={
    show footnote:f=>context {pdf.artifact([#metadata(f.location())<inline-note>]);h(.25em,weak:true);[(#f.body)]}
    show figure.where(kind:image).or(figure.where(kind:table)):f=>context {
      art-data(f,group)
      let num=if f.numbering!=none {numbering(f.numbering,f.counter.at(f.location()).first())} else {[]}
      if not source-only {block(above:6pt,below:6pt,[Insert #f.supplement #num here. #if f.kind==table{if mode=="text-only"{[The table is supplied in Separate tables.]}else{[The table follows the references.]}}else{if mode=="text-only"{[The image is supplied in Separate artwork.]}else{[The figure follows the references.]}}])}
    }
    show table:t=>{raw-data(t,group);if not source-only{pdf.artifact(block(above:6pt,below:6pt,[#if mode=="text-only"{[The unnumbered table is supplied in Separate tables.]}else{[The unnumbered table follows the references.]}]))}}
    if source-only {
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show footnote:f=>context {pdf.artifact([#metadata(f.location())<source-note>])}
      pdf.artifact(c)
    }else{c}
  }
  show footnote.entry:e=>context if not query(<inline-note>).any(m=>m.value==e.note.location()) and not query(<table-note>).any(m=>m.value.at(1)==e.note.location()) and (mode not in ("artwork","tables") or not query(<source-note>).any(m=>m.value==e.note.location())) {e}
  let replay(kind:none,legend:false,fresh:true,group:none)=context {
    for (i,item) in query(<art-item>).map(m=>m.value).filter(v=>(kind==none or v.kind==kind) and (group==none or v.group==group)).enumerate() {
      if fresh and (i>0 or (not legend and mode not in ("artwork","tables"))) {pagebreak(weak:true)}
      let title=if item.numbering!=none and item.n!=none {block(width:100%,below:5pt,sticky:kind==table or item.kind==table,[#strong[#item.supplement #numbering(item.numbering,item.n).] #if item.title!=none {item.title}])} else {item.title}
      if item.kind==table {title}
      if not legend and item.kind==table {
          show footnote:f=>context {
            let n=counter(footnote).at(f.location()).first()
            pdf.artifact([#metadata((i,f.location(),note-mark(n),f.body))<table-note>])
            super(note-mark(n))
          }
          item.body
      }else if not legend{align(center,item.body)}
      if item.kind==image {title}
      if item.translated!=none {block(item.translated)}
      if item.note!=none {block(item.note)}
      item.footnotes
      if item.kind==table {for note in query(<table-note>).map(m=>m.value).filter(v=>v.first()==i).dedup() {block(width:100%,above:lead,[#note.at(2) #note.at(3)])}}
    }
  }
  let figure-legends()=context {
    if query(<art-item>).any(m=>m.value.kind==image) or has(s("figure-legends")) {
      pagebreak(weak:true)
      heading(numbering:none,[Figure legends])
      replay(kind:image,legend:true,fresh:false)
      if has(s("figure-legends")) {s("figure-legends")}
    }
  }
  if mode=="title-page"{author-page()}
  else if mode=="cover"{
    author-page()
    if named{
      field([Cover letter],s("cover-letter"))
    }
  }
  else if mode=="supplement"{title-line();supplementary();refs()}
  else if mode in ("artwork","tables"){capture(place-art(narrative()),source-only:true);replay(kind:if mode=="tables"{table}else{image})}
  else{
    if named{author-page();pagebreak(weak:true)}
    title-line()
    abstracts()
    capture(place-art(narrative()))
    declarations()
    refs()
    if mode!="text-only"{replay(kind:image);replay(kind:table);field([Figure legends],s("figure-legends"))}else{figure-legends();block([Tables and figures are supplied in the separate artwork files.])}
    if ("appendix","supplementary","supplementary-references").any(k=>has(s(k))){if mode=="complete"{pagebreak(weak:true);supplementary()}else{block(width:100%,above:6pt,below:6pt,[Supplementary material is supplied separately. Choose Supplementary material.])}}
    if named and has(s("cover-letter")){if mode=="complete"{field([Cover letter],s("cover-letter"))}else{block(width:100%,above:6pt,below:6pt,[The cover letter is supplied separately.])}}
  }
}
