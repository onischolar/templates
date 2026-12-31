#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show: oni-figures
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
  let headfont=("Calibri",)+latin-sans
  let complete=m("document_part",d:"submission")=="complete"
  let head()=block(width:100%,{
    set text(font:headfont,size:9pt,weight:"bold")
    set par(justify:false,first-line-indent:0pt,leading:1.35pt,spacing:2pt)
    m("conference_heading")
    linebreak()
    text(weight:"regular",[Paper ID: #m("paper_id")])
  })
  let foot()=if named and (has(m("publication_doi")) or has(m("copyright_author"))){
    block(width:100%,{
      set text(font:headfont,size:10pt)
      set par(justify:false,first-line-indent:0pt,leading:1.5pt,spacing:1.5pt)
      if has(m("copyright_author")){m("copyright_author");h(5pt)}
      if has(m("publication_doi")){m("publication_doi");h(5pt)}
      [CC BY-NC 4.0]
    })
  }
  set page(paper:"a4",margin:30mm,header:move(dy:-21pt,head()),header-ascent:0pt,footer:foot(),numbering:none)
  set text(font:headfont,size:11pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(justify:true,first-line-indent:0pt,leading:1.65pt,spacing:12.65pt)
  set heading(numbering:"1.1")
  show heading:set text(font:headfont,size:11pt,weight:"bold")
  show heading.where(level:1):set text(size:12pt)
  show heading:set block(width:100%,above:12.65pt,below:6pt,sticky:true)
  show heading:set par(justify:false,first-line-indent:0pt)
  set figure(gap:6pt)
  show figure:set block(above:12.65pt,below:12.65pt)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[. ])
  show figure.caption:set text(size:10pt)
  show figure.caption:set block(width:100%,above:3pt,below:6pt,sticky:true)
  show figure.caption:set par(justify:false,first-line-indent:0pt)
  show figure.caption:set align(center)
  set table(align:left+top,inset:3pt)
  show table.cell:set par(first-line-indent:0pt,leading:1.65pt,spacing:1.65pt)
  show table.cell:set text(size:10pt)
  set math.equation(numbering:"(1)")
  show ref:r=>context{
    let e=r.element
    if e!=none and e.func()==math.equation and e.numbering!=none and r.form=="normal" and r.supplement==auto{
      link(r.target,[Equation #numbering(e.numbering,..counter(math.equation).at(e.location()))])
    }else{r}
  }
  show math.equation.where(block:true):set block(above:12.65pt,below:12.65pt)
  set footnote.entry(separator:none,clearance:0pt,gap:0pt) if not complete
  show footnote.entry:it=>if complete{it}else{none}
  show footnote:it=>if complete{it}else{context{
    counter(footnote).update(n=>calc.max(0,n - 1))
    h(2pt)
    text(style:"italic",[(Footnotes are not permitted in the ECCM paper. See Export → Complete checking copy for this note.)])
    h(2pt)
  }}
  if has(meta.title){
    block(width:100%,below:6pt,sticky:true,{
      set par(justify:false,first-line-indent:0pt,leading:2.7pt,spacing:0pt)
      align(center,text(size:18pt,weight:"bold",hyphenate:false,upper(meta.title)))
    })
  }
  if named and authors.len()>0{
    {
      set par(justify:false,first-line-indent:0pt,leading:1.65pt,spacing:0pt)
      block(width:100%,align(center,authors.enumerate().map(((i,a))=>[
        #a.name#if units(a).len()>0{super(units(a).map(u=>str(all-units.position(x=>x==u)+1)).join(","))}
        #if i==ci{super("*")}
      ]).join(", ")))
      if all-units.len()>0{v(12.65pt)}
      for (i,u) in all-units.enumerate(){block(width:100%,align(center,text(style:"italic",[#super(str(i+1))#u])))}
      if corr!=none and has(corr.at("email",default:"")){block(width:100%,align(center,text(style:"italic",[\*#corr.email])))}
    }
    v(37.95pt)
  }
  if has(s("abstract")){
    block(width:100%,above:6pt,below:6pt,sticky:true,strong[Abstract])
    text(style:"italic",s("abstract"))
    v(12.65pt)
  }
  if meta.keywords_list.len()>0{block(width:100%,above:6pt,below:12.65pt,[#strong[Keywords:] #text(style:"italic",meta.keywords_list.join("; "))])}
  let sec(k,l)=if has(s(k)){heading(level:1,numbering:none,l);s(k)}
  s("body")
  s("figures")
  s("tables")
  sec("conclusion",[Conclusions])
  if named{sec("acknowledgements",[Acknowledgements]);sec("funding",[Funding])}
  let bib()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(level:1,numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:11pt,leading:1.65pt,entry-spacing:6pt,hanging-indent:18pt)}
    else{s("bib_manual")}
  }
  let appendices()=if has(s("appendix")) or has(s("nomenclature")){
    let mat=if has(s("appendix")){s("appendix")}else{[]}
    let pieces=mat.at("children",default:(mat,))
    let cuts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:1)==1)
    let count=if has(mat){calc.max(1,cuts.len())}else{0}
    
    for i in range(count+if has(s("nomenclature")){1}else{0}){
      let letter=numbering("A",i+1)
      counter(heading).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      {
        set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")})
        set figure(numbering:n=>numbering("A.1",i+1,n))
        set math.equation(numbering:n=>[(#numbering("A.1",i+1,n))])
        show heading.where(level:1):h=>block(width:100%,above:12.65pt,below:6pt,sticky:true,text(font:headfont,size:12pt,weight:"bold",[Appendix #letter#if h.body!=[Appendix]{[ #h.body]}]))
        if i==count{heading(level:1)[Nomenclature];s("nomenclature")}
        else{
          let start=if i==0{0}else{cuts.at(i)}
          let end=if cuts.len()>0{cuts.at(i+1,default:pieces.len())}else{pieces.len()}
          if cuts.len()==0{heading(level:1)[Appendix]}
          pieces.slice(start,end).join()
        }
      }
    }
  }
  appendices()
  sec("supplementary",[Supplementary material])
  bib()
}
