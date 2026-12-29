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
  let face=("Arial",)+latin-sans
  let head-line=m("proceedings_header")
  let copy-header()=context if here().page()==1 and has(head-line){
    move(dy:-19pt,block(width:100%,{
      set text(font:("Times New Roman",)+latin-serif,size:10pt)
      set par(justify:false,first-line-indent:0pt,leading:1.5pt,spacing:0pt)
      align(center,head-line)
    }))
  }
  set page(paper:"a4",margin:(top:25.4mm,bottom:20.3mm,left:25.4mm,right:25.4mm),header:copy-header(),header-ascent:0pt,numbering:none)
  set text(font:face,size:11pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(justify:true,first-line-indent:(amount:12.5mm,all:false),leading:1.65pt,spacing:1.65pt)
  set heading(numbering:"1.1")
  show heading.where(level:1):set heading(numbering:"1.")
  show heading.where(level:4).or(heading.where(level:5),heading.where(level:6)):set heading(numbering:"1.1.")
  show heading:set text(font:face,size:11pt,weight:"regular",style:"italic")
  show heading.where(level:1):set text(size:12pt,weight:"bold",style:"normal")
  show heading.where(level:2):set text(size:12pt)
  show heading:set par(justify:false,first-line-indent:0pt)
  show heading:set block(width:100%,above:12.65pt,below:12.65pt,sticky:true)
  show heading.where(level:1):set block(above:25.3pt,below:12.65pt)
  set figure(gap:6pt)
  show figure:set block(above:10pt,below:10pt)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[. ])
  show figure.caption:set block(width:100%,sticky:true)
  show figure.caption:set par(justify:false,first-line-indent:0pt)
  show figure.caption:set text(size:11pt)
  show figure.caption:set align(center)
  show figure.caption.where(position:top):set align(left)
  show figure.caption.where(position:top):set text(style:"italic")
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:1.65pt,spacing:1.65pt)
  show table.cell:set text(size:11pt)
  set math.equation(numbering:"(1)")
  show footnote.entry:set text(size:9pt)
  if has(meta.title){
    v(12.65pt)
    block(width:100%,below:12.65pt,sticky:true,{
      set par(justify:false,first-line-indent:0pt,leading:3.3pt,spacing:0pt)
      align(center,text(size:22pt,weight:"bold",meta.title))
    })
  }
  if named and authors.len()>0{
    set par(justify:false,first-line-indent:0pt,leading:1.65pt,spacing:1.65pt)
    block(width:100%,align(center,strong(authors.enumerate().map(((i,a))=>[
      #a.name#if units(a).len()>0{super(units(a).map(u=>numbering("a",all-units.position(x=>x==u)+1)).join(","))}
      #if i==ci{super("*")}
    ]).join(", ",last:" & "))))
    for (i,u) in all-units.enumerate(){block(width:100%,align(center,text(style:"italic",[#super(numbering("a",i+1))#u])))}
    if corr!=none and has(corr.at("email",default:"")){block(width:100%,align(center,[\*#corr.email]))}
  }
  if has(s("abstract")){
    block(width:100%,inset:(x:12.7mm),above:12.65pt,below:11.5pt,{
      set text(size:10pt)
      set par(justify:true,first-line-indent:0pt,leading:1.5pt,spacing:1.5pt)
      [#strong[Abstract:] #s("abstract")]
    })
  }
  if meta.keywords_list.len()>0{
    block(width:100%,inset:(x:12.7mm),below:12.65pt,{
      set text(size:10pt)
      set par(justify:true,first-line-indent:0pt,leading:1.5pt,spacing:1.5pt)
      [#strong[Keywords:] #meta.keywords_list.join(", ")]
    })
  }
  let sec(k,l)=if has(s(k)){heading(level:1,numbering:none,l);s(k)}
  s("body")
  s("figures")
  s("tables")
  sec("conclusion",[Conclusions])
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
    if has(s("bibliography")){render-bib(s("bibliography"),size:10pt,leading:1.5pt,entry-spacing:1.5pt,hanging-indent:21.25pt)}
    else{s("bib_manual")}
  }
}
