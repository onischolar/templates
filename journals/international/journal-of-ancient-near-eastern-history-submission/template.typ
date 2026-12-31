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
  let people=if named{meta.authors}else{()}
  set document(title:if mode=="supplement"{[Supplementary Material]}else{meta.title},author:people.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1")
  set text(font:latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt,hyphenate:false)
  let lead=15.6pt
  let paragraph-gap=15.6pt
  set par(first-line-indent:0pt,leading:lead,spacing:paragraph-gap,justify:true)
  show quote.where(block:true):set block(above:lead,below:lead)
  show quote.where(block:true):set par(leading:2pt,spacing:2pt,first-line-indent:0pt,justify:true)
  show quote.where(block:true):q=>block(width:100%,inset:(left:.5in),above:20.7pt,below:20.7pt,text(size:10pt,q.body))
  set heading(numbering:"1.1")
  show heading:set text(size:12pt,weight:"bold",style:"normal")
  show heading:set block(width:100%,above:13.2pt,below:13.2pt,sticky:true)
  show heading:set par(first-line-indent:0pt)
  show heading.where(level:1):set align(left)
  show heading.where(level:2):set text(size:12pt,style:"normal",weight:"bold")
  show heading.where(level:3):set text(size:12pt,style:"normal",weight:"bold")
  show heading.where(level:4):set text(style:"normal")
  show heading.where(level:5):set text(style:"normal",weight:"bold")
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:it=>block(width:100%,sticky:true,align(left,{set par(first-line-indent:0pt,leading:lead,spacing:paragraph-gap);if it.numbering!=none{strong([#it.supplement #context it.counter.display(it.numbering)]);linebreak()};emph(it.body)}))
  show figure:set block(above:10pt,below:10pt)
  set table(align:left+top,inset:4pt,stroke:(_,y)=>(top:if y==0{.5pt},bottom:if y==0{.5pt}))
  show table:set text(size:11pt)
  show table.cell:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(leading:1.5pt,spacing:1.5pt,first-line-indent:0pt,justify:true)
  set footnote(numbering:"1")
  set footnote.entry(gap:lead)
  show footnote.entry:e=>context{if mode in ("figures","tables","captions") or query(<export-table-note>).any(m=>m.value.loc==e.note.location()){none}else{e}}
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
    }else{oni-figure-layout(p);if p.kind==image and mode in ("complete","manuscript"){let a=actual-alt(p.body,p.title).filter(has).dedup();if a.len()>0{block([Alt text: #a.join("; ")])}}}
  })
  set math.equation(numbering:"(1)")
  let section(t,k)=if present(k){heading(numbering:none,t);s(k);parbreak()}
  let title(t:meta.title)=if has(t){block(width:100%,below:26.4pt,sticky:true,align(center,text(size:14pt,weight:"bold",t)));if t==meta.title and present("english-title"){block(width:100%,align(center,s("english-title")))}}
  let notice(t)=block(width:100%,above:6pt,below:6pt,text(style:"italic",t))
  let notes(include-manual:true)=if include-manual{section("Additional notes","notes")}
  let refs()={
    if present("bibliography") or present("bib_manual"){
      pagebreak(weak:true)
      heading(numbering:none,[References])
      if present("bibliography"){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:paragraph-gap,hanging-indent:1cm)}
      else{s("bib_manual")}
    }
  }
  let identity()=if named{
    set par(first-line-indent:0pt)
    for a in people{
      block(width:100%,below:13.2pt,align(center,text(size:14pt,a.name)))
      let affs=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
      let details=("department","address","location","phone","fax","orcid","note","present_address").map(k=>a.at(k,default:"")).filter(has)
      let mail=a.at("email",default:"")
      block(width:100%,below:13.2pt,align(center,text(size:10pt,[#affs.join(", ")#if has(mail){[ (<#mail>)]}#if details.len()>0{linebreak();details.join(", ")}#if a.at("corresponding",default:false){[ (Corresponding author)]}])))
    }
    if people.any(a=>a.at("equal_contribution",default:false)){block([† These authors contributed equally to this work.])}
    block([Short title: #g("short_title")])
    block([Word count: #g("word_count")])
    block([Tables: #g("table_count")])
    block([Figures: #g("figure_count")])
    block([Supplementary material: #g("supplementary_material")])
    section("Contact details","contact-details")
    section("Present address","present-address")

  }
  let abstract()={
    if present("abstract"){heading(numbering:none)[Abstract];block(width:100%,{set text(size:12pt);set par(first-line-indent:0pt,leading:lead);s("abstract")})}
    if meta.keywords_list.len()>0{block([#emph[Keywords:] #meta.keywords_list.join("; ")])}
    section("English abstract","english-abstract")
    section("English keywords","english-keywords")
  }
  let appendix()=if present("appendix"){
    let doc=s("appendix")
    let nodes=doc.at("children",default:(doc,))
    set heading(supplement:[Appendix],numbering:(..ns)=>if ns.pos().len()==1{[Appendix #numbering("A",ns.pos().first())]}else{numbering("A.1",..ns.pos())})
    counter(heading).update(0)
    if not nodes.any(e=>e.func()==heading and e.depth==1){
      heading(numbering:none)[Appendix A]
      counter(heading).update(1)
    }
    doc
  }
  let appendices-here()=if present("appendix"){
    pagebreak(weak:true)
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    set figure(numbering:n=>[A.#n])
    appendix()
  }
  let capture(body, source-only:false, tables:false, images:true)={
    show figure:f=>context{
      if (f.kind==image and images) or (f.kind==table and tables){
        let p=oni-parts(f)
        let original=if p==none{f.body}else{p.body}
        let descriptions=actual-alt(original,if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title})
        let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
        pdf.artifact([#metadata((kind:f.kind,n:n,body:if p==none{f.body}else{p.body},title:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},footnotes:if p==none{[]}else{p.footnotes},supplement:f.supplement,alt:if descriptions.filter(has).len()>0{descriptions.filter(has).join("; ")}else{f.at("alt",default:none)},alt-values:descriptions))<submission-art>])
        if not source-only{
          let title=if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title}
          block(width:100%,above:6pt,below:6pt,[\[Place #if f.kind==table{[Table]}else{[Figure]} #n near here\]])
          if has(title){block([#if f.kind==table{[Table]}else{[Figure]} #n. #title])}
          if p!=none and p.translated!=none{block(p.translated)}
          if descriptions.filter(has).len()>0{block([Alt text: #descriptions.filter(has).join("; ")])}
        }
      }else if not source-only{f}
    }
    if tables or source-only{
      show table:t=>{
        if tables{[#metadata((kind:table,n:none,body:t,title:none,translated:none,note:none,footnotes:[],supplement:[Table],alt:none,alt-values:()))<submission-art>]}
        if tables and not source-only{block(width:100%,above:6pt,below:6pt,[Uncaptioned table is supplied separately.])}
      }
      if source-only{
        set heading(outlined:false)
        show text:none
        show raw:none
        show quote:q=>q.body
        show line:none
        show heading:none
        show ref:none
        show math.equation:none
        show footnote.entry:none
        show footnote:f=>context{pdf.artifact([#metadata(f.location())<submission-source-footnote>])}
        show list:none
        show enum:none
        show parbreak:none
        show pagebreak:none
        pdf.artifact(body)
      }else{body}
    }else{body}
  }
  let deferred(kind, artwork:false, captions-only:false)=context{
    let rows=query(<submission-art>).map(m=>m.value).filter(r=>r.kind==kind)
    if captions-only and rows.len()>0{heading(numbering:none,if kind==image{[Figure captions]}else{[Table captions]})}
    for (i,r) in rows.enumerate(){
      if not captions-only and ((kind==table) or (artwork and i>0)){pagebreak(weak:true)}
      let caption=if r.n!=none{block(width:100%,above:6pt,below:5pt,sticky:kind==table,[#strong[#if kind==image{r.supplement}else{[Table]} #r.n.] #if r.title!=none{r.title}])}
      if captions-only{if has(caption){table-body(caption)};if kind==image and r.alt-values.filter(has).len()>0{block([Alt text: #r.alt-values.filter(has).join("; ")])}}else if kind==table{if has(caption){table-body(caption)};table-body(r.body)}else if artwork{
        {
          set figure(supplement:r.supplement,numbering:_=>r.n,alt:if r.alt-values.filter(has).len()>0{r.alt-values.filter(has).join("; ")}else if has(r.title){number-text(r.title)}else{none})
          table-body(oni-figure(r.body,kind:image,caption:none))
        }
      }else{caption}
      if not (artwork and kind==image){if r.translated!=none{table-body(block(r.translated))};if r.note!=none{table-body(block(r.note))}}
    }
  }
  let label-text(x)={
    if x.func()==text{x.text}
    else if x.has("children"){x.children.map(label-text).join("")}
    else if x.has("body"){label-text(x.body)}
    else{""}
  }
  let body-with-ai()={
    let key=if named{"ai-methods"}else{"ai-methods-blind"}
    let material=s("body")
    if not present(key){material;return}
    let parts=if material==none{()}else{material.at("children",default:(material,))}
    let hi=parts.position(p=>p.func()==heading and label-text(p.body).match(regex("(?i)(method|methodology)"))!=none)
    if hi==none{material;heading[Use of Generative AI in methods];s(key)}
    else{
      let depth=parts.at(hi).at("depth",default:1)
      let stop=range(hi+1,parts.len()).find(k=>parts.at(k).func()==heading and parts.at(k).at("depth",default:1)<=depth)
      if stop==none{stop=parts.len()}
      parts.slice(0,stop).join()
      heading(level:calc.min(depth+1,3))[Use of Generative AI in methods]
      s(key);parbreak();parts.slice(stop).join()
    }
  }
  let main-text()={body-with-ai();s("figures");s("tables")}
  let title-declarations()={
    heading(numbering:none)[Author responsibility];s("author-responsibility")
    section("Author biographies","biography")
    heading(numbering:none)[Conflict of interest];s("conflicts")
    section("Acknowledgments","acknowledgements")
    section("AI use disclosure","ai-declaration")
    section("Author contributions","author-contributions")
    for (t,k) in (("Ethical considerations","ethics"),("Consent to participate","consent"),("Consent for publication","consent-publication"),("Funding","funding"),("Data availability","data-availability"),("Author note","author-note")){section(t,k)}
  }
  if mode=="references"{refs()}
  else if mode=="captions"{title(t:[Image captions and descriptions]);capture({main-text();appendices-here()},source-only:true,tables:false,images:true);deferred(image,captions-only:true);section("Image captions","figure-legends");section("Table descriptions","table-alt-text")}
  else if mode=="figures"{
    title(t:[Figures]);capture({main-text();appendices-here()},source-only:true,tables:false,images:true)
    deferred(image,artwork:true)
  }else if mode=="tables"{
    title(t:[Tables]);capture({main-text();appendices-here()},source-only:true,tables:true,images:false)
    deferred(table);section("Table descriptions","table-alt-text")
  }else if mode=="supplement"{title(t:[Supporting information]);s("supplement")}
  else if mode=="title"{title();if named{identity();title-declarations()}}
  else if mode=="cover"{title(t:[Cover letter]);title();if named{identity();section("Cover letter","cover-letter");section("Response to reviewers","revision-letter");section("Suggested peer reviewers","suggested-reviewers");section("AI use disclosure","ai-declaration");notes(include-manual:false)}}
  else{
    if named{title();identity();title-declarations();pagebreak(weak:true)}
    title();abstract()
    if mode=="complete"{main-text()}else{capture(main-text(),tables:true,images:true)}
    section("Abbreviations","abbreviations")
    if not named{section("Ethics approval","ethics-blind");section("Consent","consent-blind");section("Consent for publication","consent-publication-blind")}
    if mode=="complete"{appendices-here()}else{capture(appendices-here(),tables:true,images:true)}
    if not named{section("Data availability","data-availability-blind");section("AI use disclosure","ai-declaration-blind");if present("conflicts-blind"){section("Competing interests","conflicts-blind")}}
    notes();refs()
    section("Table captions","table-legends");section("Table descriptions","table-alt-text")

    section("Figure captions","figure-legends")
    if mode=="complete"{section("Supporting information","supplement");if named{section("Cover letter","cover-letter");section("Suggested peer reviewers","suggested-reviewers");section("Response to reviewers","revision-letter")}}
    else if present("supplement"){notice([Supporting information is supplied separately.])}
  }
}
