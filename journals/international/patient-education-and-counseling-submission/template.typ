#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:[])
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],(),[ ])
  let part=g("document_part",d:"main")
  let kind=g("article_type",d:"research")
  let named=not meta.is_blind
  let a=if named{meta.authors}else{()}
  let reflect=kind=="reflective"
  set document(title:if has(meta.title){meta.title}else{"Manuscript"},author:a.map(x=>x.name))
  set page(paper:"a4",margin:25.4mm,numbering:"1",number-align:bottom+center)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,top-edge:1em,bottom-edge:0pt,lang:meta.lang_code)
  set par(first-line-indent:0pt,leading:8.7pt,spacing:8.7pt,justify:false)
  set heading(numbering:if reflect{none}else{"1.1"})
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:12pt,below:6pt,sticky:true)
  show heading.where(level:2):set text(style:"italic")
  set table(stroke:(_,y)=>if y==0{(top:.75pt,bottom:.5pt)}else{none},inset:4pt)
  show table:set text(size:11pt)
  show table.cell:set par(first-line-indent:0pt,leading:5pt)
  set figure(gap:6pt)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(size:11pt)
  show figure.caption:set par(first-line-indent:0pt,leading:5pt)
  set math.equation(numbering:"(1)")
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt)
  let sec(k,label)=if has(s(k)){heading(numbering:none,label);s(k);parbreak()}
  let safe(k,label)=if named{sec(k,label)}else{sec(k+"-blind",label)}
  let title()=if has(meta.title){block(width:100%,below:12pt,sticky:true,text(size:16pt,weight:"bold",meta.title))}
  let units(x)=x.at("affiliation_list",default:()).filter(u=>has(u.name))
  let orgs=a.map(units).flatten().dedup(key:u=>u.name)
  let titlepage()={
    title()
    if named and a.len()>0{
      block(width:100%,below:8pt,a.map(x=>[
        #x.name
        #let marks=units(x).map(u=>numbering("a",orgs.position(v=>v.name==u.name)+1)).join(",")
        #if has(marks){super(marks)}
        #if x.at("corresponding",default:false){super("*")}
        #if x.at("equal_contribution",default:false){footnote([Equal contributor: #x.name.])}
        #if has(x.at("present_address",default:"")){footnote([Present address: #x.present_address])}
        #if has(x.at("note",default:"")){footnote(x.note)}
      ]).join(", "))
      for (i,u) in orgs.enumerate(){block(width:100%,text(size:11pt,[#super(numbering("a",i+1)) #u.name]))}
      for x in a{
        if has(x.at("address",default:"")){block([#x.name: #x.address])}
        if x.at("corresponding",default:false) or has(x.at("email",default:"")){block([#x.name#if x.at("corresponding",default:false){[ (Corresponding author)]}#if has(x.at("email",default:"")){[: #x.email]}])}
        if has(x.at("orcid",default:"")){block([#x.name: #x.orcid])}
        if has(x.at("phone",default:"")){block([#x.name: #x.phone])}
      }
      sec("contact-details",[Correspondence])
      sec("group-authorship",[Group authorship])
      sec("author-note",[Author note])
    }
  }
  let abs-fields=("abstract","abstract-objective","abstract-methods","abstract-results","abstract-conclusions","abstract-practice-implications","abstract-discussion")
  let labels=if kind=="discussion"{(("abstract-objective",[Objectives]),("abstract-discussion",[Discussion]),("abstract-conclusions",[Conclusions]))}else{(("abstract-objective",[Objectives]),("abstract-methods",[Methods]),("abstract-results",[Results]),("abstract-conclusions",[Conclusions]),("abstract-practice-implications",[Practice Implications]))}
  let abstract()=if abs-fields.any(k=>has(s(k))){
    if reflect{
      if part=="complete"{heading(numbering:none)[Abstract];abs-fields.map(s).filter(has).join([ ])}
      else{block([The abstract is not part of a Reflective Practice submission.])}
    }else{
      heading(numbering:none)[Abstract]
      if has(s("abstract")){s("abstract");parbreak()}
      for (k,label) in labels{if has(s(k)){block([#strong(label): #s(k)])}}
      let extra=abs-fields.filter(k=>k!="abstract" and not labels.any(x=>x.first()==k)).map(s).filter(has)
      if extra.len()>0{extra.join([ ])}
    }
  }
  let bib()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:11pt,leading:6pt,entry-spacing:4pt,hanging-indent:12pt)}
    else{s("bib_manual")}
  }
  let type-name=(research:"Research Paper",review:"Review Article",brief:"Brief Research Report",reflective:"Reflective Practice",intervention:"Intervention development and co-design",discussion:"Discussion Paper").at(kind,default:"Research Paper")
  let body()={
    if reflect{show heading:h=>block(width:100%,above:6pt,below:6pt,h.body);s("body")}
    else{s("body")}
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
    let nodes=b.at("children",default:(b,))
    let starts=range(nodes.len()).filter(i=>nodes.at(i).func()==heading and nodes.at(i).at("depth",default:1)==1)
    for i in range(calc.max(1,starts.len())){
      let letter=numbering("A",i+1)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      {
        set figure(numbering:n=>numbering("A.1",i+1,n))
        set math.equation(numbering:n=>[(#numbering("A.1",i+1,n))])
        show heading.where(level:1):h=>block(width:100%,above:12pt,below:6pt,sticky:true,strong([Appendix #letter#if h.body!=[Appendix]{[. #h.body]}]))
        if starts.len()==0{heading(numbering:none,[Appendix #letter])}
        nodes.slice(if i==0{0}else{starts.at(i)},starts.at(i+1,default:nodes.len())).join()
      }
    }
  }
  let coi()={
    let value=s(if named{"competing-interests"}else{"competing-interests-blind"})
    if has(value) or g("conflict_status",d:"unspecified")=="none"{
      heading(numbering:none)[Declaration of competing interest]
      if has(value){value}else{[The authors declare no competing interests.]}
    }
  }
  if part=="title-page"{titlepage();return}
  if part=="cover"{if named{title();block([Article type: #type-name]);sec("cover-letter",[Cover letter]);sec("reviewer-suggestions",[Suggested reviewers])};return}
  if part=="response"{if named{title();sec("reviewer-response",[Response to reviewers])};return}
  if part=="highlights"{sec("highlights",[Highlights]);return}
  if part=="declarations"{title();coi();return}
  if part=="supplement"{title();sec("supplementary",[Supplementary material]);sec("supplementary-caption",[Supplementary file caption]);return}
  if part=="reporting-checklist"{title();sec("reporting-checklist",[Reporting checklist]);return}
  if part in ("figures","tables","captions"){
    set footnote.entry(separator:none)
    source-art(s("body"));source-art(s("tables"));source-art(s("figures"));source-art(appendix())
    if part=="captions"{heading(numbering:none)[Figure captions];s("figure-legends")}
    separate-art(if part=="tables"{table}else{image},legends:part=="captions")
    return
  }
  titlepage()
  if kind=="research" and has(g("journal_section")) and g("journal_section")!="unspecified"{block([#g("journal_section")])}
  abstract()
  if has(s("trial-registration")){block([#strong[Trial registration:] #s("trial-registration")])}
  if meta.keywords_list.len()>0{block([#strong[Keywords:] #meta.keywords_list.join("; ")])}
  if part=="main"{
    source-art(body(),main:true,tables:false)
    source-art({s("tables");s("figures")},main:true,tables:false)
  }else{
    body();sec("tables",[Tables]);sec("figures",[Figures])
  }
  safe("ethics-statement",[Ethics statement])
  safe("consent",[Consent])
  if named{sec("author-contributions",[CRediT authorship contribution statement]);sec("funding",[Funding])}
  coi()
  safe("data-availability",[Data availability])
  safe("ai-declaration",[Declaration of generative AI and AI-assisted technologies in the manuscript preparation process])
  if named{sec("acknowledgements",[Acknowledgements])}
  bib()
  if part=="main"{source-art(appendix(),main:true,tables:false)}else{appendix()}
  if part=="main"{
    context{if query(<export-art>).any(m=>m.value.kind==image) or has(s("figure-legends")){heading(numbering:none)[Figure captions];separate-art(image,legends:true);s("figure-legends")}}
    if has(s("highlights")){block([Highlights are supplied separately.])}
    if has(s("reporting-checklist")){block([The completed reporting checklist is supplied as supplementary material.])}
    if has(s("supplementary")){block([Supplementary material is supplied separately.])}
    if has(s("supplementary-caption")){sec("supplementary-caption",[Supplementary file caption])}
    if named and has(s("cover-letter")){block([The cover letter is supplied separately.])}
  }else{
    sec("figure-legends",[Figure captions])
    if has(s("highlights")){pagebreak(weak:true);sec("highlights",[Highlights])}
    if has(s("reporting-checklist")){pagebreak(weak:true);sec("reporting-checklist",[Reporting checklist])}
    if has(s("supplementary")){pagebreak(weak:true);sec("supplementary",[Supplementary material])}
    sec("supplementary-caption",[Supplementary file caption])
    if named{sec("cover-letter",[Cover letter]);sec("reviewer-suggestions",[Suggested reviewers]);sec("reviewer-response",[Response to reviewers])}
  }
}
