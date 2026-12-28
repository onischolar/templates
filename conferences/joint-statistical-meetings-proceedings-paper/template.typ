#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let s(k)=slots.at(k,default:none)
  let has(v)=v not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let units(a)=a.affiliation_list.map(u=>u.name).filter(has).dedup()
  let all-units=authors.map(units).flatten().dedup()
  set document(title:meta.title,author:authors.map(a=>a.name),keywords:meta.keywords_list)
  set page(paper:"us-letter",margin:(x:1.5in,y:1in),header:none,footer:none,numbering:none)
  set text(font:("Times New Roman",)+latin-serif,size:10pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(justify:true,first-line-indent:0pt,leading:1.5pt,spacing:13pt)
  set heading(numbering:"1.1.1")
  show heading.where(level:1):set heading(numbering:"1.")
  show heading:it=>context{
    block(width:100%,above:if it.level==1{20pt}else{12pt},below:if it.level==1{12pt}else{3pt},sticky:true,{
      set par(justify:false,first-line-indent:0pt)
      set text(size:if it.level<=3{11pt}else{10pt},weight:if it.level<=2{"bold"}else{"regular"},style:if it.level>=3{"italic"}else{"normal"})
      let n=if it.numbering!=none{numbering(it.numbering,..counter(heading).at(it.location()))+" "}else{""}
      if it.level==1{align(center,[#n#it.body])}else{[#n#it.body]}
    })
  }
  set footnote(numbering:"1")
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:1.5pt,spacing:1.5pt)
  set math.equation(numbering:"(1)")
  show:oni-figures
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[: ])
  show figure.caption:it=>context{
    block(width:100%,above:4pt,below:4pt,sticky:true,{
      set text(size:10pt)
      set par(justify:false,first-line-indent:0pt,leading:1.5pt,spacing:1.5pt)
      let c=[#if it.numbering!=none{strong([#it.supplement #it.counter.display(it.numbering)#it.separator])}#it.body]
      if it.kind==table{align(center,c)}else{align(left,c)}
    })
  }
  set figure(gap:5pt)
  set table(align:center+top,inset:3pt)
  show table.cell:set par(justify:false,first-line-indent:0pt,leading:1.5pt,spacing:1.5pt)
  if has(meta.title){
    block(width:100%,below:30pt,sticky:true,{
      set par(justify:false,first-line-indent:0pt,leading:2.3pt,spacing:2.3pt)
      align(center,text(size:16pt,weight:"bold",meta.title))
    })
  }
  if named and authors.len()>0{
    {
      set par(justify:false,first-line-indent:0pt,leading:2pt,spacing:2pt)
      block(width:100%,align(center,text(size:13pt,authors.map(a=>[
        #a.name#if units(a).len()>0{super(units(a).map(u=>str(all-units.position(x=>x==u)+1)).join(","))}
      ]).join(", "))))
      for (i,u) in all-units.enumerate(){block(width:100%,align(center,text(size:11pt,[#super(str(i+1))#u])))}
    }
  }
  if has(s("abstract")){
    block(width:100%,above:if named and authors.len()>0{36pt}else{12pt},below:2pt,sticky:true,text(size:11pt,weight:"bold",[Abstract]))
    s("abstract")
  }
  if meta.keywords_list.len()>0{block(width:100%,above:12pt,below:6pt,[#text(size:11pt,weight:"bold",[Key Words:]) #meta.keywords_list.join(", ")])}
  let sec(k,l)=if has(s(k)){heading(numbering:none,l);s(k)}
  s("body");s("tables");s("figures")
  if has(s("conclusion")){heading[Conclusions];s("conclusion")}
  if named{sec("acknowledgements",[Acknowledgements]);sec("funding",[Funding])}
  sec(if named{"author-contributions"}else{"anonymous-author-contributions"},[Author contributions])
  sec(if named{"competing-interests"}else{"anonymous-competing-interests"},[Competing interests])
  sec(if named{"ethics"}else{"anonymous-ethics"},[Ethics])
  sec(if named{"data-availability"}else{"anonymous-data-availability"},[Data availability])
  sec(if named{"ai-use"}else{"anonymous-ai-declaration"},[AI use])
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
        set math.equation(numbering:n=>[(#numbering("A.1",i+1,n))])
        show figure.where(kind:table):set figure(numbering:n=>numbering("A.1",i+1,n))
        show figure.where(kind:image):set figure(numbering:n=>numbering("A.1",i+1,n))
        show heading.where(level:1):it=>block(width:100%,above:20pt,below:12pt,sticky:true,align(center,text(size:11pt,weight:"bold",[Appendix #letter. #it.body])))
        if cuts.len()==0{heading(level:1)[Additional material]}
        parts.slice(start,end).join()
      }
    }
  }
  sec("supplementary",[Supplementary material])
  if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:10pt,leading:1.5pt,entry-spacing:1.5pt,hanging-indent:18pt)}else{s("bib_manual")}
  }
}
