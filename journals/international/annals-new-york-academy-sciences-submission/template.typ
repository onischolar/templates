#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let g(k,d:"")=meta.at(k,default:d)
  let mode=g("document_part",d:"manuscript")
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let s(k)=slots.at(if meta.is_blind and k in ("competing-interests","data-availability","ethics-statement","consent"){k+"-blind"}else{k},default:none)
  let has(v)=v not in (none,"",[],[ ],())
  let present(k)=has(s(k))
  let lead=15.6pt
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:bottom+center)
  set text(font:latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,first-line-indent:0pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:lead+6pt,below:lead,sticky:true)
  show heading.where(level:1):set align(left)
  show heading.where(level:2):set align(left)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):set text(style:"italic",weight:"regular")
  show heading.where(level:5).or(heading.where(level:6),heading.where(level:7),heading.where(level:8),heading.where(level:9)):set text(style:"italic",weight:"regular")
  set figure(numbering:"1",gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  set table(align:left+top,inset:4pt,stroke:(x,y)=>if y==0{(top:.75pt,bottom:.5pt)}else{none})
  show table.cell:set par(leading:lead,spacing:4pt)
  set math.equation(numbering:"(1)",number-align:right)
  let title()=if has(meta.title){block(width:100%,sticky:true,below:lead,align(center,strong(meta.title)))}
  let sect(k,h)=if present(k){heading(numbering:none,h);s(k);parbreak()}
  let graphical()=if present("graphical-text") or present("graphical-abstract"){
    heading(numbering:none)[Graphical Abstract]
    if present("graphical-text"){s("graphical-text");parbreak()}
    if present("graphical-abstract"){
      {show figure:f=>f.body;s("graphical-abstract")}
    }
  }
  let front()={
    title()
    if named{
      for a in authors{
        block(width:100%,[#strong(a.name)#if has(a.at("present_address",default:"")){footnote([Present address: #a.present_address])}])
        for u in a.at("affiliation_list",default:()){if has(u.at("name",default:"")){block(u.name)}}
        if has(a.at("address",default:"")){block(a.address)}

        if has(a.at("email",default:"")){block([#if a.at("corresponding",default:false){[Corresponding author: ]}#a.email])}
        if has(a.at("orcid",default:"")){block([ORCID: #a.orcid])}
      }
    }
    sect("abstract",[Abstract])
    if meta.keywords_list.len()>0{block([*Keywords:* #meta.keywords_list.join(", ")])}
    graphical()
    if present("graphical-abstract"){counter(figure.where(kind:image)).update(0)}
  }
  let refs()=if present("bibliography") or present("bib_manual"){
    heading(numbering:none)[References]
    if present("bibliography"){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead,hanging-indent:.5in)}else{s("bib_manual")}
  }
  let table-body(body)=context{
    let start=here()
    counter("export-table-note").update(0)
    {
      show footnote:f=>{
        counter("export-table-note").step()
        context{
          let mark=numbering("a",counter("export-table-note").get().first())
          [#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<export-table-note>]
        }
      }
      body
    }
    context{
      for m in query(selector(<export-table-note>).after(start).before(here())){
        block(width:100%,above:4pt,[#super(m.value.mark) #m.value.body])
      }
    }
  }
  show footnote.entry:e=>context{if not query(<hidden-note>).any(m=>m.value==e.note.location()) and not query(<export-table-note>).any(m=>m.value.loc==e.note.location()){e}}
  let capture(content,source-only:false)={
    show figure:f=>context{
      if f.kind in (table,image){
        let p=oni-parts(f)
        let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
        let body=if p==none{f.body}else{p.body}
        let caption=if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title}
        pdf.artifact([#metadata((kind:f.kind,n:n,body:body,title:caption,note:if p==none{none}else{p.note},translated:if p==none{none}else{p.translated},footnotes:if p==none{none}else{p.footnotes}))<art>])
        if not source-only{block(width:100%,align(center,emph([#if f.kind==table{[Table]}else{[Figure]} #n is supplied separately.])))}
      }else if not source-only{f}
    }
    show table:t=>pdf.artifact([#metadata((kind:table,n:none,body:t,title:none,note:none,translated:none,footnotes:none))<art>#if not source-only{block(width:100%,align(center,emph([Table is supplied separately.])))}])
    if source-only{
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<hidden-note>])}
      pdf.artifact(content)
    }else{content}
  }
  let deferred(kind,legends:false)=context{
    let items=query(<art>).map(m=>m.value).filter(r=>r.kind==kind)
    for (i,r) in items.enumerate(){
      if not legends{pagebreak(weak:true)}
      if kind==table{
        if r.n!=none or r.title!=none{block(width:100%,sticky:true,below:6pt,[#strong[Table #r.n.] #r.title])}
        table-body(r.body)
        if r.translated!=none{r.translated}
        if r.note!=none{r.note}
        if r.footnotes!=none{r.footnotes}
      }else if legends{
        if r.n!=none or r.title!=none{block(width:100%,below:6pt,[#strong[Figure #r.n.] #r.title])}
        if r.translated!=none{r.translated}
        if r.note!=none{r.note}
      }else{align(center,r.body);if r.n!=none{block(align(center,[Figure #r.n]))}}
    }
  }
  let declarations()={
    if named and (present("acknowledgements") or present("funding")){
      heading(numbering:none)[Acknowledgments]
      if present("acknowledgements"){s("acknowledgements");parbreak()}
      if present("funding"){s("funding");parbreak()}
    }
    if named and (authors.len()>1 or present("author-contributions")){
      heading(numbering:none)[Author Contributions]
      if present("author-contributions"){s("author-contributions");parbreak()}
    }
    heading(numbering:none)[Competing Interest]
    if present("competing-interests"){s("competing-interests")}else if named and g("no_competing_interests",d:false){[The authors declare no conflicts of interest.]}
    heading(numbering:none)[Data Availability Statement]
    if present("data-availability"){s("data-availability")}
    sect("ethics-statement",[Ethics approval])
    sect("consent",[Informed consent])
  }
  let main()={s("body");s("tables");s("figures")}
  let supplement()={
    set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    counter(figure.where(kind:table)).update(0)
    counter(figure.where(kind:image)).update(0)
    sect("appendix",[Appendix])
    sect("supplementary",[Supplementary material])
  }
  if mode in ("figures","tables"){
    set footnote.entry(separator:none)
    capture({s("abstract");main()},source-only:true)
    deferred(if mode=="figures"{image}else{table})
  }else if mode=="supplement"{title();supplement();refs()}
  else if mode=="graphical-abstract"{title();graphical()}
  else if mode=="cover-letter"{if named{title();sect("cover-letter",[Cover letter])}}
  else{
    front()
    capture(main())
    declarations()
    refs()
    context{if query(<art>).any(m=>m.value.kind==image) or present("figure-legends"){heading(numbering:none)[Figure legends]}}
    deferred(image,legends:true)
    if present("figure-legends"){s("figure-legends");parbreak()}
    if mode=="complete"{
      deferred(table)
      deferred(image)
      if present("appendix") or present("supplementary"){pagebreak(weak:true);supplement()}
      if named{sect("cover-letter",[Cover letter])}
    }else{
      if present("appendix") or present("supplementary"){block([Supplementary material is submitted separately.])}
      if named and present("cover-letter"){block([Cover letter is supplied separately.])}
    }
  }
}
