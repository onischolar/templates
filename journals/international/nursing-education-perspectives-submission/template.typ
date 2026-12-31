#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let present(k)=has(s(k))
  let mode=g("document_part",d:"manuscript")
  let mode-type=g("article_type",d:"feature")
  let requested=mode-type=="feature" or meta.at("editor_requested_graphics",default:false)
  let named=not meta.is_blind and mode in ("manuscript","complete","title","cover")
  let people=if named{meta.authors}else{()}
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:top+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  let lead=15.6pt
  let paragraph-gap=lead
  set par(first-line-indent:(amount:.5in,all:true),leading:lead,spacing:paragraph-gap,justify:false)
  set par.line(numbering:if meta.at("line_numbers",default:true) and mode in ("manuscript","complete","title"){"1"}else{none},number-align:left)
  show figure:set par.line(numbering:none)
  show quote.where(block:true):set block(above:lead,below:lead)
  show quote.where(block:true):set par(leading:lead,spacing:paragraph-gap,first-line-indent:0pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  
  show heading:set block(width:100%,above:18pt,below:12pt,sticky:true)
  show heading.where(level:2):set block(above:paragraph-gap,below:paragraph-gap)
  show heading.where(level:1).or(heading.where(level:2),heading.where(level:3),heading.where(level:6),heading.where(level:7),heading.where(level:8),heading.where(level:9)):set par(first-line-indent:0pt)
  show heading.where(level:1):set align(center)
  show heading.where(level:2):set text(style:"normal",weight:"bold")
  show heading.where(level:3):set text(style:"italic",weight:"bold")
  show heading.where(level:4):it=>strong(it.body)
  show heading.where(level:5):it=>strong(emph(it.body))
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
  let note-counter=counter("nep-note")
  show footnote:f=>{
    note-counter.step()
    context{let n=note-counter.get().first();[#super(str(n))#metadata((n:n,body:f.body))<nep-note>]}
  }
  set footnote.entry(separator:none,clearance:0pt,gap:0pt,indent:0pt)
  show footnote.entry:e=>[]
  let notes()=context{
    let entries=query(<nep-note>)
    if entries.len()>0 or present("endnotes"){
      heading(numbering:none)[Footnotes]
      for m in entries{block(width:100%,[#m.value.n. #m.value.body])}
      s("endnotes")
    }
  }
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
  show: oni-figures.with(layout:p=>{
    if p.kind==table{
      p.words
      if p.above{p.captions;v(6pt,weak:true)}
      table-body(p.body,after:if p.above{none}else{[ #v(6pt,weak:true)#p.captions ]})
      if p.note!=none{block(width:100%,above:4pt,p.note)}
    }else{oni-figure-layout(p)}
  })
  set math.equation(numbering:"(1)")
  let graphic-alt(c)={
    if c==none{return ()}
    if c.func()==image{return (c.at("alt",default:none),)}
    let children=c.at("children",default:())
    if c.has("body"){children.push(c.body)}
    children.map(graphic-alt).flatten()
  }
  let actual-alt(original,title)=graphic-alt(original).map(v=>if has(v) and v!=number-text(title){v}else{none})
  let capture(body, source-only:false, tables:false, images:true)={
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
          if f.kind==table{block(width:100%,above:6pt,below:6pt,if requested{[Table #n is supplied in the separate tables file.]}else{[Table #n is not included unless requested by the editor.]})}
          else{block(width:100%,above:6pt,below:6pt,if requested{[Figure #n is supplied as separate artwork.]}else{[Figure #n is not included unless requested by the editor.]})}
        }
      }else if not source-only{f}
    }
    if tables or source-only{
      show table:t=>{
        if tables{[#metadata((kind:table,n:none,body:t,title:none,translated:none,note:none,footnotes:[],supplement:[Table],alt:none,alt-values:()))<submission-art>]}
        if tables and not source-only{block(width:100%,above:6pt,below:6pt,align(center,[Uncaptioned table supplied separately.]))}
      }
      if source-only{
        set heading(outlined:false,bookmarked:false)
        show text:none
        show raw:none
        show quote:q=>q.body
        show line:none
        show heading:none
        show ref:none
        show math.equation:none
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
      if not captions-only and ((kind==table and i>0) or (artwork and i>0)){pagebreak(weak:true)}
      let caption=if r.n!=none{block(width:100%,above:6pt,below:5pt,sticky:kind==table,[#strong[#if kind==image{r.supplement}else{[Table]} #r.n.] #if r.title!=none{r.title}])}
      if captions-only{caption}else if kind==table{caption;table-body(r.body)}else if artwork{
        {
          set figure(supplement:r.supplement,numbering:_=>r.n,alt:if r.alt-values.filter(has).len()>0{r.alt-values.filter(has).join("; ")}else if has(r.title){number-text(r.title)}else{none})
          oni-figure(r.body,kind:image,caption:r.title)
        }
      }else{caption}
      if r.translated!=none{block(r.translated)}
      if r.note!=none{block(r.note)}
      if r.footnotes!=none{r.footnotes}
    }
  }
  let section(t,k)=if present(k){heading(numbering:none,t);s(k);parbreak()}
  let title(t:meta.title)=block(width:100%,below:12pt,sticky:true,align(center,strong(t)))
  let identity()=if named{
    set par(first-line-indent:0pt)
    for a in people{
      let aff=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
      let details=aff+("degrees","degree","credentials","academic_title","department","address","location","email","phone","fax","orcid").map(k=>a.at(k,default:"")).filter(has)
      block(width:100%,[#a.name#if a.at("corresponding",default:false){[ (Corresponding author)]}#for v in details{linebreak();v}])
    }
    if has(g("author_credentials")){block([Author credentials: #g("author_credentials")])}
    section("Contact details","contact-details")
    if has(g("word_count")){block([Word count: #g("word_count")])}
    heading(numbering:none)[Conflicts of Interest and Source of Funding];s("conflicts");s("funding")
    if present("dissertation-information"){block(width:100%,[*Dissertation information:* #s("dissertation-information")])}
    if present("biography"){block(width:100%,[*Biographical sketches:* #s("biography")])}
    if present("acknowledgements"){block(width:100%,[*Acknowledgements:* #s("acknowledgements")])}
    if present("author-contributions"){block(width:100%,[*Author contributions:* #s("author-contributions")])}
    if present("ai-use"){block(width:100%,[*AI disclosure:* #s("ai-use")])}
  }
  let abstract()={
    let entries=(("abstract-aim","Aim"),("abstract-background","Background"),("abstract-methods","Method"),("abstract-results","Results"),("abstract-conclusion","Conclusion"))
    if present("abstract") or entries.any(x=>present(x.first())){
      heading(numbering:none)[Abstract]
      if present("abstract"){s("abstract");parbreak()}
      if mode-type=="feature"{
        for (k,l) in entries{if present(k){block(width:100%,[#strong(l): #s(k)])}}
      }else{entries.map(x=>x.first()).filter(present).map(s).join([ ])}
    }
    if meta.keywords_list.len()>0{block(width:100%,above:6pt,[Keywords: #meta.keywords_list.join(", ")])}
  }
  let refs()=if present("bibliography") or present("bib_manual"){
    heading(numbering:none)[References]
    if present("bibliography"){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead,hanging-indent:.5in)}else{s("bib_manual")}
  }
  let appendix()=if present("appendix"){counter(heading).update(0);set heading(numbering:"A.1");s("appendix")}
  let main-text()={
    if present("body"){oni-run-in-headings(s("body"),levels:(4,5))}
    appendix()
    s("figures")
    s("tables")
  }
  let body-disclosures()={
    section("Data availability","data-availability")
    if named{section("AI disclosure","ai-use")}
    else{section("AI disclosure","ai-use-blind")}
    if not named{section("Conflicts of interest","conflicts-blind")}
  }
  if mode=="title"{title();identity()}
  else if mode=="highlights"{title(t:[Highlights]);s("highlights")}
  else if mode=="cover"{title(t:[Cover letter]);if named{s("cover-letter")}}
  else if mode=="supplement"{title(t:[Supplementary material]);s("supplement");s("supplementary")}
  else if mode in ("tables","figures"){
    title(t:if mode=="tables"{[Tables]}else{[Figures]})
    capture(main-text(),source-only:true,tables:mode=="tables",images:mode=="figures")
    deferred(if mode=="tables"{table}else{image},artwork:mode=="figures")
  }else{
    title()
    if named{identity();pagebreak(weak:true)}
    abstract()
    if mode=="complete"{main-text()}else{capture(main-text(),tables:true,images:true)}
    body-disclosures()
    refs()
    notes()
    if present("highlights"){if mode=="complete"{section("Highlights","highlights")}else{block([Highlights are supplied separately.])}}
    if mode=="complete"{section("Figure legends","figure-captions");section("Supplementary material","supplement");s("supplementary")}
    else{
      if requested{deferred(image,captions-only:true);section("Figure legends","figure-captions")}else if present("figure-captions"){block([Figure legends are not included unless requested by the editor.])}
      if present("supplement") or present("supplementary"){block([Supplementary material is supplied separately.])}
    }
  }
}
