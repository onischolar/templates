#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let mode=g("document_part",d:"main")
  let sec(t,k)=if has(s(k)){heading(numbering:none,t);s(k)}
  let safe(k)=if named{s(k)}else{s(k+"-blind")}
  let units(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
  set document(title:meta.title,author:authors.map(a=>a.name),keywords:meta.keywords_list)
  set page(paper:"us-letter",margin:(x:79pt,top:105pt,bottom:103pt),header:context{
    let n=counter(page).get().first()
    if n>1{
      let r=if calc.rem(n,2)==0{if named{if has(g("short_authors")){g("short_authors")}else{authors.map(a=>a.name).join(", ")}}else{""}}else{if has(g("short_title")){g("short_title")}else{meta.title}}
      pdf.artifact(if calc.rem(n,2)==0{grid(columns:(22pt,1fr),text(size:9pt,str(n)),align(center,text(size:8pt,smallcaps(r))))}else{grid(columns:(1fr,22pt),align(center,text(size:8pt,smallcaps(r))),align(right,text(size:9pt,str(n))))})
    }
  },footer:context{if counter(page).get().first()==1{pdf.artifact(align(center,text(size:9pt,"1")))}})
  set text(font:("Latin Modern Roman",)+latin-serif,size:11.3pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:12pt,leading:2.7pt,spacing:2.7pt,justify:true)
  set heading(numbering:(..n)=>if n.pos().len()<=3{numbering("1.1.",..n)}else{[]})
  show heading.where(level:1):set text(weight:"bold")
  show heading.where(level:1):set align(center)
  show heading.where(level:1):set block(sticky:true,above:13pt,below:8pt)
  show heading.where(level:2):h=>context{strong(emph([#numbering("1.1.",..counter(heading).at(h.location())) #h.body. ]))}
  show heading.where(level:3):h=>context{emph([#numbering("1.1.",..counter(heading).at(h.location())) #h.body. ])}
  show heading.where(level:4):h=>emph([#h.body. ])
  show heading.where(level:5):h=>emph([#h.body. ])
  let kinds=env-kinds.filter(k=>k not in ("proof","algorithm"))
  let theorem-num(n)=context{
    let sec=calc.max(1,counter(heading).get().first())
    let count=calc.max(1,kinds.map(k=>counter(figure.where(kind:k)).get().first()).sum())
    numbering("1.1",sec,count)
  }
  show heading.where(level:1):h=>{
    if h.numbering!=none{for k in kinds{counter(figure.where(kind:k)).update(0)}}
    h
  }
  show figure.where(kind:"theorem"):set figure(numbering:theorem-num)
  show figure.where(kind:"lemma"):set figure(numbering:theorem-num)
  show figure.where(kind:"proposition"):set figure(numbering:theorem-num)
  show figure.where(kind:"corollary"):set figure(numbering:theorem-num)
  show figure.where(kind:"definition"):set figure(numbering:theorem-num)
  show figure.where(kind:"remark"):set figure(numbering:theorem-num)
  show figure.where(kind:"example"):set figure(numbering:theorem-num)
  show ref:r=>context{
    let e=r.element
    if e!=none and e.func()==figure and e.kind in kinds and e.numbering!=none and r.supplement==auto{
      let p=e.location()
      let sec=calc.max(1,counter(heading).at(p).first())
      let count=calc.max(1,kinds.map(k=>counter(figure.where(kind:k)).at(p).first()).sum())
      let pat=if query(selector(<rmmc-appendix>).before(p)).len()>0{"A.1"}else{"1.1"}
      link(r.target,[#e.supplement #numbering(pat,sec,count)])
    }else{r}
  }
  show figure.where(kind:"algorithm"): set block(above:6pt,below:6pt)
  show figure.where(kind:"algorithm"): set par(spacing:4pt)
  show raw.where(block:true): set block(above:6pt,below:6pt)
  set math.equation(numbering:"(1)",number-align:right)
  set figure(gap:5pt)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[. ])
  show figure.caption:set text(size:9.3pt)
  show figure.caption:set align(center)
  show figure.caption:set par(first-line-indent:0pt,leading:2pt)
  set table(inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:2pt)
  show footnote.entry:set text(size:8.3pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:2.7pt,spacing:2.7pt)
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:9.3pt,leading:2.7pt,entry-spacing:2.7pt)}else{s("bib_manual")}
  }
  let title()=block(width:100%,above:0pt,below:12pt,align(center,text(size:13pt,weight:"bold",upper(meta.title))))
  if mode=="supplement"{
    title()
    heading(numbering:none)[Supplementary material]
    set heading(numbering:"S1.1")
    set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    s("supplementary")
    refs()
    return
  }
  title()
  if named and authors.len()>0{block(width:100%,below:10pt,align(center,smallcaps(authors.map(a=>a.name).join(", ",last:" and "))))}
  if has(s("abstract")){block(inset:(x:24pt),above:8pt,below:10pt,text(size:9.3pt,[#strong[Abstract.] #s("abstract")]))}
  let front={
    if named and has(s("funding")){s("funding");linebreak()}
    if named and has(s("author-note")){s("author-note");linebreak()}
    if has(g("msc")){[Mathematics Subject Classification (2020): #g("msc").];linebreak()}
    if meta.keywords_list.len()>0{[Keywords: #meta.keywords_list.join(", ").]}
  }
  if has(front){footnote(numbering:n=>[],front);counter(footnote).update(0)}
  oni-run-in-headings(s("body"),levels:(2,3,4,5))
  if has(s("appendix")){
    [#metadata(none)<rmmc-appendix>]
    counter(heading).update(0)
    set heading(numbering:"A.1.",supplement:[Appendix])
    let app-theorem(n)=context{numbering("A.1",calc.max(1,counter(heading).get().first()),calc.max(1,kinds.map(k=>counter(figure.where(kind:k)).get().first()).sum()))}
    show figure.where(kind:"theorem"):set figure(numbering:app-theorem)
    show figure.where(kind:"lemma"):set figure(numbering:app-theorem)
    show figure.where(kind:"proposition"):set figure(numbering:app-theorem)
    show figure.where(kind:"corollary"):set figure(numbering:app-theorem)
    show figure.where(kind:"definition"):set figure(numbering:app-theorem)
    show figure.where(kind:"remark"):set figure(numbering:app-theorem)
    show figure.where(kind:"example"):set figure(numbering:app-theorem)
    show heading.where(level:1):h=>context{block(above:13pt,below:8pt,sticky:true,align(center,strong([Appendix #numbering("A",counter(heading).at(h.location()).first()). #h.body])))}
    show heading.where(level:2):h=>context{strong(emph([#numbering("A.1.",..counter(heading).at(h.location())) #h.body. ]))}
    show heading.where(level:3):h=>context{emph([#numbering("A.1.",..counter(heading).at(h.location())) #h.body. ])}
    let nodes=s("appendix").at("children",default:(s("appendix"),))
    let groups=()
    let current=()
    for n in nodes{
      if n.func()==heading and n.depth==1 and current.len()>0{groups.push(current);current=()}
      current.push(n)
    }
    if current.len()>0{groups.push(current)}
    let number=0
    for group in groups{
      if group.first().func()==heading and group.first().depth==1{number+=1}
      let letter=numbering("A",calc.max(1,number))
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      for k in kinds{counter(figure.where(kind:k)).update(0)}
      {
        show figure.where(kind:image):set figure(numbering:n=>[#letter.#n])
        show figure.where(kind:table):set figure(numbering:n=>[#letter.#n])
        set math.equation(numbering:n=>[(#letter.#n)])
        oni-run-in-headings(group.join(),levels:(2,3,4,5))
      }
    }
  }
  if named{sec([Acknowledgements],"acknowledgements");sec([Author contributions],"author-contributions")}
  if has(safe("data-availability")){heading(numbering:none)[Data availability];safe("data-availability")}
  if has(safe("competing-interests")){heading(numbering:none)[Competing interests];safe("competing-interests")}
  if has(s("supplementary")){
    if mode=="complete"{sec([Supplementary material],"supplementary")}else{block([Supplementary material is supplied separately.])}
  }
  refs()
  if named{
    for a in authors{
      block(above:6pt,text(size:9.3pt,[
        #smallcaps(a.name)
        #for v in units(a)+(a.at("address",default:""),a.at("orcid",default:""),a.at("present_address",default:""),a.at("note",default:"")).filter(has){linebreak();v}
        #if has(a.at("email",default:"")){linebreak();[Email address: #a.email]}
      ]))
    }
  }
}
