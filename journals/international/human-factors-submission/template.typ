#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind {slots + ("ai-declaration": slots.at("ai-declaration-blind", default: none))} else {slots}
  let slots = if meta.is_blind {
    let review-slots = slots
    for (original, anonymous) in (("data-availability", "anonymous-data-availability"),) {
      let _ = review-slots.remove(original, default: none)
      if anonymous in slots { review-slots.insert(original, slots.at(anonymous)) }
    }
    review-slots
  } else { slots }
  show: oni-academic-defaults
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ])
  let mode=g("document_part",d:"manuscript")
  let named=not meta.is_blind and mode in ("title","review-copy","accepted","manuscript","biographies","cover-letter","conflicts")
  let authors=if named{g("authors",d:())}else{()}
  let title=g("title")
  set document(title:title,author:authors.map(a=>a.name))
  let body-size=12pt
  let leading=15.6pt
  let heading-gap=21.6pt
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:top+right)
  set text(font:latin-serif,size:body-size,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(leading:leading,spacing:leading,justify:false,first-line-indent:(amount:0.5in,all:true))
  set par.line(numbering:"1",number-align:right,number-margin:left,number-clearance:12pt) if g("line_numbers",d:true) and mode in ("manuscript","accepted")
  show table.cell:set par.line(numbering:none)
  set heading(numbering:none)
  show heading.where(level:1): h=>block(width:100%,above:leading,below:leading,sticky:true,align(center,text(weight:"bold",h.body)))
  show heading.where(level:2): set text(weight:"bold")
  show heading.where(level:3): set text(weight:"bold",style:"italic")
  show heading.where(level:4): h=>[#strong[#h.body. ]]
  show heading.where(level:5): h=>[#strong[#emph[#h.body. ]]]
  show heading.where(level:2).or(heading.where(level:3)):set block(width:100%,above:leading,below:leading,sticky:true)
  show heading.where(level:1).or(heading.where(level:2)).or(heading.where(level:3)):set par(first-line-indent:0pt)
  show figure:set align(left)
  show figure.where(kind:table).or(figure.where(kind:image)):set figure.caption(position:top)
  show figure.caption:c=>context if c.kind in (table,image){
    block(width:100%,sticky:true,{
      set par(first-line-indent:0pt,leading:leading,spacing:leading)
      align(left,[#strong[#c.supplement#if c.numbering!=none{[ #c.counter.display(c.numbering)]}]#linebreak()#emph(c.body)])
    })
  }else{c}
  set figure(gap:6pt)
  set table(align:left+top,inset:(x:4pt,y:3pt))
  show table.cell:set par(first-line-indent:0pt,leading:leading,spacing:leading)
  show quote.where(block:true):set par(leading:leading,spacing:leading,first-line-indent:0pt)
  set math.equation(numbering:"(1)")
  show raw.where(block:true):oni-raw-block
  set footnote.entry(separator:none,clearance:0pt,gap:0pt,indent:0pt)
  show footnote.entry:_=>[]
  show footnote:f=>[ (#f.body)]
  let field(k,v)=if has(v){block(width:100%,[#k: #v])}
  let authors-block()={
    set par(first-line-indent:0pt)
    for a in authors{
      let units=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
      block(width:100%,sticky:true,strong(a.name))
      if units.len()>0{block(units.join("; "))}
      if a.at("corresponding",default:false){block[Corresponding author]}
      for (label,v) in (("Address",a.at("address",default:"")),("Email",a.at("email",default:"")),("Telephone",a.at("phone",default:"")),("ORCID",a.at("orcid",default:""))){field(label,v)}
    }
  }
  let section(label,k)=if has(s(k)){
    heading(numbering:none,label)
    s(k)
    parbreak()
  }
  let title-block(t:title)=if has(t){block(width:100%,sticky:true,below:leading,align(center,strong(t)))}
  let notice(body)=block(width:100%,above:leading,below:leading,emph(body))
  let declarations()={
    section("Acknowledgments","acknowledgements")
    section("Funding","funding")
    section("Competing interests","conflicts")
    section("Author contributions","author-contributions")
    section("Ethical approval","ethics")
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    pagebreak(weak:true)
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:body-size,leading:leading,entry-spacing:leading,hanging-indent:0.5in)}else{s("bib_manual")}
  }
  let appendix() = if has(s("appendix")) {
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    show heading.where(level:1): h => {
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      context {
        let n=counter(heading).at(h.location()).first()
        block(width:100%,sticky:true,[Appendix #numbering("A",n)#if h.body != [Appendix]{[. #h.body]}])
      }
    }
    let appendix-number(n)=[#numbering("A",counter(heading).get().first()).#n]
    set figure(numbering:appendix-number)
    set math.equation(numbering:n=>[(#appendix-number(n))])
    let contents=s("appendix")
    let nodes=contents.fields().at("children",default:(contents,))
    if not nodes.any(h=>h.func()==heading and (h.fields().at("level",default:auto)==1 or (h.fields().at("level",default:auto)==auto and h.fields().at("depth",default:1)==1))) {
      heading[Appendix]
    }
    oni-run-in-headings(contents)
  }
  let record-bare(t,export:false)=context {
    pdf.artifact([#metadata((kind:table,n:t.location(),supplement:[Table],body:t,title:none,translated:none,note:none,raw:true))<display-record>])
    if not export{pdf.artifact(block(width:100%,[Uncaptioned table — reproduced after the references.]))}
  }
  let record(f,k,export:false) = context {
    let p=oni-parts(f)
    if p!=none and f.kind==k {
      let n=counter(figure.where(kind:f.kind)).at(f.location()).first()
      let number=numbering(f.numbering,n)
      [#metadata((kind:f.kind,n:number,supplement:f.supplement,body:p.body,title:p.title,translated:p.translated,note:p.note,alt:p.body.at("alt",default:none)))<display-record>]
      if not export {
        block(width:100%,above:6pt,below:6pt,align(left,[INSERT #f.supplement #number#if p.title!=none{[: #p.title]} — #if f.kind==table{[table reproduced after the references.]}else{[illustration reproduced after the references.]}]))
      }
    }
  }
  let end-art()=context {
    for x in query(<display-record>).map(v=>v.value){
      pagebreak(weak:true)
      if x.title!=none{block(width:100%,sticky:true,[#strong[#x.supplement #x.n]#linebreak()#emph(x.title)])}
      x.body
      if x.translated!=none{block(x.translated)}
      if x.note!=none{block(x.note)}
    }
  }
  let abstract()={
    if has(s("abstract")) or ("abstract-objective","abstract-background","abstract-method","abstract-results","abstract-conclusion","abstract-application").any(k=>has(s(k))){
      heading(numbering:none)[Abstract]
      if has(s("abstract")){block(width:100%,{set par(first-line-indent:0pt);s("abstract")})}
      for (label,k) in (("Objective","abstract-objective"),("Background","abstract-background"),("Method","abstract-method"),("Results","abstract-results"),("Conclusion","abstract-conclusion"),("Application","abstract-application")){
        if has(s(k)){block(width:100%,{set par(first-line-indent:0pt);[#strong[#label:] #s(k)]})}
      }
    }
    let keys=g("keywords_list",d:())
    if keys.len()>0{block(width:100%,above:leading,[#emph[Keywords:] #keys.join(", ")])}
    if has(s("precis")){block(width:100%,above:leading,[#strong[Précis:] #s("precis")])}
  }
  let front()={
    title-block()
    if named{authors-block()}
    field("Running head",g("short_title"))
    field("Manuscript type",g("article_type"))
    field("Word count",g("word_count"))
    if named{declarations();section("Author correspondence","contact-details")}
    section("AI use disclosure","ai-declaration")
  }
  if mode=="title"{front();if named{section("Author biographies","author-biographies")}}
  else if mode=="cover-letter"{title-block(t:[Cover letter]);s("cover-letter")}
  else if mode=="supplement"{title-block(t:[Supplementary material]);s("supplement");refs()}
  else{
    front()
    if has(s("abstract")) or ("abstract-objective","abstract-background","abstract-method","abstract-results","abstract-conclusion","abstract-application","precis").any(k=>has(s(k))){pagebreak(weak:true)}
    abstract()
    if has(s("body")){pagebreak(weak:true)}
    {
      let ending=mode=="accepted"
      show figure.where(kind:image):set figure(alt:"Illustration included in end matter") if ending
      show figure.where(kind:table):set figure(alt:"Table included in end matter") if ending
      show figure.where(kind:image).or(figure.where(kind:table)):f=>if ending{record(f,f.kind)}else{f}
      show table:t=>if ending{record-bare(t)}else{t}
      oni-run-in-headings(s("body"))
      section("Key points","key-points")
      section("Data availability","data-availability")
      s("tables");s("figures")
      refs()
      appendix()
    }
    if named{section("Author biographies","author-biographies")}
    if mode=="accepted"{end-art()}
    if has(s("cover-letter")) and named{
      if mode=="review-copy"{section("Cover letter","cover-letter")}else{notice([Cover letter is submitted separately. Select Cover letter under Export file.])}
    }
    if has(s("supplement")){
      if mode=="review-copy"{section("Supplementary material","supplement")}else{notice([Supplementary material is submitted separately. Select Supplementary material under Export file.])}
    }
  }
}
