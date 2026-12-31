#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let present(k)=has(s(k))
  let mode=g("document_part",d:"manuscript")
  let named=not meta.is_blind and mode in ("manuscript","complete","cover")
  let people=if named{meta.authors}else{()}
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:if mode in ("cover","supplement"){25mm}else{(left:35.5pt,right:35.5pt,top:73pt,bottom:53pt)},header:context{if counter(page).get().first()>1{set text(size:8pt);grid(columns:(1fr,auto),[Societies],str(counter(page).get().first()));line(length:100%,stroke:.4pt)}},footer:none)
  set text(font:latin-serif,size:if mode in ("cover","supplement"){12pt}else{10pt},lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  let lead=8.8pt
  let paragraph-gap=8.8pt
  set par(first-line-indent:(amount:21pt,all:true),leading:lead,spacing:paragraph-gap,justify:true)
  show quote.where(block:true):set block(above:lead,below:lead)
  show quote.where(block:true):set par(leading:lead,spacing:paragraph-gap,first-line-indent:0pt)
  set heading(numbering:none)
  show heading:set text(size:10pt,weight:"bold")
  show heading:set block(width:100%,above:lead*2,below:lead,sticky:true)
  show heading:set par(first-line-indent:0pt)
  show heading.where(level:1):set text(size:12pt)
  show heading.where(level:2):set text(size:10pt,style:"italic",weight:"regular")
  show heading.where(level:3):set text(size:10pt,style:"italic",weight:"regular")
  show heading.where(level:4):h=>strong([#h.body. ])
  show heading.where(level:5):h=>strong(emph([#h.body. ]))
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:it=>block(width:100%,sticky:true,align(left,{set text(size:9pt);set par(first-line-indent:0pt,leading:4pt,spacing:4pt);if it.numbering!=none{strong([#it.supplement #context it.counter.display(it.numbering). ])};it.body}))
  show figure:set block(above:10pt,below:10pt)
  set table(align:left+top,inset:4pt,stroke:(_,y)=>(top:if y==0{.5pt},bottom:if y==0{.5pt}))
  show table:set text(size:9pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show footnote.entry:set text(size:8pt)
  show footnote.entry:set par(leading:4pt,spacing:4pt,first-line-indent:0pt)
  set footnote(numbering:"1")
  show footnote.entry:e=>context{if query(<export-table-note>).any(m=>m.value.loc==e.note.location()){none}else{e}}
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
  let title(t:meta.title)=if has(t){block(width:100%,below:paragraph-gap,sticky:true,strong(text(size:18pt,t)))}
  let notice(t)=block(width:100%,above:6pt,below:6pt,text(style:"italic",t))
  let refs()={
    if present("bibliography") or present("bib_manual"){
      heading(numbering:none,[References])
      if present("bibliography"){render-bib(s("bibliography"),size:9pt,leading:4pt,entry-spacing:4pt,hanging-indent:13pt)}
      else{s("bib_manual")}
    }
  }
  let identity()=if named{
    set par(first-line-indent:0pt)
    let aff(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
    let units=people.map(aff).flatten().dedup()
    let mark(a)=aff(a).map(u=>str(units.position(v=>v==u)+1)).join(",")
    if people.len()>0{block(width:100%,align(left,people.map(a=>[#strong(a.name)#if has(mark(a)){super(mark(a))}#if a.at("corresponding",default:false){super("*")}#if a.at("equal_contribution",default:false){super("†")}]).join([, ])))}
    for (i,u) in units.enumerate(){block([#super(str(i+1)) #u])}
    for a in people{
      let details=("department","address","location","email","phone","fax","orcid","present_address","note").map(k=>a.at(k,default:"")).filter(has)
      if details.len()>0 or a.at("corresponding",default:false){
        block(width:100%,[#a.name#if a.at("corresponding",default:false){[ (Corresponding author)]}#for v in details{linebreak();v}])
      }
    }
    if people.any(a=>a.at("equal_contribution",default:false)){block([† These authors contributed equally to this work.])}
    section("Contact details","contact-details")
    section("Present address","present-address")
  }
  let abstract()={
    if present("abstract"){heading(numbering:none)[Abstract];block(width:100%,{set par(first-line-indent:0pt);s("abstract")})}
    if meta.keywords_list.len()>0{block([#emph[Keywords:] #meta.keywords_list.join("; ")])}
  }
  let appendix()=if present("appendix"){section("Appendix","appendix")}
  let statement(t,k,required:false)=if present(k) or required{block(width:100%,{set par(first-line-indent:0pt);strong([#t:]);[ ];if present(k){s(k)}})}
  let identity-declarations(required:false)={
    let pairs=(("Author Contributions","author-contributions","author-contributions-blind"),("Funding","funding","funding-blind"),("Institutional Review Board Statement","ethics","ethics-blind"),("Informed Consent Statement","consent","consent-blind"),("Data Availability Statement","data-availability","data-availability-blind"),("Conflicts of Interest","conflicts","conflicts-blind"))
    for (t,k,b) in pairs{statement(t,if meta.is_blind{b}else{k},required:required)}
    if named{section("Acknowledgments","acknowledgements");section("Consent to participate","consent-participate");section("Consent for publication","consent-publication");section("Author note","author-note")}
  }
  let body-flow()={
    let body=s("body")
    let ai=s(if meta.is_blind{"ai-declaration-blind"}else{"ai-declaration"})
    let ai-note()=block(width:100%,{set par(first-line-indent:0pt);strong([Generative AI use:]);[ ];ai})
    if has(body){
      set heading(numbering:"1.1.")
      let pieces=body.at("children",default:(body,))
      let meth=pieces.position(h=>h.func()==heading and h.depth==1 and lower(number-text(h.body)).contains("method"))
      if not has(ai){body}
      else if meth==none{body;ai-note()}
      else{
        let stop=pieces.enumerate().find(((i,h))=>i>meth and h.func()==heading and h.depth==1)
        let i=if stop==none{pieces.len()}else{stop.first()}
        pieces.slice(0,i).join();ai-note();pieces.slice(i).join()
      }
    }else if has(ai){ai-note()}
  }
  if mode=="cover"{
    title();if named{identity();section("Cover letter","cover-letter");section("Identifying material removed from the manuscript","removed-identity-text");section("Author biographies","biography");identity-declarations();section("Generative AI use","ai-declaration")}
  }else if mode=="supplement"{
    title(t:[Supplementary material]);s("supplement")
  }else{
    text(size:10pt,style:"italic",g("article_type",d:"Article"));title()
    if named{set text(size:10pt);identity()}
    pad(left:130.5pt,{
      set par.line(numbering:if g("line_numbers",d:false){n=>text(size:5pt,str(n))}else{none},number-align:right,number-margin:right,number-clearance:13pt,numbering-scope:"document")
      show figure:set par.line(numbering:none)
      show table:set par.line(numbering:none)
      show footnote.entry:set par.line(numbering:none)
      abstract()
      line(length:100%,stroke:.35pt)
      body-flow();s("figures");s("tables")
      section("Abbreviations","abbreviations")
      section("Supplementary Materials","supplementary-materials")
      identity-declarations(required:has(s("body")) or present("abstract"))
      if named{section("Author biographies","biography")}
      appendix()
      refs()
      section("Figure captions","figure-legends")
      section("Table notes","table-legends")
      if mode=="complete"{section("Supplementary material","supplement");if named{section("Cover letter","cover-letter");section("Identifying material removed from the manuscript","removed-identity-text")}}
      else {
        if present("supplement"){notice([Supplementary material is supplied separately.])}
        if named and (present("removed-identity-text") or present("cover-letter")){notice([Cover letter is supplied separately.])}
      }
    })
  }
}
