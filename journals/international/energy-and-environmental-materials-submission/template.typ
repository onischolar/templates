#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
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
  set text(font:latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(leading:1.8pt,spacing:7pt,first-line-indent:0pt,justify:false)
  set heading(numbering:"1.1")
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(above:14pt,below:6pt,sticky:true)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):set text(style:"italic",weight:"regular")
  show heading.where(level:5):set text(weight:"regular")
  show heading.where(level:6):set text(weight:"regular",style:"italic")
  show footnote.entry:set text(size:12pt,top-edge:1em,bottom-edge:0pt)
  show footnote.entry:set par(leading:15.6pt,spacing:15.6pt,first-line-indent:0pt)
  set footnote.entry(separator:line(length:100%,stroke:.5pt),clearance:10pt,gap:5pt)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[. ])
  show figure.caption:set par(first-line-indent:0pt,justify:false)
  show figure:set block(above:12pt,below:12pt)
  set table(inset:(x:4pt,y:4pt),align:left+top)
  show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  let note-marker(n)=if n<=4{("†","‡","§","¶").at(n - 1)}else{("†","‡","§","¶").at(calc.rem(n - 1,4))*calc.ceil(n/4)}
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
  let title()=if has(meta.title){block(width:100%,sticky:true,below:12pt,text(size:16pt,weight:"bold",meta.title))}
  let front()={
    title()
    if named and authors.len()>0{
      block(width:100%,below:8pt,authors.map(a=>[
        #a.name
        #super(units(a).map(u=>str(orgs.position(x=>x==u)+1)).join(",")+if a in contacts{"*"}else{""} + if has(g("present_address")) and a.name==g("present_address_author") and units(a).len()>0{","}else{""})
        #if has(g("present_address")) and a.name==g("present_address_author"){footnote([Present address: #g("present_address")])}
      ]).join([, ]))
      for (i,u) in orgs.enumerate(){[#super(str(i+1)) #u];parbreak()}
      for a in contacts{[*Corresponding author:* #a.name#if has(a.at("email",default:"")){[, #a.email]}];parbreak()}
    }
  }
  let art-data(f,source-only:false)=context{
    let p=oni-parts(f)
    if p==none{if not source-only{f};return}
    let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
    pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:p.body,title:p.title,translated:p.translated,note:p.note,footnotes:p.footnotes))<eem-item>])
    if not source-only{block(width:100%,above:4pt,below:4pt)[#f.supplement #n #if f.kind==table{[follows the references.]}else{[is supplied separately.]}]}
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
      if not legend and i>0{pagebreak(weak:true)}
      let cap=if p.n!=none{block(width:100%,above:8pt,below:5pt,sticky:p.kind==table,[*#p.supplement #p.n.* #p.title])}else{p.title}
      if legend{cap}else if p.kind==table{cap;table-body(p.body)}else{p.body;cap}
      if p.translated!=none{block(p.translated)}
      if p.note!=none{block(p.note)}
      p.footnotes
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
      for k in ("abstract","body","tables","figures"){s(k)}
    })
    art-output(image)
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(slots.bibliography,size:12pt,leading:1.8pt,entry-spacing:1.8pt)}else{s("bib_manual")}
  }
  let appendix()=if has(s("appendix")){
    set heading(numbering:"A.1",supplement:[Appendix])
    counter(heading).update(0)
    show heading.where(level:1):h=>{
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      context{
        let n=counter(heading).at(h.location()).first()
        block(width:100%,sticky:true,[Appendix #numbering("A",n)#if h.body!=[Appendix]{[. #h.body]}])
      }
    }
    let appendix-number(n)=[#numbering("A",counter(heading).get().first()).#n]
    set figure(numbering:appendix-number)
    set math.equation(numbering:n=>[(#appendix-number(n))])
    let content=s("appendix")
    let nodes=content.fields().at("children",default:(content,))
    if not nodes.any(h=>h.func()==heading and h.fields().at("depth",default:0)==1){heading[Appendix]}
    content
  }
  if mode=="cover"{front();if named{section("Cover letter",s("cover-letter"))}}
  else if mode=="conflict"{front();section("Conflict of interest",conflict)}
  else if mode=="supplement"{title();appendix();section("Supporting information",s("supporting-information"));refs()}
  else if mode=="figures"{separate-figures()}
  else{
    front()
    if named{section("Acknowledgments",s("acknowledgements"));section("Funding",s("funding"))}
    {
      show figure.where(kind:image).or(figure.where(kind:table)):set figure(alt:"Display supplied separately.") if is-main
      show figure.where(kind:image).or(figure.where(kind:table)):f=>if is-main{art-data(f)}else{f}
      show table:t=>if is-main{raw-table(t)}else{t}
      section("Abstract",s("abstract"))
      if meta.keywords_list.len()>0{[*Keywords:* #meta.keywords_list.join(", ")];parbreak()}
      s("body")
      if named{section("Author contributions",s("author-contributions"))}
      section("Data availability",priv("data-availability"))
      section("Conflict of interest",conflict)
      refs()
      if is-main{s("tables");s("figures")}
      else{section("Tables",s("tables"));section("Figures",s("figures"))}
    }
    if is-main{
      art-output(table)
      art-output(image,legend:true)
    }
    section("Additional figure legends",s("figure-legends"))
    if is-main{
      if has(s("appendix")) or has(s("supporting-information")){[Appendices and supporting information are supplied separately.];parbreak()}
    }else{appendix();section("Supporting information",s("supporting-information"))}
    if named{section("Author biographies",s("author-biographies"))}
  }
}
