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
  let face=("Times New Roman",)+latin-serif
  let submission=m("export_file",d:"submission")=="submission"
  let pc=m("presenting_author",d:1)-1
  let cc=m("corresponding_author",d:1)-1
  let presenter=authors.at(pc,default:none)
  let corr=authors.at(cc,default:none)
  let contact1=if presenter!=none{presenter.at("email",default:"")}else{""}
  let contact2=if corr!=none{corr.at("email",default:"")}else{""}
  let permission=m("permission_text")
  set page(paper:"a4",margin:20mm,numbering:none,
    header:context if here().page()>1 and has(m("proceedings_line")){
      block(width:100%,{
        align(center,text(font:face,size:10pt,m("proceedings_line")))
        v(1pt)
        line(length:100%,stroke:.5pt)
      })
    },
    header-ascent:8pt,
    footer:context if here().page()==1 and has(permission){align(center,text(font:face,size:9pt,style:"italic",permission))},
    footer-descent:12pt)
  set text(font:face,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(justify:true,first-line-indent:5mm,leading:1.8pt,spacing:1.8pt)
  set heading(numbering:"1.1.")
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:12pt,below:8pt,sticky:true)
  show heading:set align(left)
  show heading.where(level:1):h=>upper(h)
  show heading.where(level:2):set block(above:8pt,below:4pt)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:3):set block(above:6pt,below:3pt)
  show heading.where(level:4):set text(style:"italic")
  set figure(gap:5pt)
  show figure:set block(above:8pt,below:8pt)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[: ])
  show figure.caption:set text(size:12pt)
  show figure.caption: c=>context{
    let wide=measure(c).width>170mm
    block(width:100%,sticky:true,align(if wide{left}else{center},{
      set par(justify:wide,first-line-indent:0pt)
      c
    }))
  }
  set table(align:left+top,inset:4pt)
  show table.cell:set text(size:12pt)
  set math.equation(numbering:"(1)")
  show footnote.entry:set text(size:10pt)
  show footnote.entry:e=>context{if not query(<inno-hidden-note>).any(x=>x.value==e.note.location()){e}}
  if m("edition_logo",d:true){
    align(center,image("logo-2026.png",width:2in,alt:"INTER-NOISE 2026 Adelaide"))
    v(12pt)
  }else if has(m("proceedings_line")){block(width:100%,below:12pt,align(center,text(size:12pt,m("proceedings_line"))))}
  if has(meta.title){block(width:100%,below:12pt,sticky:true,text(size:16pt,weight:"bold",meta.title))}
  if named and authors.len()>0{
    set par(first-line-indent:0pt,justify:false,leading:1.8pt,spacing:3pt)
    block(width:100%,below:8pt,authors.enumerate().map(((i,a))=>[#a.name#if units(a).len()>0{super(units(a).map(u=>str(all-units.position(z=>z==u)+1)).join(","))}#if i==pc and has(contact1){footnote(numbering:n=>"#",[Presenting author: #contact1])}#if i==cc and has(contact2){footnote(numbering:n=>"*",[Corresponding author: #contact2])}]).join("  "))
    if all-units.len()>0{
      grid(columns:(1fr,1fr),gutter:10pt,..all-units.enumerate().map(((i,u))=>block(width:100%,text(size:10pt,[#super(str(i+1)) #u]))))
    }
  }
  let sec(k,l)=if has(s(k)){heading(numbering:none,l);s(k)}
  show footnote: f=>if submission {context{pdf.artifact([#metadata(f.location())<inno-hidden-note>]);[ (Footnotes are not permitted in the submitted paper.)]}}else{f}
  if has(s("abstract")){
    block(width:100%,above:18pt,below:8pt,sticky:true,align(center,strong[ABSTRACT]))
    {
      set text(style:"italic")
      set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt)
      if submission{
        show figure.where(kind:image): f=>pdf.artifact([Images are not permitted in the abstract.])
        show figure.where(kind:table): f=>pdf.artifact([Tables are not permitted in the abstract.])
        show table: t=>pdf.artifact([Tables are not permitted in the abstract.])
        show math.equation.where(block:true):e=>pdf.artifact([Equations are not permitted in the abstract.])
        s("abstract")
      }else{s("abstract")}
    }
  }
  if meta.keywords_list.len()>0{block(width:100%,[Keywords: #meta.keywords_list.join(", ")])}
  s("body")
  s("figures")
  s("tables")
  if has(s("conclusion")){heading(level:1)[Conclusions];s("conclusion")}
  if named and (has(s("acknowledgements")) or has(s("funding"))){
    block(width:100%,above:12pt,below:8pt,sticky:true,align(center,strong[ACKNOWLEDGEMENTS]))
    if has(s("acknowledgements")){s("acknowledgements")}
    if has(s("funding")){if has(s("acknowledgements")){parbreak()};s("funding")}
  }
  if has(s("bibliography")) or has(s("bib_manual")){
    block(width:100%,above:12pt,below:8pt,sticky:true,align(center,strong[REFERENCES]))
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:1.8pt,entry-spacing:1.8pt,hanging-indent:14pt)}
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
        show heading.where(level:1):h=>block(width:100%,above:12pt,below:6pt,sticky:true,text(weight:"bold",[Appendix #letter#if h.body!=[Appendix]{[. #h.body]}]))
        if cuts.len()==0{heading(level:1)[Appendix]}
        pieces.slice(start,end).join()
      }
    }
  }
  appendices()
  sec("supplementary",[Supplementary material])
}
