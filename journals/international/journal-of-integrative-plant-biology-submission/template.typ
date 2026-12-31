#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let slots = if meta.is_blind {slots + ("ai-disclosure": slots.at("ai-disclosure-blind", default: none))} else {slots}
  show:oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let mode=g("document_mode",d:"main")
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let is-main=mode=="main"
  let priv(k)=s(if named{k}else{k+"-blind"})
  let conflict=if g("conflict_status")=="none"{[The authors declare no conflict of interest.]}else{priv("competing-interests")}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:bottom+center)
  set text(font:latin-serif,size:11pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(leading:8pt,spacing:8pt,first-line-indent:0pt,justify:false)
  set par.line(numbering:"1",numbering-scope:"document",number-margin:left,number-align:right,number-clearance:10pt) if g("line_numbers",d:true)
  show selector(raw).or(figure,footnote.entry):set par.line(numbering:none)
  set heading(numbering:none)
  show heading:set text(size:11pt,weight:"bold")
  show heading:set block(above:14pt,below:6pt,sticky:true)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):set text(style:"italic",weight:"regular")
  show heading.where(level:5):set text(weight:"regular")
  show heading.where(level:6):set text(weight:"regular",style:"italic")
  show footnote.entry:set text(size:10pt,top-edge:1em,bottom-edge:0pt)
  show footnote.entry:set par(leading:4pt,spacing:4pt,first-line-indent:0pt)
  set footnote.entry(clearance:10pt,gap:5pt)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[. ])
  show figure.caption:set par(first-line-indent:0pt,justify:false)
  show figure:set block(above:12pt,below:12pt)
  set table(inset:(x:4pt,y:4pt),align:left+top,stroke:(_,y)=>if y==0{(top:1pt,bottom:.5pt)}else{none})
  show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  let note-marker(n)=numbering("a",n)
  show footnote.entry:e=>context if not query(<eem-table-note>).any(m=>m.value.loc==e.note.location()) and not query(<eem-hidden-note>).any(m=>m.value==e.note.location()){e}
  let table-body(body)=context{
    let start=here()
    counter("eem-table-note").update(0)
    {
      show footnote:f=>{
        counter("eem-table-note").step()
        context{
          let mark=note-marker(counter("eem-table-note").get().first())
          [#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<eem-table-note>]
        }
      }
      body
    }
    context for m in query(selector(<eem-table-note>).after(start).before(here())){
      block(width:100%,above:4pt,[#super(m.value.mark) #m.value.body])
    }
  }
  show:oni-figures.with(layout:p=>if p.kind==table{
    if p.above{p.captions}
    table-body(p.body)
    if not p.above{p.captions}
    if p.note!=none{block(above:4pt,p.note)}
    p.footnotes
  }else{oni-figure-layout(p)})
  let section(label,v)=if has(v){heading(numbering:none,label);v;parbreak()}
  let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  let contacts=authors.filter(a=>a.at("corresponding",default:false))
  if contacts.len()==0{contacts=authors.filter(a=>has(a.at("email",default:"")))}
  let title()=if has(meta.title){block(width:100%,sticky:true,below:12pt,text(size:14pt,weight:"bold",meta.title))}
  let front()={
    title()
    if has(g("running_title")){[*Running title:* #g("running_title")];parbreak()}
    if named and authors.len()>0{
      block(width:100%,below:8pt,authors.map(a=>[
        #a.name
        #super(units(a).map(u=>str(orgs.position(x=>x==u)+1)).join(",")+if a in contacts{"*"}else{""} + if has(g("present_address")) and a.name==g("present_address_author") and units(a).len()>0{","}else{""})
        #if has(g("present_address")) and a.name==g("present_address_author"){footnote([Present address: #g("present_address")])}
      ]).join([, ]))
      for (i,u) in orgs.enumerate(){[#super(str(i+1)) #u];parbreak()}
      for a in contacts{[*Corresponding author:* #a.name#if has(a.at("email",default:"")){[, #a.email]}];parbreak()}
      if has(g("correspondence_address")){[*Correspondence address:* #g("correspondence_address")];parbreak()}
      if has(g("telephone")){[*Telephone:* #g("telephone")];parbreak()}
    }
  }
  let art-data(f,source-only:false)=context{
    let p=oni-parts(f)
    if p==none{if not source-only{f};return}
    let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
    pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:p.body,title:p.title,translated:p.translated,note:p.note,footnotes:p.footnotes))<eem-item>])
    if not source-only{block(width:100%,above:4pt,below:4pt)[#f.supplement #n follows the references.]}
  }
  let raw-table(t)=pdf.artifact([
    #metadata((kind:table,n:none,supplement:[Table],body:t,title:none,translated:none,note:none,footnotes:none))<eem-item>
    #block(above:4pt)[Unnumbered table follows the references.]
  ])
  let art-output(kind,legend:false)=context{
    let items=query(<eem-item>).map(m=>m.value).filter(x=>x.kind==kind)
    if items.len()==0{return}
    if legend{heading(numbering:none)[Figure legends]}
    for (i,p) in items.enumerate(){
      if not legend{pagebreak(weak:true)}
      let cap=if p.n!=none{block(width:100%,above:8pt,below:5pt,sticky:p.kind==table,[*#p.supplement #p.n.* #p.title])}else{p.title}
      if legend{cap}else if p.kind==table{cap;table-body(p.body)}else{
        if p.n!=none{block(width:100%,below:4pt,[#p.supplement #p.n])}
        p.body
      }
      if legend or p.kind==table{
        if p.translated!=none{block(p.translated)}
        if p.note!=none{block(p.note)}
        p.footnotes
      }
    }
  }
  let separate-figures()={
    set footnote.entry(separator:none)
    pdf.artifact({
      show:oni-figures
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):_=>[]
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<eem-hidden-note>])}
      show figure.where(kind:image).or(figure.where(kind:table)):f=>if f.kind==image{art-data(f,source-only:true)}
      show table:none
      for k in ("abstract","introduction","results","discussion","methods","body","tables","figures","appendix"){s(k)}
    })
    art-output(image)
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(slots.bibliography,size:11pt,leading:8pt,entry-spacing:8pt)}else{s("bib_manual")}
  }
  let appendix()=if has(s("appendix")){
    set heading(numbering:"I.1",supplement:[Appendix])
    counter(heading).update(0)
    show heading.where(level:1):h=>{
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      context{
        let n=counter(heading).at(h.location()).first()
        block(width:100%,sticky:true,[Appendix #numbering("I",n)#if h.body!=[Appendix]{[. #h.body]}])
      }
    }
    let appendix-number(n)=[#numbering("I",counter(heading).get().first()).#n]
    set figure(numbering:appendix-number)
    set math.equation(numbering:n=>[(#appendix-number(n))])
    let content=s("appendix")
    let nodes=content.fields().at("children",default:(content,))
    if not nodes.any(h=>h.func()==heading and h.fields().at("depth",default:0)==1){heading[Appendix]}
    content
  }
  let body-content()={
    let sections=(("introduction","Introduction"),("results","Results"),("discussion","Discussion"),("methods","Materials and Methods"))
    let aliases=(introduction:("introduction","background"),results:("results","results and discussion","results & discussion"),discussion:("discussion","conclusion","conclusions"),methods:("methods","materials and methods","materials & methods","experimental","methodology"))
    let identify(h)=aliases.keys().find(k=>lower(number-text(h.body)) in aliases.at(k))
    let body=s("body")
    let nodes=if has(body){body.fields().at("children",default:(body,))}else{()}
    let groups=(introduction:(),results:(),discussion:(),methods:(),extra:())
    let key="extra"
    for x in nodes{
      if x.func()==heading and x.fields().at("depth",default:0)==1{
        let k=identify(x)
        if k!=none{key=k}
      }
      groups.insert(key,groups.at(key)+(x,))
    }
    for (k,label) in sections{
      let parts=groups.at(k)
      if parts.len()>0{
        for x in parts{x}
        if has(s(k)){s(k);parbreak()}
      }else if has(s(k)){heading(numbering:none,label);s(k);parbreak()}
      if k=="introduction"{for x in groups.extra{x};if groups.extra.len()>0{parbreak()}}
    }
    section("Data availability",priv("data-availability"))
  }
  if mode=="cover"{front();if named{section("Cover letter",s("cover-letter"))}}
  else if mode=="supplement"{title();section("Supporting information",s("supporting-information"));refs()}
  else if mode=="figures"{separate-figures()}
  else{
    front()
    if is-main and named and (has(s("abstract")) or has(s("body")) or has(s("introduction"))){pagebreak(weak:true)}
    {
      set footnote.entry(separator:none)
      show footnote:f=>context{[#metadata(f.location())<eem-hidden-note> (#f.body)]}
      show figure.where(kind:image).or(figure.where(kind:table)):set figure(alt:"Display follows the references.") if is-main and not g("line_numbers",d:true)
      show figure.where(kind:image).or(figure.where(kind:table)):f=>if is-main{art-data(f)}else{f}
      show table:t=>if is-main{raw-table(t)}else{t}
      section("Abstract",s("abstract"))
      if meta.keywords_list.len()>0{[*Keywords:* #meta.keywords_list.join(", ")];parbreak()}
      body-content()
      if named{section("Acknowledgements",s("acknowledgements"));section("Funding",s("funding"));section("Author contributions",s("author-contributions"))}
      section("Conflicts of interest",conflict)
      section("AI disclosure",s("ai-disclosure"))
      refs()
      if is-main{s("figures");s("tables")}
      else{section("Figures",s("figures"));section("Tables",s("tables"))}
      if not is-main{appendix()}
    }
    if is-main{
      art-output(image,legend:true)
      section("Additional figure legends",s("figure-legends"))
      art-output(image)
      art-output(table)
      if has(s("appendix")){pagebreak(weak:true);appendix()}
    }else{section("Figure legends",s("figure-legends"))}
    if is-main{
      if has(s("supporting-information")){[Supporting information is supplied separately.];parbreak()}
    }else{section("Supporting information",s("supporting-information"))}
  }
}
