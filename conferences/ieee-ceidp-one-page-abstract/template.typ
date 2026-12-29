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
  let face=("Arial",)+latin-sans
  set page(paper:"us-letter",margin:(top:15mm,bottom:17.5mm,x:1in),numbering:none)
  set text(font:face,size:11pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(justify:true,first-line-indent:0pt,leading:3.55pt,spacing:10pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set align(center)
  show heading:set block(width:100%,above:10pt,below:8pt,sticky:true)
  set figure(gap:4pt)
  show figure:set block(above:6pt,below:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[. ])
  show figure.caption:set text(size:10pt)
  show figure.caption:set block(width:100%,sticky:true)
  show figure.caption:set align(center)
  show table.cell:set text(size:10pt)
  set table(align:left+top,inset:3pt)
  set math.equation(numbering:"(1)")
  block(width:100%,below:10pt,align(center,text(size:14pt,weight:"bold",[IEEE CEIDP 1-PAGE ABSTRACT])))
  if has(meta.title){block(width:100%,below:10pt,align(center,text(size:16pt,weight:"bold",meta.title)))}
  if named and authors.len()>0{
    block(width:100%,below:10pt,align(center,text(size:12pt,authors.map(a=>[#a.name#if units(a).len()>0{super(units(a).map(u=>str(all-units.position(z=>z==u)+1)).join(","))}]).join(", "))))
    for (i,u) in all-units.enumerate(){block(width:100%,below:10pt,align(center,text(size:11pt,style:"italic",[#super(str(i+1))#u])))}
    let emails=authors.map(a=>a.at("email",default:"")).filter(has)
    if emails.len()>0{block(width:100%,below:10pt,align(center,emails.join("; ")))}
  }
  let target(kind,n)=label("ceidp-asset-"+(if kind==image{"figure"}else{"table"})+"-"+str(n))
  let capture-figure(f)=context{
    let p=oni-parts(f)
    let item=(origin:f.location(),kind:f.kind,n:counter(figure.where(kind:f.kind)).at(f.location()).first(),
      body:if p==none{f.body}else{p.body},
      title:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},
      translated:if p==none{none}else{p.translated},
      note:if p==none{none}else{p.note},
      footnotes:if p==none{none}else{p.footnotes})
    pdf.artifact([#metadata(item)<ceidp-artwork>])
  }
  let capture-table(t)=pdf.artifact([#metadata((origin:none,kind:table,n:none,body:t,title:none,translated:none,note:none,footnotes:none))<ceidp-artwork>])
  show ref:r=>context{
    let e=r.element
    if e!=none and e.func()==figure and e.kind in (image,table) and query(<ceidp-artwork>).any(x=>x.value.origin==e.location()){
      let n=counter(figure.where(kind:e.kind)).at(e.location()).first()
      let lab=if r.supplement==auto{e.supplement}else{r.supplement}
      link(target(e.kind,n),[#if lab!=none{[#lab ]}#n])
    }else{r}
  }
  let sec(k,l)=if has(s(k)){heading(numbering:none,l);s(k)}
  {
    show figure.where(kind:image).or(figure.where(kind:table)):capture-figure
    show table:capture-table
    if has(s("abstract-objective")) or has(s("abstract")){
      heading(numbering:none)[Purpose/Aim]
      s("abstract-objective")
      s("abstract")
    }
    sec("abstract-methods",[Experimental/Modeling methods])
    if has(s("abstract-results")) or has(s("body")){
      heading(numbering:none)[Results/discussion]
      s("abstract-results")
      s("body")
    }
    if has(s("abstract-conclusions")) or has(s("conclusion")){
      heading(numbering:none)[Conclusions]
      s("abstract-conclusions")
      s("conclusion")
    }
    if meta.keywords_list.len()>0{block(width:100%)[#strong[Keywords:] #meta.keywords_list.join(", ")]}
  }
  context{
    let items=query(<ceidp-artwork>).map(q=>q.value)
    if items.len()>0 or has(s("appendix")) or has(s("figures")) or has(s("tables")){
      heading(numbering:none)[Appendix (Figure, table, image…)]
      for it in items{
        if it.n!=none{[#metadata(none)#target(it.kind,it.n)]}
        if it.kind==table and it.title!=none{block(width:100%,sticky:true,below:4pt,[Table #it.n. #it.title])}
        align(center,it.body)
        if it.kind==image and it.title!=none{block(width:100%,above:4pt,align(center,[Figure #it.n. #it.title]))}
        if it.translated!=none{it.translated}
        if it.note!=none{it.note}
        it.footnotes
        parbreak()
      }
    }
  }
  s("figures")
  s("tables")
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
  if named{sec("acknowledgements",[Acknowledgements]);sec("funding",[Funding])}
  sec("supplementary",[Supplementary material])
  if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:10pt,leading:2pt,entry-spacing:3pt,hanging-indent:14pt)}
    else{s("bib_manual")}
  }
}
