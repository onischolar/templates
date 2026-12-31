#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let slots = if meta.is_blind {slots + ("ai-use": slots.at("ai-use-blind", default: none))} else {slots}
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
  let banner={
    grid(columns:(87pt,1fr,85pt),align:center+horizon,
      if m("edition_logos",d:true){image("ec3-logo-1.png",width:87.12pt,alt:"EC³ conference mark")},
      block(width:100%,align(center,text(size:10pt,[#m("edition_name")#linebreak()#m("edition_joint")#linebreak()#m("edition_place")#linebreak()#m("edition_date")]))),
      if m("edition_logos",d:true){grid(columns:(45.6pt,32.88pt),gutter:4.32pt,align:center+horizon,image("ec3-logo-3.png",width:45.6pt,alt:"CIB conference mark"),image("ec3-logo-2.png",width:32.88pt,alt:"CIB W78 conference mark"))})
  }
  set page(paper:"a4",margin:(x:20mm,y:25mm),columns:2,numbering:none)
  set columns(gutter:8mm)
  set text(font:face,size:10pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(justify:true,first-line-indent:0pt,leading:2pt,spacing:2pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:6pt,below:3pt,sticky:true)
  show heading:set align(left)
  show heading.where(level:2):set text(size:10pt,weight:"bold")
  show heading.where(level:3):set text(size:10pt,weight:"bold",style:"italic")
  show heading.where(level:4):set text(size:10pt,weight:"regular",style:"italic")
  show heading.where(level:5):set text(size:10pt,weight:"regular",style:"italic")
  set figure(gap:3pt)
  show figure:set block(above:3pt,below:3pt)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[: ])
  show figure.caption:set text(size:9pt,weight:"regular")
  show figure.caption:set block(width:100%,sticky:true)
  show figure.caption:set align(center)
  set table(align:left+top,inset:3pt)
  show table.cell:set text(size:10pt)
  set math.equation(numbering:"(1)")
  show footnote.entry:set text(size:9pt)
  let info={
    set text(size:12pt,top-edge:1em,bottom-edge:0pt)
    set par(leading:2pt,spacing:2pt,justify:false)
    if has(meta.title){block(width:100%,below:2pt,align(center,strong(upper(meta.title))))}
    if named and authors.len()>0{
      block(width:100%,below:2pt,align(center,authors.map(a=>[#a.name#if all-units.len()>1 and units(a).len()>0{super(units(a).map(u=>str(all-units.position(z=>z==u)+1)).join(","))}]).join(", ",last:", and ")))
      for (i,u) in all-units.enumerate(){block(width:100%,below:2pt,align(center,[#if all-units.len()>1{super(str(i+1))} #u]))}
    }
  }
  let front={
    place(top,dy:-35pt,banner)
    v(25pt)
    context{let h=measure(info,width:170mm).height;info;v(calc.max(0pt,140pt-h))}
  }
  place(top,scope:"parent",float:true,clearance:4.7pt,block(width:100%,front))
  let sec(k,l)=if has(s(k)){heading(numbering:none,l);s(k)}
  if has(s("abstract")){heading(numbering:none)[Abstract];s("abstract")}
  if meta.keywords_list.len()>0{block(width:100%,[ #strong[Keywords:] #meta.keywords_list.join(", ") ])}
  s("body")
  s("figures")
  s("tables")
  sec("conclusion",[Conclusions])
  sec("nomenclature",[Nomenclature])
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
  if named{sec("acknowledgements",[Acknowledgments]);sec("funding",[Funding])}
  heading(numbering:none)[Use of generative AI tools declaration]
  if has(s("ai-use")){s("ai-use")}
  else if m("ai_use")=="no"{[The authors did not use generative AI tools in the preparation of this paper.]}
  else if m("ai_use")=="yes" and has(m("ai_tool")) and has(m("ai_purpose")){[During the preparation of this paper the authors used #m("ai_tool") to #m("ai_purpose"). The authors reviewed and edited the output and take full responsibility for the content of the paper.]}
  if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:10pt,leading:2pt,entry-spacing:6pt,hanging-indent:3.5mm)}else{s("bib_manual")}
  }
}
