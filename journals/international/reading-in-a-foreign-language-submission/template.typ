#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let present(k)=has(s(k))
  let mode=g("document_part",d:"manuscript")
  let named=not meta.is_blind and mode in ("manuscript","complete","cover","title")
  let people=if named{meta.authors}else{()}
  set document(title:if mode=="supplement"{[Supplementary Material]}else{meta.title},author:people.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:top+right)
  set text(font:latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  let lead=15.6pt
  let paragraph-gap=15.6pt
  set par(first-line-indent:.5in,leading:lead,spacing:paragraph-gap,justify:false)
  show quote.where(block:true):set block(above:lead,below:lead)
  show quote.where(block:true):set par(leading:lead,spacing:paragraph-gap,first-line-indent:0pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:lead*2,below:lead,sticky:true)
  show heading:set par(first-line-indent:0pt)
  show heading.where(level:1):set align(center)
  show heading.where(level:2):set text(size:12pt,style:"normal",weight:"bold")
  show heading.where(level:3):set text(size:12pt,style:"italic",weight:"bold")
  show heading.where(level:4):set text(style:"normal",weight:"bold")
  show heading.where(level:5):set text(style:"italic",weight:"bold")
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:it=>block(width:100%,sticky:true,align(left,{set par(first-line-indent:0pt,leading:lead,spacing:paragraph-gap);if it.numbering!=none{strong([#it.supplement #context it.counter.display(it.numbering)]);linebreak()};emph(it.body)}))
  show figure:set block(above:10pt,below:10pt)
  set table(align:left+top,inset:4pt,stroke:(_,y)=>(top:if y==0{.5pt},bottom:if y==0{.5pt}))
  show table:set text(size:12pt)
  show table.cell:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(leading:4.2pt,spacing:4.2pt,first-line-indent:0pt)
  set footnote(numbering:"1")
  show footnote.entry:e=>context{if mode in ("figures","tables") or query(<export-table-note>).any(m=>m.value.loc==e.note.location()){none}else{e}}
  let table-body(body,after:none)=context {
    let start=here()
    counter("export-table-note").update(0)
    {
      show footnote:f=>{
        counter("export-table-note").step()
        context{
          let n=counter("export-table-note").get().first()
          let mark=numbering("a",n)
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
  let title(t:meta.title)=if has(t){block(width:100%,below:paragraph-gap,sticky:true,align(center,strong(text(size:12pt,t))))}
  let notice(t)=block(width:100%,above:6pt,below:6pt,text(style:"italic",t))
  let refs()={
    if present("bibliography") or present("bib_manual"){
      pagebreak(weak:true)
      heading(numbering:none,[References])
      if present("bibliography"){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:paragraph-gap,hanging-indent:.5in)}
      else{s("bib_manual")}
    }
  }
  let identity()=if named{
    set par(first-line-indent:0pt)
    let aff(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
    let units=people.map(aff).flatten().dedup()
    let mark(a)=aff(a).map(u=>str(units.position(v=>v==u)+1)).join(",")
    let moved=people.filter(a=>has(a.at("present_address",default:"")))
    if people.len()>0{block(width:100%,align(left,people.map(a=>[#strong(a.name)#if has(mark(a)){super(mark(a))}#if a.at("corresponding",default:false){super("*")}#if a.at("equal_contribution",default:false){super("†")}#if a in moved{footnote([Present address: #a.present_address])}]).join([, ])))}
    for (i,u) in units.enumerate(){block([#super(str(i+1)) #u])}
    for a in people{
      let details=("degree","highest_degree","department","address","location","email","phone","fax","orcid","note").map(k=>a.at(k,default:"")).filter(has)
      if details.len()>0 or a.at("corresponding",default:false){
        block(width:100%,[#a.name#if a.at("corresponding",default:false){[ (Corresponding author)]}#for v in details{linebreak();v}])
      }
    }
    if people.any(a=>a.at("equal_contribution",default:false)){block([† These authors contributed equally to this work.])}
    section("Contact details","contact-details")
    section("Present address","present-address")
    section("Author biographies","biography")
  }
  let abstract()={
    if present("abstract"){heading(numbering:none)[Abstract];block(width:100%,{set par(first-line-indent:0pt);s("abstract")})}
    if meta.keywords_list.len()>0{block([#emph[Keywords:] #meta.keywords_list.join(", ")])}
  }
  let appendix()=if present("appendix"){section("Appendix","appendix")}
  let appendices-here()=if present("appendix"){pagebreak(weak:true);appendix()}
  let run-in(body)={
    let pending=none
    let marks=()
    let flush(node,markers)={
      block(width:100%,height:0pt,above:15.6pt,below:0pt,sticky:true,{show heading:_=>[];node})
      for marker in markers{marker}
      if node.depth in (4,5){h(.5in)}
      text(weight:"bold",style:if node.depth==5{"italic"}else{"normal"},node.body+[. ])
    }
    for part in body.at("children",default:(body,)){
      if part.func()==heading{
        if pending!=none{flush(pending,marks);parbreak();pending=none;marks=()}
        if part.depth in (4,5){pending=part}else{part}
      }else if pending!=none and part.func() in (parbreak,[ ].func()){}
      else if pending!=none and part.func() in ((context none).func(),metadata){marks.push(part)}
      else{if pending!=none{flush(pending,marks);pending=none;marks=()};part}
    }
    if pending!=none{flush(pending,marks)}
  }
  let ai()=section("Declaration of AI Use in the Writing Process",if meta.is_blind{"ai-declaration-blind"}else{"ai-declaration"})
  let statements()={
    if named{
      section("Acknowledgments","acknowledgements")
      section("Funding","funding")
      section("Author contributions","author-contributions")
      section("Author note","author-note")
      section("Conflicts of interest","conflicts")
      section("Ethics statement","ethics")
      section("Consent","consent")
      section("Data availability","data-availability")
    }else{section("Ethics statement","ethics-blind")}
  }
  let cover()=if named{
    section("Cover letter","cover-letter")
    section("Publication status","publication-status")
    section("Declaration of AI Use in the Writing Process","ai-declaration")
  }
  if mode=="cover"{title(t:[Cover letter]);title();if named{identity();cover()}}
  else if mode=="title"{title();if named{identity()}}
  else{
    title()
    if named{identity()}
    if has(g("word_count")){block([Word count: #g("word_count")])}
    pagebreak(weak:true)
    abstract()
    pagebreak(weak:true)
    title()
    if present("body"){run-in(s("body"))}
    s("tables");s("figures")
    section("Abbreviations","abbreviations")
    statements()
    ai()
    refs()
    appendices-here()
    section("Supporting information","supplement")
    section("Figure captions","figure-legends")
    section("Table captions","table-legends")
    if mode=="complete" and named{section("Cover letter","cover-letter");section("Publication status","publication-status")}
    else if named and (present("cover-letter") or present("publication-status")){notice([A cover letter is supplied separately.])}
  }
}

