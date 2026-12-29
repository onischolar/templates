#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults.with(table-align:left)
  show:oni-figures
  let m(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(v)=v not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
  let all-units=authors.map(units).flatten().dedup()
  set document(title:meta.title,author:authors.map(a=>a.name),keywords:meta.keywords_list)
  let face=("Times New Roman",)+latin-serif
  let paper=m("paper_size",d:"a4")
  set page(paper:paper,margin:if paper=="us-letter"{(top:17.5mm,bottom:20.1mm,x:32.8mm)}else{(top:25mm,bottom:30mm,x:30mm)},numbering:none)
  set text(font:face,size:11pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(justify:true,first-line-indent:4mm,leading:1pt,spacing:1pt)
  set heading(numbering:"1.1")
  show heading:set align(left)
  show heading:set text(size:11pt,weight:"regular")
  show heading:set block(width:100%,above:12pt,below:0pt,sticky:true)
  show heading.where(level:1):h=>upper(h)
  show heading.where(level:1):set block(above:24pt,below:12pt)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:2):set block(above:18pt,below:6pt)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):set text(style:"italic")
  set figure(gap:5pt)
  show figure:set block(above:24pt,below:24pt)
  show figure:set align(left)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set block(above:6pt,below:6pt)
  set figure.caption(separator:[. ])
  show figure.caption:set text(size:10pt,weight:"regular")
  show figure.caption:set par(leading:1pt,first-line-indent:0pt)
  show figure.caption:set block(width:100%,sticky:true)
  show figure.caption:set align(left)
  set table(align:left+top,inset:3pt)
  show table.cell:set text(size:10pt,weight:"regular")
  show table.cell: it => {
    show strong: st => st.body
    it
  }
  show table.cell:set par(leading:1pt,first-line-indent:0pt)
  set math.equation(numbering:"(1)")
  show math.equation.where(block:true):set block(above:5pt,below:5pt)
  show math.equation.where(block:true):set align(left)
  show math.equation.where(block:true):set block(inset:(left:12mm))
  show footnote.entry:set text(size:10pt)
  let front={
    set par(justify:false,first-line-indent:0pt,leading:1pt,spacing:1pt)
    if has(meta.title){block(width:100%,below:18pt,text(size:16pt,weight:"regular",meta.title))}
    if named and authors.len()>0{
      for u in all-units{
        let aa=authors.filter(a=>units(a).contains(u))
        block(width:100%,below:1pt,text(size:12pt,aa.map(a=>a.name).join(", ",last:" & ")))
        block(width:100%,below:6pt,text(size:10pt,style:"italic",u))
      }
      for a in authors.filter(a=>units(a).len()==0){block(width:100%,below:1pt,text(size:12pt,a.name))}
    }
  }
  if has(s("abstract")){
    context{
      let h=measure(front,width:150mm).height
      front
      v(calc.max(0pt,72mm - h - 7.3pt))
    }
    block(width:100%,below:24pt,{
      set par(first-line-indent:0pt,justify:true)
      [ABSTRACT: #s("abstract")]
    })
  }else{front}
  if meta.keywords_list.len()>0{block(width:100%,below:12pt,[Keywords: #meta.keywords_list.join(", ")])}
  let sec(k,l)=if has(s(k)){heading(level:1,numbering:none,l);s(k)}
  s("body")
  s("figures")
  s("tables")
  sec("conclusion",[Conclusions])
  if named{sec("acknowledgements",[Acknowledgements]);sec("funding",[Funding])}
  if has(s("bibliography")) or has(s("bib_manual")){
    heading(level:1,numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:10pt,leading:1pt,entry-spacing:1pt,hanging-indent:4mm)}
    else{s("bib_manual")}
  }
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
        show heading.where(level:1):h=>block(width:100%,above:12pt,below:6pt,sticky:true,text(weight:"regular",[Appendix #letter#if h.body!=[Appendix]{[. #h.body]}]))
        if cuts.len()==0{heading(level:1)[Appendix]}
        pieces.slice(start,end).join()
      }
    }
  }
  appendices()
  sec("supplementary",[Supplementary material])
}
