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
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(width:493.2pt,height:699.84pt,margin:(inside:44pt,outside:41pt,top:59pt,bottom:52pt),numbering:"1",number-align:top+right)
  set text(font:latin-serif,size:10pt,top-edge:1em,bottom-edge:0pt,lang:"en")
  set par(justify:true,leading:2pt,spacing:5pt,first-line-indent:(amount:12pt,all:false))
  set heading(numbering:"1.1.")
  show heading:set text(size:10pt,weight:"bold")
  show heading:set block(width:100%,above:12pt,below:5pt,sticky:true)
  show heading:set align(left)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(style:"italic",weight:"regular")
  show heading.where(level:4):set text(style:"italic",weight:"regular")
  show heading.where(level:5):set text(style:"italic",weight:"regular")
  set math.equation(numbering:"(1)",number-align:right)
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:it=>block(width:100%,sticky:it.kind==table,align(center,text(size:10pt,style:"italic",[
    #if it.numbering!=none{strong([#it.supplement #context it.counter.display(it.numbering). ])}#it.body
  ])))
  show figure:set block(above:9pt,below:9pt)
  set table(align:left+top,inset:4pt,stroke:(_,y)=>(top:if y==0{.5pt},bottom:if y==0{.5pt}))
  show table.cell:set text(size:9pt)
  show table.cell:set par(first-line-indent:0pt,leading:2pt,spacing:3pt)
  show footnote.entry:set text(size:8pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:1.8pt,spacing:3pt)
  let title()=if has(meta.title){block(width:100%,below:12pt,sticky:true,text(size:16pt,weight:"bold",meta.title))}
  let aff(a)=a.at("affiliation_list",default:()).map(v=>v.at("name",default:"")).filter(has).dedup()
  let authors()=if named and people.len()>0{
    let units=people.map(aff).flatten().dedup()
    block(width:100%,below:7pt,people.map(a=>{
      let marks=aff(a).map(k=>str(units.position(x=>x==k)+1))
      [#a.name#if marks.len()>0{super(marks.join(","))}]
    }).join(", ",last:" and "))
    for (i,u) in units.enumerate(){block(width:100%,below:3pt,text(size:8pt,[#super(str(i+1)) #u]))}
  }
  let front()={
    if present("abstract"){
      block(width:100%,above:12pt,below:4pt,strong[Abstract])
      block(width:100%,{
        set text(size:9pt,top-edge:1em,bottom-edge:0pt)
        set par(first-line-indent:0pt,leading:2pt,spacing:4pt)
        s("abstract")
      })
    }
    if meta.keywords_list.len()>0{block(width:100%,above:7pt,below:6pt,text(size:8pt,[#strong[Keywords:] #meta.keywords_list.join("; ")]))}
  }
  let section(label,k)=if present(k){heading(numbering:none,label);s(k);parbreak()}
  let declarations()={
    if named{section("Acknowledgements","acknowledgements");section("Funding","funding")}
    section("Data availability",if named{"data-availability"}else{"data-availability-blind"})
    section("AI disclosure",if named{"ai-declaration"}else{"ai-declaration-blind"})
    let k=if named{"conflicts"}else{"conflicts-blind"}
    heading(numbering:none)[Competing interests]
    if present(k){s(k);parbreak()}
    else if g("conflict_status")=="none"{[The author(s) declare none.];parbreak()}
  }
  let refs()=if present("bibliography") or present("bib_manual"){
    heading(numbering:none)[References]
    if present("bibliography"){render-bib(s("bibliography"),size:8pt,leading:1.6pt,entry-spacing:2pt,hanging-indent:12pt)}
    else{s("bib_manual")}
  }
  let contacts()=if named and (people.len()>0 or present("contact-details")){
    let corr=people.filter(a=>a.at("corresponding",default:false))
    if corr.len()==0{
      let first=people.find(a=>has(a.at("email",default:"")))
      if first!=none{corr=(first,)}
    }
    if corr.len()==0{corr=people.slice(0,calc.min(1,people.len()))}
    heading(numbering:none)[Correspondence]
    for a in corr{
      let items=aff(a)+("address","department","location","email","orcid","position").map(k=>a.at(k,default:"")).filter(has)
      block(width:100%,[#strong(a.name)#if items.len()>0{[, #items.join(", ")]}])
    }
    if present("contact-details"){s("contact-details")}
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
  if mode=="supplement"{
    title();authors()
    heading(numbering:none)[Supplementary material]
    set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    if present("supplement"){s("supplement");refs()}
  }else{
    title();authors();front()
    s("body");s("figures");s("tables")
    appendix()
    section("Notes","notes")
    declarations()
    refs();contacts()
    if present("supplement"){
      if mode=="complete"{pagebreak(weak:true);section("Supplementary material","supplement")}
      else{block([Supplementary material is provided in the separate supplementary-material export.])}
    }
  }
}
