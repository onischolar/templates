#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],(),[ ])
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let mode=g("document_part",d:"main")
  let article=g("article_type",d:"empirical")
  let badge=article=="empirical" or g("badge_eligible",d:false)
  let has-body=("body","introduction","methods","results","discussion","conclusion").any(k=>has(s(k)))
  set document(title:meta.title,author:authors.map(a=>a.name),keywords:meta.keywords_list)
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:top+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,top-edge:1em,bottom-edge:0pt,lang:"en")
  set par(leading:15.6pt,spacing:15.6pt,justify:false,first-line-indent:(amount:.5in,all:true))
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:1).or(heading.where(level:2)).or(heading.where(level:3)):set par(first-line-indent:0pt)
  show heading.where(level:1).or(heading.where(level:2)).or(heading.where(level:3)):set block(width:100%,above:24pt,below:15.6pt,sticky:true)
  show heading.where(level:1):set align(center)
  show heading.where(level:2):set align(left)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):h=>strong([#h.body. ])
  show heading.where(level:5):h=>strong(emph([#h.body. ]))
  set math.equation(numbering:"(1)")
  set table(inset:(x:4pt,y:4pt),align:left+top,stroke:(_,y)=>(top:if y==0{.5pt}else{none},bottom:if y==0{.5pt}else{none}))
  show table.cell:set par(leading:5pt,spacing:5pt,first-line-indent:0pt)
  set figure(gap:6pt)
  set figure.caption(separator:[ ])
  show figure.where(kind:image).or(figure.where(kind:table)):set figure.caption(position:top)
  show figure.caption:set block(width:100%,below:6pt,sticky:true)
  show figure.caption:set par(leading:5pt,spacing:5pt,first-line-indent:0pt)
  show figure.caption:c=>align(left,[#strong(c.supplement) #strong(c.counter.display(c.numbering)) #linebreak()#emph(c.body)])
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(leading:4pt,spacing:4pt,first-line-indent:0pt)
  show footnote.entry:f=>context {
    if not query(<ampps-table-note>).any(m=>m.value.loc==f.note.location()){f}
  }
  let table-body(body)=context{
    let start=here()
    counter("ampps-table-note").update(0)
    {
      show footnote:f=>{
        counter("ampps-table-note").step()
        context{
          let mark=numbering("a",counter("ampps-table-note").get().first())
          [#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<ampps-table-note>]
        }
      }
      body
    }
    context for m in query(selector(<ampps-table-note>).after(start).before(here())){
      block(width:100%,above:4pt,[#super(m.value.mark) #m.value.body])
    }
  }
  let priv(k)=s(if named{k}else{k+"-blind"})
  let title()=if has(meta.title){block(width:100%,below:15.6pt,sticky:true,align(center,strong(meta.title)))}
  let info()=if named{
    set par(first-line-indent:0pt,leading:8pt,spacing:8pt)
    for a in authors{
      block(width:100%,align(center,strong(a.name)))
      for u in a.at("affiliation_list",default:()){if has(u.name){block(width:100%,align(center,u.name))}}
      if a.at("corresponding",default:false) and has(a.at("email",default:"")){block(width:100%,[Correspondence: #a.email])}
      if has(a.at("orcid",default:"")){block(width:100%,[ORCID: #a.orcid])}
    }
    if has(g("short_title")){block(width:100%,[Short title: #g("short_title")])}
    if has(s("author-note")){s("author-note")}
    if has(s("contact-details")){s("contact-details")}
  }
  let field(k,label,level:1)=if has(s(k)){heading(level:level,label);s(k)}
  let value-field(v,label,level:1)=if has(v){heading(level:level,label);v}
  let missing(label)=block(width:100%,[Please supply the required #label statement before submission.])
  let disclose()={
    let rows=((priv("preregistration"),[Preregistration]),(priv("data-availability"),[Data, materials, and online resources]),(s("reporting"),[Reporting]),(priv("ethics"),[Ethical approval]))
    if rows.any(x=>has(x.first())) or (badge and has-body){
      heading[Disclosures]
      for (v,l) in rows{
        if has(v){heading(level:2,l);v}
        else if badge and has-body{missing(l)}
      }
    }
  }
  let contents()={
    let keys=("introduction","methods","results","discussion","conclusion")
    let labels=([Introduction],[Method],[Results],[Discussion],[Conclusion])
    let aliases=(("introduction","background"),("method","methods","materials and methods","methodology"),("results","result","results and discussion","results & discussion"),("discussion","general discussion"),("conclusion","conclusions"))
    let material=s("body")
    let nodes=if has(material){material.at("children",default:(material,))}else{()}
    let key(h)=aliases.position(a=>lower(number-text(h.body)) in a)
    let found=nodes.enumerate().filter(((i,h))=>h.func()==heading and h.at("depth",default:1)==1 and key(h)!=none)
    let existing=found.map(((i,h))=>key(h))
    let done=()
    let emit(j)=if has(s(keys.at(j))){heading(labels.at(j));s(keys.at(j))}
    for (i,h) in nodes.enumerate(){
      let k=found.find(x=>x.first()==i)
      if k!=none{
        let j=key(h)
        for prior in range(j){
          if prior not in done and prior not in existing{
            if prior==1{disclose()}
            emit(prior);done.push(prior)
          }
        }
        if j==1 and j not in done{disclose()}
        h
        if j not in done and has(s(keys.at(j))){s(keys.at(j))}
        if j==2 and lower(number-text(h.body)) in ("results and discussion","results & discussion") and has(s("discussion")) and 3 not in done{s("discussion");done.push(3)}
        done.push(j)
      }else{h}
    }
    for j in range(keys.len()){
      if j not in done{
        if j==1{disclose()}
        emit(j)
      }
    }
    s("tables");s("figures")
  }
  let long-tables(content)={
    show: oni-figures.with(layout:p=>context{
      if p.kind!=table{oni-figure-layout(p);return}
      let whole={show table:t=>t;block(width:100%,{p.captions;p.body;if p.note!=none{p.note}})}
      if not oni-exceeds-page(whole){
        show table:t=>t
        p.words
        if p.above{p.captions;v(6pt,weak:true)}
        table-body(p.body)
        if not p.above{v(6pt,weak:true);p.captions}
        if p.note!=none{block(p.note)}
        return
      }
      let n=counter(figure.where(kind:table)).get().first()
      pdf.artifact([#metadata((n:n,title:p.title,body:p.body,note:p.note,translated:p.translated,footnotes:p.footnotes))<ampps-long-table>])
      block(width:100%,[Table #n appears after References.])
    })
    content
  }
  let replay-long()=context{
    for item in query(<ampps-long-table>).map(m=>m.value){
      pagebreak(weak:true)
      if item.n!=none{
        block(width:100%,below:6pt,sticky:true,[*Table #item.n*#linebreak()#emph(item.title)])
      }else if item.title!=none{block(sticky:true,item.title)}
      if item.translated!=none{block(sticky:true,item.translated)}
      table-body(item.body)
      if item.note!=none{block(item.note)}
    }
  }
  let conflicts=priv("competing-interests")
  let endmatter()={
    if named and has(s("author-contributions")){field("author-contributions",[Author Contributions])}
    else if named and has-body{missing([Author Contributions])}
    if has(conflicts){value-field(conflicts,[Conflicts of Interest])}
    else if g("conflict_status",d:"unspecified")=="none"{
      heading[Conflicts of Interest]
      [The author(s) declare that there were no conflicts of interest with respect to the authorship or the publication of this article.]
    }else if named and has-body{missing([Conflicts of Interest])}
    if named{field("acknowledgements",[Acknowledgments]);field("funding",[Funding])}
    if has(s("supplemental-note")) or has(s("supplementary")){
      heading[Supplemental Material]
      s("supplemental-note")
      if has(s("supplementary")) and mode!="complete"{block(width:100%,[Supplemental material is supplied in the separate supplement.])}
    }
    value-field(priv("prior-versions"),[Prior versions])
    value-field(priv("ai-declaration"),[AI disclosure])
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    pagebreak(weak:true)
    heading[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:.5in)}else{s("bib_manual")}
  }
  let appendix()=if has(s("appendix")){
    show: oni-figures
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    show heading.where(level:1):h=>context{
      pagebreak(weak:true)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      block(width:100%,below:15.6pt,sticky:true,align(center,strong([Appendix #counter(heading).display("A")#linebreak()#h.body])))
    }
    let tag(n)=numbering("A1",calc.max(1,counter(heading).get().first()),n)
    set figure(numbering:tag)
    set math.equation(numbering:n=>[(#tag(n))])
    oni-run-in-headings(s("appendix"))
  }
  let supplement()={
    show: oni-figures
    heading[Supplemental Material]
    set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    for c in (figure.where(kind:image),figure.where(kind:table),math.equation){counter(c).update(0)}
    s("supplementary")
  }
  let cover()={
    title();heading[Cover letter]
    info()
    if named{field("cover-letter",[Cover letter text]);field("prior-review-response",[Response to previous APS review])}
  }
  if mode=="title-page"{title();info();return}
  if mode=="cover-letter"{cover();return}
  if mode=="supplement"{
    show link:it=>if repr(it.dest).starts-with("<oni-ref-"){it.body}else{it}
    title();supplement();refs();return
  }
  title();info()
  if has(s("abstract")){
    if article=="commentary" and mode!="complete"{block(width:100%,[Commentaries do not include an abstract; the text remains in the complete proof.])}
    else{field("abstract",[Abstract])}
  }
  if meta.keywords_list.len()>0{block(width:100%,[#emph[Keywords:] #meta.keywords_list.join(", ")])}
  long-tables(oni-run-in-headings(contents()))
  endmatter()
  refs()
  appendix()
  replay-long()
  field("figure-legends",[Additional figure legends])
  if mode=="complete"{
    if has(s("supplementary")){pagebreak(weak:true);supplement()}
    if named and (has(s("cover-letter")) or has(s("prior-review-response"))){pagebreak(weak:true);cover()}
  }else if named and (has(s("cover-letter")) or has(s("prior-review-response"))){block(width:100%,[The cover letter and prior-review response are supplied separately.])}
}
