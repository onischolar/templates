#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  show:oni-figures
  let s(k)=slots.at(k,default:none)
  let m(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
  let all-units=authors.map(units).flatten().dedup()
  set document(title:meta.title,author:authors.map(a=>a.name),keywords:meta.keywords_list)
  let mode=m("export_file",d:"complete")
  let extended=mode=="extended"
  let submission=mode!="complete"
  let face=("Times New Roman",)+latin-serif
  set page(paper:"us-letter",margin:1in,numbering:if extended{none}else{"1"},number-align:center)
  set text(font:face,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(justify:true,first-line-indent:0pt,leading:1.8pt,spacing:13.8pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set align(left)
  show heading:set block(width:100%,above:13.8pt,below:13.8pt,sticky:true)
  show heading.where(level:1):h=>upper(h)
  show heading.where(level:2):set block(above:13.8pt,below:3pt)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):set text(style:"italic")
  set figure(gap:5pt)
  show figure:set block(above:13.8pt,below:13.8pt)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[. ])
  show figure.caption:set text(size:12pt)
  show figure.caption:set block(width:100%,sticky:true)
  show figure.caption:set align(center)
  set table(align:left+top,inset:3pt)
  show table.cell:set text(size:12pt)
  set math.equation(numbering:"(1)")
  set footnote.entry(separator:none) if submission
  set footnote.entry(clearance:0pt,gap:0pt) if extended
  show footnote.entry:e=>context{if not query(<geo-abstract-note>).any(x=>x.value==e.note.location()){e}}
  if has(meta.title){block(width:100%,below:13.8pt,align(center,text(size:14pt,weight:"bold",meta.title)))}
  if named and authors.len()>0{
    block(width:100%,below:13.8pt,align(center,text(weight:"bold",authors.enumerate().map(((i,a))=>[#a.name#super(str(i+1))]).join(", ",last:", and "))))
    for (i,a) in authors.enumerate(){
      let contact=(units(a).join("; "),a.at("address",default:""),if has(a.at("email",default:"")){"e-mail: "+a.email}else{""}).filter(has)
      if contact.len()>0{block(width:100%,below:1.8pt,[#super(str(i+1))#contact.join("; ")])}
    }
  }
  let sec(k,l)=if has(s(k)){heading(numbering:none,l);s(k)}
  if has(s("abstract")){
    heading(numbering:none)[Abstract]
    if submission{
      show figure.where(kind:image):f=>pdf.artifact(block(width:100%,text(style:"italic",[Images are not permitted in the abstract. Select Complete reading copy to inspect this image.])))
      show figure.where(kind:table):f=>pdf.artifact(block(width:100%,text(style:"italic",[Tables are not permitted in the abstract. Select Complete reading copy to inspect this table.])))
      show table:t=>pdf.artifact([Tables are not permitted in the abstract. Select Complete reading copy to inspect this table.])
      show math.equation.where(block:true):e=>pdf.artifact([Display equations are not permitted in the abstract. Select Complete reading copy to inspect this equation.])
      show list: l=>pdf.artifact([Lists are not permitted in the abstract. Select Complete reading copy to inspect this list.])
      show enum: l=>pdf.artifact([Lists are not permitted in the abstract. Select Complete reading copy to inspect this list.])
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<geo-abstract-note>]);[ (Footnotes are not permitted in the abstract. Select Complete reading copy to inspect this note.)]}
      s("abstract")
    }else{s("abstract")}
  }
  if submission{counter(footnote).update(0)}
  if meta.keywords_list.len()>0{
    if extended{block(width:100%,text(style:"italic",[Keywords are not part of the extended abstract submission. Choose Complete reading copy to view them.]))}
    else{block(width:100%,[Keywords: #meta.keywords_list.join(", ")])}
  }
  if extended{
    let omitted=("body","figures","tables","conclusion","acknowledgements","funding","nomenclature","bibliography","bib_manual","appendix","supplementary").any(k=>has(s(k)))
    if omitted{
      block(width:100%,text(style:"italic",[Only the title, author information and extended abstract are submitted in this file. Select Complete reading copy or Full paper submission to inspect the remaining manuscript.]))
    }
  }else{
    s("body")
    s("figures")
    s("tables")
    sec("conclusion",[Conclusion])
    if named{sec("acknowledgements",[Acknowledgments]);sec("funding",[Funding])}
    sec("nomenclature",[Notation])
    if has(s("bibliography")) or has(s("bib_manual")){
      heading(numbering:none)[References]
      if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:1.8pt,entry-spacing:1.8pt,hanging-indent:5mm)}
      else{s("bib_manual")}
    }
    let appendices()=if has(s("appendix")){
      let mat=s("appendix")
      let pieces=mat.at("children",default:(mat,))
      let cuts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:1)==1)
      for i in range(calc.max(1,cuts.len())){
        let letter=numbering("A",i+1)
        let start=if i==0{0}else{cuts.at(i)}
        let end=if cuts.len()>0{cuts.at(i+1,default:pieces.len())}else{pieces.len()}
        counter(heading).update(0)
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        {
          set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")})
          set figure(numbering:n=>numbering("A.1",i+1,n))
          set math.equation(numbering:n=>[(#numbering("A.1",i+1,n))])
          show heading.where(level:1):h=>block(width:100%,above:12pt,below:6pt,sticky:true,text(weight:"regular",[Appendix #letter#if h.body!=[Appendix]{[. #h.body]}]))
          if cuts.len()==0{heading(level:1)[Appendix]}
          pieces.slice(start,end).join()
        }
      }
    }
    appendices()
    sec("supplementary",[Supplementary material])
  }
}
