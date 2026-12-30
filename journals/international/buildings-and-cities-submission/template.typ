#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  show:oni-figures.with(layout:parts=>if parts.kind!=table{oni-figure-layout(parts)}else{context{
    let owner=here()
    let tc=counter("bc-table-note")
    tc.update(0)
    {
      show footnote:f=>context{
        tc.step()
        context{
          let mark=numbering("a",tc.get().first())
          [#metadata((owner:owner,mark:mark,body:f.body))<bc-table-note>#super(mark)]
        }
      }
      oni-figure-layout(parts)
    }
    context{
      let entries=query(<bc-table-note>).map(m=>m.value).filter(e=>e.owner==owner)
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
  set heading(numbering:(..n)=>if n.pos().len()==1{numbering("1.",..n.pos())}else{numbering("1.1",..n.pos())})
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:lead+8pt,below:lead,sticky:true)
  show heading:set par(first-line-indent:0pt)
  show heading.where(level:2):set text(size:11pt,weight:"bold")
  show heading.where(level:3):set text(size:11pt,style:"italic",weight:"regular")
  show heading.where(level:4).or(heading.where(level:5),heading.where(level:6),heading.where(level:7),heading.where(level:8),heading.where(level:9)):set heading(numbering:none)
  set math.equation(numbering:"(1)",number-align:right)
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:bottom)
  show figure.caption:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  let nc=counter("bc-endnote")
  set footnote.entry(separator:none,clearance:0pt,gap:0pt,indent:0pt)
  show footnote.entry:_=>[]
  show footnote:f=>context{
    nc.step()
    context{
      let i=nc.get().first()
      [#metadata((index:i,body:f.body))<bc-endnote>#link(label("bc-note-"+str(i)),super(str(i)))]
    }
  }
  let notes(include-explicit:true)=context{
    let entries=query(<bc-endnote>).map(e=>e.value)
    if entries.len()>0 or (include-explicit and has(s("notes"))){
      heading(numbering:none)[Notes]
      set par(first-line-indent:0pt)
      for e in entries{block(width:100%,[#metadata(none)#label("bc-note-"+str(e.index))#super(str(e.index)) #e.body])}
      if include-explicit and has(s("notes")){s("notes")}
    }
  }
  let title(t:meta.title)=if has(t){block(width:100%,sticky:true,below:lead,align(left,strong(t)))}
  let sec(label,k,required:false)={if required or has(s(k)){heading(numbering:none,label);if has(s(k)){s(k);parbreak()}}}
  let identity()=if named{
    set par(first-line-indent:0pt)
    let units(a)=a.at("affiliation_list",default:()).map(x=>if has(x.at("name_en",default:"")){x.name_en}else{x.at("name",default:"")}).filter(has).dedup()
    for a in people{
      block(width:100%,sticky:true,strong(a.name))
      if units(a).len()>0{block(units(a).join("; "))}
      for (l,v) in (("Address",a.at("address",default:"")),("Email",a.at("email",default:"")),("ORCID",a.at("orcid",default:"")),("Present address",a.at("present_address",default:""))){if has(v){block([#l: #v])}}
      if a.at("corresponding",default:false){block([Corresponding author])}
    }
    sec([Author biography],"author-biography");sec([Author note],"author-note");sec([Contact details],"contact-details")
  }
  let abstract()={
    sec([Abstract],"abstract",required:true)
    sec(if g("relevance_type",d:"policy")=="practice"{[Practice relevance]}else{[Policy relevance]},"relevance",required:true)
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
      let letter=numbering("A",i+1)
      counter(heading).update(0)
      {
        set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")})
        show heading.where(level:1):h=>block(width:100%,above:lead+8pt,below:lead,sticky:true,strong([Appendix #letter. #h.body]))
        if cuts.len()==0{heading[Appendix]}
        pieces.slice(if i==0{0}else{cuts.at(i)},cuts.at(i+1,default:pieces.len())).join()
      }
    }
  }
  let safe-slot(k)=if named{k}else{k+"-blind"}
  let declaration()={
    sec([Ethics and consent],safe-slot("ethics"))
    if named{sec([Acknowledgements],"acknowledgements");sec([Funding information],"funding")}
    heading(numbering:none)[Competing interests]
    if has(s(safe-slot("conflicts"))){s(safe-slot("conflicts"));parbreak()}else if g("conflict_status")=="none"{[The authors have no competing interests to declare.];parbreak()}
    sec([AI DECLARATION],safe-slot("ai-disclosure"))
    sec([Data availability statement],safe-slot("data-availability"),required:true)
    if named{sec([Authors’ contributions],"author-contributions")}
  }
  if mode=="title"{title();identity();return}
  if mode=="supplement"{title();sec([Supplementary material],"supplement");notes(include-explicit:false);return}
  title();identity();abstract()
  s("body");s("figures");s("tables");appendix()
  sec([Supplementary files],"supplementary-caption")
  if mode=="complete"{sec([Supplementary material],"supplement")}else if has(s("supplement")){block([Supplementary material is supplied separately.])}
  declaration()
  notes()
  refs()
}
