#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let present(k)=has(s(k))
  let mode=g("document_part",d:"manuscript")
  let named=not meta.is_blind and mode in ("manuscript","complete","title","cover")
  let revised=g("artwork_layout",d:"inline")=="separate"
  let people=if named{meta.authors}else{()}
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:top+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  let lead=15.6pt
  let paragraph-gap=15.6pt
  set par(first-line-indent:0.5in,leading:lead,spacing:paragraph-gap,justify:false)
  show quote.where(block:true):set block(above:15.6pt,below:15.6pt)
  show quote.where(block:true):set par(leading:lead,spacing:paragraph-gap,first-line-indent:0pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:paragraph-gap,below:paragraph-gap,sticky:true)
  show heading:set par(first-line-indent:0pt)
  show heading.where(level:2).or(heading.where(level:3),heading.where(level:4),heading.where(level:5)):set text(style:"italic",weight:"regular")
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:set par(first-line-indent:0pt,leading:lead,spacing:paragraph-gap)
  show figure:set block(above:10pt,below:10pt)
  set table(align:(x,y)=>if y==0{center+top}else if x==0{left+top}else{right+top},inset:4pt)
  show table:set text(size:12pt)
  show table.cell:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(leading:lead,spacing:paragraph-gap,first-line-indent:0pt)
  set footnote(numbering:"1")
  show footnote:f=>{
    counter("jfh-note").step()
    context{let n=counter("jfh-note").get().first();[#super(str(n))#metadata((n:n,body:f.body,loc:f.location()))<jfh-note>]}
  }
  set footnote.entry(separator:none,clearance:0pt,gap:0pt,indent:0pt)
  show footnote.entry:e=>context if not query(<jfh-note>).any(m=>m.value.loc==e.note.location()) and not query(<export-table-note>).any(m=>m.value.loc==e.note.location()) and not query(<submission-source-footnote>).any(m=>m.value==e.note.location()){e}
  let table-body(body,after:none)=context {
    let start=here()
    counter("export-table-note").update(0)
    {
      show footnote:f=>{
        counter("export-table-note").step()
        context{
          let n=counter("export-table-note").get().first()
          let marks=("†","‡","§","¶");let mark=marks.at(calc.rem(n - 1,marks.len())) * calc.ceil(n/marks.len())
          [#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<export-table-note>]
        }
      }
      body
    }
    if after!=none{after}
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
      table-body(p.body,after:if p.above{none}else{[ #v(6pt,weak:true)#p.captions ]})
      if p.note!=none{block(width:100%,above:4pt,p.note)}
    }else{oni-figure-layout(p)}
  })
  set math.equation(numbering:"(1)")
  let section(t,k)=if present(k){heading(numbering:none,t);s(k);parbreak()}
  let title(t:meta.title)=if has(t){block(width:100%,below:paragraph-gap,sticky:true,align(center,strong(t)))}
  let notice(en,zh,tw)=block(width:100%,above:6pt,below:6pt,text(style:"italic",if g("lang") in ("zh-TW","zh-HK","zh-Hant"){tw}else if meta.lang_code=="zh"{zh}else{en}))
  let refs()=if present("bibliography") or present("bib_manual"){
    heading(numbering:none)[References]
    if present("bibliography"){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:paragraph-gap,hanging-indent:.5in)}
    else{s("bib_manual")}
  }
  let identity()=if named{
    set par(first-line-indent:0pt)
    let aff(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
    let units=people.map(aff).flatten().dedup()
    let mark(a)=aff(a).map(u=>numbering("a",units.position(v=>v==u)+1)).join(",")
    if people.len()>0{block(width:100%,align(center,people.map(a=>[#strong(a.name)#if has(mark(a)){super(mark(a))} #if a.at("corresponding",default:false){super("*")}#if has(a.at("present_address",default:"")){footnote([Present address: #a.present_address])}]).join([, ])))}
    for (i,u) in units.enumerate(){block([#super(numbering("a",i+1)) #u])}
    for a in people{
      let details=("department","address","location","email","phone","fax","orcid","note").map(k=>a.at(k,default:"")).filter(has)
      if details.len()>0 or a.at("corresponding",default:false){
        block(width:100%,[#a.name#if a.at("corresponding",default:false){[ (Corresponding author)]}#for v in details{linebreak();v}])
      }
    }
    section("Contact details","contact-details")
    section("Present address","present-address")
  }
  let select(named-key,blind-key)=if named{s(named-key)}else{s(blind-key)}
  let abstract()={
    let parts=(("abstract-objective",[Objectives]),("abstract-methods",[Methods]),("abstract-results",[Results]),("abstract-conclusion",[Conclusions]))
    let reg=select("trial-registration","trial-registration-blind")
    if present("abstract") or parts.any(x=>present(x.first())) or has(reg){
      heading(numbering:none)[Abstract]
      if present("abstract"){s("abstract");parbreak()}
      for (k,label) in parts{if present(k){block(width:100%,[*#label:* #s(k)]);parbreak()}}
      if has(reg){block([*Clinical trial registration:* #reg]);parbreak()}
    }
    section("Translated abstract","abstract-translated")
    if meta.keywords_list.len()>0{block([Keywords: #meta.keywords_list.join(", ")])}
    section("Practitioner Points","practitioner-points")
  }
  let appendix()=if present("appendix"){
    let material=s("appendix")
    let pieces=material.at("children",default:(material,))
    let cuts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).depth==1)
    for i in range(calc.max(1,cuts.len())){
      pagebreak(weak:true)
      let letter=numbering("A",i+1)
      let start=if i==0{0}else{cuts.at(i)}
      let end=if cuts.len()>0{cuts.at(i+1,default:pieces.len())}else{pieces.len()}
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(math.equation).update(0)
      {
        set figure(numbering:n=>letter+"."+str(n))
        set math.equation(numbering:n=>[(#(letter+"."+str(n)))])
        show heading.where(level:1):h=>block(width:100%,sticky:true,strong([Appendix #letter#if has(h.body) and h.body!=[Appendix]{[. #h.body]}]))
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
  let actual-alt(original,title)=graphic-alt(original).map(v=>if has(v) and v!=number-text(title){v}else{none})
  let capture(body, source-only:false, tables:false, images:true, move:true)={
    show figure.where(kind:image):set figure(alt:"Figure")
    show figure.where(kind:table):set figure(alt:"Table")
    show figure:f=>context{
      if (f.kind==image and images) or (f.kind==table and tables){
        let p=oni-parts(f)
        let original=if p==none{f.body}else{p.body}
        let descriptions=actual-alt(original,if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title})
        let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
        pdf.artifact([#metadata((kind:f.kind,n:n,body:if p==none{f.body}else{p.body},title:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},footnotes:if p==none{[]}else{p.footnotes},supplement:f.supplement,alt:if descriptions.filter(has).len()>0{descriptions.filter(has).join("; ")}else{f.at("alt",default:none)},alt-values:descriptions))<submission-art>])
        if not source-only{
          if not move{f}
          else if f.kind==table{block(width:100%,above:6pt,below:6pt,align(center,[Table #n supplied separately.]))}
          else{block(width:100%,above:6pt,below:6pt,align(center,[Figure #n supplied separately.]))}
        }
      }else if not source-only{f}
    }
    if tables or source-only{
      show table:t=>{
        if tables{[#metadata((kind:table,n:none,body:t,title:none,translated:none,note:none,footnotes:[],supplement:[Table],alt:none,alt-values:()))<submission-art>]}
        if tables and not source-only{if move{block(width:100%,above:6pt,below:6pt,align(center,[Table supplied separately.]))}else{t}}
      }
      if source-only{
        set heading(outlined:false,bookmarked:false)
        show selector(text).or(raw,line,heading,ref,math.equation,list,enum,parbreak,pagebreak):none
        show quote:q=>q.body
        show footnote:f=>context{pdf.artifact([#metadata(f.location())<submission-source-footnote>])}
        pdf.artifact(body)
      }else{body}
    }else{body}
  }
  let deferred(kind, artwork:false, captions-only:false)=context{
    let rows=query(<submission-art>).map(m=>m.value).filter(r=>r.kind==kind)
    if captions-only and rows.len()>0{heading(numbering:none,if kind==image{[Figure captions]}else{[Table captions]})}
    for (i,r) in rows.enumerate(){
      if not captions-only and ((kind==table and i>0) or (artwork and i>0)){pagebreak(weak:true)}
      let caption=if r.n!=none{block(width:100%,above:6pt,below:5pt,sticky:kind==table,[#strong[#if kind==image{r.supplement}else{[Table]} #r.n.] #if r.title!=none{r.title}])}
      if captions-only{caption;if kind==image{block([Alt text: #if r.alt-values.filter(has).len()>0{r.alt-values.filter(has).join("; ")}else{[Not supplied.]}])}}else if kind==table{caption;table-body(r.body)}else if artwork{
        {
          set figure(supplement:r.supplement,numbering:_=>r.n,alt:if r.alt-values.filter(has).len()>0{r.alt-values.filter(has).join("; ")}else if has(r.title){number-text(r.title)}else{none})
          oni-figure(r.body,kind:image,caption:r.title)
        }
        block([Alt text: #if r.alt-values.filter(has).len()>0{r.alt-values.filter(has).join("; ")}else{[Not supplied.]}])
      }else{caption}
      if r.translated!=none{block(r.translated)}
      if r.note!=none{block(r.note)}
      if r.footnotes!=none{r.footnotes}
    }
  }
  let method-disclosures()={
    for (label,value) in (([Ethics approval],select("ethics","ethics-blind")),([Consent],select("consent","consent-blind")),([Permission],select("permission","permission-blind"))){
      if has(value){block(width:100%,[*#label:* #value]);parbreak()}
    }
  }
  let main-text()={
    let val=s("body")
    let pieces=if has(val){val.at("children",default:(val,))}else{()}
    let method=pieces.position(c=>c.func()==heading and c.depth==1 and "methods" in lower(number-text(c.body)))
    let any-methods=has(select("ethics","ethics-blind")) or has(select("consent","consent-blind")) or has(select("permission","permission-blind"))
    if method==none {if has(val){val};if any-methods{heading(numbering:none)[Methods];method-disclosures()}}
    else{pieces.slice(0,method+1).join();method-disclosures();pieces.slice(method+1).join()}
    s("figures");s("tables")
  }
  let notes()=context{
    let entries=query(selector(<jfh-note>).before(here()))
    if entries.len()>0{heading(numbering:none)[Footnotes];for m in entries{block(width:100%,[#m.value.n. #m.value.body])}}
  }
  let acknowledgments()=if named and (present("acknowledgements") or present("funding")){
    heading(numbering:none)[Acknowledgments]
    s("acknowledgements");parbreak()
    if present("funding"){s("funding");parbreak()}
  }
  let declarations()={
    if named{section("Author contributions (CRediT)","author-contributions")}
    if named{
      heading(numbering:none)[Conflicts of interest]
      if present("conflicts"){s("conflicts")}else if g("conflict_status")=="none"{[The authors declare no conflicts of interest.]};parbreak()
      section("Data accessibility statement","data-availability")
      section("AI disclosure statement","ai-declaration")
    }else{
      section("Conflicts of interest","conflicts-blind")
      section("Data accessibility statement","data-availability-blind")
      section("AI disclosure statement","ai-declaration-blind")
    }
  }
  let graphical()=if present("graphical-abstract"){
    show figure:f=>f.body
    align(center,s("graphical-abstract"))
  }
  if mode in ("figures","tables","legends"){
    title(t:if mode=="tables"{[Tables]}else{[Figures]})
    capture(main-text(),source-only:true,tables:mode=="tables",images:mode!="tables")
    deferred(if mode=="tables"{table}else{image},artwork:mode=="figures",captions-only:mode=="legends")
    if mode!="tables"{section("Additional figure legends","figure-legends")}
  }else if mode=="title"{
    title();identity();notes()
  }else if mode=="cover"{
    title();if named{identity();section("Cover letter","cover-letter")};notes()
  }else if mode=="appendix"{title();appendix();notes();refs()}
  else if mode=="supplement"{title(t:[Supplementary material]);s("supplement");notes();refs()}
  else if mode=="graphical-abstract"{title(t:[Graphical abstract]);graphical()}
  else{
    title();identity();acknowledgments();abstract()
    capture(main-text(),tables:revised and mode!="complete",images:true,move:revised and mode!="complete")
    declarations();refs()
    deferred(image,captions-only:true)
    section("Additional figure legends","figure-legends")
    section("Table captions","table-legends")
    if mode=="complete"{
      appendix();section("Supporting information","supplement")
      if present("graphical-abstract"){pagebreak(weak:true);title(t:[Graphical abstract]);graphical()}
      if named{section("Cover letter","cover-letter")}
    }else{
      if present("appendix"){notice("Appendices are supplied separately.","附录另交。","附錄另交。")}
      if present("supplement"){notice("Supporting information is supplied separately.","补充材料另交。","補充資料另交。")}
      if present("graphical-abstract"){notice("Graphical abstract is supplied separately.","图形摘要另交。","圖形摘要另交。")}
      if named and present("cover-letter"){notice("Cover letter is supplied separately.","投稿信另交。","投稿信另交。")}
    }
    notes()
  }
}