#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  show:oni-figures
  let s(k)=slots.at(k,default:none)
  let m(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
  let all-units=authors.map(units).flatten().dedup()
  set document(title:meta.title,author:authors.map(a=>a.name),keywords:meta.keywords_list)
  let face=("Times New Roman",)+latin-serif
  let mode=m("export_file",d:"submission")
  set page(paper:"us-letter",margin:.75in,columns:2,numbering:none)
  set columns(gutter:.5in)
  set text(font:face,size:10pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(justify:true,first-line-indent:0pt,leading:1.5pt,spacing:1.5pt)
  set heading(numbering:none)
  show heading: h=>[#strong(h.body): ]
  set figure(gap:3pt)
  show figure:set block(above:4pt,below:4pt)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[. ])
  show figure.caption:set text(size:10pt)
  show figure.caption:set block(width:100%,sticky:true)
  show figure.caption:set align(center)
  set table(align:left+top,inset:3pt)
  show table.cell:set text(size:10pt)
  set math.equation(numbering:"(1)")
  show footnote.entry:set text(size:9pt)
  let front={
    if has(meta.title){block(width:100%,align(center,strong(meta.title)))}
    if named and authors.len()>0{
      block(width:100%,align(center,authors.enumerate().map(((i,a))=>if i+1==m("presenting_author",d:1){underline(a.name)}else{a.name}).join(", ")))
      for u in all-units{block(width:100%,align(center,u))}
    }
  }
  place(top,scope:"parent",float:true,clearance:11.5pt,block(width:100%,front))
  if has(s("abstract")){[#strong[Statement of Purpose:] #s("abstract")];parbreak()}
  oni-run-in-headings(s("body"),levels:(1,2,3,4,5))
  s("figures")
  s("tables")
  if has(s("conclusion")){[#strong[Conclusions:] #s("conclusion")];parbreak()}
  if named{if has(s("acknowledgements")){[#strong[Acknowledgements:] #s("acknowledgements")];parbreak()};if has(s("funding")){[#strong[Funding:] #s("funding")];parbreak()}}
  if meta.keywords_list.len()>0{
    if mode=="complete"{[#strong[Keywords (online submission):] #meta.keywords_list.join(", ")];parbreak()}
    else{[Keywords are entered in the online form. Choose Complete reading copy to review them.];parbreak()}
  }
  if has(s("bibliography")) or has(s("bib_manual")){
    [#strong[References:]]
    if has(s("bibliography")){render-bib(s("bibliography"),size:10pt,leading:1.5pt,entry-spacing:1.5pt)}else{s("bib_manual")}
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
        show heading.where(level:1):h=>block(width:100%,above:12pt,below:6pt,sticky:true,text(weight:"bold",[Appendix #letter#if h.body!=[Appendix]{[. #h.body]}]))
        if cuts.len()==0{heading(level:1)[Appendix]}
        pieces.slice(start,end).join()
      }
    }
  }
  appendices()
  if has(s("supplementary")){parbreak();heading(numbering:none)[Supplementary material];s("supplementary")}
}
