#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:),slots: (:))={
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  set document(title:meta.title,author:authors.map(a=>a.name),keywords:meta.keywords_list)

  show:oni-academic-defaults
  let a4=g("paper_size",d:"letter")=="a4"
  let sz=if g("font_size",d:"10")=="12"{12pt}else if g("font_size",d:"10")=="11"{11pt}else{10pt}
  set page(paper:if a4{"a4"}else{"us-letter"},margin:(top:25mm,bottom:if a4{43mm}else{25.4mm},left:19.05mm,right:if a4{12.95mm}else{19.05mm}),header:none,footer:none)
  set text(font:("Times New Roman",)+latin-serif,size:sz,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(justify:true,first-line-indent:0pt,leading:.15em,spacing:1.15em)
  set heading(numbering:none)
  show heading:it=>context{block(width:100%,above:1.15em,below:.5em,sticky:true,{
    set text(size:sz,weight:if it.level<=2{"bold"}else{"regular"},style:if it.level==3{"italic"}else{"normal"})
    set par(justify:false,first-line-indent:0pt)
    let value=if it.numbering!=none{[#numbering(it.numbering,..counter(heading).at(it.location())) #it.body]}else{it.body}
    if it.level==1{align(center,upper(value))}else{value}
  })}
  show:oni-figures
  show figure.caption:set text(size:sz,weight:"regular")
  show figure.caption:set block(width:100%,sticky:true)
  show figure.caption:set par(first-line-indent:0pt,justify:false)
  show figure.caption:set align(center)
  set figure(gap:6pt)
  set figure.caption(separator:[. ])
  set table(align:left+top,inset:3pt)
  show table.cell:set par(first-line-indent:0pt,leading:.15em,spacing:.15em)
  set math.equation(numbering:"(1)")
  {
    set text(size:12pt)
    set par(justify:false,first-line-indent:0pt,leading:1.8pt,spacing:1.8pt)
    if has(meta.title){v(10mm);block(width:100%,align(center,text(weight:"bold",upper(meta.title))));v(15.6pt)}
    if named and authors.len()>0{
      let unit(a)=a.affiliation_list.map(u=>u.name).filter(has).dedup()
      let units=authors.map(unit).flatten().dedup()
      let names=authors.map(a=>{
        let ids=unit(a).map(u=>str(units.position(x=>x==u)+1))
        [#a.name#if units.len()>1 and ids.len()>0{super(ids.join(","))}]
      })
      block(width:100%,align(center,text(style:"italic",names.join(", "))))
      v(15.6pt)
      for (i,u) in units.enumerate(){
        block(width:100%,align(center,[#if units.len()>1{super(str(i+1));[ ]}#u]))
      }
      if units.len()>0{v(11.5pt)}
    }
  }
  if has(s("abstract")){s("abstract");parbreak()}
  if meta.keywords_list.len()>0{block(width:100%,above:6pt,below:6pt,sticky:true,[*Keywords:* #meta.keywords_list.join(", ")])}
  let sec(k,l)=if has(s(k)){heading(numbering:none,l);s(k)}
  s("body");s("tables");s("figures")
  if named{sec("acknowledgements",[Acknowledgements]);sec("funding",[Funding])}
  sec(if named{"author-contributions"}else{"anonymous-author-contributions"},[Author contributions])
  sec(if named{"competing-interests"}else{"anonymous-competing-interests"},[Competing interests])
  sec(if named{"ethics"}else{"anonymous-ethics"},[Ethics])
  sec(if named{"data-availability"}else{"anonymous-data-availability"},[Data availability])
  sec(if named{"ai-use"}else{"anonymous-ai-declaration"},[AI use])
  sec("supplementary",[Supplementary material])
  if has(s("appendix")){
    let mat=s("appendix")
    let parts=if mat.has("children"){mat.children}else{(mat,)}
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
        set math.equation(numbering:n=>[(#numbering("A.1",i+1,n))])
        show figure.where(kind:table):set figure(numbering:n=>numbering("A.1",i+1,n))
        show figure.where(kind:image):set figure(numbering:n=>numbering("A.1",i+1,n))
        show heading.where(level:1):it=>block(width:100%,above:1.15em,below:.5em,sticky:true,align(center,text(size:sz,weight:"bold",[APPENDIX #letter. #upper(it.body)])))
        if cuts.len()==0{heading(level:1)[Additional material]}
        parts.slice(start,end).join()
      }
    }
  }
  if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:sz,leading:.15em,entry-spacing:.15em,hanging-indent:.25in)}else{s("bib_manual")}
  }
}
