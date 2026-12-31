#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let present(k)=has(s(k))
  let mode=g("document_part",d:"manuscript")
  let endnote=false
  let named=not meta.is_blind and mode in ("manuscript","complete","title","cover")
  let people=if named{meta.authors}else{()}
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:if mode=="title"{(left:18mm,right:18mm,top:16mm,bottom:16mm)}else{(left:20mm,right:25mm,top:25mm,bottom:25mm)},header:context{set text(size:12pt);grid(columns:(1fr,auto),gutter:12pt,[],str(counter(page).get().first()))},footer:none)
  set text(font:("Times New Roman",)+latin-serif,size:if mode=="title"{10pt}else{11pt},lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  let lead=if mode=="title"{2pt}else{1.65pt}
  let paragraph-gap=4pt
  set par(first-line-indent:(amount:5mm,all:true),leading:lead,spacing:paragraph-gap,justify:mode!="title")
  show quote.where(block:true):set block(above:lead,below:lead)
  show quote.where(block:true):set par(leading:lead,spacing:paragraph-gap,first-line-indent:0pt)
  set heading(numbering:"1.1")
  show heading:set text(size:if mode=="title"{14pt}else{11pt},weight:"bold")
  show heading:set block(width:100%,above:lead*2,below:lead,sticky:true)
  show heading:set par(first-line-indent:0pt)
  show heading.where(level:1):set align(left)
  show heading.where(level:2):set text(size:11pt,style:"italic",weight:"regular")
  show heading.where(level:3):set text(size:11pt,style:"italic",weight:"regular")
  show heading.where(level:4):h=>strong([#h.body. ])
  show heading.where(level:5):h=>strong(emph([#h.body. ]))
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:set text(size:10pt)
  show figure.caption:set align(center)
  set figure.caption(separator:[. ])
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure:set block(above:10pt,below:10pt)
  set table(align:left+top,inset:4pt,stroke:(_,y)=>(top:if y==0{.5pt},bottom:if y==0{.5pt}))
  show table:set text(size:10pt)
  show table.cell:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(leading:lead,spacing:paragraph-gap,first-line-indent:0pt)
  set footnote.entry(separator:none,clearance:0pt,gap:0pt) if endnote
  set footnote(numbering:"1")
  show footnote.entry:e=>context{if endnote or mode in ("artwork","figures","tables","captions") or query(<export-table-note>).any(m=>m.value==e.note.location()){none}else{e}}
  show footnote:f=>if endnote{counter("ep-note").step();context{let n=counter("ep-note").get().first();[#super(str(n))#metadata((n:n,body:f.body))<ep-note>]}}else{f}
  let notes()=context{
    let entries=query(<ep-note>).map(m=>m.value)
    if endnote and entries.len()>0{pagebreak(weak:true);heading(numbering:none)[Notes];for e in entries{block(width:100%,[#e.n. #e.body])}}
  }
  let find-notes(c)={
    if c==none{return ()}
    if c.func()==footnote{return (c,)}
    let children=c.at("children",default:())
    if c.has("body"){children.push(c.body)}
    children.map(find-notes).flatten()
  }
  let note-mark(n)=numbering("a",n)
  let table-body(body,after:none)={
    let entries=find-notes(body)
    counter("export-table-note").update(0)
    {
      show footnote:f=>{
        counter("export-table-note").step()
        context [#metadata(f.location())<export-table-note>#super(note-mark(counter("export-table-note").get().first()))]
      }
      body
    }
    if after!=none{after}
    for (i,f) in entries.enumerate(){block(width:100%,above:4pt,[#super(note-mark(i+1)) #f.body])}
  }
  let graphic-alt(c)={
    if c==none{return ()}
    if c.func()==image{return (c.at("alt",default:none),)}
    let children=c.at("children",default:())
    if c.has("body"){children.push(c.body)}
    children.map(graphic-alt).flatten()
  }
  let actual-alt(original,title)=graphic-alt(original).map(v=>if has(v) and v!=number-text(title){v}else{none})
  show: oni-figures.with(layout:p=>{
    if p.kind==table{
      p.words
      if p.above{p.captions;v(6pt,weak:true)}
      table-body(p.body,after:if p.above{none}else{[ #v(6pt,weak:true)#p.captions ]})
      if p.note!=none{block(width:100%,above:4pt,p.note)}
    }else{oni-figure-layout(p);if p.kind==image and mode=="complete"{let a=actual-alt(p.body,p.title).filter(has).dedup();if a.len()>0{block([Alt text: #a.join("; ")])}}}
  })
  set math.equation(numbering:"(1)")
  let section(t,k)=if present(k){heading(numbering:none,t);s(k);parbreak()}
  let title(t:meta.title)=if has(t){block(width:100%,below:paragraph-gap,sticky:true,align(left,text(size:14pt,t)))}
  let notice(t)=block(width:100%,above:6pt,below:6pt,text(style:"italic",t))
  let refs()={
    if present("bibliography") or present("bib_manual"){
      pagebreak(weak:true)
      heading(numbering:none,[References])
      if present("bibliography"){render-bib(s("bibliography"),size:10pt,leading:lead,entry-spacing:4pt,hanging-indent:5mm)}
      else{s("bib_manual")}
    }
  }
  let identity()=if named{
    set par(first-line-indent:0pt)
    let aff(a)=a.at("affiliation_list",default:()).map(u=>u.at("name",default:"")).filter(has).dedup()
    for a in people{
      block(a.name)
      let details=("position","department","location").map(k=>a.at(k,default:"")).filter(has)+aff(a)
      if details.len()>0{block([#a.name: #details.join("; ")])}
      for k in ("address","phone","email","orcid","present_address","note"){let v=a.at(k,default:"");if has(v){block(v)}}
      if a.at("corresponding",default:false){block([Corresponding author: #a.name])}
    }
    if has(g("word_count")){block([Word count: #g("word_count")])}
    section("Author positions","author-positions")
    section("Contact details","contact-details")
    section("Present address","present-address")
    section("Author biographies","biography")
  }
  let abstract()={
    heading(numbering:none)[Abstract]
    for (t,key) in (("Problem and aim","abstract-problem"),("Approach","abstract-approach"),(if g("article_type")=="review"{"Synthesis"}else if g("article_type")=="conceptual"{"Main argument"}else{"Findings"},"abstract-findings"),("Conclusions","abstract-conclusions")){
      block(width:100%,above:6pt,below:6pt,[*#t:* #s(key)])
    }
    if present("abstract"){s("abstract");parbreak()}
    block(width:100%,above:6pt,below:12pt,[*Key words:* #meta.keywords_list.join("; ")])
    heading(numbering:none)[Contribution and implications for informatics education]
    list([*Knowledge contribution:* #s("knowledge-contribution")],[*Educational and community value:* #s("educational-value")],[*Implications for CS education:* #s("implications")])
    if present("conditions-limits"){list([*Conditions and limits:* #s("conditions-limits")])}
    if present("additional-contribution"){s("additional-contribution")}
  }
  let appendix()=if present("appendix"){
    counter(heading).update(0)
    set heading(numbering:(..n)=>if n.pos().len()==1{[Appendix #numbering("A",n.pos().first()).]}else{numbering("A.1",..n.pos())})
    let x=s("appendix")
    if not x.at("children",default:(x,)).any(c=>c.func()==heading and c.depth==1){heading[]}
    x
  }

  let body-flow(x)=if has(x){oni-run-in-headings(x,levels:(4,5))}
  let main-text()={body-flow(s("body"));s("figures");s("tables");appendix()}
  let statements()=if named{
    heading(numbering:none)[4. Author statements]
    for (t,keys) in (("4.1 Funding statement and acknowledgements",("funding","acknowledgements")),("4.2 Conflict of interest statement",("conflicts",)),("4.3 Ethics approval / exemption statement",("ethics",)),("4.4 Consent/assent and voluntariness safeguards",("consent-participate",)),("4.5 Privacy/data-protection safeguards",("privacy-protection",)),("4.6 Data/materials/code availability statement",("data-availability",)),("4.7 Generative AI / AI-assisted tools disclosure",("ai-declaration",)),("4.8 Author contributions / contributorship statement",("author-contributions",))){
      heading(level:2,numbering:none,t)
      for key in keys{if present(key){s(key);parbreak()}}
    }
    section("Author note","author-note")
  }
  let title-page()={
    heading(numbering:none)[INFEDU title page]
    heading(numbering:none)[1. Submission details]
    title()
    block([Manuscript type: #if g("article_type")=="review"{[Review]}else if g("article_type")=="conceptual"{[Conceptual/theoretical]}else{[Research]}])
    heading(numbering:none)[2. Author identification and contact details]
    identity()
    heading(numbering:none)[3. Corresponding author details]
    if named{for a in people.filter(a=>a.at("corresponding",default:false)){block([#a.name #a.at("email",default:"")])}}
    statements()
    heading(numbering:none)[5. Author declaration]
    if named{s("author-declaration")}
    heading(numbering:none)[6. Anonymised manuscript checklist]
    if named{s("anonymisation-check")}
    if named{section("7. Optional cover-letter note","cover-note")}
  }
  if mode=="title"{title-page()}
  else if mode=="supplement"{title(t:[Supplementary material]);s("supplement")}
  else if mode=="cover"{title();if named{identity();section("Cover letter","cover-letter")}}
  else{
    if named and mode=="complete"{title-page();pagebreak(weak:true)}
    title()
    if named and mode!="complete"{identity()}
    abstract()
    body-flow(s("body"));s("figures");s("tables")
    section("Abbreviations","abbreviations")
    if named and mode!="complete"{statements();section("Author declaration","author-declaration");section("Anonymised manuscript checklist","anonymisation-check");section("Cover-letter note","cover-note")}
    else if not named{
      for (t,key) in (("Conflict of interest","conflicts-blind"),("Ethics statement","ethics-blind"),("Data availability","data-availability-blind"),("AI disclosure","ai-declaration-blind")){section(t,key)}
    }
    refs()
    appendix()
    section("Figure captions","figure-legends")
    section("Table captions","table-legends")
    if mode=="complete"{section("Supplementary material","supplement");if named{section("Cover letter","cover-letter")}}
    else{
      if present("supplement"){notice([Supplementary material is supplied separately.])}
      if named and present("cover-letter"){notice([Cover letter is supplied separately.])}
    }
  }
}
