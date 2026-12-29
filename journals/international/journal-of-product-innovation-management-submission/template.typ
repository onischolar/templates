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
  set text(font:latin-serif,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(leading:15.6pt,spacing:15.6pt,first-line-indent:(amount:.5in,all:true),justify:false)
  set heading(numbering:none)
  show heading:set par(first-line-indent:0pt)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:23.6pt,below:15.6pt,sticky:true)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(style:"italic",weight:"regular")
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  show figure.caption:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  set math.equation(numbering:"(1)")
  let title(t:meta.title)=if has(t){block(width:100%,below:15.6pt,sticky:true,align(center,strong(t)))}
  let section(k,label)=if has(s(k)){heading(numbering:none,label);s(k);parbreak()}
  let summary(k,label)=if has(s(k)){
    heading(numbering:none,label)
    set par(leading:1.8pt,spacing:6pt,first-line-indent:0pt)
    s(k)
    parbreak()
  }
  let identity()=if named{
    set par(first-line-indent:0pt)
    for a in authors{
      block(strong([#a.name#if a.at("corresponding",default:false){super("*")}]))
      for v in (a.affiliation_list.map(u=>u.name).filter(has).dedup().join("; "),a.at("address",default:""),a.at("phone",default:""),a.at("email",default:""),a.at("orcid",default:"")){
        if has(v){block(v)}
      }
    }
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
      let letter=numbering("A",i+1)
      let start=if i==0{0}else{cuts.at(i)}
      let end=if cuts.len()>0{cuts.at(i+1,default:pieces.len())}else{pieces.len()}
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(math.equation).update(0)
      {
        set figure(numbering:n=>letter+"."+str(n))
        set math.equation(numbering:n=>[(#letter.#n)])
        set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")})
        show heading.where(level:1):h=>block(width:100%,above:23.6pt,below:15.6pt,sticky:true,strong([Appendix #letter#if has(h.body) and h.body!=[Appendix]{[. #h.body]}]))
        if cuts.len()==0{heading[Appendix]}
        pieces.slice(start,end).join()
      }
    }
  }
  let note-anchor(n)=label("jpim-note-"+str(n))
  set footnote.entry(separator:none,clearance:0pt,gap:0pt)
  show footnote.entry:e=>[]
  show footnote:f=>context{
    let n=counter(footnote).at(f.location()).first()
    link(note-anchor(n),super(str(n)))
    pdf.artifact([#metadata((n:n,body:f.body))<jpim-note>])
  }
  let notes()=context{
    let items=query(<jpim-note>).map(m=>m.value)
    if items.len()>0{
      pagebreak(weak:true)
      heading(numbering:none)[Footnotes]
      for x in items{
        block(width:100%,[#metadata(none)#note-anchor(x.n)#super(str(x.n)) #x.body])
      }
    }
  }
  let collect(c)=if has(c){
    show figure:f=>context{
      if f.kind not in (image,table){return f}
      let p=oni-parts(f)
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      pdf.artifact([#metadata((kind:f.kind,n:n,body:if p==none{f.body}else{p.body},caption:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},footnotes:if p==none{none}else{p.footnotes},alt:f.at("alt",default:none)))<jpim-art>])
      if f.kind==table{block(width:100%,align(center,[Insert Table #n here]))}
      else{block(width:100%,align(center,[Insert Figure #n here]))}
    }
    show table:t=>pdf.artifact([
      #metadata((kind:table,n:none,body:t,caption:none,translated:none,note:none,footnotes:none,alt:none))<jpim-art>
      #block(width:100%,align(center,[Insert table here]))
    ])
    c
  }
  let artwork()=context{
    let items=query(<jpim-art>).map(m=>m.value)
    for kind in (table,image){
      let group=items.filter(a=>a.kind==kind)
      if group.len()>0{pagebreak(weak:true)}
      for (i,x) in group.enumerate(){
        if i>0{v(12pt)}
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
  let ai-key=if not named{"ai-appendix-blind"}else if has(s("ai-appendix")){"ai-appendix"}else{"ai-appendix-blind"}
  if mode=="title"{title();identity();return}
  if mode=="cover"{title(t:[Cover letter]);if named{identity();s("cover-letter");section("ai-declaration",[AI Disclosure])};return}
  if mode=="ai-appendix"{title();section(ai-key,[Generative AI Disclosure Appendix]);return}
  title()
  identity()
  summary("abstract",[Academic Summary])
  summary("managerial-summary",[Managerial Summary])
  if meta.keywords_list.len()>0{block([*Keywords:* #meta.keywords_list.join(", ")])}
  collect(s("body"))
  if has(s("tables")){collect(s("tables"))}
  if has(s("figures")){collect(s("figures"))}
  collect(appendix())
  if named{section("acknowledgements",[Acknowledgements])}
  section(if named and has(s("data-availability")){"data-availability"}else{"data-availability-blind"},[Data Availability Statement])
  refs()
  artwork()
  notes()
  if mode=="complete"{
    section(ai-key,[Generative AI Disclosure Appendix])
    if named{section("ai-declaration",[Cover Letter AI Disclosure]);section("cover-letter",[Cover Letter])}
  }
}
