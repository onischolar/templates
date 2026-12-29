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
  let mode=m("export_file",d:"full")
  let submission=mode!="complete"
  let header-name=if named and authors.len()>0{authors.first().name+if authors.len()==2{" and "+authors.at(1).name}else if authors.len()>2{" et al."}else{""}}else{""}
  set page(paper:"a4",margin:25mm,numbering:none,header:context if here().page()>1 and has(header-name){align(center,text(font:face,size:8pt,header-name))})
  set text(font:face,size:10pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(justify:true,first-line-indent:5mm,leading:1.5pt,spacing:1.5pt)
  set heading(numbering:(..n)=>if n.pos().len()<=2{numbering("1.1",..n.pos())}else{none})
  show heading:set text(size:10pt,weight:"bold")
  show heading.where(level:1):set text(size:13pt)
  show heading.where(level:1):set block(width:100%,sticky:true,above:18pt,below:6pt)
  show heading.where(level:2):set text(size:11pt)
  show heading.where(level:2):set block(width:100%,sticky:true,above:12pt,below:6pt)
  show heading.where(level:3):h=>[ #strong(h.body) ]
  show heading.where(level:4):h=>[ #strong(h.body) ]
  show heading.where(level:5):h=>[ #strong(h.body) ]
  set figure(gap:3pt)
  show figure:set block(above:12pt,below:12pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  set figure.caption(separator:[. ])
  show figure.caption:set text(size:9pt,style:"italic",weight:"regular")
  show figure.caption:set block(width:100%,sticky:true)
  show figure.caption:set align(center)
  set table(align:left+top,inset:4pt,stroke:(_,y)=>if y==0{(top:1pt,bottom:1pt)})
  show table.cell:set text(size:10pt)
  set math.equation(numbering:"(1)")
  set footnote.entry(separator:none) if submission
  show footnote.entry:set text(size:9pt)
  show footnote.entry:e=>context{if not query(<fib-hidden-note>).any(x=>x.value==e.note.location()){e}}
  if has(meta.title){block(width:100%,above:18pt,below:18pt,align(center,text(size:15pt,weight:"bold",meta.title)))}
  if named and authors.len()>0{
    let corr=authors.at(m("corresponding_author",d:1)-1,default:none)
    block(width:100%,below:12pt,align(center,text(size:11pt,authors.map(a=>[
      #a.name#if units(a).len()>0{super(units(a).map(u=>str(all-units.position(z=>z==u)+1)).join(","))}#if a==corr{text("*")}
    ]).join(", "))))
    for (i,u) in all-units.enumerate(){block(width:100%,align(center,[#super(str(i+1)) #u]))}
    if corr!=none and has(corr.at("email",default:"")){block(width:100%,align(center,[#text("*")Corresponding author email: #corr.email]))}
  }
  let sec(k,l)=if has(s(k)){heading(numbering:none,l);s(k)}
  show footnote:f=>if submission{context{pdf.artifact([#metadata(f.location())<fib-hidden-note>]);[ (Footnotes are not permitted in the submission. Choose Complete reading copy to inspect this note.)]}}else{f}
  if has(s("abstract")){
    if mode=="extended"{[The extended abstract has no separate abstract section. Choose Full paper or Complete reading copy to read this section.]}
    else{heading(numbering:none)[Abstract];s("abstract")}
  }
  if meta.keywords_list.len()>0{block(width:100%,above:10pt,below:6pt,text(style:"italic",[Keywords: #meta.keywords_list.join(", ").]))}
  oni-run-in-headings(s("body"),levels:(3,4,5))
  s("figures")
  s("tables")
  sec("conclusion",[Conclusions])
  if named{if has(s("acknowledgements")){block(width:100%,above:12pt,below:8pt,sticky:true,text(size:13pt,weight:"bold",[Acknowledgements]));s("acknowledgements")};sec("funding",[Funding])}
  if has(s("bibliography")) or has(s("bib_manual")){
    block(width:100%,above:12pt,below:8pt,sticky:true,text(size:13pt,weight:"bold",[References]))
    if has(s("bibliography")){render-bib(s("bibliography"),size:9pt,leading:1.35pt,entry-spacing:1.35pt,hanging-indent:5mm)}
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
        show heading.where(level:1):h=>block(width:100%,above:12pt,below:6pt,sticky:true,text(weight:"bold",[Appendix #letter#if h.body!=[Appendix]{[. #h.body]}]))
        if cuts.len()==0{heading(level:1)[Appendix]}
        pieces.slice(start,end).join()
      }
    }
  }
  appendices()
  sec("supplementary",[Supplementary material])
}
