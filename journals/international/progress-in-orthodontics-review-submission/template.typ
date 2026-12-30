#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:))={
  show:oni-academic-defaults
  let s(k)=slots.at(k,default:[])
  let has(x)=x not in (none,"",[],(),[ ])
  let g(k,d:"")=meta.at(k,default:d)
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let mode=g("document_part",d:"manuscript")
  let ai=if named{"declaration-of-generative-ai"}else{"anonymous-declaration-of-generative-ai"}
  let title=if meta.title==""{"Manuscript"}else{meta.title}
  set document(title:title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:bottom+right)
  set text(font:latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(above:18pt,below:15.6pt,sticky:true)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  set par.line(numbering:if g("line_numbers",d:true) and mode in ("manuscript","complete"){"1"}else{none},numbering-scope:"document",number-align:right,number-margin:left,number-clearance:10pt)
  show par.line:set text(size:9pt,weight:"regular")
  set math.equation(numbering:"(1)")
  set figure(numbering:"1",gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure:set par.line(numbering:none)
  show figure.caption:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  show figure.caption:it=>context block(width:100%,sticky:it.position==top,[#if it.numbering!=none{strong([#it.supplement #it.counter.display(it.numbering). ])}#it.body])
  set table(inset:(x:4pt,y:4pt),align:left+top,stroke:(_,y)=>(top:if y==0{.5pt},bottom:if y==0{.5pt}))
  show table:set text(size:10pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show table:t=>block(breakable:true,stroke:(bottom:.5pt),t)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show footnote.entry:set par.line(numbering:none)
  set footnote.entry(separator:none) if mode=="figures"
  show raw.where(block:true):oni-raw-block
  show footnote.entry:f=>context {if not query(<review-table-note>).any(m=>m.value.loc==f.note.location()) and not query(<hidden-image-note>).any(m=>m.value==f.note.location()){f}}
  let table-body(body)=context {
    let start=here()
    counter("review-table-note").update(0)
    {
      show footnote:f=>{
        counter("review-table-note").step()
        context {
          let mark=numbering("a",counter("review-table-note").get().first())
          [#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<review-table-note>]
        }
      }
      body
    }
    context for m in query(selector(<review-table-note>).after(start).before(here())){
      block(width:100%,above:4pt,[#super(m.value.mark) #m.value.body])
    }
  }
  show:oni-figures.with(layout:p=>{
    if p.kind==table{
      p.words
      if p.above{p.captions;v(6pt,weak:true)}
      table-body(p.body)
      if not p.above{v(6pt,weak:true);p.captions}
      if p.note!=none{block(width:100%,p.note)}
      p.footnotes
    }else{oni-figure-layout(p)}
  })
  let sec(k,label,l:1)=if has(s(k)){heading(level:l,label);s(k)}
  let graphic-alt(c)={
    if c==none{return ()}
    if c.func()==image{return (c.at("alt",default:none),)}
    let children=c.at("children",default:())
    if c.has("body"){children.push(c.body)}
    children.map(graphic-alt).flatten()
  }
  let collect(f,show-notice:false)=context {
    let p=oni-parts(f)
    let v=if p==none{(body:f.body,title:if f.caption==none{none}else{f.caption.body},translated:none,note:none,footnotes:none)}else{p}
    let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
    let descriptions=graphic-alt(v.body).filter(has)
    let alt=if descriptions.len()>0{descriptions.join("; ")}else{f.at("alt",default:none)}
    pdf.artifact([#metadata((n:n,supplement:f.supplement,body:v.body,title:v.title,translated:v.translated,note:v.note,footnotes:v.footnotes,alt:alt))<review-figure>])
    if show-notice{block(width:100%,[#if n==none{[Figure artwork]}else{[#f.supplement #n]} is supplied separately.])}
  }
  let source-art(x)={
    set figure(alt:"Source element")
    show image:none
    show figure.where(kind:image):f=>collect(f)
    show figure.where(kind:table):none
    show table:none
    show heading:set heading(bookmarked:false,outlined:false)
    show selector(text).or(heading,ref,math.equation,list,enum,parbreak,raw,quote,line,rect):none
    show footnote:f=>context {pdf.artifact([#metadata(f.location())<hidden-image-note>])}
    pdf.artifact(x)
  }
  let replay(graphics:false)=context {
    let items=query(<review-figure>).map(x=>x.value)
    if items.len()>0 and not graphics{heading[Figure Legends]}
    for (i,p) in items.enumerate(){
      if graphics{
        if i>0{pagebreak(weak:true)}
        {
          figure(p.body,kind:image,supplement:p.supplement,caption:p.title,numbering:if p.n==none{none}else{_=>p.n},alt:if has(p.alt){p.alt}else{"Figure"})
        }
      }else if p.n!=none or p.title!=none{block(width:100%,[#if p.n!=none{strong([#p.supplement #p.n. ])}#if p.title!=none{p.title}])}
      if p.translated!=none{block(p.translated)}
      if p.note!=none{block(p.note)}
      p.footnotes
    }
  }
  let units(x)=x.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  let front()={
    block(width:100%,below:12pt,sticky:authors.len()>0,text(size:14pt,weight:"bold",title))
    if authors.len()>0 {
      block(width:100%,authors.map(x=>[#x.name#super(units(x).map(u=>str(orgs.position(v=>v==u)+1)).join(","))]).join(", "))
      for (i,u) in orgs.enumerate(){block(width:100%,[#super(str(i+1)) #u])}
      for x in authors{
        let em=x.at("email",default:"")
        if x.at("corresponding",default:false){block([Corresponding author: #x.name#if has(em){[, #link("mailto:"+em,em)]}])}
        else if has(em){block([#x.name: #link("mailto:"+em,em)])}
        let id=x.at("orcid",default:"")
        if has(id){block([#x.name, ORCID: #link(if id.starts-with("http"){id}else{"https://orcid.org/"+id},id)])}
        let adr=x.at("present_address",default:"")
        if has(adr){block([#x.name, Present address: #adr])}
        if has(x.at("note",default:"")){block([#x.name: #x.note])}
      }
    }
  }
  let abstract()={
    let cols=(("abstract-background",[Background]),("abstract-objective",[Objective]),("abstract-methods",[Methods]),("abstract-main-text",[Main text]),("abstract-results",[Results]),("abstract-conclusions",[Conclusions]))
    if has(s("abstract")) or cols.any(x=>has(s(x.first()))){
      heading[Abstract]
      s("abstract")
      for (k,l) in cols{if has(s(k)){block(width:100%,[#strong(l) #s(k)])}}
    }
    if meta.keywords_list.len()>0{block([*Keywords:* #meta.keywords_list.join(", ")])}
  }
  let appendices()=if has(s("appendix")){
    set heading(numbering:"A.1",supplement:[Appendix])
    counter(heading).update(0)
    show heading.where(level:1):h=>context block(width:100%,sticky:true,strong([Appendix #counter(heading).display("A") #if h.body!=[Appendix]{h.body}]))
    let x=s("appendix")
    if not x.at("children",default:(x,)).any(n=>n.func()==heading and n.depth==1){heading[Appendix]}
    x
  }
  let body=s("body")
  let nodes=body.at("children",default:(body,))
  let meth=nodes.position(n=>n.func()==heading and lower(n.body.at("text",default:"")) in ("methods","materials and methods","methodology","method"))
  let insert-ai=if meth!=none and has(s(ai)){
    let next=nodes.slice(meth+1).position(n=>n.func()==heading and n.depth<=nodes.at(meth).depth)
    if next==none{nodes.len()}else{meth+1+next}
  }
  let flow()={
    if insert-ai==none{body}else{
      nodes.slice(0,insert-ai).join()
      block([*Use of generative AI:* #s(ai)])
      nodes.slice(insert-ai).join()
    }
    s("tables");s("figures")
    if insert-ai==none{sec(ai,[Use of generative AI],l:2)}
  }
  let declarations()={
    let decls=(("ethics","Ethics approval and consent to participate",false),("consent-publication","Consent for publication",false),("data-availability","Availability of data and materials",false),("competing-interests","Competing interests",false),("funding","Funding",true),("author-contributions","Authors’ contributions",true),("acknowledgements","Acknowledgements",true),("authors-information","Authors’ information",true))
    let na=g("not_applicable_declarations").split(regex("\\s*;\\s*"))
    let required=has(body) or has(s("abstract")) or ("ethics","consent-publication","data-availability","competing-interests","funding","author-contributions","acknowledgements").any(k=>has(s(k)))
    if required or has(s("authors-information")){
      heading[Declarations]
      for (k,t,private) in decls{
        let actual=if named{k}else{"anonymous-"+k}
        if (named or not private or k in na or t in na) and (k!="authors-information" or has(s(actual))){
          heading(level:2,t)
          if has(s(actual)){s(actual)}else if k in na or t in na{[Not applicable]}
        }
      }
    }
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt)}
    else{s("bib_manual")}
  }
  let supp()=if has(s("supplementary")){
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    show figure.where(kind:image):set figure(numbering:"S1")
    show figure.where(kind:table):set figure(numbering:"S1")
    sec("supplementary",[Supplementary Material])
  }
  if mode=="figures"{
    source-art(body);source-art(s("tables"));source-art(s("figures"));source-art(appendices())
    replay(graphics:true);return
  }
  if mode=="supplement"{supp();if has(s("supplementary")){refs()};return}
  if mode=="cover"{if named{heading[Cover Letter];front();s("cover-letter")};return}
  front();abstract()
  {
    show figure.where(kind:image):f=>if mode=="manuscript"{collect(f,show-notice:true)}else{f}
    flow()
  }
  sec("abbreviations",[List of abbreviations])
  declarations()
  if mode=="manuscript" and has(s("supplementary")){block([Supplementary material is supplied separately.])}
  refs()
  {
    show figure.where(kind:image):f=>if mode=="manuscript"{collect(f,show-notice:true)}else{f}
    appendices()
  }
  if mode=="manuscript"{replay()}
  sec("figure-legends",[Figure Legends])
  if mode=="complete"{supp();if named{sec("cover-letter",[Cover Letter])}}
}
