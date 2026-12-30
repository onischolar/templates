#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let g(k,d:"")=meta.at(k,default:d)
  let mode=g("document_part",d:"manuscript")
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let s(k)=slots.at(if meta.is_blind and k in ("data-availability","ethics-statement","consent","competing-interests"){k+"-blind"}else{k},default:none)
  let has(v)=v not in (none,"",[],[ ],())
  let present(k)=has(s(k))
  let end-tables=true
  let lead=15.6pt
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:bottom+center)
  set text(font:latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,first-line-indent:0pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:lead+6pt,below:lead,sticky:true)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(style:"italic",weight:"regular")
  set figure(numbering:"1",gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  set table(align:left+top,inset:4pt,stroke:(x,y)=>if y==0{(top:.75pt,bottom:.5pt)}else{none})
  show table.cell:set par(leading:lead,spacing:4pt)
  set math.equation(numbering:"(1)",number-align:right)
  let title()=if has(meta.title){block(width:100%,sticky:true,below:lead,align(center,strong(meta.title)))}
  let sect(k,h)=if present(k){heading(numbering:none,h);s(k);parbreak()}
  let mandated(k,h)={heading(numbering:none,h);if present(k){s(k);parbreak()}}
  let title-page()={
    title()
    if named{
      for a in authors{
        block(width:100%,strong(a.name))
        for u in a.at("affiliation_list",default:()){if has(u.at("name",default:"")){block(u.name)}}
        if has(a.at("address",default:"")){block(a.address)}
        if has(a.at("email",default:"")){block([#if a.at("corresponding",default:false){[Corresponding author: ]}#a.email])}
        if has(a.at("orcid",default:"")){block([ORCID: #a.orcid])}
      }
    }
    if has(g("running_head")){block([*Running head:* #g("running_head")])}
    if meta.keywords_list.len()>0{block([*Keywords:* #meta.keywords_list.join(", ")])}
    if named{mandated("funding",[Funding]);mandated("acknowledgements",[Acknowledgments])}
  }
  let front()={title-page();pagebreak(weak:true);sect("abstract",[Abstract])}
  let refs()=if present("bibliography") or present("bib_manual"){
    heading(numbering:none)[References]
    if present("bibliography"){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead)}else{s("bib_manual")}
  }
  let graphic-alt(c)={
    if c==none{return ()}
    if c.func()==image{return (c.at("alt",default:none),)}
    let children=c.at("children",default:())
    if c.has("body"){children.push(c.body)}
    children.map(graphic-alt).flatten()
  }
  let alt-line(body,title)={
    let values=graphic-alt(body).filter(a=>has(a) and a!=number-text(title))
    block(width:100%,above:3pt,below:4pt,[Alt text: #if values.len()>0{values.join("; ")}else{[Alternative text not supplied.]}])
  }
  let main-content()={s("body");s("tables");s("figures")}
  let capture(content,source-only:false)={
    show figure:f=>context{
      let p=oni-parts(f)
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      let body=if p==none{f.body}else{p.body}
      let cap=if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title}
      if f.kind==image or (f.kind==table and (source-only or end-tables)){
        pdf.artifact([#metadata((kind:f.kind,n:n,body:body,title:cap,note:if p==none{none}else{p.note},translated:if p==none{none}else{p.translated},footnotes:if p==none{none}else{p.footnotes}))<gpb-art>])
        if not source-only{
          if f.kind==image{
            block(width:100%,sticky:true,below:4pt,[#strong[Figure #n.] #cap])
            alt-line(body,cap)
            if p!=none and p.translated!=none{p.translated}
            if p!=none and p.note!=none{p.note}
            if p!=none and p.footnotes!=none{p.footnotes}
          }else{block(width:100%,align(center,emph([Table #n appears at the end of the manuscript.])))}
        }
      }else if not source-only{f}
    }
    if end-tables or source-only{
      show table:t=>pdf.artifact([#metadata((kind:table,n:none,body:t,title:none,note:none,translated:none,footnotes:none))<gpb-art>#if not source-only{block(width:100%,align(center,emph([Table appears at the end of the manuscript.])))}])
      content
    }else{content}
  }
  let deferred(kind)=context{
    for r in query(<gpb-art>).map(m=>m.value).filter(r=>r.kind==kind){
      pagebreak(weak:true)
      if kind==table{
        if r.n!=none or r.title!=none{block(width:100%,sticky:true,below:6pt,[#strong[Table #r.n.] #r.title])}
        r.body
        if r.translated!=none{r.translated}
        if r.note!=none{r.note}
        if r.footnotes!=none{r.footnotes}
      }else{align(center,r.body);if r.n!=none{block(align(center,[Figure #r.n]))}}
    }
  }
  let declarations()={
    sect("data-availability",[Data availability])
    sect("ethics-statement",[Ethics approval])
    sect("consent",[Consent])
    heading(numbering:none)[Conflicts of interest]
    if present("competing-interests"){s("competing-interests")}else if named and g("no_competing_interests",d:false){[The authors declare no competing interests.]}
    if named {
      mandated("funding",[Funding])
      mandated("acknowledgements",[Acknowledgments])
      sect("author-contributions",[Author contributions])
    }
  }
  let support()={
    set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    counter(figure.where(kind:table)).update(0)
    counter(figure.where(kind:image)).update(0)
    sect("appendix",[Appendix])
    sect("supplementary",[Supplementary material])
  }
  let graphical()={
    if present("graphical-abstract"){show figure:f=>f.body;s("graphical-abstract")}
  }
  if mode in ("figures","tables"){
    {
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show footnote:none
      pdf.artifact(capture({s("abstract");main-content()},source-only:true))
    }
    deferred(if mode=="figures"{image}else{table})
  }else if mode=="supplement"{title();support();refs()}
  else if mode=="graphical-abstract"{graphical()}
  else if mode=="title-page"{title-page()}
  else if mode=="cover-letter"{if named{title();sect("cover-letter",[Cover letter])}}
  else{
    capture({front();main-content()})
    declarations()
    refs()
    sect("figure-legends",[Figure legends])
    deferred(table)
    if mode=="complete"{
      deferred(image)
      if present("appendix") or present("supplementary"){pagebreak(weak:true);support()}
      if present("graphical-abstract"){pagebreak(weak:true);graphical()}
      if named{sect("cover-letter",[Cover letter])}
    }else{
      if present("appendix") or present("supplementary"){block([Supplementary material is supplied separately.])}
      if present("graphical-abstract"){block([Graphical abstract is supplied separately.])}
      if named and present("cover-letter"){block([Cover letter is supplied separately.])}
    }
  }
}
