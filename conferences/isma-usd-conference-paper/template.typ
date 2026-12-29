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
  let headfont=("Helvetica",)+latin-sans
  let bodyfont=("Times New Roman",)+latin-serif
  set page(paper:"a4",margin:(top:30mm,bottom:22mm,left:22mm,right:22mm),numbering:none)
  set text(font:bodyfont,size:11pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(justify:true,first-line-indent:0pt,leading:1.65pt,spacing:6.65pt)
  set heading(numbering:"1.1")
  show heading:set text(font:headfont,size:11pt,weight:"bold")
  show heading.where(level:1):set text(size:14pt)
  show heading.where(level:2):set text(size:12pt)
  show heading:set block(width:100%,above:20pt,below:20pt,sticky:true)
  show heading:set par(justify:false,first-line-indent:0pt)
  show heading.where(level:1):set align(left)
  set figure(gap:6pt)
  show figure:set block(above:17pt,below:17pt)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[: ])
  show figure.caption:set text(font:bodyfont,size:11pt)
  show figure.caption:set block(width:100%,sticky:true)
  show figure.caption:it=>layout(size=>{
    if measure(it,width:size.width).height<=13pt{align(center,it)}
    else{set par(justify:true,first-line-indent:0pt);align(left,it)}
  })
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:1.65pt,spacing:1.65pt)
  show table.cell:set text(size:11pt)
  set math.equation(numbering:"(1)")
  show ref:r=>context{
    let e=r.element
    if e!=none and e.func()==math.equation and e.numbering!=none and r.form=="normal" and r.supplement==auto{
      link(r.target,[Equation #numbering(e.numbering,..counter(math.equation).at(e.location()))])
    }else{r}
  }
  show math.equation.where(block:true):set block(above:5pt,below:5pt)
  show footnote.entry:set text(size:9pt)
  if has(meta.title){
    v(21pt)
    block(width:100%,below:28pt,sticky:true,{
      set text(font:headfont,size:17pt,weight:"bold",hyphenate:false)
      set par(justify:false,first-line-indent:0pt,leading:3pt,spacing:0pt)
      meta.title
    })
  }
  if named and authors.len()>0{
    set par(justify:false,first-line-indent:0pt,leading:1.65pt,spacing:5pt)
    block(width:100%,sticky:true,strong(authors.map(a=>[
      #a.name#if units(a).len()>0{super(units(a).map(u=>str(all-units.position(x=>x==u)+1)).join(","))}
    ]).join(", ")))
    for (i,u) in all-units.enumerate(){
      block(width:100%,above:5pt,below:0pt,[#super(str(i+1)) #u])
    }
    if corr!=none and has(corr.at("email",default:"")){block(width:100%,[e-mail: #corr.email])}
  }
  if has(s("abstract")){
    block(width:100%,above:16pt,below:2pt,sticky:true,text(font:headfont,size:14pt,weight:"bold",[Abstract]))
    s("abstract")
    v(14pt)
  }
  if meta.keywords_list.len()>0{block(width:100%,[Keywords: #meta.keywords_list.join("; ")])}
  let sec(k,l)=if has(s(k)){heading(level:1,numbering:none,l);s(k)}
  s("body")
  s("figures")
  s("tables")
  sec("conclusion",[Conclusions])
  if named{sec("acknowledgements",[Acknowledgements]);sec("funding",[Funding])}
  let bib()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(level:1,numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:11pt,leading:1.65pt,entry-spacing:6pt,hanging-indent:20pt)}
    else{s("bib_manual")}
  }
  let appendices()=if has(s("appendix")) or has(s("nomenclature")){
    let mat=if has(s("appendix")){s("appendix")}else{[]}
    let pieces=mat.at("children",default:(mat,))
    let cuts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:1)==1)
    let count=if has(mat){calc.max(1,cuts.len())}else{0}
    pagebreak(weak:true)
    heading(level:1,numbering:none)[Appendix]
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
        show heading.where(level:1):h=>block(width:100%,above:20pt,below:6pt,sticky:true,text(font:headfont,size:14pt,weight:"bold",[#letter#if h.body!=[Appendix]{[ #h.body]}]))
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
  bib()
  appendices()
  sec("supplementary",[Supplementary material])
}
