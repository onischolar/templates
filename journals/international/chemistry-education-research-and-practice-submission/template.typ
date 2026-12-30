#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:[])
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],(),[ ])
  let part=g("document_part",d:"main")
  let a=if meta.is_blind{()}else{meta.authors}
  let named=not meta.is_blind
  set document(title:if has(meta.title){meta.title}else{"Manuscript"},author:a.map(x=>x.name))
  set page(paper:"a4",margin:24mm,numbering:"1",number-align:bottom+right)
  set text(font:latin-serif,size:12pt,top-edge:1em,bottom-edge:0pt,lang:meta.lang_code)
  set par(first-line-indent:0pt,leading:8.7pt,spacing:8.7pt,justify:false)
  set heading(numbering:none)
  show heading:set text(font:latin-sans,size:12pt,weight:"bold")
  show heading:set block(width:100%,above:12pt,below:6pt,sticky:true)
  show heading.where(level:1):set text(size:14pt)
  show heading.where(level:3):set text(style:"italic")
  set figure(gap:6pt)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(size:10pt,font:latin-sans)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt)
  set table(inset:4pt)
  show table:set text(size:10pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt)
  let symbols=("†","‡","§","¶","║")
  set footnote(numbering:n=>symbols.at(calc.rem(n - 1,symbols.len())) * (calc.floor((n - 1)/symbols.len()) + 1))
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt)
  set math.equation(numbering:"(1)")
  let units(x)=x.at("affiliation_list",default:()).filter(u=>has(u.name))
  let orgs=a.map(units).flatten().dedup(key:u=>u.name)
  let title(with-note:false)=if has(meta.title){block(width:100%,below:10pt,sticky:true,text(size:18pt,font:latin-sans,weight:"bold",[#meta.title#if with-note and named and has(s("title-note")){footnote(s("title-note"))}]))}
  let sec(k,label)=if has(s(k)){heading(numbering:none,label);s(k);parbreak()}
  let identity()=if named and a.len()>0{
    block(width:100%,below:8pt,a.map(x=>[
      #x.name
      #let marks=units(x).map(u=>numbering("a",orgs.position(v=>v.name==u.name)+1)).join(",")
      #if has(marks){super(marks)}
      #if x.at("corresponding",default:false){super("*")}
      #if x.at("equal_contribution",default:false){footnote([Equal contribution: #x.name.])}
      #if has(x.at("present_address",default:"")){footnote([Present address: #x.present_address])}
      #if has(x.at("note",default:"")){footnote(x.note)}
    ]).join([, ],last:[ and ]))
    for (i,u) in orgs.enumerate(){block(width:100%,text(size:10pt,style:"italic",[#super(numbering("a",i+1)) #u.name]))}
    for x in a{
      if x.at("corresponding",default:false) or has(x.at("email",default:"")){block(width:100%,text(size:10pt,[#x.name#if x.at("corresponding",default:false){[ (corresponding author)]}#if has(x.at("email",default:"")){[: #x.email]}]))}
      if has(x.at("orcid",default:"")){block(width:100%,text(size:10pt,[#x.name: #x.orcid]))}
    }
  }
  let front()={
    title(with-note:true)
    identity()
    let abs=("abstract","abstract-objective","abstract-methods","abstract-results","abstract-conclusions").map(s).filter(has)
    if abs.len()>0{heading(numbering:none)[Abstract];{show parbreak:[ ];abs.join([ ])};parbreak()}
    if meta.keywords_list.len()>0{block([#strong[Keywords:] #meta.keywords_list.join("; ")])}
  }
  let private-sec(k,label)=if named{sec(k,label)}else{sec(k+"-blind",label)}
  let refs()={
    if has(s("bibliography")) or has(s("bib_manual")){
      heading(numbering:none)[References]
      if has(s("bibliography")){render-bib(s("bibliography"),size:11pt,leading:6pt,entry-spacing:5pt,hanging-indent:12pt)}
      else{s("bib_manual")}
    }
  }
  let note-content(x)=if has(x){
    show footnote:f=>{
      counter("cerp-body-note").step()
      context{let n=counter("cerp-body-note").get().first();[#super(str(n))#metadata((n:n,loc:f.location(),body:f.body))<cerp-endnote>]}
    }
    x
  }
  show footnote.entry:f=>context{
    if not query(<cerp-endnote>).any(m=>m.value.loc==f.note.location()) and not query(<export-table-note>).any(m=>m.value.loc==f.note.location()) and not query(<export-hidden-note>).any(m=>m.value==f.note.location()){f}
  }
  let sym(n)=symbols.at(calc.rem(n - 1,symbols.len())) * (calc.floor((n - 1)/symbols.len()) + 1)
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
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      {
        let letter=numbering("A",i+1)
        set figure(numbering:n=>[#letter#n])
        set math.equation(numbering:n=>[(#letter#n)])
        show heading.where(level:1):h=>block(width:100%,above:12pt,below:6pt,sticky:true,strong([Appendix #letter#if h.body!=[Appendix]{[. #h.body]}]))
        if starts.len()==0{heading(numbering:none,[Appendix #letter])}
        nodes.slice(if i==0{0}else{starts.at(i)},starts.at(i+1,default:nodes.len())).join()
      }
    }
  }
  let supplement()={
    title()
    if named and a.len()>0{block(a.map(x=>x.name).join(", "));for (i,u) in orgs.enumerate(){block(u.name)}}
    heading(numbering:none)[Supplementary Information]
    counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)
    set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    s("supplementary-information")
    s("supplement")
  }
  let toc()={
    if has(s("toc-graphic")){s("toc-graphic")}
    if has(s("toc-text")){s("toc-text")}
  }
  let titlepage()={
    title(with-note:true)
    identity()
    if named{sec("acknowledgements",[Acknowledgements]);sec("author-contributions",[Author contributions]);sec("funding",[Funding])}
  }
  if part=="title"{titlepage();return}
  if part=="cover"{if named{title();sec("cover-letter",[Cover letter]);sec("reviewer-suggestions",[Suggested reviewers])};return}
  if part=="response"{if named{title();sec("reviewer-response",[Response to reviewers])};return}
  if part=="supplement"{supplement();refs();return}
  if part=="toc"{toc();return}
  if part in ("figures","tables"){
    source-art(s("body"));source-art(s("figures"));source-art(s("tables"));source-art(appendix())
    separate-art(if part=="tables"{table}else{image})
    return
  }
  front()
  if has(s("body")){note-content(s("body"))}
  if has(s("tables")){note-content(s("tables"))}
  if has(s("figures")){note-content(s("figures"))}
  note-content(appendix())
  private-sec("ethics",[Ethical approval])
  private-sec("consent",[Consent])
  if named{sec("author-contributions",[Author contributions]);sec("funding",[Funding])}
  let conflict=s(if named{"competing-interests"}else{"competing-interests-blind"})
  let legacy-conflict=s(if named{"conflicts"}else{"conflicts-blind"})
  if has(conflict) or has(legacy-conflict) or g("conflict_status",d:"unspecified")=="none"{
    heading(numbering:none)[Conflicts of interest]
    if has(conflict) or has(legacy-conflict){(conflict,legacy-conflict).filter(has).join(parbreak())}
    else{[There are no conflicts to declare.]}
  }
  private-sec("data-availability",[Data availability])
  if named{sec("acknowledgements",[Acknowledgements])}
  private-sec("ai-declaration",[Declaration of AI use])
  context{
    let notes=query(<cerp-endnote>)
    if notes.len()>0 or has(s("notes")){
      heading(numbering:none)[Notes]
      if has(s("notes")){s("notes");parbreak()}
      for m in notes{block([#m.value.n. #m.value.body])}
    }
  }
  refs()
  if part=="complete"{
    if has(s("supplementary-information")) or has(s("supplement")){pagebreak(weak:true);supplement()}
    if has(s("toc-graphic")) or has(s("toc-text")){pagebreak(weak:true);heading(numbering:none)[Table of contents entry];toc()}
    if named{sec("cover-letter",[Cover letter]);sec("reviewer-suggestions",[Suggested reviewers]);sec("reviewer-response",[Response to reviewers])}
  }else{
    if has(s("supplementary-information")) or has(s("supplement")){block([Supplementary information is supplied separately.])}
    if has(s("toc-graphic")) or has(s("toc-text")){block([Table of contents entry is supplied separately.])}
  }
}
