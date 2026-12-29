#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  show:oni-figures
  let m(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(v)=v not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
  let all-units=authors.map(units).flatten().dedup()
  let ci=m("corresponding_author",d:1)-1
  let corr=authors.at(ci,default:none)
  set document(title:meta.title,author:authors.map(a=>a.name),keywords:meta.keywords_list)
  let poster=m("paper_type",d:"full")=="poster"
  let face=if poster{("Calibri",)+latin-sans}else{("Times New Roman",)+latin-serif}
  let fs=if poster{11pt}else{12pt}
  let lead=fs*.15
  let line=fs+lead
  set page(paper:"a4",margin:30mm,numbering:none)
  set text(font:face,size:fs,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(justify:true,first-line-indent:0pt,leading:lead,spacing:lead)
  set heading(numbering:none)
  show heading:set text(font:face,size:fs,weight:"regular")
  show heading.where(level:1):set text(weight:"bold",size:12pt)
  show heading:set align(left)
  show heading:set block(width:100%,above:line,below:line,sticky:true)
  show heading.where(level:2):set block(below:lead)
  show heading.where(level:3):set block(below:lead)
  show heading.where(level:4):set block(below:lead)
  show heading.where(level:2):h=>underline(h)
  show heading.where(level:3):h=>underline(h)
  show heading.where(level:4):h=>underline(h)
  set figure(gap:6pt)
  show figure:set block(above:line,below:line)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[. ])
  show figure.caption:set text(size:fs)
  show figure.caption:set block(width:100%,sticky:true)
  show figure.caption:set align(left)
  show figure.caption:set par(justify:false,first-line-indent:0pt)
  set table(align:left+top,inset:4pt)
  show table.cell:set text(size:fs,weight:"regular")
  show table.cell:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  set math.equation(numbering:"(1)")
  show math.equation.where(block:true):set block(above:line,below:line)
  show ref:r=>context{
    let e=r.element
    if e!=none and e.func()==math.equation and e.numbering!=none and r.form=="normal" and r.supplement==auto{
      link(r.target,[Equation #numbering(e.numbering,..counter(math.equation).at(e.location()))])
    }else{r}
  }
  show footnote.entry:set text(size:9pt)
  let display-name(a)=a.name
  if has(meta.title){
    block(width:100%,below:line,sticky:true,{
      set par(justify:false,first-line-indent:0pt,leading:lead,spacing:0pt)
      text(size:12pt,weight:"bold",meta.title)
    })
  }
  if named and authors.len()>0{
    set par(justify:false,first-line-indent:0pt,leading:lead,spacing:lead)
    block(width:100%,authors.map(a=>[
      #display-name(a)#if units(a).len()>0{super(units(a).map(u=>str(all-units.position(x=>x==u)+1)).join(","))}
    ]).join(", ",last:" and "))
    for (i,u) in all-units.enumerate(){block(width:100%,text(style:"italic",[#super(str(i+1))#u]))}
    if corr!=none and has(corr.at("email",default:"")){block(width:100%,corr.email)}
  }
  if has(s("abstract")){
    block(width:100%,above:line,below:line,sticky:true,strong[Abstract])
    s("abstract")
  }
  if meta.keywords_list.len()>0{block(width:100%,above:line,below:lead,[#strong[Keywords:] #meta.keywords_list.join(", ")])}
  let sec(k,l)=if has(s(k)){heading(level:1,numbering:none,l);s(k)}
  s("body")
  s("figures")
  s("tables")
  sec("conclusion",[Conclusion])
  if named{sec("acknowledgements",[Acknowledgements]);sec("funding",[Funding])}
  let appendices()=if has(s("appendix")){
    let mat=s("appendix")
    let pieces=mat.at("children",default:(mat,))
    let cuts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:1)==1)
    for i in range(calc.max(1,cuts.len())){
      let letter=numbering("A",i+1)
      let start=if i==0{0}else{cuts.at(i)}
      let end=if cuts.len()>0{cuts.at(i+1,default:pieces.len())}else{pieces.len()}
      counter(heading).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      {
        set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")})
        set figure(numbering:n=>numbering("A.1",i+1,n))
        set math.equation(numbering:n=>[(#numbering("A.1",i+1,n))])
        show heading.where(level:1):h=>block(width:100%,above:12pt,below:6pt,sticky:true,text(weight:"bold",[Appendix #letter#if h.body!=[Appendix]{[. #h.body]}]))
        if cuts.len()==0{heading(level:1)[Appendix]}
        pieces.slice(start,end).join()
      }
    }
  }
  appendices()
  sec("supplementary",[Supplementary material])
  if has(s("bibliography")) or has(s("bib_manual")){
    heading(level:1,numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:fs,leading:lead,entry-spacing:lead,hanging-indent:10mm)}
    else{s("bib_manual")}
  }
}
