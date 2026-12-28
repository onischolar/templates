#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let units(a)=a.affiliation_list.map(u=>u.name).filter(has).dedup()
  let all-units=authors.map(units).flatten().dedup()
  let ci=g("corresponding_author_number",d:1) - 1
  let corr=authors.at(ci,default:none)
  set document(title:meta.title,author:authors.map(a=>a.name),keywords:meta.keywords_list)
  set page(paper:"a4",margin:(x:20mm,y:25mm),columns:2,header:none,footer:none,numbering:none)
  set columns(gutter:8mm)
  set text(font:("Times New Roman",)+latin-serif,size:10pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(justify:true,first-line-indent:0pt,leading:2pt,spacing:5pt)
  set heading(numbering:none)
  show heading:it=>block(width:100%,above:if it.level==1{6pt}else{3pt},below:5pt,sticky:true,{
    set par(justify:false,first-line-indent:0pt)
    text(size:if it.level==1{12pt}else{10pt},weight:"bold",it.body)
  })
  set list(indent:0pt,body-indent:5mm)
  set enum(indent:0pt,body-indent:5mm)
  set math.equation(numbering:"(1)",supplement:none)
  show math.equation.where(block:true):set block(above:3pt,below:3pt)
  show ref:r=>context{
    let e=r.element
    if e!=none and e.func()==math.equation and e.numbering!=none and r.form=="normal" and r.supplement==auto{
      link(r.target,numbering(e.numbering,..counter(math.equation).at(e.location())))
    }else{r}
  }
  show:oni-figures
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[: ])
  show figure.caption:set text(size:10pt,style:"italic",weight:"regular")
  show figure.caption:set block(width:100%,sticky:true,above:3pt,below:3pt)
  show figure.caption:set align(center)
  set figure(gap:3pt)
  set table(align:center+top,inset:3pt,stroke:.5pt)
  show table.cell:set text(size:9pt)
  show table.cell:set par(first-line-indent:0pt,leading:2pt,spacing:0pt)
  show footnote.entry:set text(size:9pt)
  let front()={
    set text(size:12pt)
    set par(justify:false,first-line-indent:0pt,leading:2pt,spacing:2pt)
    if has(meta.title){block(width:100%,below:14pt,sticky:true,align(center,text(weight:"bold",meta.title)))}
    if named and authors.len()>0{
      block(width:100%,align(center,authors.enumerate().map(((i,a))=>[
        #a.name#if all-units.len()>1 and units(a).len()>0{super(units(a).map(u=>str(all-units.position(x=>x==u)+1)).join(","))}
        #if corr!=none and i==ci{super("*")}
      ]).join(", ")))
      for (i,u) in all-units.enumerate(){block(width:100%,align(center,[#if all-units.len()>1{super(str(i+1))}#u]))}
      if corr!=none and has(corr.at("email",default:"")){block(width:100%,align(center,[\*Corresponding author: #corr.at("email",default:"")]))}
    }
  }
  context{
    if oni-exceeds-page(front(),columns:1,share:.6){page(columns:1,front())}
    else{place(top,scope:"parent",float:true,clearance:28pt,front())}
  }
  let sec(k,l)=if has(s(k)){heading(numbering:none,l);s(k)}
  sec("abstract",[Abstract])
  sec("highlights",[Key Innovations])
  sec("practical-implications",[Practical Implications])
  if meta.keywords_list.len()>0{block(width:100%,above:3pt,below:3pt,[Keywords: #meta.keywords_list.join("; ")])}
  s("body")
  s("tables")
  s("figures")
  sec("conclusion",[Conclusion])
  if named{sec("acknowledgements",[Acknowledgments]);sec("funding",[Funding])}
  sec(if named{"author-contributions"}else{"anonymous-author-contributions"},[Author contributions])
  sec(if named{"competing-interests"}else{"anonymous-competing-interests"},[Competing interests])
  sec(if named{"ethics"}else{"anonymous-ethics"},[Ethics])
  sec(if named{"data-availability"}else{"anonymous-data-availability"},[Data availability])
  sec(if named{"ai-use"}else{"anonymous-ai-declaration"},[AI Notice])
  sec("nomenclature",[Nomenclature])
  if has(s("appendix")){
    let mat=s("appendix")
    let parts=mat.at("children",default:(mat,))
    let cuts=range(parts.len()).filter(i=>parts.at(i).func()==heading and parts.at(i).at("depth",default:1)==1)
    for i in range(calc.max(1,cuts.len())){
      let start=if i==0{0}else{cuts.at(i)}
      let end=if cuts.len()>0{cuts.at(i+1,default:parts.len())}else{parts.len()}
      let letter=numbering("A",i+1)
      counter(math.equation).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
      {
        set heading(numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")},supplement:[Appendix])
        show heading.where(level:1):set heading(numbering:n=>letter)
        set math.equation(numbering:n=>[(#numbering("A1",i+1,n))])
        show figure.where(kind:table):set figure(numbering:n=>numbering("A1",i+1,n))
        show figure.where(kind:image):set figure(numbering:n=>numbering("A1",i+1,n))
        show heading.where(level:1):it=>block(width:100%,above:8pt,below:3pt,sticky:true,{
          set par(justify:false,first-line-indent:0pt)
          text(size:12pt,weight:"bold",[Appendix #letter. #it.body])
        })
        if cuts.len()==0{heading(level:1)[Additional material]}
        parts.slice(start,end).join()
      }
    }
  }
  sec("supplementary",[Supplementary material])
  if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    set par(justify:false,first-line-indent:0pt,leading:2pt,spacing:3pt)
    if has(s("bibliography")){render-bib(s("bibliography"),size:10pt,leading:2pt,entry-spacing:6pt,hanging-indent:5mm)}else{s("bib_manual")}
  }
}
