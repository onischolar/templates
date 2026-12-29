#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  show:oni-figures.with(layout:parts=>if parts.kind!=table{oni-figure-layout(parts)}else{context{
    let owner=here()
    let tc=counter("disasters-table-note")
    tc.update(0)
    {
      show footnote:f=>context{
        tc.step()
        context{
          let mark=numbering("a",tc.get().first())
          [#metadata((owner:owner,mark:mark,body:f.body))<disasters-table-note>#super(mark)]
        }
      }
      oni-figure-layout(parts)
    }
    context{
      let entries=query(<disasters-table-note>).map(m=>m.value).filter(e=>e.owner==owner)
      for e in entries{block(width:100%,[#super(e.mark) #e.body])}
    }
  }})
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(v)=v not in (none,"",[],[ ],())
  let mode=g("document_part",d:"main")
  let named=not meta.is_blind
  let people=if named{meta.authors}else{()}
  let lead=8.7pt
  set document(title:meta.title,author:people.map(a=>a.name),keywords:meta.keywords_list)
  set page(paper:"a4",margin:1in,numbering:"1",number-align:top+right)
  set text(font:latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,first-line-indent:(amount:.5in,all:true),justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:1).or(heading.where(level:2),heading.where(level:3),heading.where(level:6),heading.where(level:7),heading.where(level:8),heading.where(level:9)):set block(width:100%,above:lead+8pt,below:lead,sticky:true)
  show heading.where(level:1).or(heading.where(level:2),heading.where(level:3),heading.where(level:6),heading.where(level:7),heading.where(level:8),heading.where(level:9)):set par(first-line-indent:0pt)
  show heading.where(level:1):set align(left)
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
  let nc=counter("disasters-endnote")
  set footnote.entry(separator:none,clearance:0pt,gap:0pt,indent:0pt)
  show footnote.entry:_=>[]
  show footnote:f=>context{
    nc.step()
    context{
      let i=nc.get().first()
      [#metadata((index:i,body:f.body))<disasters-endnote>#link(label("disasters-note-"+str(i)),super(str(i)))]
    }
  }
  let notes(include-explicit:true)=context{
    let entries=query(<disasters-endnote>).map(e=>e.value)
    if entries.len()>0 or (include-explicit and has(s("notes"))){
      heading(numbering:none)[Endnotes]
      set par(first-line-indent:0pt)
      for e in entries{block(width:100%,[#metadata(none)#label("disasters-note-"+str(e.index))#super(str(e.index)) #e.body])}
      if include-explicit and has(s("notes")){s("notes")}
    }
  }
  let title(t:meta.title)=if has(t){block(width:100%,sticky:true,below:lead,align(center,strong(t)))}
  let sec(label,k)=if has(s(k)){heading(numbering:none,label);s(k);parbreak()}
  let identity()=if named{
    set par(first-line-indent:0pt)
    let units(a)=a.at("affiliation_list",default:()).map(x=>x.at("name",default:"")).filter(has).dedup()
    for a in people{
      let contact=(a.at("address",default:""),a.at("email",default:"")).filter(has)
      block(width:100%,sticky:true,[#strong(a.name)])
      if a.at("corresponding",default:false) and contact.len()>0{block([*Corresponding author:* #contact.join("; ")])}
      if units(a).len()>0{block(units(a).join("; "))}
      if has(a.at("orcid",default:"")){block([ORCID: #a.orcid])}
      if has(a.at("email",default:"")) and not a.at("corresponding",default:false){block(a.email)}
    }
  }
  let disclosure()=if named{
    if has(g("word_count")){block([*Word count:* #g("word_count")])}
    sec([Conflicts of interest],"conflicts")
    sec([Funding],"funding")
    let ack=(s("acknowledgements"),s("author-contributions"),s("ai-writing")).filter(has)
    if ack.len()>0{heading(numbering:none)[Acknowledgements];ack.join(parbreak())}
  }
  let abstract()={
    let groups=(("abstract-motivation",[Motivation]),("abstract-purpose",[Purpose]),("abstract-approach-methods",[Approach and methods]),("abstract-findings",[Findings]),("abstract-policy-implications",[Policy implications]))
    if has(s("abstract")) or groups.any(g=>has(s(g.first()))){heading(numbering:none)[Abstract]}
    if has(s("abstract")){s("abstract");parbreak()}
    for (key,heading-label) in groups{if has(s(key)){block([#strong(heading-label): #s(key)])}}
    sec([Practitioner Points],"practitioner-points")
    if meta.keywords_list.len()>0{block([*Keywords:* #meta.keywords_list.join("; ")])}
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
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
  if mode=="title"{title();identity();disclosure();notes(include-explicit:false)}
  else if mode=="supplement"{title(t:[Supporting information]);title();s("supplement");refs();notes(include-explicit:false)}
  else{
    title()
    if named{identity()}
    abstract()
    body()
    s("figures")
    s("tables")
    if named and mode=="complete"{disclosure()}
    else if named and (has(s("conflicts")) or has(s("funding")) or has(s("acknowledgements")) or has(s("author-contributions")) or has(s("ai-writing"))){block(width:100%,above:6pt,[Author contributions and acknowledgements accompany the separate title page.])}
    sec([Data accessibility statement],if named{"data-availability"}else{"data-availability-blind"})
    sec([Ethics statement],if named{"ethics"}else{"ethics-blind"})
    refs()
    appendix()
    if mode=="complete"{sec([Supporting information],"supplement")}
    else if has(s("supplement")){block(width:100%,above:6pt,[Supporting information is submitted separately.])}
    notes()
  }
}
