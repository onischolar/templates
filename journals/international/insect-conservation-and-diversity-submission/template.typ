#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let s(k)=slots.at(if meta.is_blind and k in ("competing-interests","data-availability","ai-declaration","ethics-statement","consent-statement"){k+"-blind"}else{k},default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let present(k)=has(s(k))
  let mode=g("document_part",d:"manuscript")
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let lead=15.6pt
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:30mm,numbering:"1",number-align:bottom+center)
  set text(font:latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(leading:lead,spacing:lead,first-line-indent:0pt,justify:false)
  set par.line(numbering:"1",numbering-scope:"document") if g("line_numbers",d:true) and mode in ("manuscript","initial","revision","complete")
  show selector(raw).or(figure,table,footnote.entry):set par.line(numbering:none)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:lead+8pt,below:lead,sticky:true)
  show heading:set par(first-line-indent:0pt)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(style:"italic",weight:"regular")
  show heading.where(level:4):set text(size:11pt,style:"italic",weight:"regular")
  set math.equation(numbering:"(1)",number-align:right)
  set figure(gap:6pt)
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  set table(align:left+top,inset:4pt,stroke:(_,y)=>(top:if y==0{.75pt}else{none},bottom:if y==0{.5pt}else{none}))
  show table.cell:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show figure:set block(above:10pt,below:10pt)
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  let title(t:meta.title)=if has(t){block(width:100%,below:lead,sticky:true,text(weight:"bold",size:12pt,t))}
  let section(k,label)=if present(k){heading(numbering:none,label);s(k);parbreak()}
  let units(a)=a.at("affiliation_list",default:()).filter(u=>has(u.name))
  let orgs=authors.map(units).flatten().dedup(key:u=>u.name)
  let marks(a)=units(a).map(u=>numbering("1",orgs.position(x=>x.name==u.name)+1)).join(",")
  let front(title-only:false)={
    if has(meta.title){title()}
    if has(g("title_translation")){block(g("title_translation"))}
    if named and authors.len()>0{
      block(width:100%,authors.map(a=>[#a.name#if has(marks(a)){super(marks(a))}#if a.at("corresponding",default:false){super("*")}#if has(a.at("note",default:"")){footnote(numbering:n=>("†","‡","§","¶").at(calc.rem(n - 1,4)) * (calc.floor((n - 1)/4) + 1),a.note)}#if has(a.at("present_address",default:"")){footnote(numbering:n=>("†","‡","§","¶").at(calc.rem(n - 1,4)) * (calc.floor((n - 1)/4) + 1),[Present address: #a.present_address])}]).join(", "))
      for (idx,u) in orgs.enumerate(){block(width:100%,[#super(numbering("1",idx+1)) #u.name])}
      for a in authors{
        if has(a.at("address",default:"")) and not units(a).any(u=>u.name==a.address){block([#a.name: #a.address])}
        if has(a.at("email",default:"")) or a.at("corresponding",default:false){block([#if a.at("corresponding",default:false){[Corresponding author: ]}#a.name#if has(a.at("email",default:"")){[, #a.email]}])}
        if has(a.at("orcid",default:"")){block([#a.name: #a.orcid])}
      }
      if has(g("correspondence")){block(g("correspondence"))}
      section("contact-details",[Correspondence])
    }
    if has(g("running_title")){block([Running title: #g("running_title")])}
    if named{
      if has(g("correspondence_phone")){block([Telephone: #g("correspondence_phone")])}
      if has(g("correspondence_fax")){block([Fax: #g("correspondence_fax")])}
    }
    heading(numbering:none)[Data availability statement]
    if present("data-availability"){s("data-availability")}
    if named{section("funding",[Funding])}
    section("ethics-statement",[Ethics approval])
    section("consent-statement",[Consent statement])
    section("trial-registration",[Trial registration])
    if named{section("permissions",[Permissions])}
  }
  let abstract-page()={
    let parts=("abstract-introduction","abstract-methods","abstract-results","abstract-conclusions").filter(present)
    if present("abstract") or parts.len()>0{
      heading(numbering:none)[Abstract]
      if present("abstract"){s("abstract")}
      if parts.len()>0{enum(..parts.map(s))}
    }
    section("abstract-translation",[Translated abstract])
    if meta.keywords_list.len()>0{block([*Keywords:* #meta.keywords_list.join("; ")])}
  }
  let refs()=if present("bibliography") or present("bib_manual"){
    heading(numbering:none)[References]
    if present("bibliography"){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead,hanging-indent:.5in)}else{s("bib_manual")}
  }
  show footnote.entry:f=>context {if not query(<export-table-note>).any(m=>m.value.loc==f.note.location()) and not query(<source-note>).any(m=>m.value==f.note.location()) and not query(<body-endnote>).any(m=>m.value.loc==f.note.location()){f}}
  let table-body(body)=context {
    let start=here()
    counter("export-table-note").update(0)
    {
      show footnote:f=>{
        counter("export-table-note").step()
        context{
          let n=counter("export-table-note").get().first()
          let mark=("†","‡","§","¶").at(calc.rem(n - 1,4)) * (calc.floor((n - 1)/4) + 1)
          [#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<export-table-note>]
        }
      }
      body
    }
    context {
      for m in query(selector(<export-table-note>).after(start).before(here())){
        block(width:100%,above:4pt,[#super(m.value.mark) #m.value.body])
      }
    }
  }
  show: oni-figures.with(layout:p=>{
    if p.kind==table{
      p.words
      if p.above{p.captions;v(6pt,weak:true)}
      table-body(p.body)
      if not p.above{v(6pt,weak:true);p.captions}
      if p.note!=none{block(width:100%,above:4pt,p.note)}
    }else{oni-figure-layout(p)}
  })
  let appendix()=if present("appendix"){section("appendix",[Appendix])}
  let graphic-alt(c)={
    if c==none{return ()}
    if c.func()==image{return (c.at("alt",default:none),)}
    let children=c.at("children",default:())
    if c.has("body"){children.push(c.body)}
    children.map(graphic-alt).flatten()
  }
  let capture(body,source-only:false)={
    show figure:f=>context{
      if f.kind in (image,table){
        let p=oni-parts(f)
        let original=if p==none{f.body}else{p.body}
        let title=if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title}
        let descriptions=graphic-alt(original).filter(a=>has(a) and a!=number-text(title))
        let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
        pdf.artifact([#metadata((kind:f.kind,n:n,body:original,title:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},footnotes:if p==none{none}else{p.footnotes},supplement:f.supplement,alt:if descriptions.len()>0{descriptions.join("; ")}else{f.at("alt",default:none)}))<submission-art>])
        if not source-only{block(width:100%,above:3pt,below:3pt,align(center,[#f.supplement #n is #if f.kind==image{if mode in ("initial","complete"){[placed after the grouped figure legends.]}else{[submitted separately; its legend appears after the references.]}}else if mode=="revision"{[submitted separately.]}else{[placed after the references.]}]))}
      }else if not source-only{f}
    }
    show table:t=>pdf.artifact([
      #metadata((kind:table,n:none,body:t,title:none,translated:none,note:none,footnotes:none,supplement:[Table],alt:none))<submission-art>
      #if not source-only{block(width:100%,above:6pt,below:6pt,align(center,[Table is #if mode=="revision"{[submitted separately.]}else{[placed after the references.]}]))}
    ])
    if source-only{
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect,pagebreak):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<source-note>])}
      pdf.artifact(body)
    }else{body}
  }
  let deferred(kind,legends:false,art-only:false)=context{
    for (idx,r) in query(<submission-art>).map(m=>m.value).filter(r=>r.kind==kind).enumerate(){
      if not legends and (idx>0 or mode in ("manuscript","initial","revision","complete")){pagebreak(weak:true)}
      if kind==table and legends{if r.n!=none{block(width:100%,above:6pt,below:6pt,[#strong[#r.supplement #r.n.] #r.title])}}
      else if kind==table {

        if r.n!=none{block(width:100%,above:6pt,below:5pt,sticky:true,[#strong[#r.supplement #r.n.] #r.title])}
        table-body(r.body)
      }else if legends{block(width:100%,above:6pt,below:6pt,[#strong[#r.supplement #r.n.] #r.title])}
      else if art-only{align(center,r.body);if r.n!=none{block(width:100%,above:6pt,align(center,[#r.supplement #r.n]))}}
      else{
        set figure(supplement:r.supplement,numbering:if r.n==none{none}else{_=>r.n},alt:if has(r.alt){r.alt}else{"Figure "+str(r.n)})
        oni-figure(r.body,kind:image,caption:r.title)
      }
      if not art-only{
        if r.translated!=none{block(r.translated)}
        if r.note!=none{block(r.note)}
        if r.footnotes!=none{r.footnotes}
      }
    }
  }
  let main-content()={s("body");s("tables");s("figures")}
  let declarations()={
    let ai=if named{s("ai-declaration")}else{s("ai-declaration-blind")}
    if named or present("competing-interests") or has(ai){
      heading(numbering:none)[Acknowledgements]
      if named and present("acknowledgements"){s("acknowledgements")}
      if present("competing-interests"){heading(level:2,numbering:none)[Conflict of interest];s("competing-interests")}
      else if named and g("no_competing_interests",d:false){heading(level:2,numbering:none)[Conflict of interest];[The authors declare no competing interests.]}
      if has(ai){heading(level:2,numbering:none)[Declaration of AI use];ai}
    }
    if named{heading(numbering:none)[Author contributions];if present("author-contributions"){s("author-contributions")}}
  }
  if mode in ("figures","tables","captions"){
    set footnote.entry(separator:none)
    capture({s("abstract");main-content()},source-only:true)
    deferred(if mode=="tables"{table}else{image},legends:mode=="captions")
    if mode=="captions"{section("figure-legends",[Figure legends])}
  } else if mode=="supplement"{
    set figure(numbering:"S1");set math.equation(numbering:"(S1)")
    title();appendix();section("supplementary",[Supporting information]);refs()
  } else if mode=="title-page"{
    front(title-only:true)
    if named{if present("competing-interests"){section("competing-interests",[Conflict of interest])}else if g("no_competing_interests",d:false){heading(numbering:none)[Conflict of interest];[The authors declare no competing interests.]}}
  } else if mode=="cover-letter"{
    if named{title();section("cover-letter",[Cover letter])}
  } else if mode=="graphical-text"{
    title()
    if named and authors.len()>0{block(authors.map(a=>[#a.name#if a.at("corresponding",default:false){super("*")}]).join(", "))}
    section("graphical-text",[Graphical abstract])
  } else if mode=="graphical-image"{
    set page(width:50mm,height:60mm,margin:0mm,numbering:none)
    show figure:f=>f.body
    align(center+horizon,block(width:50mm,height:60mm,{
      show image: set image(width:100%,height:60mm,fit:"contain")
      s("graphical-abstract")
    }))
  } else {
    front();abstract-page()
    capture(main-content())
    declarations()
    refs()
    if mode!="revision"{deferred(table)}
    context{if query(<submission-art>).any(m=>m.value.kind==image) or present("figure-legends"){pagebreak(weak:true);heading(numbering:none)[Figure legends]}}
    deferred(image,legends:true);s("figure-legends")
    if mode in ("initial","complete"){deferred(image,art-only:true)}
    if mode=="complete"{
      if present("appendix") or present("supplementary"){pagebreak(weak:true);appendix();section("supplementary",[Supporting information])}
      if present("graphical-text") or present("graphical-abstract"){pagebreak(weak:true);section("graphical-text",[Graphical abstract text]);section("graphical-abstract",[Graphical abstract image])}
      if named{section("cover-letter",[Cover letter])}
    }else{
      if present("appendix") or present("supplementary"){block([Supporting information is submitted separately.])}
      if present("graphical-text") or present("graphical-abstract"){block([Graphical abstract is submitted separately.])}
      if named and present("cover-letter"){block([Cover letter is submitted separately.])}
    }
  }
}
