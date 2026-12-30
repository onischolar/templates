#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let present(k)=has(s(k))
  let mode=g("document_part",d:"main")
  let named=not meta.is_blind
  let people=if named{meta.authors}else{()}
  let lead=if g("line_spacing",d:"double")=="one-half"{8.7pt}else{15.6pt}
  set document(title:meta.title,author:people.map(a=>a.name),keywords:meta.keywords_list)
  set page(paper:"a4",margin:1in,numbering:"1",number-align:bottom+center)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,first-line-indent:0pt,justify:false)
  set heading(numbering:"1.1")
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:lead+8pt,below:lead,sticky:true)
  show heading:set par(first-line-indent:0pt)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  show heading.where(level:4):set text(weight:"regular",style:"italic")
  show heading.where(level:5):set text(weight:"regular",style:"italic")
  set math.equation(numbering:"(1)",number-align:right)
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show figure:set block(above:lead,below:lead)
  set table(align:left+top,inset:(x:4pt,y:5pt),stroke:(x,y)=>(top:if y==0{.6pt}else{none},bottom:if y==0{.5pt}else{none}))
  show table:set text(size:12pt)
  show table.cell:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show:oni-figures
  let section(t,k)=if present(k){heading(numbering:none,t);s(k);parbreak()}
  let title(t:meta.title)=if has(t){block(width:100%,below:lead,sticky:true,align(center,text(size:14pt,weight:"bold",t)))}
  let refs()=if present("bibliography") or present("bib_manual"){
    heading(numbering:none)[References]
    if present("bibliography"){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead,hanging-indent:.3in)}else{s("bib_manual")}
  }
  let identity()=if named{
    for a in people{
      let aff=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
      block(width:100%,sticky:true,[#strong(a.name)#if a.at("corresponding",default:false){[ (Corresponding author)]}])
      for u in aff{block(width:100%,u)}
      for key in ("address","present_address","email","phone","orcid","note"){
        let v=a.at(key,default:"")
        if has(v){block(width:100%,v)}
      }
    }
    section("Contact details","contact-details")
    section("Author note","author-note")
  }
  let declarations()={
    let selected(k)=if named and present(k){k}else{k+"-blind"}
    if named{section("Acknowledgements","acknowledgements");section("Funding","funding")}
    section("Conflicts of Interest",selected("conflicts"))
    section("Author contributions",selected("author-contributions"))
    section("Ethics",selected("ethics"))
    section("Data Availability Statement",selected("data-availability"))
    section("AI disclosure",selected("ai-declaration"))
  }
  let appendix()={
    let material=s("appendix")
    if not has(material){return}
    let pieces=if material.has("children"){material.children}else{(material,)}
    let cuts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:1)==1)
    for i in range(calc.max(1,cuts.len())){
      let letter=numbering("A",i+1)
      let start=if i==0{0}else{cuts.at(i)}
      let end=if cuts.len()>0{cuts.at(i+1,default:pieces.len())}else{pieces.len()}
      for c in (figure.where(kind:table),figure.where(kind:image),math.equation){counter(c).update(0)}
      {
        set figure(numbering:n=>numbering("A.1",i+1,n))
        set math.equation(numbering:n=>[(#numbering("A.1",i+1,n))])
        set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")})
        show heading.where(level:1):h=>block(width:100%,above:lead+8pt,below:lead,sticky:true,strong([Appendix #letter#if h.body!=[Appendix]{[. #h.body]}]))
        if cuts.len()==0{heading(level:1)[Appendix]}
        pieces.slice(start,end).join()
      }
    }
  }
  if mode=="supplement"{
    title(t:[Supporting Information]);title();s("supplement");refs();return
  }
  title();identity()
  section("Summary","abstract")
  if meta.keywords_list.len()>0{block([*Key words:* #meta.keywords_list.join("; ")])}
  s("body");s("figures");s("tables");appendix();declarations();refs()
  if present("supplement"){
    if mode=="complete"{section("Supporting Information","supplement")}
    else{block(width:100%,above:lead,below:lead,emph(if meta.lang_code=="zh"{[补充材料另交。]}else{[Supporting information is supplied separately.]}))}
  }
}
