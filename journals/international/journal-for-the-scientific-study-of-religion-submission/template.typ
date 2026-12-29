#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  show:oni-figures
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(v)=v not in (none,"",[],[ ],())
  let mode=g("document_part",d:"main")
  let named=not meta.is_blind
  let people=if named{meta.authors}else{()}
  let lead=15.6pt
  set document(title:meta.title,author:people.map(a=>a.name),keywords:meta.keywords_list)
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:top+right)
  set text(font:latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,first-line-indent:(amount:.5in,all:true),justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:1).or(heading.where(level:2),heading.where(level:3),heading.where(level:6),heading.where(level:7),heading.where(level:8),heading.where(level:9)):set block(width:100%,above:lead+8pt,below:lead,sticky:true)
  show heading.where(level:1).or(heading.where(level:2),heading.where(level:3),heading.where(level:6),heading.where(level:7),heading.where(level:8),heading.where(level:9)):set par(first-line-indent:0pt)
  show heading.where(level:1):set align(center)
  show heading.where(level:2):set align(left)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):h=>strong([#h.body. ])
  show heading.where(level:5):h=>strong(emph([#h.body. ]))
  set math.equation(numbering:"(1)",number-align:right)
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  let title(t:meta.title)=if has(t){block(width:100%,sticky:true,below:lead,align(center,strong(t)))}
  let sec(label,k)=if has(s(k)){heading(numbering:none,label);s(k);parbreak()}
  let identity()=if named{
    set par(first-line-indent:0pt)
    let units(a)=a.at("affiliation_list",default:()).map(x=>x.at("name",default:"")).filter(has).dedup()
    for a in people{
      let contact=(a.at("address",default:""),a.at("email",default:"")).filter(has)
      block(width:100%,sticky:true,[#strong(a.name)#if a.at("corresponding",default:false) and contact.len()>0{footnote(numbering:n=>"*",[Corresponding author: #a.name. #contact.join("; ")])}])
      if units(a).len()>0{block(units(a).join("; "))}
      if has(a.at("orcid",default:"")){block([ORCID: #a.orcid])}
      if has(a.at("email",default:"")) and not a.at("corresponding",default:false){block(a.email)}
    }
  }
  let disclosure()=if named{
    if has(g("word_count")){block([*Word count:* #g("word_count")])}
    heading(numbering:none)[Conflicts of interest]
    if has(s("conflicts")){s("conflicts")}else if g("conflict_status")=="none"{[The authors declare no conflicts of interest.]}
    parbreak()
    sec([Funding],"funding")
    sec([Acknowledgments],"acknowledgements")
  }
  let abstract()={
    sec([Abstract],"abstract")
    sec([Trial registration],"trial-registration")
    if meta.keywords_list.len()>0{block([*Keywords:* #meta.keywords_list.join("; ")])}
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    pagebreak(weak:true)
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead,hanging-indent:.5in)}else{s("bib_manual")}
  }
  let appendix()=if has(s("appendix")){
    let material=s("appendix")
    let pieces=material.at("children",default:(material,))
    let cuts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:1)==1)
    for i in range(calc.max(1,cuts.len())){
      pagebreak(weak:true)
      let letter=numbering("A",i+1)
      let start=if i==0{0}else{cuts.at(i)}
      let end=if cuts.len()>0{cuts.at(i+1,default:pieces.len())}else{pieces.len()}
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(math.equation).update(0)
      counter(heading).update((i,0))
      {
        set figure(numbering:n=>letter+"."+str(n))
        set math.equation(numbering:n=>[(#(letter+"."+str(n)))])
        set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")})
        show heading.where(level:1):h=>block(width:100%,above:lead+8pt,below:lead,sticky:true,align(center,strong([Appendix #letter#if has(h.body) and h.body!=[Appendix]{[. #h.body]}])))
        if cuts.len()==0{heading[Appendix]}
        oni-run-in-headings(pieces.slice(start,end).join(),levels:(4,5))
      }
    }
  }
  let body()={
    let material=s("body")
    let ai=s(if named{"ai-methods"}else{"ai-methods-blind"})
    if not has(ai){oni-run-in-headings(material);return}
    let nodes=material.at("children",default:(material,))
    let h1=nodes.enumerate().filter(((i,h))=>h.func()==heading and h.at("depth",default:1)==1)
    let start=h1.find(((i,h))=>lower(number-text(h.body)).contains("method"))
    if start==none{oni-run-in-headings(material);heading[Methods];ai}
    else{
      let next=h1.find(((i,h))=>i>start.first())
      let cut=if next==none{nodes.len()}else{next.first()}
      oni-run-in-headings(nodes.slice(0,cut).join())
      parbreak()
      ai
      parbreak()
      oni-run-in-headings(nodes.slice(cut).join())
    }
  }
  if mode=="title"{title();identity();disclosure()}
  else if mode=="abstract"{title();abstract()}
  else if mode=="supplement"{title(t:[Supporting information]);title();s("supplement");refs()}
  else{
    title()
    if named{identity()}
    if mode=="complete"{abstract()}
    else if has(s("abstract")) or meta.keywords_list.len()>0 or has(s("trial-registration")){block(width:100%,above:6pt,below:6pt,[The abstract is submitted separately.])}
    body()
    s("figures")
    s("tables")
    if named and mode=="complete"{disclosure()}
    else if named and (has(s("conflicts")) or has(s("funding")) or has(s("acknowledgements"))){block(width:100%,above:6pt,[Author declarations and acknowledgments accompany the separate title page.])}
    refs()
    appendix()
    if mode=="complete"{sec([Supporting information],"supplement")}
    else if has(s("supplement")){block(width:100%,above:6pt,[Supporting information is submitted separately.])}
  }
}
