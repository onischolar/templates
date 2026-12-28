#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:),slots: (:))={
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let complete=g("document_part",d:"submission")=="complete"
  let addresses=g("author_addresses").split(";")
  let sec(k,l)=if has(s(k)){heading(numbering:none,l);oni-run-in-headings(s(k),levels:(3,))}
  set document(title:meta.title,author:authors.map(a=>a.name),keywords:meta.keywords_list)
  set page(paper:"us-letter",margin:(top:.5in,bottom:1in,left:.75in,right:.75in),numbering:none,header:none,footer:none)
  set text(font:("Arial",)+latin-sans,size:11pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(justify:false,first-line-indent:0pt,leading:1.65pt,spacing:13pt)
  set heading(numbering:none)
  show heading:it=>block(width:100%,above:12.65pt,below:12.65pt,sticky:true,{
    set text(size:11pt,weight:if it.level<=2{"bold"}else{"regular"})
    if it.level==1{align(center,upper(it.body))}
    else{it.body}
  })
  show heading.where(level:3):it=>text(size:11pt,[#h(15pt)#underline(it.body). ])
  show heading.where(level:4):it=>text(size:11pt,emph(it.body))
  set footnote(numbering:"(1)")
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(justify:false,first-line-indent:0pt,leading:1.35pt,spacing:1.35pt)
  set math.equation(numbering:"(1)")
  show math.equation.where(block:true):set block(above:25.3pt,below:25.3pt)
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[: ])
  show figure.caption:set align(center)
  show figure.caption:set block(width:100%,sticky:true,above:0pt,below:5pt)
  show figure.caption:set par(justify:false,first-line-indent:0pt)
  show:oni-figures.with(layout:p=>{
    if p.kind==table and p.number!=none{
      p.words
      block(width:100%,sticky:true,above:0pt,below:6pt,{
        set par(justify:false,first-line-indent:0pt,leading:1.65pt,spacing:1.65pt)
        align(center,[#p.number#linebreak()#if p.title!=none{p.title}])
      })
      if p.translated!=none{block(width:100%,sticky:true,above:0pt,below:5pt,align(center,p.translated))}
      align(center,p.body)
      if p.note!=none{block(above:4pt,p.note)}
      p.footnotes
    }else{oni-figure-layout(p)}
  })
  show figure:set block(above:12.65pt,below:12.65pt)
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:1.65pt,spacing:1.65pt)
  let author-card(i,a)=block(width:100%,{
    set par(first-line-indent:0pt,justify:false,leading:1.65pt,spacing:1.65pt)
    set align(center)
    a.name
    for u in a.affiliation_list.map(u=>u.name).filter(has).dedup(){linebreak();u}
    let addr=if has(addresses.at(i,default:"")){addresses.at(i)}else{a.at("location",default:"")}
    if has(addr){for line in addr.split("\n"){linebreak();line}}
    if i==0 and has(a.at("email",default:"")){linebreak();a.email}
  })
  v(155pt)
  if has(meta.title){block(width:100%,sticky:true,align(center,strong(meta.title)))}
  if authors.len()>0{
    v(if authors.len()>=3{29.45pt}else{16.8pt})
    if authors.len() < 3{
      for (i,a) in authors.enumerate(){author-card(i,a);if i+1 < authors.len(){v(12.65pt)}}
    }else{
      grid(columns:(1fr,1fr),column-gutter:18pt,row-gutter:12.65pt,align:center+top,..authors.enumerate().map(((i,a))=>author-card(i,a)))
    }
  }
  let unsupported(what)=text(style:"italic",[AMPP does not accept #what in the abstract. Choose Export file → Complete manuscript to review this material.])
  if has(s("abstract")){
    heading(numbering:none)[Abstract]
    if complete{s("abstract")}else{
      show figure:it=>context{
        if it.numbering!=none{it.counter.update(n=>calc.max(0,n - 1))}
        unsupported(if it.kind==table{"tables"}else{"figures"})
      }
        show math.equation:it=>context{
          if it.block and it.numbering!=none{counter(math.equation).update(n=>calc.max(0,n - 1))}
          unsupported("equations")
        }
      s("abstract")
    }
  }
  if meta.keywords_list.len()>0{block(width:100%,above:0pt,below:0pt,[Key words: #meta.keywords_list.join(", ")])}
  if has(s("body")){oni-run-in-headings(s("body"),levels:(3,))}
  s("tables");s("figures")
  sec("conclusion",[Conclusions])
  if named{sec("acknowledgements",[Acknowledgements]);sec("funding",[Funding])}
  sec(if named{"author-contributions"}else{"anonymous-author-contributions"},[Author contributions])
  sec(if named{"competing-interests"}else{"anonymous-competing-interests"},[Competing interests])
  sec(if named{"ethics"}else{"anonymous-ethics"},[Ethics])
  sec(if named{"data-availability"}else{"anonymous-data-availability"},[Data availability])
  sec(if named{"ai-use"}else{"anonymous-ai-declaration"},[AI use])
  if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:11pt,leading:1.65pt,entry-spacing:1.65pt,hanging-indent:18pt)}else{s("bib_manual")}
  }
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
        set math.equation(numbering:n=>[(#numbering("A.1",i+1,n))])
        show figure.where(kind:table):set figure(numbering:n=>numbering("A.1",i+1,n))
        show figure.where(kind:image):set figure(numbering:n=>numbering("A.1",i+1,n))
        show heading.where(level:1):it=>block(width:100%,above:12.65pt,below:12.65pt,sticky:true,align(center,text(size:11pt,weight:"bold",[APPENDIX #letter. #upper(it.body)])))
        if cuts.len()==0{heading(level:1)[Additional material]}
        oni-run-in-headings(parts.slice(start,end).join(),levels:(3,))
      }
    }
  }
  sec("supplementary",[Supplementary material])
}
