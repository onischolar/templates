#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let s(k)=slots.at(if meta.is_blind and k in ("competing-interests","data-availability","ai-declaration","ethics-statement","consent-statement"){k+"-blind"}else{k},default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let present(k)=has(s(k))
  let mode=g("document_part",d:"main")
  let review=g("article_type",d:"research")=="review"
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let lead=4pt
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25.4mm,numbering:"1",number-align:bottom+center)
  set text(font:latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,first-line-indent:0pt,justify:false)
  show selector(figure).or(table,raw,footnote.entry):set par.line(numbering:none)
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
    if has(meta.title){title(t:[#meta.title#if present("abbreviations"){footnote([Abbreviations: #s("abbreviations")])}])}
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
    if not has(meta.title) and present("abbreviations"){[Abbreviations#footnote(s("abbreviations"))];parbreak()}
    if not title-only{
      section("abstract",[Abstract])
      if not review or present("impact-statement"){heading(numbering:none)[Impact statement];s("impact-statement");parbreak()}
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
  let appendix()=if has(s("appendix")){
    let material=s("appendix")
    let pieces=material.at("children",default:(material,))
    let cuts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).depth==1)
    for i in range(calc.max(1,cuts.len())){
      pagebreak(weak:true)
      let letter=numbering("A",i+1)
      let start=if i==0{0}else{cuts.at(i)}
      let end=if cuts.len()>0{cuts.at(i+1,default:pieces.len())}else{pieces.len()}
      counter(figure.where(kind:table)).update(0);counter(figure.where(kind:image)).update(0)
      counter(math.equation).update(0)
      counter(heading).update((i,0))
      {
        set figure(numbering:"S1")
        set math.equation(numbering:"(S1)")
        set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")})
        show heading.where(level:1):h=>block(width:100%,above:lead+8pt,below:lead,sticky:true,strong([Appendix #letter#if has(h.body) and h.body!=[Appendix]{[. #h.body]}]))
        if cuts.len()==0{heading[Appendix]}
        pieces.slice(start,end).join()
      }
    }
  }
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
        if not source-only{block(width:100%,above:3pt,below:3pt,align(center,[#f.supplement #n appears after the references.]))}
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
      if kind==table {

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
  let body-content()={
    let fields=(("introduction","Introduction"),("results","Results"),("discussion","Discussion"),("methods","Materials and methods"))
    let body=s("body")
    let nodes=if has(body){body.fields().at("children",default:(body,))}else{()}
    let key(h)=if h.func()==heading and h.depth==1{
      let t=lower(number-text(h.body))
      if t in ("materials and methods","materials & methods","methods","experimental methods"){("methods",)}
      else if t in ("results and discussion","results & discussion"){("results","discussion")}
      else if t in fields.map(x=>x.first()){(t,)}else{()}
    }else{()}
    let seen=nodes.map(key).flatten()
    for pair in fields.slice(0,1){if pair.first() not in seen{section(..pair)}}
    let done=()
    for n in nodes{
      n
      for k in key(n).filter(k=>k not in done){
        if present(k){parbreak();s(k);parbreak()}
        done.push(k)
      }
    }
    for pair in fields.slice(1){if pair.first() not in seen{section(..pair)}}
  }
  let main-content()={body-content();s("tables");s("figures")}
  let declarations()={
    if named{if not review or present("author-contributions"){heading(numbering:none)[CRediT authorship contribution statement];s("author-contributions");parbreak()}}
    if present("competing-interests"){section("competing-interests",[Declaration of competing interest])}
    else if named{heading(numbering:none)[Declaration of competing interest];if g("no_competing_interests",d:false){[The authors declare no competing interests.]}}
    section("data-availability",[Data availability statement])
    section("ethics-statement",[Ethics approval])
    section("consent-statement",[Informed consent])
    section("ai-declaration",[Declaration of generative AI and AI-assisted technologies in the manuscript preparation process])
    if named{
      if present("acknowledgements") or present("funding"){
        heading(numbering:none)[Acknowledgements]
        if present("acknowledgements"){s("acknowledgements");parbreak()}
        if present("funding"){block([Funding: #s("funding")])}
      }
    }
  }
  if mode in ("figures","tables","captions"){
    set footnote.entry(separator:none)
    capture({s("abstract");s("impact-statement");main-content()},source-only:true)
    deferred(if mode=="tables"{table}else{image},legends:mode=="captions")
    if mode=="captions"{section("figure-legends",[Figure captions])}
  }
  else if mode=="supplement"{set figure(numbering:"S1");appendix();section("supplementary",[Supporting information]);refs()}
  else if mode=="title-page"{front(title-only:true);if named{declarations()}}
  else{
    capture({front();main-content()})
    declarations()
    refs()
    if not review{deferred(table)}
    context{if query(<submission-art>).any(m=>m.value.kind==image) or present("figure-legends"){heading(numbering:none)[Figure legends]}}
    deferred(image,legends:true)
    section("figure-legends",[Additional figure captions])
    deferred(image,art-only:true)
    if review{deferred(table)}
    if mode=="complete"{appendix()}else if present("appendix"){[Appendix is supplied separately as supporting information.]}
    if mode=="complete"{
      if present("supplementary"){pagebreak(weak:true);section("supplementary",[Supplementary material])}
    }else{
      if present("supplementary"){block([Supplementary material is submitted separately.])}
    }
  }
}
