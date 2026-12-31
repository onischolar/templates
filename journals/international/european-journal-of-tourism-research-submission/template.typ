#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:),slots: (:))={
  let slots = if meta.is_blind {slots + ("ai-declaration": slots.at("ai-declaration-blind", default: none))} else {slots}
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:[])
  let has(x)=x not in (none,"",[],[ ])
  let titlepage=meta.at("export_part",default:"manuscript")=="title-page"
  let named=not meta.is_blind
  let au=if named{meta.authors}else{()}
  set document(title:meta.title,author:au.map(a=>a.name))
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:bottom+center)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:"en",region:"GB",top-edge:1em,bottom-edge:0pt)
  set par(justify:true,leading:8.7pt,spacing:8.7pt,first-line-indent:0pt)
  set heading(numbering:"1.1.")
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(width:100%,sticky:true,above:20.7pt,below:8.7pt)
  show heading.where(level:2):set text(style:"italic",weight:"regular")
  show heading.where(level:3):set text(style:"italic",weight:"regular")
  show heading.where(level:4):set text(style:"italic",weight:"regular")
  show heading.where(level:5):set text(style:"italic",weight:"regular")
  set table(align:left+top)
  show table:set par(first-line-indent:0pt,leading:8.7pt)
  show figure.caption:set text(size:12pt,style:"italic")
  show figure.caption:set par(justify:false,leading:8.7pt)
  show figure.caption:it=>context block(width:100%,sticky:it.position==top,above:5pt,below:5pt,align(if it.kind==table{left}else{center},{
    if it.kind==table and it.numbering!=none{
      [#text(style:"normal")[#it.supplement #it.counter.display(it.numbering).] #it.body]
    }else{it}
  }))
  set figure.caption(separator:[. ])
  let note-count=counter("ejtr-endnote")
  set footnote.entry(separator:none,clearance:0pt,gap:0pt,indent:0pt)
  show footnote.entry:it=>[]
  show footnote:f=>context {
    note-count.step()
    context{
      let n=note-count.get().first()
      [#metadata((index:n,body:f.body))<ejtr-note>#link(label("ejtr-note-"+str(n)),super(str(n)))]
    }
  }
  let notes(include-manual:true)=context{
    let entries=query(<ejtr-note>).map(e=>e.value)
    if entries.len()>0 or (include-manual and has(s("notes"))){
      heading(numbering:none,[Endnotes])
      for e in entries{
        block(width:100%,above:3pt,below:3pt,[#metadata(none)#label("ejtr-note-"+str(e.index))#super(str(e.index)) #e.body])
      }
      if include-manual{s("notes")}
    }
  }
  let abs()={
    if has(s("abstract")){
      heading(numbering:none,[Abstract])
      s("abstract")
    }
    if meta.keywords_list.len()>0{
      parbreak()
      [*Keywords:* #meta.keywords_list.join("; ")]
    }
  }
  let byline()=if au.len()>0{
    let aff=au.map(a=>a.at("affiliation",default:"")).filter(has).dedup()
    block(width:100%,below:8.7pt,align(center,{
      au.map(a=>{
        let f=a.at("affiliation",default:"")
        [#strong(a.name)#if has(f){super(str(aff.position(x=>x==f)+1))}#if a.at("corresponding",default:false){super([\*])}]
      }).join([, ],last:[ and ])
    }))
    for (i,f) in aff.enumerate(){[#super(str(i+1))#f];parbreak()}
    for a in au{
      if has(a.at("email",default:"")){[#a.name: #a.email];parbreak()}
    }
    if au.any(a=>a.at("corresponding",default:false)){
      [#super([\*]) Corresponding author: #au.filter(a=>a.at("corresponding",default:false)).map(a=>a.name).join(", ")]
      parbreak()
    }
    for (k,t) in (("correspondence_address","Postal address"),("telephone","Telephone")){
      if has(meta.at(k,default:"")){[#t: #meta.at(k)];parbreak()}
    }
  }else if named{
    for (k,t) in (("correspondence_address","Postal address"),("telephone","Telephone")){
      if has(meta.at(k,default:"")){[#t: #meta.at(k)];parbreak()}
    }
  }
  block(width:100%,below:12pt,align(center,text(size:14pt,weight:"bold",meta.title)))
  if named{byline()}
  abs()
  if titlepage {
    if named and has(s("acknowledgements")){heading(numbering:none,[Acknowledgements]);s("acknowledgements")}
    if named and has(s("funding")){heading(numbering:none,[Funding]);s("funding")}
    notes(include-manual:false)
  }else{
    if has(s("introduction")){heading([Introduction]);s("introduction")}
    s("body")
    if has(s("conclusion")){heading([Conclusion]);s("conclusion")}
    if has(s("appendix")){
      counter(heading).update(0)
      set heading(numbering:(..ns)=>[Appendix #numbering("A.1",..ns.pos())])
      let n(i)=[#numbering("A",counter(heading).get().first())#i]
      show figure.where(kind:image):set figure(numbering:n)
      show figure.where(kind:table):set figure(numbering:n)
      set math.equation(numbering:i=>[(#n(i))])
      show heading.where(level:1):h=>{
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        h
      }
      s("appendix")
    }
    if (named and (has(s("acknowledgements")) or has(s("funding")))) or has(s("ai-declaration")){
      heading(numbering:none,[Acknowledgements])
      if named{s("acknowledgements");s("funding")}
      s("ai-declaration")
    }
    notes()
    if has(s("bibliography")){
      heading(numbering:none,[References])
      render-bib(s("bibliography"),size:12pt,leading:8.7pt,entry-spacing:8.7pt,hanging-indent:12.7mm)
    }
  }
}
