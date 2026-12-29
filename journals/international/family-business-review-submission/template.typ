#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let s(k)=slots.at(k,default:none)
  let has(v)=v not in (none,"",[],[ ],())
  let mode=meta.at("document_part",default:"manuscript")
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  set document(title:meta.title,author:authors.map(a=>a.name))
  show:oni-academic-defaults
  show:oni-figures
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:top+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(leading:15.6pt,spacing:15.6pt,first-line-indent:(amount:.5in,all:true),justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:1).or(heading.where(level:2),heading.where(level:3),heading.where(level:6),heading.where(level:7),heading.where(level:8),heading.where(level:9)): set par(first-line-indent:0pt)
  show heading:set block(width:100%,above:23.6pt,below:15.6pt,sticky:true)
  show heading.where(level:1):set align(center)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):h=>strong([#h.body. ])
  show heading.where(level:5):h=>strong(emph([#h.body. ]))
  set figure(gap:8pt)
  show figure:set block(above:12pt,below:12pt)
  show figure.caption:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:top)
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  set footnote(numbering:"1")
  show footnote.entry:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  set math.equation(numbering:"(1)")
  let title()=if has(meta.title){block(width:100%,below:15.6pt,sticky:true,align(center,strong(meta.title)))}
  let section(k,label)=if has(s(k)){heading(numbering:none,label);s(k);parbreak()}
  let identity()=if named{
    set par(first-line-indent:0pt)
    for a in authors{
      block(strong([#a.name#if a.at("corresponding",default:false){super("*")}]))
      for v in (a.affiliation_list.map(u=>u.name).filter(has).dedup().join("; "),a.at("address",default:""),a.at("phone",default:""),a.at("email",default:""),a.at("orcid",default:"")){
        if has(v){block(v)}
      }
    }
    section("correspondence",[Correspondence])
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    pagebreak(weak:true)
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:.5in)}else{s("bib_manual")}
  }
  let appendix()=if has(s("appendix")){
    let material=s("appendix")
    let pieces=material.at("children",default:(material,))
    let cuts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).depth==1)
    for i in range(calc.max(1,cuts.len())){
      pagebreak(weak:true)
      let letter=numbering("A",i+1)
      let start=if i==0{0}else{cuts.at(i)}
      let end=if cuts.len()>0{cuts.at(i+1,default:pieces.len())}else{pieces.len()}
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(math.equation).update(0)
      {
        set figure(numbering:n=>letter+str(n))
        set math.equation(numbering:n=>[(#letter#n)])
        set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")})
        show heading.where(level:1):h=>block(width:100%,above:23.6pt,below:15.6pt,sticky:true,align(center,strong([Appendix #letter#if has(h.body) and h.body!=[Appendix]{[\ #h.body]}])))
        if cuts.len()==0{heading[Appendix]}
        pieces.slice(start,end).join()
      }
    }
  }
  let collect(c)=if has(c){
    show figure:f=>context{
      if f.kind not in (image,table){return f}
      let p=oni-parts(f)
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      pdf.artifact([#metadata((kind:f.kind,n:n,body:if p==none{f.body}else{p.body},caption:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},footnotes:if p==none{none}else{p.footnotes},alt:f.at("alt",default:none)))<fbr-art>])
      if f.kind==table{block(width:100%,align(center,[Insert Table #n about here]))}
      else{block(width:100%,align(center,[Insert Figure #n about here]))}
    }
    show table:t=>pdf.artifact([
      #metadata((kind:table,n:none,body:t,caption:none,translated:none,note:none,footnotes:none,alt:none))<fbr-art>
      #block(width:100%,align(center,[Insert table about here]))
    ])
    c
  }
  let artwork()=context{
    let items=query(<fbr-art>).map(m=>m.value)
    for kind in (image,table){
      for x in items.filter(a=>a.kind==kind){
        pagebreak(weak:true)
        if x.n==none and x.caption==none{x.body;continue}
        let cap=[#strong(if kind==table{[Table #x.n.]}else{[Figure #x.n.]}) #if x.caption!=none{x.caption}]
        if kind==table{block(width:100%,sticky:true,below:8pt,cap);x.body}
        else{figure(x.body,kind:image,caption:x.caption,numbering:if x.n==none{none}else{n=>x.n},alt:x.alt)}
        if x.translated!=none{block(x.translated)}
        if x.note!=none{block(x.note)}
        if x.footnotes!=none{x.footnotes}
      }
    }
  }
  let abstract()={
    section("abstract",[Abstract])
    if meta.keywords_list.len()>0{block(width:100%,above:8pt,below:12pt,[#emph[Keywords:] #meta.keywords_list.join(", ")])}
  }
  if mode=="contact"{title();identity();abstract();return}
  title()
  identity()
  abstract()
  collect(oni-run-in-headings(s("body"),levels:(4,5)))
  if has(s("figures")){collect(s("figures"))}
  if has(s("tables")){collect(s("tables"))}
  if named{section("acknowledgements",[Acknowledgments])}
  refs()
  artwork()
  appendix()
}
