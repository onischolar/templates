#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let present(k)=has(s(k))
  let named=not meta.is_blind
  let people=if named{meta.authors}else{()}
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:(left:25.4mm,right:40mm,top:25.4mm,bottom:25.4mm),numbering:"1",number-align:bottom+center)
  set text(font:latin-serif,size:12pt,lang:"en",region:"GB",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:8.7pt,spacing:8.7pt,justify:false)
  set heading(numbering:none)
  show heading:set block(width:100%,above:12pt,below:8.7pt,sticky:true)
  show heading:set align(left)
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:2):set text(weight:"regular",style:"italic")
  show heading.where(level:3):set text(size:12pt,weight:"regular",style:"italic")
  show heading.where(level:4):set text(size:12pt,weight:"regular",style:"italic")
  show heading.where(level:5):set text(size:12pt,weight:"regular")
  show quote.where(block:false):set smartquote(quotes:(single:("“","”"),double:("‘","’")))
  show quote.where(block:false):set quote(quotes:true)
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:it=>block(width:100%,sticky:true,align(center,strong([
    #if it.numbering!=none{[#it.supplement #context it.counter.display(it.numbering). ]}
    #it.body
  ])))
  show figure:set block(above:12pt,below:12pt)
  set table(align:left+top,inset:4pt)
  show table.cell:set par(leading:8.7pt,spacing:8.7pt)
  set math.equation(numbering:"(1)",number-align:right)
  set footnote(numbering:"1")
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(leading:8.7pt,spacing:8.7pt)
  let section(t,k)=if present(k){heading(numbering:none,t);s(k);parbreak()}
  let title()=if has(meta.title){block(width:100%,below:8.7pt,sticky:true,align(left,strong(meta.title)))}
  let authors()=if named{
    set par(first-line-indent:0pt,leading:8.7pt,spacing:8.7pt)
    for a in people{
      let aff=a.at("affiliation_list",default:()).map(u=>u.at("name",default:"")).filter(has).dedup()
      let details=aff+("position","email","address","orcid","present_address").map(k=>a.at(k,default:"")).filter(has)
      block(width:100%,sticky:true,[
        #strong(a.name)#if a.at("corresponding",default:false){[ (Corresponding author)]}
        #if details.len()>0{[ — #details.join("; ")]}
      ])
    }
  }
  let refs()=if present("bibliography") or present("bib_manual"){
    heading(numbering:none)[References]
    if present("bibliography"){render-bib(s("bibliography"),size:12pt,leading:8.7pt,entry-spacing:8.7pt,hanging-indent:.5in)}
    else{s("bib_manual")}
  }
  let appendix()={
    let disclosure=if named and present("ai-declaration"){"ai-declaration"}else{"ai-declaration-blind"}
    let material=if present("appendix"){s("appendix")}else{[]}
    if present(disclosure){
      if has(material) and not material.at("children",default:(material,)).any(p=>p.func()==heading and p.at("depth",default:1)==1){material=heading(level:1)[Supplementary appendix]+material}
      material+=heading(level:1)[AI disclosure]+s(disclosure)
    }
    if not has(material){return}
    let pieces=material.at("children",default:(material,))
    let cuts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:1)==1)
    counter(heading).update(0)
    for i in range(calc.max(1,cuts.len())){
      let letter=numbering("A",i+1)
      let start=if i==0{0}else{cuts.at(i)}
      let end=if cuts.len()>0{cuts.at(i+1,default:pieces.len())}else{pieces.len()}
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(math.equation).update(0)
      {
        set figure(numbering:n=>numbering("A1",i+1,n))
        set math.equation(numbering:n=>[(#numbering("A1",i+1,n))])
        set heading(numbering:(..n)=>if n.pos().len()==1{[Appendix #letter]}else{numbering("A.1",i+1,..n.pos().slice(1))})
        if cuts.len()==0{heading(numbering:none)[Appendix #letter]}
        pieces.slice(start,end).join()
      }
    }
  }
  let acknowledgements()=if named and (present("acknowledgements") or present("funding")){
    heading(numbering:none)[Acknowledgements]
    if present("acknowledgements"){s("acknowledgements");parbreak()}
    if present("funding"){s("funding");parbreak()}
  }
  title()
  authors()
  if has(g("word_count")){block([Word count: #g("word_count")])}
  if g("document_part",d:"manuscript")=="title"{
    acknowledgements()
    if named{section("Author information","author-note")}
  }else{
    section("Abstract","abstract")
    if meta.keywords_list.len()>0{block(width:100%,above:6pt,[#strong[Keywords:] #meta.keywords_list.join("; ")])}
    s("body")
    s("figures")
    s("tables")
    section("Notes","notes")
    acknowledgements()
    if named{
      section("Declaration of interests","conflicts")
      section("Ethics statement","ethics")
      section("Data availability","data-availability")
      section("Author information","author-note")
    }
    appendix()
    section("Supporting information","supplement")
    refs()
  }
}
