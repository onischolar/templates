#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let g(k,d:"")=meta.at(k,default:d)
  let mode=g("document_part",d:"manuscript")
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let s(k)=slots.at(if meta.is_blind and k in ("data-availability","competing-interests"){k+"-blind"}else{k},default:none)
  let has(v)=v not in (none,"",[],[ ],())
  let present(k)=has(s(k))
  let lead=15.6pt
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:bottom+center)
  set text(font:latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(leading:lead,spacing:lead,first-line-indent:0pt,justify:false)
  set heading(numbering:"1.1")
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:lead+6pt,below:lead,sticky:true)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(style:"italic",weight:"regular")
  set figure(numbering:"1",gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  set table(align:left+top,inset:4pt,stroke:(x,y)=>if y==0{(top:.75pt,bottom:.5pt)}else{none})
  show table.cell:set par(leading:lead,spacing:lead)
  set math.equation(numbering:"(1)",number-align:right)
  let title()=if has(meta.title){block(width:100%,sticky:true,below:lead,align(center,strong(meta.title)))}
  let sect(k,h)=if present(k){heading(numbering:none,h);s(k);parbreak()}
  let aff(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has)
  let units=authors.map(aff).flatten().dedup()
  let marks(a)=aff(a).map(u=>numbering("a",units.position(x=>x==u)+1)).join(",")
  let title-page()={
    title()
    if named{
      block(width:100%,align(center,authors.map(a=>[#a.name#if has(marks(a)){super(marks(a))}#if a.at("corresponding",default:false){super("*")}#if has(a.at("present_address",default:"")){footnote([Present address: #a.present_address])}]).join(", ")))
      for (i,u) in units.enumerate(){block([#super(numbering("a",i+1)) #u])}
      for a in authors{
        if has(a.at("address",default:"")){block([#a.name: #a.address])}
        if has(a.at("email",default:"")){block([#if a.at("corresponding",default:false){[*Corresponding author:* ]}#a.name: #a.email])}
        if has(a.at("phone",default:"")){block([#a.name telephone: #a.phone])}
        if has(a.at("orcid",default:"")){block([#a.name ORCID: #a.orcid])}
      }
    }
  }
  let graphic()={
    if present("graphical-abstract"){
      show figure:f=>f.body
      show image:set image(width:130mm,height:50mm,fit:"contain")
      align(center,s("graphical-abstract"))
    }
  }
  let front()={
    title-page()
    if present("graphical-abstract"){heading(numbering:none)[Graphical abstract];graphic();counter(figure.where(kind:image)).update(0)}
    else{heading(numbering:none)[Graphical abstract]}
    heading(numbering:none)[Highlights]
    if present("highlights"){s("highlights")}
    sect("abstract",[Abstract])
    if meta.keywords_list.len()>0{block([*Keywords:* #meta.keywords_list.join(", ")])}
    sect("abbreviations",[Abbreviations])
  }
  let refs()=if present("bibliography") or present("bib_manual"){
    heading(numbering:none)[References]
    if present("bibliography"){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead,hanging-indent:1.5em)}else{s("bib_manual")}
  }
  show footnote.entry:f=>context{
    if not query(<brj-table-note>).any(m=>m.value.loc==f.note.location()) and not query(<brj-body-note>).any(m=>m.value==f.note.location()){f}
  }
  let table-body(body)=context{
    let start=here()
    counter("brj-table-note").update(0)
    {
      show footnote:f=>{
        counter("brj-table-note").step()
        context{
          let mark=numbering("a",counter("brj-table-note").get().first())
          [#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<brj-table-note>]
        }
      }
      body
    }
    context{
      for m in query(selector(<brj-table-note>).after(start).before(here())){
        block(width:100%,above:4pt,[#super(m.value.mark) #m.value.body])
      }
    }
  }
  show: oni-figures.with(layout:p=>{
    if p.kind==table{
      p.words
      if p.above{p.captions;v(6pt,weak:true)}
      table-body(p.body)
      if not p.above{v(6pt,weak:true);p.captions}
      if p.note!=none{block(width:100%,above:4pt,p.note)}
    }else{oni-figure-layout(p)}
  })
  let avoid-footnotes(content)={
    show footnote:f=>context{[#pdf.artifact([#metadata(f.location())<brj-body-note>]) (#f.body)]}
    content
  }
  let main-content()={s("body");s("tables");s("figures")}
  let capture(content)={
    show figure:f=>context{
      let p=oni-parts(f)
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      let body=if p==none{f.body}else{p.body}
      let cap=if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title}
      pdf.artifact([#metadata((kind:f.kind,n:n,body:body,title:cap,note:if p==none{none}else{p.note},translated:if p==none{none}else{p.translated},footnotes:if p==none{none}else{p.footnotes}))<brj-art>])
    }
    show table:t=>pdf.artifact([#metadata((kind:table,n:none,body:t,title:none,note:none,translated:none,footnotes:none))<brj-art>])
    show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect,pagebreak):none
    show footnote:f=>context{pdf.artifact([#metadata(f.location())<brj-body-note>])}
    pdf.artifact(content)
  }
  let deferred(kind,legends:false)=context{
    for r in query(<brj-art>).map(m=>m.value).filter(r=>r.kind==kind){
      if not legends{pagebreak(weak:true)}
      if legends{
        if r.n!=none{block(width:100%,sticky:true,[#strong[Figure #r.n.] #r.title])}
      }else if kind==table{
        if r.n!=none or r.title!=none{block(width:100%,sticky:true,below:6pt,[#strong[Table #r.n.] #r.title])}
        table-body(r.body)
      }else{align(center,r.body);if r.n!=none{block(align(center,[Figure #r.n]))}}
      if r.translated!=none{r.translated}
      if r.note!=none{r.note}
      if r.footnotes!=none{r.footnotes}
    }
  }
  let declarations()={
    if named{sect("acknowledgements",[Acknowledgements]);sect("author-contributions",[Author Contributions])}
    heading(numbering:none)[Conflict of Interest]
    if present("competing-interests"){s("competing-interests")}else if named and g("no_competing_interests",d:false){[The authors declare no conflict of interest.]}
    if named{sect("funding",[Funding])}
    sect("data-availability",[Data availability])
  }
  let support()={
    set heading(numbering:(..ns)=>"S"+ns.pos().map(str).join("."))
    set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    counter(heading).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(figure.where(kind:image)).update(0)
    counter(math.equation).update(0)
    sect("appendix",[Supplementary information])
    s("supplementary")
  }
  if mode in ("figures","tables","legends"){
    capture({s("abstract");s("abbreviations");main-content()})
    if mode=="legends"{deferred(image,legends:true);sect("figure-legends",[Figure legends])}
    else{deferred(if mode=="figures"{image}else{table})}
  }else if mode=="supplement"{title();avoid-footnotes(support());refs()}
  else if mode=="graphical-abstract"{set page(width:130mm,height:50mm,margin:0mm,numbering:none);graphic()}
  else if mode=="highlights"{sect("highlights",[Highlights])}
  else if mode=="title-page"{title-page()}
  else if mode=="cover-letter"{if named{title();sect("cover-letter",[Cover letter]);sect("suggested-reviewers",[Suggested reviewers])}}
  else{
    front()
    avoid-footnotes(main-content())
    declarations()
    refs()
    sect("figure-legends",[Figure legends])
    if mode=="complete"{
      if present("appendix") or present("supplementary"){pagebreak(weak:true);avoid-footnotes(support())}
      if named{sect("cover-letter",[Cover letter]);sect("suggested-reviewers",[Suggested reviewers])}
    }else{
      if present("appendix") or present("supplementary"){block([Supplementary information is supplied separately.])}
      if named and (present("cover-letter") or present("suggested-reviewers")){block([Cover letter and reviewer information are supplied separately.])}
    }
  }
}
