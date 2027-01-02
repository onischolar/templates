#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:),slots: (:))={
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,[],[ ],"",())
  let mode=g("document_part",d:"main")
  let named=not meta.is_blind
  let aa=if named{meta.authors}else{()}
  let safe(k)=s(if named{k}else{k+"-blind"})
  let units(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
  let orgs=aa.map(units).flatten().dedup()
  let contacts=aa.filter(a=>a.at("corresponding",default:false))
  if contacts.len()==0 {
    let with-email=aa.filter(a=>has(a.at("email",default:"")))
    contacts=with-email.slice(0,calc.min(1,with-email.len()))
  }
  let lead=15.6pt
  let line-numbering=if g("line_numbers",d:true){n=>text(str(n),size:9pt)}else{none}
  set document(title:meta.title,author:aa.map(a=>a.name),keywords:meta.keywords_list)
  set page(paper:"us-letter",margin:1in,numbering:"1")
  set text(font:latin-serif,size:12pt,top-edge:1em,bottom-edge:0pt,lang:"en")
  set par(leading:lead,spacing:lead,first-line-indent:0pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(above:lead+5pt,below:lead,sticky:true)
  show heading.where(level:2):set text(size:12pt,style:"italic")
  show heading.where(level:3):set text(size:11pt,style:"italic")
  show heading.where(level:4):set text(size:11pt,weight:"regular")
  show heading.where(level:5):set text(size:11pt,weight:"regular",style:"italic")
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(size:11pt)
  show figure.caption:set par(leading:4pt,spacing:4pt,first-line-indent:0pt)
  set table(inset:(x:4pt,y:4pt),align:left+top)
  show table:set text(size:11pt)
  show table.cell:set par(leading:4pt,spacing:4pt,first-line-indent:0pt)
  set math.equation(numbering:"(1)")
  show footnote.entry:e=>context if not query(<aast-local-table-note>).any(m=>m.value.loc==e.note.location()) and not query(<source-note>).any(m=>m.value==e.note.location()){e}
  let table-body(content)=context {
    let start=here()
    counter("aast-local-note").update(0)
    {
      show footnote:f=>{
        counter("aast-local-note").step()
        context {
          let mark=numbering("a",counter("aast-local-note").get().first())
          [#super(text(style:"italic",mark))#metadata((mark:mark,loc:f.location(),body:f.body))<aast-local-table-note>]
        }
      }
      content
    }
    context {
      let notes=query(selector(<aast-local-table-note>).after(start).before(here()))
      set text(size:10pt)
      set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
      for m in notes{block(width:100%,above:3pt,[#super(text(style:"italic",m.value.mark)) #m.value.body])}
      if notes.len()>0{counter(footnote).update(n=>n - notes.len())}
    }
  }
  let is-conclusion(h)=h.func()==heading and h.body in ([Conclusion],[Conclusions],[conclusion],[conclusions])
  let run-conclusion(body)={
    let parts=body.at("children",default:(body,))
    let gap=(parbreak,[ ].func())
    let marker=((context none).func(),metadata)
    let after=false
    for (i,part) in parts.enumerate(){
      if after and part.func() in gap{
        let next=parts.slice(i).find(next=>next.func() not in gap+marker)
        if next==none or next.func()!=heading{continue}
      }else if part.func() not in marker{after=is-conclusion(part)}
      part
    }
  }
  let title()=if has(meta.title){block(width:100%,below:10pt,sticky:true,align(center,text(size:16pt,weight:"bold",meta.title)))}
  let people()=if named {
    if aa.len()>0 {
      block(width:100%,below:8pt,align(center,aa.map(a=>[
        #a.name
        #if a in contacts{super("*")}
        #let indices=units(a).map(u=>str(orgs.position(x=>x==u)+1))
        #if indices.len()>0{super(indices.join(","))}
        #if has(a.at("present_address",default:"")){footnote(numbering:"*",[Present address: #a.present_address])}
      ]).join([, ])))
      for (i,u) in orgs.enumerate(){block(width:100%,below:4pt,align(center,[#super(str(i+1)) #u]))}
      for a in contacts{
        if has(a.at("email",default:"")){block(width:100%,below:4pt,[#strong[Corresponding author:] #a.name, #link("mailto:"+a.email,a.email)])}
      }
      if has(g("correspondence_phone")){block(width:100%,below:4pt,[*Phone:* #g("correspondence_phone")])}
    }
    for k in ("author-note","contact-details"){if has(s(k)){s(k)}}
  }
  let section(v,t)=if has(v){heading(numbering:none,outlined:false,t);v}
  let sections(ks,t)=section(ks.map(s).filter(has).join(parbreak()),t)
  let references()={
    let auto-bib=s("bibliography")
    let manual=s("bib_manual")
    if has(auto-bib) or has(manual){
      heading(numbering:none,outlined:false)[References]
      render-bib(if has(auto-bib){auto-bib}else{manual},size:12pt,leading:lead,entry-spacing:lead,hanging-indent:14pt)
    }
  }
  let art-label(k,n)=label("aast-art-"+(if k==table{"table"}else{"image"})+"-"+str(n))
  let fnum(f)=counter(figure.where(kind:f.kind)).at(f.location()).first()
  let record(f)=context{
    let p=oni-parts(f)
    if p==none{return f}
    pdf.artifact([#metadata((origin:f.location(),kind:f.kind,n:fnum(f),numbering:f.numbering,supplement:f.supplement,body:p.body,title:p.title,translated:p.translated,note:p.note,footnotes:p.footnotes))<aast-deferred-art>])
  }
  show ref:r=>context{
    let x=r.element
    if x!=none and x.func()==figure and x.kind in (image,table) and query(<aast-deferred-art>).any(m=>m.value.origin==x.location()){
      let name=if r.supplement==auto{x.supplement}else{r.supplement}
      link(art-label(x.kind,fnum(x)),[#if name!=none{[#name ]}#numbering(x.numbering,fnum(x))])
    }else{r}
  }
  let deferred(k,legends:false)=context {
    let items=query(<aast-deferred-art>).map(m=>m.value).filter(m=>m.kind==k)
    if legends {
      let caps=items.filter(x=>x.title!=none).map(x=>{
        block(width:100%,above:6pt,[#strong[#x.supplement #numbering(x.numbering,x.n).] #x.title])
        if x.translated!=none{block(x.translated)}
        if x.note!=none{block(x.note)}
      })
      if caps.len()>0 or has(s("figure-legends")){
        pagebreak(weak:true)
        section((s("figure-legends"),caps.join()).filter(has).join(parbreak()),[Figure Captions])
      }
      return
    }
    if items.len()>0 and k==table{pagebreak(weak:true)}
    for x in items{
      if k==image{pagebreak(weak:true)}
      pdf.artifact([#metadata(none)#art-label(k,x.n)])
      block(width:100%,above:10pt,below:6pt,sticky:true,[#strong[#x.supplement #numbering(x.numbering,x.n)#if k==table{[.]}] #if k==table and x.title!=none{x.title}])
      if k==table{
        table-body(x.body)
        if x.translated!=none{block(x.translated)}
        if x.note!=none{block(x.note)}
      }else{align(center,x.body)}
      if k!=table{x.footnotes}
    }
  }
  let toc(preview:false)={
    if preview {
      for k in ("toc-graphic","graphical-abstract"){if has(s(k)){s(k)}}
    }else{
      show figure:f=>f.body
      for k in ("toc-graphic","graphical-abstract"){if has(s(k)){align(center+horizon,s(k))}}
    }
  }
  let supporting(review:false,front:true)={
    set page(numbering:"S1")
    counter(page).update(1)
    heading(numbering:none,outlined:false,if review{[Information for Review Only]}else{[Supporting Information]})
    if front{title();people()}
    for c in (counter(figure.where(kind:image)),counter(figure.where(kind:table)),counter(math.equation)){c.update(0)}
    show figure.where(kind:image).or(figure.where(kind:table)):set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    if review {
      section(s("significance-statement"),[Significance])
      if has(s("review-only")){s("review-only")}
    }else{
      for k in ("supplementary-information","supporting-information","supplementary","supplementary-caption"){if has(s(k)){s(k)}}
    }
  }
  let support= ("supplementary-information","supporting-information","supplementary","supplementary-caption").any(k=>has(s(k)))
  let review-material=has(s("significance-statement")) or has(s("review-only"))
  let toc-material=has(s("toc-graphic")) or has(s("graphical-abstract"))
  let notice(t)=block(width:100%,above:6pt,below:6pt,text(style:"italic",t))
  let cover(front:true)=if named {
    heading(numbering:none,outlined:false)[Cover Letter]
    if front{title();people()}
    if has(s("cover-letter")){s("cover-letter")}
  }
  if mode=="cover-letter"{cover();return}
  if mode in ("supporting","review-only"){
    set page(numbering:"S1")
    supporting(review:mode=="review-only")
    references()
    return
  }
  if mode=="toc-graphic"{
    set page(width:3.25in,height:1.75in,margin:0pt,numbering:none)
    toc()
    return
  }
  title()
  people()
  if (has(meta.title) or aa.len()>0) and (has(s("abstract")) or meta.keywords_list.len()>0){pagebreak(weak:true)}
  {
    set par.line(numbering:line-numbering,number-clearance:12pt,numbering-scope:"document")
    section(s("abstract"),[Abstract])
  }
  if meta.keywords_list.len()>0{block(width:100%,above:6pt,below:8pt,[*Keywords:* #meta.keywords_list.join(", ")])}
  if has(s("abstract")) or meta.keywords_list.len()>0{pagebreak(weak:true)}
  {
    set par.line(numbering:line-numbering,number-clearance:12pt,numbering-scope:"document")
    show figure.where(kind:image).or(figure.where(kind:table)):record
    show heading:h=>if is-conclusion(h){text(weight:"regular",h.body)+[. ]}else{h}
    section(s("introduction"),[Introduction])
    if has(s("body")){run-conclusion(s("body"))}
    sections(("materials-methods","methods","experimental-methods"),[Materials and Methods])
    section(safe("ai-research"),[Use of AI in research])
    section(s("results-discussion"),[Results/Discussion])
    if has(s("conclusions")){s("conclusions")}
    if has(s("appendix")){
      counter(heading).update(0)
      set heading(supplement:[Appendix],numbering:"A.1")
      s("appendix")
    }
    for k in ("tables","figures","schemes","charts","graphs"){if has(s(k)){s(k)}}
  }
  sections(("abbreviations","nomenclature","glossary"),[Abbreviations Used])
  section((if named{s("acknowledgements")}else{none},safe("ai-declaration")).filter(has).join(parbreak()),[Acknowledgment])
  section(s("supporting-note"),[Supporting Information])
  if support and mode=="main"{notice([Supporting information is supplied in the separate Supporting Information file.])}
  section(safe("author-contributions"),[Author Contributions])
  section(safe("data-availability"),[Data Availability Statement])
  section(safe("competing-interests"),[Competing Interests])
  if has(s("bibliography")) or has(s("bib_manual")){pagebreak(weak:true)}
  references()
  section(safe("funding"),[Funding])
  if named{section(s("meeting-presentation"),[Meeting presentation])}
  deferred(image,legends:true)
  deferred(table)
  deferred(image)
  if toc-material {
    pagebreak(weak:true)
    heading(numbering:none,outlined:false)[For Table of Contents Only]
    toc(preview:true)
  }
  if mode=="main" {
    if review-material{notice([The significance statement and review-only information are supplied in the separate Review-only Information file.])}
    if named and has(s("cover-letter")){notice([The cover letter is supplied separately.])}
  }
  if mode=="preview"{
    if support{pagebreak(weak:true);supporting()}
    if review-material{pagebreak(weak:true);supporting(review:true)}
    if named and has(s("cover-letter")){pagebreak(weak:true);cover(front:false)}
  }
}
