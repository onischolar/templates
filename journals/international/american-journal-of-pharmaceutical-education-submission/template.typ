#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:[])
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],(),[ ])
  let part=g("document_part",d:"manuscript")
  let kind=g("article_type",d:"research")
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  set document(title:if has(meta.title){meta.title}else{"Manuscript"},author:authors.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:bottom+center)
  set text(font:if g("font_face",d:"times")=="arial"{("Arial",)+latin-sans}else{("Times New Roman",)+latin-serif},size:11pt,top-edge:1em,bottom-edge:0pt,lang:meta.lang_code)
  set par(leading:14.3pt,spacing:14.3pt,justify:false,first-line-indent:0pt)
  set heading(numbering:"1.1")
  show heading:set text(size:11pt,weight:"bold")
  show heading:set block(width:100%,above:14.3pt,below:14.3pt,sticky:true)
  show heading:set par(first-line-indent:0pt,leading:14.3pt)
  set table(stroke:(_,y)=>if y==0{(top:.5pt,bottom:.5pt)}else{none},align:left+top,inset:4pt)
  show table:set par(first-line-indent:0pt,justify:false,leading:14.3pt,spacing:14.3pt)
  show table.cell.where(y:0):set text(weight:"bold")
  show footnote.entry:set text(size:11pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:14.3pt,spacing:14.3pt)
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set par(first-line-indent:0pt,leading:14.3pt)
  set math.equation(numbering:"(1)")
  let title()=if has(meta.title){block(width:100%,below:14.3pt,sticky:true,strong(meta.title))}
  let sec(k,label)=if has(s(k)){heading(numbering:none,label);s(k);parbreak()}
  let private-sec(k,t)=if named{sec(k,t)}else{sec(k+"-blind",t)}
  let notice(x)=block(width:100%,above:6pt,below:6pt,emph(x))
  let keys()=if meta.keywords_list.len()>0{block([#strong[Keywords:] #meta.keywords_list.join("; ")])}
  let titlepage()={
    title()
    if named{
      let degrees=g("author_degrees").split(regex("\s*;\s*"))
      for (i,a) in authors.enumerate(){
        let degree=a.at("degree",default:degrees.at(i,default:""))
        block([#strong(a.name)#if has(degree){[, #degree]}])
        let units=a.affiliation_list.map(u=>u.at("name",default:"")).filter(has)
        if units.len()>0{block(units.join("; "))}
        for (label,v) in (("Postal address",a.at("address",default:"")),("Telephone",a.at("phone",default:"")),("Email",a.at("email",default:"")),("ORCID",a.at("orcid",default:"")),("Present address",a.at("present_address",default:"")),("Author note",a.at("note",default:""))){if has(v){block([#label: #v])}}
        if a.at("corresponding",default:false){block([Corresponding author])}
        if a.at("equal_contribution",default:false){block([Equal contributor])}
      }
      sec("contact-details",[Correspondence details])
      sec("author-note",[Author note])
      sec("funding",[Financial support])
      sec("conflicts",[Financial disclosures and conflicts of interest])

    }
    keys()
    for (label,k) in (("Total word count","word_count"),("Abstract word count","abstract_word_count"),("Number of tables","table_count"),("Number of figures","figure_count"),("Number of appendices","appendix_count")){if has(g(k)){block([#label: #g(k)])}}
  }
  let ab=if kind=="narrative-review"{(("abstract-objective",[Objectives]),("abstract-findings",[Findings]),("abstract-summary",[Summary]))}else{(("abstract-objective",[Objective]),("abstract-methods",[Methods]),("abstract-results",[Results]),("abstract-conclusions",[Conclusion]))}
  let abst()={
    let alt=("abstract","abstract-objective","abstract-methods","abstract-results","abstract-conclusions","abstract-findings","abstract-summary")
    if alt.any(k=>has(s(k))){
      heading(numbering:none)[Abstract]
      if kind in ("commentary","letter"){
        show parbreak:[ ]
        alt.map(s).filter(has).join([ ])
      }else{
        if has(s("abstract")){s("abstract");parbreak()}
        for (k,label) in ab{if has(s(k)){block([#strong(label): #s(k)])}}
        let extra=alt.filter(k=>k!="abstract" and not ab.any(x=>x.first()==k)).map(s).filter(has)
        if extra.len()>0{extra.join([ ])}
      }
    }
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:11pt,leading:14.3pt,entry-spacing:14.3pt,hanging-indent:12pt)}
    else{s("bib_manual")}
  }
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
      let caption=if x.n!=none or x.title!=none{[#x.supplement #x.n. #if x.title!=none{x.title}]}
      if not legends and i>0 and kind==image{pagebreak(weak:true)}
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
  let app()=if has(s("appendix")){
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
        show heading.where(level:1):h=>block(width:100%,above:14.3pt,below:14.3pt,sticky:true,strong([Appendix #letter#if h.body!=[Appendix]{[. #h.body]}]))
        if cuts.len()==0{heading(numbering:none,[Appendix #letter])}
        pieces.slice(if i==0{0}else{cuts.at(i)},cuts.at(i+1,default:pieces.len())).join()
      }
    }
  }
  let ai()=private-sec("ai-declaration",[Declaration of generative AI and AI-assisted technologies in the writing process])
  let coi()={
    private-sec("conflicts",[Declaration of competing interest])
    if not has(s(if named{"conflicts"}else{"conflicts-blind"})) and g("conflict_status",d:"unspecified")=="none"{[The authors declare no competing interests.]}
  }
  let ga()=if has(s("graphical-abstract")){s("graphical-abstract")}
  if part=="title"{titlepage();return}
  if part=="cover"{if named{title();sec("cover-letter",[Cover letter]);sec("reviewer-suggestions",[Suggested reviewers])};return}
  if part=="credit"{if named{title();sec("author-contributions",[CRediT authorship contribution statement])};return}
  if part=="declaration"{title();coi();return}
  if part=="highlights"{sec("highlights",[Highlights]);return}
  if part=="graphical-abstract"{ga();return}
  if part=="appendix"{app();return}
  if part=="supplement"{title();sec("supplement",[Supplementary material]);return}
  if part=="response"{if named{title();sec("reviewer-response",[Response to reviewers])};return}
  if part in ("figures","tables","captions"){
    set footnote.entry(separator:none)
    source-art(s("body"));source-art(s("figures"));source-art(s("tables"))
    if part=="captions"{heading(numbering:none)[Figure captions];s("figure-legends")}
    separate-art(if part=="tables"{table}else{image},legends:part=="captions")
    return
  }
  if part=="artwork"{
    set footnote.entry(separator:none)
    source-art(s("body"));source-art(s("figures"));source-art(s("tables"))
    separate-art(table);separate-art(image);app()
    return
  }
  set par.line(numbering:"1",numbering-scope:"page",number-margin:left,number-align:right,number-clearance:10pt) if part=="manuscript" and g("line_numbers",d:true)
  if part=="complete" and named and authors.len()>0{titlepage();pagebreak(weak:true)}
  {

    title()
    if part=="manuscript" and named and authors.len()>0{block(authors.map(a=>a.name).join(", "))}
    abst()
    keys()
    if part=="manuscript"{
      source-art(s("body"),main:true)
      source-art({s("figures");s("tables")},main:true)
      if has(s("appendix")){notice([The appendix is supplied separately.])}
      if has(s("supplement")){notice([Supplementary material is supplied separately.])}
      if has(s("highlights")){notice([Highlights are supplied separately.])}
      if has(s("graphical-abstract")){notice([The graphical abstract is supplied separately.])}
      if named and has(s("author-contributions")){notice([The CRediT statement is supplied separately.])}
      if has(s(if named{"conflicts"}else{"conflicts-blind"})) or g("conflict_status",d:"unspecified")=="none"{notice([The competing interest declaration is supplied separately.])}
    }else{
      s("body")
      sec("tables",[Tables]);sec("figures",[Figures])
    }
    private-sec("ethics",[Ethics approval])
    private-sec("consent",[Consent])
    private-sec("data-availability",[Data availability])
    private-sec("acknowledgements",[Acknowledgment])
    if part=="manuscript" or not named{private-sec("funding",[Funding])}
    ai()
    refs()
  }
  if part=="manuscript"{
    context{if query(<export-art>).any(m=>m.value.kind==image) or has(s("figure-legends")){heading(numbering:none)[Figure captions];separate-art(image,legends:true);s("figure-legends")}}
  }else{
    sec("figure-legends",[Figure captions])
    if has(s("appendix")){pagebreak(weak:true);app()}
    if has(s("supplement")){pagebreak(weak:true);sec("supplement",[Supplementary material])}
    if has(s("highlights")){pagebreak(weak:true);sec("highlights",[Highlights])}
    if has(s("graphical-abstract")){pagebreak(weak:true);ga()}
    if named{sec("author-contributions",[CRediT authorship contribution statement])}
    coi()
    if named{sec("cover-letter",[Cover letter]);sec("reviewer-suggestions",[Suggested reviewers]);sec("reviewer-response",[Response to reviewers])}
  }
}
