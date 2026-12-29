#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let s(k)=slots.at(if meta.is_blind and k in ("competing-interests","data-availability","ai-declaration"){k+"-blind"}else{k},default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let present(k)=has(s(k))
  let mode=g("document_part",d:"main")
  let separate-art=g("artwork_placement",d:"separate")=="separate" and mode=="main"
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let lead=4pt
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25.4mm,numbering:"1",number-align:bottom+center)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,first-line-indent:0pt,justify:false)
  show selector(figure).or(table,raw,footnote.entry):set par.line(numbering:none)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:lead+8pt,below:lead,sticky:true)
  show heading:set par(first-line-indent:0pt)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(style:"italic",weight:"regular")
  show heading.where(level:4).or(heading.where(level:5),heading.where(level:6)):set heading(numbering:none)
  show heading.where(level:4).or(heading.where(level:5),heading.where(level:6)):set text(size:11pt,weight:"regular",style:"italic")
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
  let title(t:meta.title)=if has(t){block(width:100%,below:lead,sticky:true,text(weight:"regular",size:18pt,t))}
  let section(k,label)=if present(k){heading(numbering:none,label);s(k);parbreak()}
  let units(a)=a.at("affiliation_list",default:()).filter(u=>has(u.name))
  let orgs=authors.map(units).flatten().dedup(key:u=>u.name)
  let marks(a)=units(a).map(u=>numbering("a",orgs.position(x=>x.name==u.name)+1)).join(",")
  let front(title-only:false)={
    if has(meta.title){title(t:[#meta.title#if present("abbreviations"){footnote([Abbreviations: #s("abbreviations")])}])}
    if title-only{
      if has(g("title_zh")){block(width:100%,text(size:14pt,font:zh-serif,g("title_zh")))}
      if has(g("running_title")){block([Running title: #g("running_title")])}
    }
    if named and authors.len()>0{
      block(width:100%,authors.map(a=>[#a.name#if has(marks(a)){super(marks(a))}#if a.at("corresponding",default:false){super("*")}#if has(a.at("note",default:"")){footnote(a.note)}#if has(a.at("present_address",default:"")){footnote([Present address: #a.present_address])}]).join(", "))
      for (idx,u) in orgs.enumerate(){block(width:100%,[#super(numbering("a",idx+1)) #emph(u.name)])}
      for a in authors{
        if has(a.at("address",default:"")) and not units(a).any(u=>u.name==a.address){block([#a.name: #a.address])}
        if has(a.at("email",default:"")) or a.at("corresponding",default:false){block([#if a.at("corresponding",default:false){[Corresponding author: ]}#a.name#if has(a.at("email",default:"")){[, #a.email]}])}
        if has(a.at("orcid",default:"")){block([#a.name: #a.orcid])}
      }
      if has(g("correspondence")){block(g("correspondence"))}
      section("contact-details",[Correspondence])
    }
    if not has(meta.title) and present("abbreviations"){[Abbreviations#footnote(s("abbreviations"))];parbreak()}
    if title-only{
      for (label,key) in (([Manuscript pages],"manuscript_pages"),([Figures],"figure_count"),([Colour figures],"color_figure_count"),([Black-and-white figures],"bw_figure_count"),([Tables],"table_count")){if has(g(key)){block([#label: #g(key)])}}
    }else{section("abstract",[Abstract]);if meta.keywords_list.len()>0{block([*Keywords:* #meta.keywords_list.sorted(key:k=>lower(k)).join("; ")])}}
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
        set figure(numbering:n=>letter+"."+str(n))
        set math.equation(numbering:n=>[(#(letter+"."+str(n)))])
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
      if f.kind==image or (source-only and f.kind==table){
        let p=oni-parts(f)
        let original=if p==none{f.body}else{p.body}
        let title=if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title}
        let descriptions=graphic-alt(original).filter(a=>has(a) and a!=number-text(title))
        let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
        pdf.artifact([#metadata((kind:f.kind,n:n,body:original,title:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},footnotes:if p==none{none}else{p.footnotes},supplement:f.supplement,alt:if descriptions.len()>0{descriptions.join("; ")}else{f.at("alt",default:none)}))<submission-art>])
        if not source-only{block(width:100%,above:3pt,below:3pt,align(center,[#f.supplement #n is submitted separately.]))}
      }else if not source-only{f}
    }
    show table:t=>if not source-only{t}else{pdf.artifact([
      #metadata((kind:table,n:none,body:t,title:none,translated:none,note:none,footnotes:none,supplement:[Table],alt:none))<submission-art>
      #if not source-only{block(width:100%,above:6pt,below:6pt,align(center,[Table is submitted separately.]))}
    ])}
    if source-only{
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect,pagebreak):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<source-note>])}
      pdf.artifact(body)
    }else{body}
  }
  let deferred(kind,legends:false)=context{
    for (idx,r) in query(<submission-art>).map(m=>m.value).filter(r=>r.kind==kind).enumerate(){
      if not legends and (idx>0 or mode in ("main","complete")){pagebreak(weak:true)}
      if kind==table and legends{if r.n!=none{block(width:100%,above:6pt,below:6pt,[#strong[#r.supplement #r.n.] #r.title])}}
      else if kind==table {
        if r.n!=none{block(width:100%,above:6pt,below:5pt,sticky:true,[#strong[#r.supplement #r.n.] #r.title])}
        table-body(r.body)
      }else if legends{block(width:100%,above:6pt,below:6pt,[#strong[#r.supplement #r.n.] #r.title])}
      else{
        set figure(supplement:r.supplement,numbering:if r.n==none{none}else{_=>r.n},alt:if has(r.alt){r.alt}else{"Figure "+str(r.n)})
        oni-figure(r.body,kind:image,caption:r.title)
      }
      if r.translated!=none{block(r.translated)}
      if r.note!=none{block(r.note)}
      if r.footnotes!=none{r.footnotes}
    }
  }
  let main-content()={s("body");s("tables");s("figures")}
  let declarations()={
    if named{section("author-contributions",[CRediT authorship contribution statement])}
    if mode=="complete" and named{section("competing-interests",[Declaration of competing interest])}
    section("data-availability",[Data availability statement])
    section("ai-declaration",[Declaration of generative AI and AI-assisted technologies in the manuscript preparation process])
    if named and mode!="complete"{section("funding",[Funding])}
    if named and mode=="complete"{
      if present("acknowledgements") or present("funding"){
        heading(numbering:none)[Acknowledgements]
        if present("acknowledgements"){s("acknowledgements");parbreak()}
        if present("funding"){block([Funding: #s("funding")])}
      }
    }
  }
  if mode in ("figures","tables","captions"){
    set footnote.entry(separator:none)
    capture({s("abstract");main-content();appendix()},source-only:true)
    deferred(if mode=="tables"{table}else{image},legends:mode=="captions")
    if mode=="captions"{section("figure-legends",[Figure captions])}
  }
  else if mode=="declaration"{if named{title(t:[Declaration of competing interest]);if present("competing-interests"){s("competing-interests")}else if g("no_competing_interests",d:false){[The authors declare no known competing financial interests or personal relationships that could have appeared to influence the work reported in this paper.]}}}
  else if mode=="highlights"{section("highlights",[Highlights])}
  else if mode=="supplement"{section("supplementary",[Supplementary material]);refs()}
  else if mode=="title-page"{front(title-only:true);if named{section("acknowledgements",[Acknowledgements]);section("funding",[Funding]);section("competing-interests",[Declaration of competing interest]);if not present("competing-interests") and g("no_competing_interests",d:false){block([The authors declare no competing interests.])}}}
  else{
    if separate-art{capture({front();main-content();appendix()})}else{front();main-content();appendix()}
    declarations()
    refs()
    if separate-art{context{if query(<submission-art>).any(m=>m.value.kind==image){heading(numbering:none)[Figure captions]}};deferred(image,legends:true)}
    section("figure-legends",[Additional figure captions])
    if mode=="complete"{
      if present("highlights"){pagebreak(weak:true);section("highlights",[Highlights])}
      if present("supplementary"){pagebreak(weak:true);section("supplementary",[Supplementary material])}
    }else{
      if present("highlights"){block([Highlights are submitted separately.])}
      if present("supplementary"){block([Supplementary material is submitted separately.])}
      if named and (present("competing-interests") or g("no_competing_interests",d:false)){block([Declaration of competing interest is submitted separately.])}
    }
  }
}
