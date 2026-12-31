#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:),slots: (:))={
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,[],[ ],"",())
  let present(k)=has(s(k))
  let named=not meta.is_blind
  let people=if named{meta.authors}else{()}
  let mode=g("document_part",d:"manuscript")
  set document(title:meta.title,author:if mode=="abstract"{()}else{people.map(a=>a.name)})
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:bottom+center)
  set text(font:latin-serif,size:12pt,top-edge:1em,bottom-edge:0pt,lang:"en",region:"GB")
  set par(justify:true,leading:3pt,spacing:6pt,first-line-indent:(amount:12pt,all:false))
  set heading(numbering:"1.1.")
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:15pt,below:6pt,sticky:true)
  show heading:set align(left)
  show heading.where(level:2):set text(size:11pt,weight:"bold")
  show heading.where(level:3):set text(size:11pt,weight:"bold",style:"italic")
  show heading.where(level:4):set text(size:11pt,weight:"regular",style:"italic")
  show heading.where(level:5):set text(size:11pt,weight:"regular",style:"italic")
  set math.equation(numbering:"(1)",number-align:right)
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:it=>block(width:100%,sticky:it.kind==table,align(left,text(size:11pt,[
    #if it.numbering!=none{strong([#it.supplement #context it.counter.display(it.numbering). ])}#it.body
  ])))
  show figure:set block(above:12pt,below:12pt)
  set table(align:left+top,inset:5pt,stroke:(_,y)=>(top:if y==0{.5pt},bottom:if y==0{.5pt}))
  show table.cell:set text(size:10pt)
  show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:4pt)
  set footnote(numbering:"1")
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:2.5pt,spacing:4pt)
  let title(with-ack:false)=if has(meta.title){
    block(width:100%,below:12pt,sticky:true,align(center,text(size:16pt,weight:"bold",[
      #meta.title#if with-ack and named and (present("acknowledgements") or present("funding")){
        footnote({
          if present("acknowledgements"){s("acknowledgements")}
          if present("funding"){if present("acknowledgements"){parbreak()};strong[Funding:] + [ ] + s("funding")}
        })
      }
    ])))
  }
  let aff(a)=a.at("affiliation_list",default:()).map(u=>u.at("name",default:"")).filter(has).dedup()
  let authors()=if named and people.len()>0{
    let units=people.map(aff).flatten().dedup()
    block(width:100%,below:8pt,align(center,people.map(a=>{
      let marks=aff(a).map(u=>str(units.position(x=>x==u)+1))
      [#a.name#if marks.len()>0{super(marks.join(","))}]
    }).join(", ",last:" and ")))
    for (i,u) in units.enumerate(){block(width:100%,below:3pt,align(center,text(size:11pt,[#super(str(i+1)) #u])))}
    for a in people{
      let fields=("email","orcid","address").map(k=>a.at(k,default:"")).filter(has)
      if fields.len()>0{block(width:100%,align(center,text(size:10pt,[#a.name: #fields.join("; ")])))}
    }
  }
  let front()={
    if present("abstract"){
      block(width:100%,above:12pt,below:6pt,sticky:true,strong[Abstract])
      block(width:100%,{
        set par(first-line-indent:0pt)
        s("abstract")
      })
    }
    if meta.keywords_list.len()>0{block(width:100%,above:6pt,[#strong[Keywords:] #meta.keywords_list.join("; ")])}
    if has(g("jel_codes")){block(width:100%,above:4pt,[#strong[JEL classification:] #g("jel_codes")])}
  }
  let section(label,k)=if present(k){heading(numbering:none,label);s(k);parbreak()}
  let refs()=if present("bibliography") or present("bib_manual"){
    heading(numbering:none)[References]
    if present("bibliography"){render-bib(s("bibliography"),size:11pt,leading:2.5pt,entry-spacing:4pt,hanging-indent:14pt)}
    else{s("bib_manual")}
  }
  let appendix()=if present("appendix"){
    counter(heading).update(0)
    set heading(numbering:(..n)=>if n.pos().len()==1{[Appendix #numbering("A",..n.pos())]}else{numbering("A.1",..n.pos())})
    show heading.where(level:1):h=>{
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      h
    }
    let nr(n)=[#numbering("A",counter(heading).get().first()).#n]
    set figure(numbering:nr)
    set math.equation(numbering:n=>[(#nr(n))])
    s("appendix")
  }
  if mode=="abstract"{front()}
  else{
    title(with-ack:true);authors();front()
    s("body");s("figures");s("tables")
    appendix()
    section("Notes","notes")
    section("Competing interests",if named{"conflicts"}else{"conflicts-blind"})
    section("Data availability",if named{"data-availability"}else{"data-availability-blind"})
    section("AI disclosure",if named{"ai-declaration"}else{"ai-declaration-blind"})
    refs()
  }
}
