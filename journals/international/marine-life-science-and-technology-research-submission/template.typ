#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let g(k,d:"")=meta.at(k,default:d)
  let mode=g("document_part",d:"manuscript")
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let s(k)=slots.at(if meta.is_blind and k in ("data-availability","ethics-statement","consent","competing-interests","declarations"){k+"-blind"}else{k},default:none)
  let has(v)=v not in (none,"",[],[ ],())
  let present(k)=has(s(k))
  let end-tables=true
  let lead=7.25pt
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:bottom+center)
  set text(font:latin-serif,size:10pt,lang:meta.lang_code,hyphenate:false,top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,first-line-indent:0pt,justify:false)
  set par.line(numbering:n=>text(size:8pt,str(n)),numbering-scope:"document",number-margin:left,number-align:right,number-clearance:9pt) if g("line_numbers",d:true) and mode in ("manuscript","revision","complete")
  show raw:set par.line(numbering:none)
  show figure:set par.line(numbering:none)
  show footnote.entry:set par.line(numbering:none)
  set heading(numbering:none)
  show heading:set text(size:10pt,weight:"bold")
  show heading:set block(width:100%,above:lead+6pt,below:lead,sticky:true)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(style:"italic",weight:"regular")
  set figure(numbering:"1",gap:6pt)
  set figure.caption(separator:[ ])
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  set table(align:left+top,inset:4pt,stroke:(x,y)=>if y==0{(top:.75pt,bottom:.5pt)}else{none})
  show table.cell:set par(leading:lead,spacing:4pt)
  set math.equation(numbering:"(1)",number-align:right)
  let title()=if has(meta.title){block(width:100%,sticky:true,below:lead,align(center,strong(meta.title)))}
  let sect(k,h)=if present(k){heading(numbering:none,h);s(k);parbreak()}
  let mandated(k,h)={heading(numbering:none,h);if present(k){s(k);parbreak()}}
  let title-page()={
    if has(g("running_head")){block([#g("running_head")])}
    title()
    if named{
      for a in authors{
        block(width:100%,strong(a.name))
        for u in a.at("affiliation_list",default:()){if has(u.at("name",default:"")){block(u.name)}}
        if has(a.at("address",default:"")){block(a.address)}
        if has(a.at("email",default:"")){block([#if a.at("corresponding",default:false){[Corresponding author: ]}#a.email])}
        if has(a.at("orcid",default:"")){block([ORCID: #a.orcid])}
        if has(a.at("present_address",default:"")){block([Present address: #a.present_address])}
      }
    }
    if named{sect("funding",[Funding]);sect("acknowledgements",[Acknowledgements])}
  }
  let front()={title-page();sect("abstract",[Abstract]);if meta.keywords_list.len()>0{block([*Keywords:* #meta.keywords_list.join(", ")])}}
  let refs()=if present("bibliography") or present("bib_manual"){
    heading(numbering:none)[References]
    if present("bibliography"){render-bib(s("bibliography"),size:10pt,leading:lead,entry-spacing:lead)}else{s("bib_manual")}
  }
  show footnote.entry:f=>context{
    if not query(<mlst-table-note>).any(m=>m.value.loc==f.note.location()){f}
  }
  let table-body(body)=context{
    let start=here()
    counter("mlst-table-note").update(0)
    {
      show footnote:f=>{
        counter("mlst-table-note").step()
        context{
          let mark=numbering("a",counter("mlst-table-note").get().first())
          [#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<mlst-table-note>]
        }
      }
      body
    }
    context{
      for m in query(selector(<mlst-table-note>).after(start).before(here())){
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
  let main-content()={s("body");s("tables");s("figures")}
  let capture(content,source-only:false)={
    show figure:f=>context{
      let p=oni-parts(f)
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      let body=if p==none{f.body}else{p.body}
      let cap=if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title}
      if f.kind==image or (f.kind==table and (source-only or end-tables)){
        pdf.artifact([#metadata((kind:f.kind,n:n,body:body,title:cap,note:if p==none{none}else{p.note},translated:if p==none{none}else{p.translated},footnotes:if p==none{none}else{p.footnotes}))<mlst-art>])
        if not source-only{
          if f.kind==image{
            block(width:100%,align(center,emph([Fig. #n original image is supplied separately; its legend appears at the end.])))
          }else{block(width:100%,align(center,emph([Table #n#if mode=="revision"{[ is supplied separately.]}else{[ appears at the end of the manuscript.]}])))}
        }
      }else if not source-only{f}
    }
    if end-tables or source-only{
      show table:t=>pdf.artifact([#metadata((kind:table,n:none,body:t,title:none,note:none,translated:none,footnotes:none))<mlst-art>#if not source-only{block(width:100%,align(center,emph([Table#if mode=="revision"{[ is supplied separately.]}else{[ appears at the end of the manuscript.]}])))}])
      content
    }else{content}
  }
  let deferred(kind,legends:false)=context{
    for r in query(<mlst-art>).map(m=>m.value).filter(r=>r.kind==kind){
      if not legends{pagebreak(weak:true)}
      if kind==table{
        if r.n!=none or r.title!=none{block(width:100%,sticky:true,below:6pt,[#strong[Table #r.n] #r.title])}
        if mode!="revision"{table-body(r.body)
          if r.translated!=none{r.translated}
          if r.note!=none{r.note}
          if r.footnotes!=none{r.footnotes}
        }
      }else if legends{
        if r.n!=none or r.title!=none{block(width:100%,sticky:true,below:6pt,[#strong[Fig. #r.n] #r.title])}
        if r.translated!=none{r.translated}
        if r.note!=none{r.note}
        if r.footnotes!=none{r.footnotes}
      }else{align(center,r.body);if r.n!=none{block(align(center,[Fig. #r.n]))}}
    }
  }
  let declarations()={
    if named{sect("acknowledgements",[Acknowledgements]);sect("author-contributions",[Authors’ Contributions])}
    sect("data-availability",[Data Availability])
    heading(numbering:none)[Statements and Declarations]
    if present("declarations"){s("declarations");parbreak()}
    heading(level:2,numbering:none)[Conflicts of Interest]
    if present("competing-interests"){s("competing-interests")}else if named and g("no_competing_interests",d:false){[The authors declare no competing interests.]}
    sect("ethics-statement",[Animal and Human Rights Statement])
    sect("consent",[Consent])
  }
  let support()={
    set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    counter(figure.where(kind:table)).update(0)
    counter(figure.where(kind:image)).update(0)
    sect("appendix",[Appendix])
    sect("supplementary",[Supplementary material])
  }
  if mode in ("figures","tables"){
    {
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show footnote:none
      pdf.artifact(capture({s("abstract");main-content()},source-only:true))
    }
    deferred(if mode=="figures"{image}else{table})
  }else if mode=="supplement"{title();block([Marine Life Science & Technology]);if named{authors.map(a=>a.name).join(", ");parbreak();for a in authors{for u in a.at("affiliation_list",default:()){if has(u.at("name",default:"")){block(u.name)}};if a.at("corresponding",default:false) and has(a.at("email",default:"")){block(a.email)}}};support();refs()}
  else if mode=="title-page"{title-page()}
  else if mode=="cover-letter"{if named{title();sect("cover-letter",[Cover letter])}}
  else{
    capture({front();main-content()})
    declarations()
    refs()
    deferred(table)
    pagebreak(weak:true)
    sect("figure-legends",[Figure legends])
    deferred(image,legends:true)
    if mode=="complete"{
      deferred(image)
      if present("appendix") or present("supplementary"){pagebreak(weak:true);support()}
      if named{sect("cover-letter",[Cover letter])}
    }else{
      if present("appendix") or present("supplementary"){block([Supplementary material is supplied separately.])}
      if named and present("cover-letter"){block([Cover letter is supplied separately.])}
    }
  }
}
