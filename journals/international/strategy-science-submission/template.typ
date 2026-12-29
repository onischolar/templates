#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show: oni-figures
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let mode=g("document_part",d:"manuscript")
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let lead=14.3pt
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:top+right)
  set text(font:latin-serif,size:11pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,first-line-indent:(amount:.5in,all:true),justify:false)
  set heading(numbering:none)
  show heading:set text(size:11pt,weight:"bold")
  show heading:set block(width:100%,above:lead+8pt,below:lead,sticky:true)
  show heading:set par(first-line-indent:0pt)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(style:"italic",weight:"regular")
  show heading.where(level:4).or(heading.where(level:5),heading.where(level:6)):set text(style:"italic",weight:"regular")
  set math.equation(numbering:"(1)")
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show figure:set block(above:10pt,below:10pt)
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show footnote.entry:set text(size:11pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  let section(k,label)=if has(s(k)){heading(numbering:none,label);s(k);parbreak()}
  let title(t:meta.title)=if has(t){block(width:100%,below:lead,sticky:true,align(center,strong(t)))}
  let ident()=if named{
    set par(first-line-indent:0pt)
    for a in authors{
      block(strong([#a.name#if a.at("corresponding",default:false){super("*")}]))
      for v in (a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup().join("; "),a.at("address",default:""),a.at("phone",default:""),a.at("email",default:""),a.at("orcid",default:"")){
        if has(v){block(v)}
      }
    }
    section("correspondence",[Correspondence])
  }
  let abstract()={
    section("abstract",[Abstract])
    if meta.keywords_list.len()>0{block(width:100%,above:8pt,below:lead,[*Keywords:* #meta.keywords_list.join(", ")])}
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    pagebreak(weak:true)
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:11pt,leading:lead,entry-spacing:lead,hanging-indent:.5in)}else{s("bib_manual")}
  }
  let collect(c,mark:true)=if has(c){
    show figure:f=>context{
      if f.kind not in (image,table){return f}
      let p=oni-parts(f)
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      pdf.artifact([#metadata((kind:f.kind,n:n,body:if p==none{f.body}else{p.body},caption:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},footnotes:if p==none{none}else{p.footnotes},alt:f.at("alt",default:none)))<stsc-display>])
      if mark{block(width:100%,above:6pt,below:6pt,align(center,[Insert #f.supplement#if n!=none{[ #n]} here]))}
    }
    show table:t=>pdf.artifact([
      #metadata((kind:table,n:none,body:t,caption:none,translated:none,note:none,footnotes:none,alt:none))<stsc-display>
      #if mark{block(width:100%,above:6pt,below:6pt,align(center,[Insert table here]))}
    ])
    c
  }
  let artwork()=context{
    let items=query(<stsc-display>).map(m=>m.value)
    for kind in (table,image){
      for x in items.filter(a=>a.kind==kind){
        pagebreak(weak:true)
        if kind==table{
          if x.n!=none or x.caption!=none {
            block(width:100%,sticky:true,below:6pt,[#strong[Table#if x.n!=none{[ #x.n]}.] #if x.caption!=none{x.caption}])
          }
          x.body
        }else{figure(x.body,kind:image,caption:x.caption,numbering:if x.n==none{none}else{_=>x.n},alt:x.alt)}
        if x.translated!=none{block(x.translated)}
        if x.note!=none{block(x.note)}
        if x.footnotes!=none{x.footnotes}
      }
    }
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
        set figure(numbering:n=>letter+"."+str(n))
        set math.equation(numbering:n=>[(#(letter+"."+str(n)))])
        set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")})
        show heading.where(level:1):h=>block(width:100%,above:lead+8pt,below:lead,sticky:true,strong([Appendix #letter#if has(h.body) and h.body!=[Appendix]{[. #h.body]}]))
        if cuts.len()==0{heading[Appendix]}
        collect(pieces.slice(start,end).join())
      }
    }
  }
  let private()=if named{
    section("acknowledgements",[Acknowledgments])
    section("funding",[Funding])
    section("conflicts",[Conflicts of interest])
    section("author-contributions",[Author contributions])
  }
  if mode=="title"{title();ident();private()}
  else if mode=="cover"{title(t:[Cover letter]);title();ident();if named{s("cover-letter");private()}}
  else if mode=="supplement"{title(t:[Online supplement]);title();s("supplement");refs()}
  else{
    title()
    ident()
    abstract()
    collect(s("body"))
    collect(s("figures"),mark:false)
    collect(s("tables"),mark:false)
    appendix()
    private()
    refs()
    artwork()
    if mode=="complete"{section("supplement",[Online supplement])}
    else if has(s("supplement")){block(width:100%,above:lead,[Online supplement is submitted separately.])}
  }
}
