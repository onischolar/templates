#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],(),[ ])
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let units(a)=a.affiliation_list.map(u=>u.name).filter(has).dedup()
  set document(title:meta.title,author:authors.map(a=>a.name),keywords:meta.keywords_list)
  let sans=("Microsoft Sans Serif",)+latin-sans
  let complete=g("document_part",d:"submission")=="complete"
  let pi=g("presenting_author_number",d:1) - 1
  set page(paper:"us-letter",margin:(x:50.7pt,top:72pt,bottom:72pt),columns:2,header:none,footer:none,numbering:none)
  set columns(gutter:35.4pt)
  set text(font:sans,size:9pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(justify:true,first-line-indent:0pt,leading:1.2pt,spacing:11.4pt)
  set heading(numbering:none)
  show heading:it=>block(width:100%,above:8pt,below:1pt,sticky:true,{
    set par(justify:false)
    text(size:9pt,upper(it.body))
  })
  set math.equation(numbering:"(1)")
  show math.equation.where(block:true):set block(above:6pt,below:6pt)
  show:oni-figures
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[ – ])
  show figure.caption:set text(size:9pt,weight:"regular")
  show figure.caption:set block(width:100%,above:4pt,below:4pt,sticky:true)
  show figure.caption:set align(left)
  show figure.caption:set par(justify:false,first-line-indent:0pt)
  set table(align:left+top,inset:3pt)
  show table:set align(center)
  show table.cell:set par(leading:1.2pt,spacing:1.2pt)
  set footnote.entry(separator:none,clearance:0pt,gap:0pt) if not complete
  show footnote.entry:it=>if complete{it}else{none}
  show footnote:it=>if complete{it}else{context{
    counter(footnote).update(n=>calc.max(0,n - 1))
    h(2pt)
    text(style:"italic",[(Footnote not permitted in the ICCE extended abstract. Choose Export file → Complete manuscript to review it.)])
    h(2pt)
  }}
  if has(meta.title) or authors.len()>0{
    place(top,scope:"parent",float:true,block(width:100%,below:10pt,{
      set par(first-line-indent:0pt,justify:false,leading:1.2pt,spacing:1.2pt)
      if has(meta.title){block(width:100%,below:10pt,align(center,text(size:12pt,weight:"bold",upper(meta.title))))}
      for (i,a) in authors.enumerate(){
        align(center,[#if i==pi{underline(a.name)}else{a.name}#if units(a).len()>0{[, #units(a).join(", ")]}#if has(a.at("email",default:"")){[, #link("mailto:"+a.at("email"))]}])
      }
    }))
  }
  if has(s("abstract")){s("abstract")}
  if meta.keywords_list.len()>0{block(width:100%,above:6pt,below:6pt,[Keywords: #meta.keywords_list.join(", ")])}
  s("body");s("tables");s("figures")
  let sec(k,l)=if has(s(k)){heading(level:1,numbering:none,l);s(k)}
  if has(s("conclusion")){heading(level:1)[Conclusions];s("conclusion")}
  if named{sec("acknowledgements",[Acknowledgments]);sec("funding",[Funding])}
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
        set math.equation(numbering:n=>[(#numbering("A-1",i+1,n))])
        show figure.where(kind:table):set figure(numbering:n=>numbering("A-1",i+1,n))
        show figure.where(kind:image):set figure(numbering:n=>numbering("A-1",i+1,n))
        show heading.where(level:1):it=>block(width:100%,above:12pt,below:4pt,sticky:true,text(size:9pt,weight:"bold",[Appendix #letter. #it.body]))
        if cuts.len()==0{heading(level:1)[Additional material]}
        parts.slice(start,end).join()
      }
    }
  }
  sec("supplementary",[Supplementary material])
  if has(s("bibliography")) or has(s("bib_manual")){
    heading(level:1,numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:9pt,leading:1.2pt,entry-spacing:1.2pt,hanging-indent:0pt)}else{s("bib_manual")}
  }
}
