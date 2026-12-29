#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  show:oni-figures
  let m(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(v)=v not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
  let all-units=authors.map(units).flatten().dedup()
  set document(title:meta.title,author:authors.map(a=>a.name),keywords:meta.keywords_list)
  let face=("Times New Roman",)+latin-serif
  let mode=m("export_file",d:"full")
  let pid=m("paper_id")
  let meeting=m("meeting_line")
  let ci=m("corresponding_author",d:1)-1
  set text(font:face,size:11pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set page(paper:"a4",margin:(top:20mm,bottom:25mm,x:20mm),numbering:none,
    header:if has(pid){context align(right,text(size:12pt,[#pid, Page #counter(page).display("1")]))},
    header-ascent:10mm,
    footer:if has(meeting){align(center,text(size:10pt,meeting))},
    footer-descent:10mm)
  set par(justify:true,first-line-indent:0pt,leading:1.65pt,spacing:10pt)
  set heading(numbering:"1.")
  show heading:set text(size:11pt,weight:"regular")
  show heading:set block(width:100%,above:12pt,below:3pt,sticky:true)
  show heading.where(level:1):set align(center)
  show heading.where(level:1):set text(size:12pt,weight:"bold")
  show heading.where(level:1):set block(above:18pt,below:6pt)
  show heading.where(level:1):h=>upper(h)
  show heading.where(level:2):set text(weight:"bold")
  show heading.where(level:3):set block(below:0pt)
  show heading.where(level:4):set block(below:0pt)
  set figure(gap:5pt)
  show figure:set block(above:12pt,below:12pt)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[. ])
  show figure.caption:set text(size:10pt,weight:"bold")
  show figure.caption:set block(width:100%,sticky:true)
  show figure.caption:set align(center)
  set table(align:left+top,inset:4pt)
  show table.cell:set text(size:10pt)
  set math.equation(numbering:"(1)")
  show math.equation.where(block:true):set block(above:12pt,below:12pt)
  show ref:r=>context{
    let e=r.element
    if e!=none and e.func()==math.equation and e.numbering!=none and r.form=="normal" and r.supplement==auto{
      link(r.target,[Eq. #numbering(e.numbering,..counter(math.equation).at(e.location()))])
    }else{r}
  }
  if has(meta.title){
    align(center,block(width:100%,below:6pt,sticky:true,text(size:16pt,weight:"bold",meta.title)))
  }
  if named and authors.len()>0{
    align(center,block(width:100%,above:6pt,below:6pt,{
      set par(justify:false,leading:1.65pt,spacing:2pt)
      authors.enumerate().map(((i,a))=>[
        #a.name#if units(a).len()>0{super(units(a).map(u=>str(all-units.position(x=>x==u)+1)).join(","))}#if i==ci{text("*")}
      ]).join(", ")
      for (i,u) in all-units.enumerate(){linebreak();[#super(str(i+1))#u]}
      for (i,a) in authors.enumerate(){if has(a.at("email",default:"")){linebreak();[#a.email#if i==ci{text(" (*)")}]}}
      if has(m("author_contacts")){linebreak();m("author_contacts")}
      if ci >= 0 and ci < authors.len(){linebreak();text("* Corresponding Author")}
    }))
  }
  let sec(k,l)=if has(s(k)){heading(level:1,numbering:none,l);s(k)}
  sec("abstract",[Abstract])
  sec("abstract-en",[Abstract (English)])
  if meta.keywords_list.len()>0{block(width:100%,above:6pt,below:6pt,[#strong[Keywords:] #meta.keywords_list.join(", ")])}
  if mode=="abstract"{
    let omitted=("body","figures","tables","conclusion","acknowledgements","funding","nomenclature","bibliography","bib_manual","appendix","supplementary").any(k=>has(s(k)))
    if omitted{
      block(width:100%,above:12pt,text(style:"italic",[The full manuscript and its references are not part of this abstract export. Choose Full paper to view them.]))
    }
  }else{
    s("body")
    s("figures")
    s("tables")
    sec("conclusion",[Conclusions])
    if named{sec("acknowledgements",[Acknowledgements]);sec("funding",[Funding])}
    sec("nomenclature",[Nomenclature])
    if has(s("bibliography")) or has(s("bib_manual")){
      heading(level:1,numbering:none)[References]
      if has(s("bibliography")){render-bib(s("bibliography"),size:11pt,leading:1.65pt,entry-spacing:6pt,hanging-indent:10mm)}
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
