#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let s(k)=slots.at(if meta.is_blind and k in ("competing-interests","data-availability","ai-declaration","ethics-statement","consent-statement"){k+"-blind"}else{k},default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let present(k)=has(s(k))
  let mode=g("document_part",d:"main")
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let lead=15.6pt
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25.4mm,numbering:"1",number-align:bottom+center)
  set text(font:latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,first-line-indent:0pt,justify:false)
  set par.line(numbering:"1",numbering-scope:"document") if g("line_numbers",d:true) and mode in ("main","complete")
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
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  set table(align:left+top,inset:4pt,stroke:(_,y)=>(top:if y==0{.75pt}else{none},bottom:if y==0{.5pt}else{none}))
  show table.cell:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show figure:set block(above:10pt,below:10pt)
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  let title(t:meta.title)=if has(t){block(width:100%,below:lead,sticky:true,text(weight:"bold",size:16pt,t))}
  let section(k,label)=if present(k){heading(numbering:none,label);s(k);parbreak()}
  let units(a)=a.at("affiliation_list",default:()).filter(u=>has(u.name))
  let orgs=authors.map(units).flatten().dedup(key:u=>u.name)
  let marks(a)=units(a).map(u=>numbering("a",orgs.position(x=>x.name==u.name)+1)).join(",")
  let front(title-only:false)={
    if has(meta.title){title()}
    if named and authors.len()>0{
      block(width:100%,authors.map(a=>[#a.name#if has(marks(a)){super(marks(a))}#if a.at("corresponding",default:false){super("*")}#if has(a.at("note",default:"")){footnote(a.note)}#if has(a.at("present_address",default:"")){footnote([Present address: #a.present_address])}]).join(", "))
      for (idx,u) in orgs.enumerate(){block(width:100%,[#super(numbering("a",idx+1)) #u.name])}
      for a in authors{
        if has(a.at("address",default:"")) and not units(a).any(u=>u.name==a.address){block([#a.name: #a.address])}
        if has(a.at("email",default:"")) or a.at("corresponding",default:false){block([#if a.at("corresponding",default:false){[Corresponding author: ]}#a.name#if has(a.at("email",default:"")){[, #a.email]}])}
        if has(a.at("orcid",default:"")){block([#a.name: #a.orcid])}
      }
      if has(g("correspondence")){block(g("correspondence"))}
      section("contact-details",[Correspondence])
    }
    if has(g("running_title")){block([Running title: #g("running_title")])}
    for (k,label) in (("count_total","Total word count"),("count_abstract","Summary"),("count_body","Main text"),("count_ack","Acknowledgements"),("count_refs","References"),("count_tables","Tables"),("count_legends","Figure legends"),("number_tables","Number of tables"),("number_figures","Number of figures")){if has(g(k)){block([#label: #g(k)])}}
    if not title-only{
      section("abstract",[Abstract])
      if meta.keywords_list.len()>0{block([*Keywords:* #meta.keywords_list.join("; ")])}
    }
  }
  let refs()=if present("bibliography") or present("bib_manual"){
    heading(numbering:none)[References]
    if present("bibliography"){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead,hanging-indent:.5in)}else{s("bib_manual")}
  }
  show footnote.entry:f=>context {if not query(<export-table-note>).any(m=>m.value.loc==f.note.location()) and not query(<source-note>).any(m=>m.value==f.note.location()){f}}
  let table-body(body)=context {
    let start=here()
    counter("export-table-note").update(0)
    {
      show footnote:f=>{
        counter("export-table-note").step()
        context{
          let mark=numbering("a",counter("export-table-note").get().first())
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
        if not source-only{block(width:100%,above:3pt,below:3pt,align(center,[#f.supplement #n is #if f.kind==image{[presented after the references.]}else{[presented after the references.]}]))}
      }else if not source-only{f}
    }
    show table:t=>pdf.artifact([
      #metadata((kind:table,n:none,body:t,title:none,translated:none,note:none,footnotes:none,supplement:[Table],alt:none))<submission-art>
      #if not source-only{block(width:100%,above:6pt,below:6pt,align(center,[Table appears after the references.]))}
    ])
    if source-only{
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect,pagebreak):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<source-note>])}
      pdf.artifact(body)
    }else{body}
  }
  let deferred(kind,legends:false,art-only:false)=context{
    for (idx,r) in query(<submission-art>).map(m=>m.value).filter(r=>r.kind==kind).enumerate(){
      if not legends and (idx>0 or mode in ("main","complete")){pagebreak(weak:true)}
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
    if named{section("author-contributions",[Author contributions])}
    if present("competing-interests"){section("competing-interests",[Conflict of interest])}
    else if named and g("no_competing_interests",d:false){heading(numbering:none)[Conflict of interest];[The authors declare no competing interests.]}
    section("ai-declaration",[Declaration of AI use])
    section("data-availability",[Data accessibility])
  }
  if mode in ("figures","tables","captions"){
    set footnote.entry(separator:none)
    capture({s("abstract");main-content()},source-only:true)
    deferred(if mode=="tables"{table}else{image},legends:mode=="captions")
    if mode=="captions"{section("figure-legends",[Figure legends])}
  } else if mode=="supplement"{
    set figure(numbering:"S1");show figure.where(kind:image):set figure(supplement:[Figure]);set math.equation(numbering:"(S1)")
    appendix();section("supplementary",[Supporting information]);refs()
  } else if mode=="title-page"{front(title-only:true)}
  else if mode=="translated-abstract"{title();section("abstract-translation",[Translated abstract])}
  else if mode=="cover-letter"{
    if named{front(title-only:true);section("cover-letter",[Cover letter]);if present("competing-interests"){section("competing-interests",[Conflict of interest])}else if g("no_competing_interests",d:false){heading(numbering:none)[Conflict of interest];[The authors declare no competing interests.]}}
  } else if mode=="graphical"{
    title();section("graphical-text",[Graphical abstract]);s("graphical-abstract")
  } else {
    capture({front();main-content()})
    if named and (present("acknowledgements") or present("funding")){heading(numbering:none)[Acknowledgements];s("acknowledgements");if present("funding"){block([Funding: #s("funding")])}}
    declarations()
    section("supplementary-legends",[Supporting information legends]);section("permissions",[Permissions])
    refs()
    context{if query(<submission-art>).any(m=>m.value.kind==image) or present("figure-legends"){heading(numbering:none)[Figure legends]}}
    deferred(image,legends:true)
    s("figure-legends")
    deferred(table);deferred(image,art-only:true)
    if mode=="complete"{
      if present("appendix") or present("supplementary"){pagebreak(weak:true);counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0);set figure(numbering:"S1");show figure.where(kind:image):set figure(supplement:[Figure]);set math.equation(numbering:"(S1)");appendix();section("supplementary",[Supporting information])}
      if present("graphical-text") or present("graphical-abstract"){pagebreak(weak:true);section("graphical-text",[Graphical abstract text]);section("graphical-abstract",[Graphical abstract image])}
      if named and present("cover-letter"){pagebreak(weak:true);section("cover-letter",[Cover letter])}
      if present("abstract-translation"){pagebreak(weak:true);section("abstract-translation",[Translated abstract])}
    }else{
      if present("appendix") or present("supplementary"){block([Supporting information is submitted separately.])}
      if present("graphical-text") or present("graphical-abstract"){block([Graphical abstract is supplied separately.])}
      if present("abstract-translation"){block([Translated abstract is supplied separately for online publication.])}
      if named and present("cover-letter"){block([Cover letter is submitted separately.])}
    }
  }
}
