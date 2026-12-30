#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:[])
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],(),[ ])
  let part=g("document_part",d:"manuscript")
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  set document(title:if has(meta.title){meta.title}else{"Manuscript"},author:authors.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,header:context{
    set text(size:12pt)
    let rt=g("short_title")
    grid(columns:(1fr,auto),if has(rt){upper(rt)}else{[]},str(counter(page).get().first()))
  })
  set text(font:("Times New Roman",)+latin-serif,size:12pt,top-edge:1em,bottom-edge:0pt,lang:meta.lang_code)
  set par(first-line-indent:(amount:.5in,all:true),leading:15.6pt,spacing:15.6pt,justify:false)
  set par.line(numbering:"1",numbering-scope:"document",number-margin:left,number-align:right,number-clearance:10pt) if part in ("manuscript","complete") and g("line_numbers",d:true)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:25.6pt,below:15.6pt,sticky:true)
  show heading:set par(first-line-indent:0pt,leading:15.6pt,justify:false)
  show heading.where(level:1):set align(center)
  show heading.where(level:2):set align(left)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):h=>strong([#h.body. ])
  show heading.where(level:5):h=>strong(emph([#h.body. ]))
  set table(stroke:(_,y)=>if y==0{(top:.75pt,bottom:.5pt)}else{none},align:left+top,inset:4pt)
  show table:set par(first-line-indent:0pt,justify:false,leading:15.6pt,spacing:15.6pt)
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  set figure(gap:8pt)
  show figure.caption:set par(first-line-indent:0pt,leading:15.6pt)
  set math.equation(numbering:"(1)")
  let title()=if has(meta.title){block(width:100%,below:15.6pt,sticky:true,align(center,strong(meta.title)))}
  let sec(k,label)=if has(s(k)){heading(numbering:none,label);s(k);parbreak()}
  let tail(k,label)=if named{sec(k,label)}else{sec(k+"-blind",label)}
  let notice(x)=block(width:100%,above:6pt,below:6pt,emph(x))
  let titlepage()={
    title()
    set par(first-line-indent:0pt)
    if named{
      for a in authors{
        block(strong(a.name))
        let units=a.affiliation_list.map(u=>u.at("name",default:"")).filter(has)
        if units.len()>0{block(units.join("; "))}
        for (label,v) in (("Postal address",a.at("address",default:"")),("Telephone",a.at("phone",default:"")),("Email",a.at("email",default:"")),("ORCID",a.at("orcid",default:"")),("Present address",a.at("present_address",default:"")),("Author note",a.at("note",default:""))){if has(v){block([#label: #v])}}
        if a.at("corresponding",default:false){block([Corresponding author])}
        if a.at("equal_contribution",default:false){block([Equal contributor])}
      }
      sec("author-job-titles",[Author positions])
      sec("author-note",[Author note])
      sec("contact-details",[Correspondence details])
    }
    if has(g("short_title")){block([Running title: #g("short_title")])}
    if has(g("word_count")){block([Word count: #g("word_count")])}
  }
  let abs()={
    title()
    if has(s("abstract")) or ("abstract-objective","abstract-methods","abstract-results","abstract-conclusions").any(k=>has(s(k))){
      heading(numbering:none)[Abstract]
      set par(first-line-indent:0pt)
      show parbreak:[ ]
      ("abstract","abstract-objective","abstract-methods","abstract-results","abstract-conclusions").map(s).filter(has).join([ ])
    }
    if meta.keywords_list.len()>0{block(width:100%,above:12pt,[#emph[Keywords:] #meta.keywords_list.join(", ")])}
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    pagebreak(weak:true)
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:.5in)}
    else{s("bib_manual")}
  }
  let flow(x)=if has(x){oni-run-in-headings(x,levels:(4,5))}
  let source-art(content, main:false, tables:true) = {
    show selector(figure.where(kind:image)).or(figure.where(kind:table)): f=>context {
      if f.kind==table and not tables{f;return}
      let p=oni-parts(f)
      if p!=none {
        let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
        pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:p.body,title:p.title,note:p.note,translated:p.translated,footnotes:p.footnotes))<export-art>])
        if main{block(width:100%,above:6pt,below:6pt,if n==none{[An item is supplied separately.]}else if f.kind==table{[#f.supplement #n is supplied separately.]}else{[#f.supplement #n is supplied as a separate file.]})}
      }
    }
    show table:t=>if not tables{t}else{pdf.artifact([#metadata((kind:table,n:none,supplement:[Table],body:t,title:none,note:none,translated:none,footnotes:[]))<export-art>#if main{block(above:6pt,below:6pt,[An unnumbered table is supplied separately.])}])}
    if main{content}else{
      show heading:set heading(bookmarked:false,outlined:false)
      show selector(text).or(heading).or(ref).or(math.equation).or(list).or(enum).or(parbreak).or(raw).or(quote).or(line).or(rect):none
      show footnote:f=>context {pdf.artifact([#metadata(f.location())<export-hidden-note>])}
      content
    }
  }
  show footnote.entry:f=>context {if not query(<export-table-note>).any(m=>m.value.loc==f.note.location()) and not query(<export-hidden-note>).any(m=>m.value==f.note.location()){f}}
  let sym(n)=numbering("a",n)
  let table-body(body,after:[])=context {
    let start=here()
    counter("export-table-note").update(0)
    {
      show footnote:f=>{
        counter("export-table-note").step()
        context{
          let mark=sym(counter("export-table-note").get().first())
          [#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<export-table-note>]
        }
      }
      body
    }
    after
    context {
      for m in query(selector(<export-table-note>).after(start).before(here())){
        block(width:100%,above:4pt,[#super(m.value.mark) #m.value.body])
      }
    }
  }
  let separate-art(kind, legends:false, items: none)=context {
    let items=if items==none{query(<export-art>).map(m=>m.value).filter(x=>x.kind==kind)}else{items}
    for (i,x) in items.enumerate(){
      let caption=if x.n!=none or x.title!=none{[ #strong[#x.supplement #x.n.] #if x.title!=none{x.title}]}
      if not legends and i>0{pagebreak(weak:true)}
      let captions={if caption!=none{block(width:100%,above:6pt,caption)};if x.translated!=none{block(x.translated)}}
      if not legends and kind==table{
        if caption!=none{block(width:100%,below:6pt,sticky:true,caption)}
        if x.translated!=none{block(width:100%,below:4pt,x.translated)}
        table-body(x.body)
      }else if legends{
        captions
        if x.note!=none{block(x.note)}
      }else{
        align(center,x.body)
        captions
        if x.note!=none{block(x.note)}
        x.footnotes
      }
      if kind==table and x.note!=none{block(x.note)}
      if kind==table or legends{x.footnotes}
    }
  }
  show: oni-figures.with(layout:p=>{
    if p.kind==table{
      p.words
      if p.above{p.captions;v(6pt,weak:true)}
      table-body(p.body,after:if not p.above{v(6pt,weak:true);p.captions}else{[]})
      if p.note!=none{block(width:100%,above:4pt,p.note)}
    }else{oni-figure-layout(p)}
  })
  let appendix()=if has(s("appendix")){
    let b=s("appendix")
    let pieces=b.at("children",default:(b,))
    let cuts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:1)==1)
    for i in range(calc.max(1,cuts.len())){
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      {
        let letter=numbering("A",i+1)
        set figure(numbering:n=>[#letter#n])
        set math.equation(numbering:n=>[(#letter#n)])
        show heading.where(level:1):h=>block(width:100%,above:25.6pt,below:15.6pt,sticky:true,align(center,strong([Appendix #letter#if h.body!=[Appendix]{[. #h.body]}])))
        if cuts.len()==0{heading(level:1,[Appendix #letter])}
        pieces.slice(if i==0{0}else{cuts.at(i)},cuts.at(i+1,default:pieces.len())).join()
      }
    }
  }
  if part in ("figures","tables","captions"){
    set footnote.entry(separator:none)
    source-art(s("body"))
    source-art(s("figures"))
    source-art(s("tables"))
    source-art(appendix())
    if part=="captions"{heading(numbering:none)[Figure captions];s("figure-legends")}
    separate-art(if part=="tables"{table}else{image},legends:part=="captions")
    return
  }
  if part=="title"{titlepage();return}
  if part=="cover"{if named{title();sec("cover-letter",[Cover letter]);sec("reviewer-suggestions",[Suggested reviewers]);sec("reviewer-exclusions",[Excluded reviewers])};return}
  if part=="supplement"{title();sec("supplement",[Supplementary material]);return}
  if part=="review-only"{title();sec("review-only-material",[Materials for review only]);return}
  if part=="response"{if named{title();sec("reviewer-response",[Response to reviewers])};return}
  if part=="abstract"{abs();return}
  let front = named and (authors.len()>0 or ("author-job-titles","author-note","contact-details").any(k=>has(s(k))) or has(g("short_title")) or has(g("word_count")))
  let summary = ("abstract","abstract-objective","abstract-methods","abstract-results","abstract-conclusions").any(k=>has(s(k))) or meta.keywords_list.len()>0
  if front{titlepage()}
  if summary{if front{pagebreak(weak:true)};abs()}
  if has(s("body")){if front or summary{pagebreak(weak:true)};title()}
  else if not front and not summary{title()}
  if part=="manuscript"{
    source-art(flow(s("body")),main:true)
    source-art({s("figures");s("tables")},main:true)
  }else{
    flow(s("body"))
    sec("tables",[Tables])
    sec("figures",[Figures])
  }
  if has(s("appendix")){pagebreak(weak:true);if part=="manuscript"{source-art(appendix(),main:true)}else{appendix()}}
  tail("acknowledgements",[Acknowledgments])
  tail("funding",[Funding])
  tail("conflicts",[Conflict of interest])
  tail("ethics",[Ethics statement])
  tail("consent",[Consent])
  tail("author-contributions",[Author contributions])
  tail("data-availability",[Data availability])
  tail("ai-declaration",[AI use disclosure])
  if part=="manuscript" and has(s("supplement")){notice([Supplementary material is supplied separately.])}
  if part=="manuscript" and has(s("review-only-material")){notice([Materials for review only are supplied separately and are not for publication.])}
  refs()
  if part=="manuscript"{
    context{if query(<export-art>).any(m=>m.value.kind==image) or has(s("figure-legends")){pagebreak(weak:true);heading(numbering:none)[Figure captions];separate-art(image,legends:true);s("figure-legends")}}
  }else{
    sec("figure-legends",[Figure captions])
    if has(s("supplement")){pagebreak(weak:true);sec("supplement",[Supplementary material])}
    if has(s("review-only-material")){pagebreak(weak:true);sec("review-only-material",[Materials for review only])}
    if named and has(s("cover-letter")){pagebreak(weak:true);sec("cover-letter",[Cover letter])}
    if named{sec("reviewer-suggestions",[Suggested reviewers]);sec("reviewer-exclusions",[Excluded reviewers]);sec("reviewer-response",[Response to reviewers])}
  }
}
