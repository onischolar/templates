#import "/__oni__/prelude.typ": *

#let oni-template(meta: (:), slots: (:)) = {
  let has(x)=x not in (none,"",[],[ ])
  let s(k)=slots.at(k,default:none)
  let m(k,default:"")={
    let x=meta.at(k,default:default)
    if x==none{default}else{str(x)}
  }
  let title=meta.at("title",default:"")
  let named=not meta.at("is_blind",default:false)
  let names=if named{meta.at("authors",default:()).map(a=>a.name).filter(has)}else{()}
  let en=m("language")=="en"
  let tr(de,en-text)=if en{en-text}else{de}
  let type=m("degree",default:"bachelor")
  let degree=if type=="master"{[Masterarbeit]}else{[Bachelorarbeit]}
  let choice=m("font_mode",default:"times12")
  let times=choice=="times12"
  let font=if times{("Times New Roman",)+latin-serif}else if choice.starts-with("arial"){("Arial",)+latin-sans}else{("Verdana",)+latin-sans}
  let size=if times{12pt}else if choice.ends-with("10"){10pt}else{11pt}
  let lead=if m("spacing",default:"one3")=="one3"{size*.3}else{1.5pt}
  let roman=m("page_numbers",default:"roman")=="roman"
  let work=("abstract","abstract-en","abstract-de","dedication","acknowledgements","abbreviations","body","bibliography","bib_manual","appendix","declaration").any(k=>has(s(k)))
  show:oni-academic-defaults
  set document(title:if has(title){title}else{degree},author:names)
  set page(paper:"a4",margin:25mm,numbering:none)
  set text(font:font,size:size,lang:tr("de","en"),top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead+6pt,justify:true,first-line-indent:0pt)
  {
    set text(font:("Calibri",)+latin-sans,size:12pt,lang:"de")
    set par(leading:2pt,spacing:4pt,justify:false)
    align(center,{
      v(5mm)
      text(size:17pt,fill:rgb("#61a60e"),weight:"bold")[Hochschule für Technik und Wirtschaft Berlin]
      v(14mm)
      if has(title){
        line(length:100%,stroke:.5pt)
        v(10mm)
        block(width:100%,text(size:18pt,fill:rgb("#61a60e"),weight:"bold",title))
        v(5mm)
        line(length:100%,stroke:.5pt)
      }
      v(5pt)
      text(size:16pt,degree)
      v(1fr)
      if m("programme")!="" {
        [Name des Studiengangs]
        v(5pt)
        text(size:18pt,m("programme"))
      }
      if m("faculty")!="" {
        v(6pt)
        text(size:18pt,weight:"bold",fill:rgb("#61a60e"))[Fachbereich #m("faculty")]
      }
      if names.len()>0 {
        v(6pt)
        [vorgelegt von]
        v(5pt)
        text(size:18pt,names.join(linebreak()))
      }
      v(1fr)
      if m("date")!="" {
        [Datum:]
        v(5pt)
        text(size:14pt,[Berlin, #m("date")])
      }
      if named and (m("supervisor")!="" or m("examiner")!="") {
        v(10mm)
        if m("supervisor")!="" { block(width:100%,text(size:18pt)[Erstgutachter_in: #m("supervisor")]) }
        if m("examiner")!="" { block(width:100%,text(size:18pt)[Zweitgutachter_in: #m("examiner")]) }
      }
      v(15mm)
    })
  }
  if work{
    set page(numbering:none,number-align:right+bottom,header:if m("running_title")!=""{align(left,text(size:9pt,m("running_title")))})
    pagebreak(weak:true)
    set heading(numbering:"1.1")
    show heading:set text(size:size,weight:"bold")
    show heading.where(level:1):set text(size:size+4pt)
    show heading.where(level:2):set text(size:size+2pt)
    show heading:set block(width:100%,sticky:true,above:15pt,below:7pt)
    show heading:set par(justify:false,leading:lead)
    set figure(gap:6pt)
    show figure.caption:set block(width:100%)
    show figure.caption:set align(left)
    show figure.where(kind:table):set figure.caption(position:top)
    set table(align:left+top)
    let front(k,label)=if has(s(k)){heading(numbering:none,outlined:false,label);s(k);pagebreak(weak:true)}
    let summary(k,primary,label)=if has(s(k)) or (primary and has(s("abstract"))){
      heading(numbering:none,outlined:false,label)
      if primary and has(s("abstract")){s("abstract");if has(s(k)) and s(k)!=s("abstract"){parbreak();s(k)}}else{s(k)}
      pagebreak(weak:true)
    }
    if named{front("dedication",tr([Widmung],[Dedication]));front("acknowledgements",tr([Danksagung],[Acknowledgements]))}
    set page(numbering:if roman{"i"}else{"1"})
    if roman{counter(page).update(1)}
    summary("abstract-de",not en,[Kurzfassung])
    summary("abstract-en",en,[Abstract])
    context if query(heading.where(outlined:true)).len()>0 {
      heading(numbering:none,outlined:false,tr([Inhaltsverzeichnis],[Table of contents]))
      show outline.entry:set block(above:0pt,below:3pt)
      show outline.entry.where(level:1):set block(above:8pt,below:3pt)
      outline(title:none,depth:6)
      pagebreak(weak:true)
    }
    context if query(figure.where(kind:image,outlined:true)).len()>0 {
      heading(numbering:none,outlined:false,tr([Abbildungsverzeichnis],[List of figures]))
      outline(title:none,target:figure.where(kind:image,outlined:true))
      pagebreak(weak:true)
    }
    context if query(figure.where(kind:table,outlined:true)).len()>0 {
      heading(numbering:none,outlined:false,tr([Tabellenverzeichnis],[List of tables]))
      outline(title:none,target:figure.where(kind:table,outlined:true))
      pagebreak(weak:true)
    }
    front("abbreviations",tr([Abkürzungsverzeichnis],[Abbreviations]))
    set page(numbering:"1")
    if roman{counter(page).update(1)}
    if has(s("body")){s("body")}
    if has(s("bibliography")) or has(s("bib_manual")){
      pagebreak(weak:true)
      heading(numbering:none,tr([Literaturverzeichnis],[References]))
      if has(s("bibliography")){s("bibliography")}else{s("bib_manual")}
    }
    if has(s("appendix")){
      pagebreak(weak:true)
      heading(numbering:none,tr([Anhang],[Appendices]))
      counter(heading).update(0)
      set heading(numbering:"A.1", supplement: [Anhang])
      s("appendix")
    }
    if has(s("declaration")) and named{
      pagebreak(weak:true)
      heading(numbering:none,tr([Eigenständigkeitserklärung],[Declaration of authorship]))
      s("declaration")
    }
  }
}
