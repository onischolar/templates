#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let slots = if meta.is_blind {slots + ("ai-disclosure": slots.at("ai-disclosure-blind", default: none))} else {slots}
  show: oni-academic-defaults
  show: oni-figures
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],(),[ ])
  let mode=meta.at("document_mode",default:"submission")
  let named = not meta.is_blind and (mode in ("submission","complete","title-page","cover","manuscript"))
  let authors=if named {meta.authors}else{()}
  let units(a)=a.affiliation_list.map(u=>u.name).filter(has).dedup()
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:top+right)
  set text(font:latin-serif,lang:"en",size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(justify:false,leading:15.6pt,spacing:15.6pt,first-line-indent:0pt)
  set heading(numbering:none)
  show heading.where(level:1):it=>upper(it)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(above:20pt,below:15.6pt,sticky:true)
  show heading:set par(first-line-indent:0pt)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  show figure:set block(above:15.6pt,below:15.6pt)
  show figure.caption:set align(left)
  show figure.caption:set block(width:100%)
  show figure.caption:set par(leading:15.6pt,spacing:15.6pt,first-line-indent:0pt)
  show figure.caption.where(position:top):set block(sticky:true,below:5pt)
  set table(align:left+top,inset:(x:5pt,y:5pt))
  show table.cell:set par(leading:15.6pt,spacing:15.6pt,first-line-indent:0pt)
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(leading:15.6pt,first-line-indent:0pt)
  set footnote.entry(separator:none) if mode in ("figures","tables")
  show footnote.entry:entry=>context {if mode not in ("figures","tables") or not query(<source-footnote>).any(m=>m.value==entry.note.location()) {entry}}
  let field(label,value,level:1)=if has(value) {
    heading(level:level,numbering:none,label)
    value
    parbreak()
  }
  let pair(label,value)=if has(value) {
    block(width:100%,[#strong[#label:] #value])
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")) {
    pagebreak(weak:true)
    heading(numbering:none)[References]
    if has(s("bibliography")) {render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:0pt)}
    else{s("bib_manual")}
  }
  let titlepage(with-declarations:true)={
    set par(first-line-indent:0pt)
    if has(meta.title){block(width:100%,align(center,text(size:16pt,weight:"bold",meta.title)))}
    let all=authors.map(units).flatten().dedup()
    let degrees=meta.at("author_degrees",default:"").split(";")
    let marks=("†","‡","§","¶","‖","※")
    let mark(i)=if i < marks.len(){marks.at(i)}else{numbering("a",i+1)}
    align(center,text(size:16pt,authors.enumerate().map(((i,a))=>[#strong(a.name)#if i < degrees.len() and has(degrees.at(i)){[, #degrees.at(i)]}#if units(a).len()>0{super(units(a).map(u=>mark(all.position(x=>x==u))).join(","))}]).join([, ],last:[, and ])))
    if all.len()>0{parbreak();strong[From the];parbreak()}
    for (i,u) in all.enumerate(){[#mark(i) #u];parbreak()}
    if named{
      field([Address correspondence to],authors.filter(a=>a.at("corresponding",default:false)).map(a=>[#a.name, #meta.at("correspondence_address",default:"") #if has(a.at("email",default:"")){[(email: #a.email)]}]).join([#parbreak()]))
      pair([Telephone],meta.at("correspondence_phone",default:""))
      field([Conflicts of Interest],s("conflict-of-interest"))
      field([Funding],s("funding"))
      field([Funder influence],s("funder-role"))
      field([AI Disclosure],s("ai-disclosure"))
      field([Running Head],meta.at("running_title",default:""))
    }
  }
  let abstract-part()={
    set par(first-line-indent:0pt)
    let groups=(([Background],("abstract-background","abstract-objective")), ([Methods],("abstract-design","abstract-methods")), ([Results],("abstract-results",)), ([Conclusions],("abstract-discussion","abstract-conclusions")))
    if has(s("abstract")) or groups.any(g=>g.at(1).any(k=>has(s(k)))){
      heading(numbering:none)[Abstract]
      if has(s("abstract")){s("abstract");parbreak()}
      for (label,ks) in groups{
        let vals=ks.filter(k=>has(s(k))).map(s)
        if vals.len()>0{pair(label,vals.join([ ]))}
      }
    }
    pair([Keywords],meta.keywords_list.join("; "))
  }
  let body-part()={
    field([Introduction],s("introduction"))
    field([Conceptual framework],s("conceptual-framework"))
    field([Methods],s("methods"))
    field([Ethics approval],if named and has(s("ethics")){s("ethics")}else{s("anonymous-ethics")},level:if has(s("methods")){2}else{1})
    if not named {field([Informed consent],s("anonymous-consent"),level:if has(s("methods")){2}else{1})}
    for (label,k) in (([Name of registry],"trial_registry_name"),([Registration number],"trial_registration"),([Date of prospective registration],"trial_registration_date"),([Date of first patient enrollment],"trial_enrollment_date"),([Link to trial documents],"trial_registry_url")){pair(label,meta.at(k,default:""))}
    s("body")
    parbreak()
    field([Results],s("results"))
    field([Discussion],s("discussion"))
    field([Strengths and limitations],s("limitations"),level:if has(s("discussion")){2}else{1})
    field([Conclusions],s("conclusions"))
    field([Implications],s("implications"))
  }
  let paragraphs(c,art:false)=c.at("children",default:(c,)).fold(([],),(out,el)=>if el.func()==parbreak {out+([],)} else if art and ((el.has("child") and el.child.func()==(context none).func()) or el.func() in (figure,table)) {out.slice(0,-1)+(out.last()+el,[],)} else {out.slice(0,-1)+(out.last()+el,)}).filter(c=>c!=[])
  let references(c)={
    if c.func()==ref {return (c.target,)}
    let children=c.at("children",default:())
    if c.has("body") {children.push(c.body)}
    if c.has("child") {children.push(c.child)}
    children.map(references).flatten()
  }
  let table-chunk(i,c)={
    show figure.where(kind:table):f=>[#if f.has("label"){pdf.artifact([#metadata((i,f.label))<table-position>])}#f]
    c
    parbreak()
  }
  let place-tables(c)=context {
    let chunks=if has(s("tables")) {paragraphs(s("tables"),art:true).enumerate().map(((i,c))=>table-chunk(i,c))} else {()}
    let labels=query(<table-position>).map(m=>m.value)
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
  let capture-art(body,only:false)={
    show figure:f=>context {
      if f.kind not in (image,table) or (f.kind==table and not only){if not only{f};return}
      let raw=oni-parts(f)
      let p=if raw==none {(body:f.body,title:if f.caption==none {none}else{f.caption.body},translated:none,note:none,footnotes:none)}else{raw}
      let num=if f.numbering!=none{numbering(f.numbering,..f.counter.at(f.location()))}else{none}
      pdf.artifact([#metadata((kind:f.kind,body:p.body,title:p.title,translated:p.translated,note:p.note,footnotes:p.footnotes,num:num,supplement:f.supplement))<submission-art>])
      if not only {[#f.supplement #if num!=none {num} #[is supplied separately. Select Export mode → Separate figures.]]}
    }
    show table:t=>if not only{t}else{pdf.artifact([#metadata((kind:table,body:t,title:none,translated:none,note:none,footnotes:none,num:none,supplement:[Table]))<submission-art>])}
    if only {
      show selector(text).or(heading,ref,math.equation,raw,quote,line,rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<source-footnote>])}
      show list:none
      show enum:none
      show parbreak:none
      pdf.artifact(body)
    }else{body}
  }
  let replay(kind,legends:false)=context {
    for (i,item) in query(<submission-art>).map(m=>m.value).filter(v=>v.kind==kind).enumerate(){
      if not legends and (mode=="manuscript" or i>0){pagebreak(weak:true)}
      let caption=if item.num!=none {block(width:100%,below:5pt,sticky:kind==table,[#strong[#item.supplement #item.num.] #if item.title!=none {item.title}])}
      if legends {caption}else if kind==table {caption;item.body}else{align(center,item.body);caption}
      if item.translated!=none{block(item.translated)}
      if item.note!=none{block(item.note)}
      if item.footnotes!=none{item.footnotes}
    }
  }
  let supplement(include-appendix:true,include-extra:true)={
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
    set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    if include-appendix and has(s("appendix")){
      counter(heading).update(0)
      set heading(numbering:"A.1",supplement:[Appendix])
      s("appendix")
      parbreak()
    }
    if include-extra{field([Supplementary material],s("supplementary"));field([Supplementary references],s("supplementary-references"))}
  }
  if mode=="title-page"{titlepage()}
  else if mode=="cover"{if has(meta.title){strong(meta.title)};field([Cover letter],s("cover-letter"))}
  else if mode=="supplement"{if has(meta.title){strong(meta.title)};supplement()}
  else if mode in ("figures","tables"){
    if has(meta.title){block(width:100%,strong(meta.title))}
    heading(numbering:none,if mode=="figures" {[Figures]}else{[Tables]})
    capture-art({place-tables(body-part());s("figures")},only:true)
    replay(if mode=="figures" {image} else {table})
  }else{
    if named{titlepage();pagebreak(weak:true)}else if has(meta.title){block(width:100%,align(center,strong(meta.title)))}
    {
      set page(margin:(left:1.5in,right:1in,top:1in,bottom:1in))
      set par.line(numbering:if meta.at("line_numbers",default:true){n=>text(size:8pt,str(n))}else{none},numbering-scope:"document")
      abstract-part()
      if ("key-known","key-adds","key-implications").any(k=>has(s(k))){
        pagebreak(weak:true)
        heading(numbering:none)[Key messages]
        field([What is already known on this topic],s("key-known"),level:2)
        field([What this study adds],s("key-adds"),level:2)
        field([How this study might affect research, practice or policy],s("key-implications"),level:2)
      }
      {
        show heading.where(level:1):it=>{pagebreak(weak:true);it}
        capture-art(place-tables(body-part()))
      }
      if named and has(s("acknowledgements")){pagebreak(weak:true);field([Acknowledgements],s("acknowledgements"))}
    }

    if named{
      field([Author contributions],s("author-contributions"))
      field([CRediT],s("credit"))
      field([Informed consent],s("consent"))
      field([Consent for publication],s("consent-publication"))
      field([Data Availability Statement],s("data-availability"))
    } else {
      field([Conflicts of Interest],s("anonymous-conflict-of-interest"))
      field([Consent for publication],s("anonymous-consent-publication"))
      field([Data Availability Statement],s("anonymous-data-availability"))
      field([AI Disclosure],s("ai-disclosure"))
    }
    capture-art(s("figures"))
    refs()
    context{if query(<submission-art>).any(m=>m.value.kind==image) or has(s("figure-legends")){heading(numbering:none)[Figure legends]}}
    replay(image,legends:true)
    if has(s("figure-legends")){s("figure-legends")}
    if mode=="complete"{replay(image)}
    if has(s("appendix")) or has(s("supplementary")) or has(s("supplementary-references")){
      if mode=="complete"{pagebreak(weak:true);supplement()}
      else{
        if has(s("appendix")){[Appendix is supplied separately. Select Export mode → Separate supplement.]}
        if has(s("supplementary")) or has(s("supplementary-references")){[Supplementary material is submitted separately. Select Export mode → Separate supplement.]}
      }
    }
    if mode=="complete" and named {field([Cover letter],s("cover-letter"))}
  }
}
