#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,[],[ ],"",())
  let mode=meta.at("document_part",default:"main")
  let safe(k)=if named{s(k)}else{s(k+"-blind")}
  let unit(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
  let head(label,v)={if has(v){heading(numbering:none,label);v}}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:bottom+right)
  set text(font:latin-serif,size:12pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt)
  set par(leading:15.6pt,spacing:43.2pt,first-line-indent:0pt,justify:false)
  set heading(numbering:none)
  show heading:set text(font:latin-sans,weight:"bold",size:11pt)
  show heading:set block(above:12pt,below:8pt,sticky:true)
  show heading.where(level:1):set text(size:14pt)
  show heading.where(level:2):set text(size:12pt)
  show heading.where(level:3):set text(size:11pt,weight:"regular",style:"italic")
  set math.equation(numbering:"(1)")
  show ref:r=>context{
    let e=r.element
    if e!=none and e.func()==math.equation and e.numbering!=none and r.supplement==auto{link(r.target,[Equation #numbering(e.numbering,..counter(math.equation).at(e.location()))])}else{r}
  }
  set figure(gap:6pt)
  set figure.caption(separator:[. ])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set par(leading:15.6pt,spacing:0pt,justify:false)
  show figure.caption:set align(center)
  show figure.caption:set text(weight:"bold")
  show table:set par(leading:1.8pt,spacing:2pt,justify:false)
  set table(inset:(x:3pt,y:2pt))
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(leading:1.5pt,spacing:2pt,justify:false)
  show regex("[!-~]{48,}"):x=>x.text.clusters().chunks(9).map(v=>v.join("")).join(sym.zws)
  if mode in ("revision","complete") and has(s("reviewer-response")){
    head([Responses to Reviewers],s("reviewer-response"))
    pagebreak(weak:true)
  }
  block(sticky:true,below:12pt,align(center,text(font:latin-sans,size:16pt,weight:"bold",meta.title)))
  if named{
    align(center,authors.map(a=>a.name).join(", "))
    for a in authors{
      if has(unit(a)){align(center,unit(a).join("; "))}
      if has(a.at("email",default:"")){align(center,a.email)}
      if has(a.at("present_address",default:"")){align(center,[Present address: #a.present_address])}
      if has(a.at("note",default:"")){a.note}
    }
    head([Author note],s("author-note"))
  }
  head([Abstract],s("abstract"))
  if meta.keywords_list.len()>0{
    if named or mode=="complete"{block([*Keywords:* #meta.keywords_list.join(", ")])}
    else{block([Keywords are provided separately in the online submission.])}
  }
  slots.body
  s("tables");s("figures")
  if named{
    head([Acknowledgements],s("acknowledgements"))
    head([Funding],s("funding"))
    head([Author contributions],s("author-contributions"))
  }
  head([Competing interests],safe("competing-interests"))
  if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt)}else{s("bib_manual")}
  }
  if has(s("appendix")){
    counter(heading).update(0)
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    set figure(numbering:n=>numbering("A1",calc.max(1,counter(heading).get().first()),n))
    set math.equation(numbering:n=>numbering("(A1)",calc.max(1,counter(heading).get().first()),n))
    show heading.where(level:1):h=>context{
      let n=counter(heading).at(h.location())
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      block(above:12pt,below:8pt,sticky:true,strong([Appendix #numbering("A",n.first()). #h.body]))
    }
    s("appendix")
  }
  head([Supplementary Material],s("supplementary"))
  if mode=="main" and has(s("reviewer-response")){[Reviewer responses accompany the revised manuscript.]}
}
