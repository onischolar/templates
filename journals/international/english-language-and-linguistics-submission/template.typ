#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind {slots + ("ai-declaration": slots.at("ai-declaration-blind", default: none))} else {slots}
  let review-anonymous = meta.is_blind
  let slots = if review-anonymous {
    let result = slots
    for (original, safe) in (("data-availability", "data-availability-blind"),) {
      if original in result { let _ = result.remove(original) }
      if safe in result { result.insert(original, result.at(safe)) }
    }
    result
  } else { slots }
  show: oni-academic-defaults
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ])
  let mode = g("document_part",d:"manuscript")
  let named = not meta.is_blind and mode in ("title", "review-copy", "manuscript",)
  let authors=if named{g("authors",d:())}else{()}
  let title=g("title")
  let aff(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
  set document(title:title,author:authors.map(a=>a.name))
  let leading=15.6pt
  set page(paper:"a4",margin:1.5in,numbering:"1",number-align:top+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(leading:leading,spacing:leading,justify:false,first-line-indent:0.5in)
  set heading(numbering:"1.1.1")
  show heading:set text(size:12pt,weight:"regular")
  show heading.where(level:1):h=>context block(width:100%,above:leading+4pt,below:leading,sticky:true,smallcaps([#if h.numbering!=none{[#counter(heading).at(h.location()).first() ]}#h.body]))
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):set text(weight:"regular",style:"normal")
  show heading.where(level:5):set text(weight:"bold")
  show heading:set block(width:100%,above:leading+4pt,below:leading,sticky:true)
  show heading:set par(first-line-indent:0pt)
  set figure(gap:6pt)
  set figure.caption(separator:[: ])
  show figure.caption:set text(size:12pt,weight:"regular")
  show figure.where(kind:image):set figure(supplement:[figure])
  show figure.where(kind:table):set figure(supplement:[table])
  show figure.caption:set par(first-line-indent:0pt,leading:leading)
  show figure.caption:c=>context if c.kind in (image,table){
    let prefix=if c.kind==table{[Table]}else{[Figure]}
    block(width:100%,sticky:true,align(center,[
      #prefix#if c.numbering!=none{[ #c.counter.display(c.numbering)]}: #if c.kind==table{emph(c.body)}else{c.body}
    ]))
  }else{c}
  show figure.where(kind:table):set figure.caption(position:top)
  set table(align:left+top,inset:(x:4pt,y:4pt))
  show table.cell:set par(leading:1.8pt,spacing:1.8pt,first-line-indent:0pt)
  show footnote.entry:set text(size:12pt,top-edge:1em,bottom-edge:0pt)
  show footnote.entry:set par(leading:leading,spacing:leading,first-line-indent:0pt)
  show quote.where(block:true):set text(size:12pt)
  show quote.where(block:true):set par(leading:leading,spacing:leading,first-line-indent:0pt)
  set math.equation(numbering:"(1)")
  show raw.where(block:true):oni-raw-block
  let section(t,k)={
    if has(s(k)){
      heading(numbering:none,t)
      s(k)
      parbreak()
    }
  }
  let title-note = (
    s("acknowledgements"),
    if has(s("author-contributions")) {[*Author contributions:* #s("author-contributions")]},
  ).filter(has).join(parbreak())
  let front-title(t:title)=if has(t){
    block(width:100%,above:0pt,below:leading,sticky:true,align(center,[#strong(t)#if named and has(title-note){footnote(title-note)}]))
  }
  let authors-block()={
    set par(first-line-indent:0pt)
    for a in authors{
      let ids=aff(a)
      block(width:100%,sticky:true,align(center,upper(a.name)))
      if ids.len()>0{block(width:100%,align(center,ids.join("; ")))}
    }
  }
  let competing()={
    if has(s("conflicts")){section("Competing interests","conflicts")}
    else if g("conflict_status",d:"unspecified")=="none"{
      heading(numbering:none)[Competing interests]
      [The author(s) declare none.]
    }
  }
  let private()={
    section("Funding","funding")
    section("Ethics statement","ethics")
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    pagebreak(weak:true)
    block(width:100%,above:leading,below:leading,align(center,[REFERENCES]))
    if has(s("bibliography")){
      render-bib(s("bibliography"),size:12pt,leading:leading,entry-spacing:leading,hanging-indent:0.5in)
    }else{s("bib_manual")}
  }
  let appendix()=if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:"Appendix")
    show heading.where(level:1):h=>{
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      context{
        let n=counter(heading).at(h.location()).first()
        block(width:100%,sticky:true,[#"Appendix" #numbering("A",n)#if h.body != [Appendix]{[. #h.body]}])
      }
    }
    let app-number(n)=[#numbering("A",counter(heading).get().first()).#n]
    set figure(numbering:app-number)
    set math.equation(numbering:n=>[(#app-number(n))])
    let contents=s("appendix")
    let nodes=contents.fields().at("children",default:(contents,))
    if not nodes.any(h=>h.func()==heading and (h.fields().at("level",default:auto)==1 or (h.fields().at("level",default:auto)==auto and h.fields().at("depth",default:1)==1))){
      heading[Appendix]
    }
    contents
  }
  let abstract()={
    if has(s("abstract")){
      heading(numbering:none,"Abstract")
      s("abstract")
      parbreak()
    }
    if meta.keywords_list.len()>0{
      block(width:100%,above:leading,[#strong("Keywords:") #meta.keywords_list.join(", ")])
    }
  }
  if mode=="title"{
    front-title()
    authors-block()
    competing()
  }else if mode=="supplement"{
    front-title(t:"Supplementary material")
    s("supplement")
  }else{
    front-title()
    if named{authors-block();competing()}
    if has(s("abstract")){pagebreak(weak:true);abstract();pagebreak(weak:true)}
    s("body")
    s("tables")
    s("figures")
    if named{
      private()
      if authors.any(a=>has(a.at("address",default:"")) or has(a.at("email",default:""))){
        pagebreak(weak:true)
        block(emph[Author’s address:])
        for a in authors{
          if has(a.at("address",default:"")){block(a.address)}
          if has(a.at("email",default:"")){block([E-mail: #a.email])}
        }
      }
    }
    appendix()
    section("Data availability","data-availability")
    section("AI declaration","ai-declaration")
    refs()
    
    if has(s("supplement")){
      if mode=="review-copy"{section("Supplementary material","supplement")}
      else{block(above:leading,emph("Supplementary material is supplied separately."))}
    }
  }
}
