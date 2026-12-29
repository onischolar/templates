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
  let sans=("Arial",)+latin-sans
  set page(paper:"a4",margin:20mm,columns:2,numbering:none,
    footer:context if here().page()==1 and (has(m("edition_footer")) or m("edition_logo",d:true)){
      grid(columns:(16mm,1fr),align:(center+horizon,left+horizon),if m("edition_logo",d:true){image("esb-2027-logo.png",width:15.3mm,alt:"European Society of Biomechanics Congress 2027")},text(font:face,size:9pt,m("edition_footer")))
    })
  set columns(gutter:.5in)
  set text(font:face,size:10pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(justify:true,first-line-indent:0pt,leading:1.5pt,spacing:1.5pt)
  set heading(numbering:none)
  show heading:set text(font:sans,size:12pt,weight:"bold")
  show heading:set block(width:100%,above:11.5pt,below:3pt,sticky:true)
  show heading:set align(left)
  show heading.where(level:2):set text(size:11pt)
  show heading.where(level:3):set text(size:10pt)
  show heading.where(level:4):set text(size:10pt,style:"italic")
  show heading.where(level:5):set text(size:10pt,style:"italic")
  set figure(gap:3pt)
  show figure:set block(above:4pt,below:4pt)
  show figure.where(kind:table):set figure.caption(position:bottom)
  set figure.caption(separator:[: ])
  show figure.caption:set text(size:10pt,style:"italic")
  show figure.caption:set block(width:100%,sticky:true)
  show figure.caption:set align(left)
  set table(align:center+horizon,inset:3pt,stroke:.5pt)
  show table.cell:set text(size:10pt)
  set math.equation(numbering:"(1)")
  show footnote.entry:set text(size:9pt)
  let front={
    if has(meta.title){block(width:100%,above:5pt,below:5pt,align(center,text(font:sans,size:14pt,weight:"bold",upper(meta.title))))}
    if named and authors.len()>0{
      block(width:100%,below:3pt,align(center,text(font:sans,size:10pt,weight:"bold",authors.map(a=>[#a.name#if units(a).len()>0{[ (#units(a).map(u=>str(all-units.position(z=>z==u)+1)).join(","))]}]).join(", "))))
      if all-units.len()>0{block(width:100%,align(center,text(font:sans,size:10pt,style:"italic",all-units.enumerate().map(((i,u))=>[#(i+1). #u]).join("; "))))}
    }
  }
  place(top,scope:"parent",float:true,clearance:11.5pt,block(width:100%,front))
  let body=s("body")
  if has(s("abstract")){
    let pieces=if has(body){body.at("children",default:(body,))}else{()}
    let first=pieces.position(x=>x.func()==heading)
    if first!=none and pieces.at(first).body==[Introduction]{
      for (i,piece) in pieces.enumerate(){piece;if i==first{s("abstract");parbreak()}}
    }else{heading(numbering:none)[Introduction];s("abstract");body}
  }else{body}
  s("figures")
  s("tables")
  if has(s("conclusion")){heading(numbering:none)[Discussion];s("conclusion")}
  if meta.keywords_list.len()>0{if mode=="complete"{[#strong[Keywords:] #meta.keywords_list.join(", ")]}else{[Keywords are not a separate section in the submission format. Choose Complete reading copy to review them.]};parbreak()}
  if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:9pt,leading:1.35pt,entry-spacing:1.35pt,hanging-indent:4mm)}else{s("bib_manual")}
  }
  if named{if has(s("acknowledgements")) or has(s("funding")){heading(numbering:none)[Acknowledgements];set text(size:9pt);s("acknowledgements");s("funding")}}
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
  if has(s("supplementary")){heading(numbering:none)[Supplementary material];s("supplementary")}
}
