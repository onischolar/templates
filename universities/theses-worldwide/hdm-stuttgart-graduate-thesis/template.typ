#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  let s(k)=slots.at(k,default:none)
  let has(k)=s(k) not in (none,[],[ ])
  let val(k)={
    let x=meta.at(k,default:"")
    if x==none {""}else{str(x)}
  }
  let en=val("language")=="en"
  let tr(d,e)=if en {e}else{d}
  let master=val("degree")=="master"
  let kind=if master {tr([Masterarbeit],[Master's thesis])}else{tr([Bachelorarbeit],[Bachelor's thesis])}
  let named=not meta.is_blind
  let names=if named {meta.authors.map(a=>a.name).filter(n=>n not in ("",none))}else{()}
  let title=meta.at("title",default:"")
  let arial=val("font_mode")=="arial"
  let sans=("Arial",)+latin-sans
  let font=if arial {sans}else{("Times New Roman",)+latin-serif}
  let sz=if arial {11pt}else{12pt}
  let lead=if arial {5.4pt}else{5.9pt}
  let with-paper=("abstract","abstract-en","abstract-de","declaration","acknowledgements","abbreviations","body","bibliography","appendix","glossary","index").any(has)
  show:oni-academic-defaults
  set document(title:if title in (none,"",[]) {kind}else{title},author:names)
  set page(paper:"a4",margin:(top:25mm,bottom:20mm,left:35mm,right:25mm),numbering:none)
  set text(font:font,size:sz,lang:if en {"en"}else{"de"},top-edge:1em,bottom-edge:0pt,fill:black)
  set par(justify:true,leading:lead,spacing:lead+6pt,first-line-indent:0pt)
  {
    set text(font:sans,size:16pt)
    set par(justify:false,leading:4pt,spacing:10pt)
    align(center,{
      v(10mm)
      text(size:22pt,weight:"bold",title)
      if val("subtitle")!="" {v(6pt);text(val("subtitle"))}
      v(18pt)
      v(1fr)
      text(weight:"bold",kind)
      if val("programme")!="" {v(12pt);tr([im Studiengang],[in the degree programme]);linebreak();val("programme")}
      if names.len()>0 {v(12pt);tr([vorgelegt von],[submitted by]);linebreak();v(8pt);text(weight:"bold",names.join(linebreak()));linebreak()}
      if named and val("student_id")!="" {[#tr([Matr.-Nr.:],[Student ID:]) #val("student_id")];linebreak()}
      if val("date")!="" {v(12pt);val("date");linebreak()}
      v(4pt)
      tr([an der Hochschule der Medien Stuttgart],[at Stuttgart Media University])
      v(1fr)
    })
    if named {
      let pairs=()
      if val("supervisor")!="" {pairs+=(tr([Erstprüfer/in:],[First examiner:]),val("supervisor"))}
      if val("examiner")!="" {pairs+=(tr([Zweitprüfer/in:],[Second examiner:]),val("examiner"))}
      if pairs.len()>0 {grid(columns:(if en {48mm}else{42mm},1fr),row-gutter:6pt,align:left+top,..pairs)}
    }
    v(10mm)
  }
  if with-paper {
    pagebreak(weak:true)
    let header-body=context {
      set text(size:10pt)
      set par(justify:false,first-line-indent:0pt,leading:2pt,spacing:0pt)
      let pg=here().page()
      let hs=query(heading.where(level:1)).filter(h=>h.location().page()<=pg)
      let h1=hs.filter(h=>h.location().page()==pg).first(default:hs.last(default:none))
      let phrase=if h1==none {[]}
        else if h1.numbering==none {h1.body}
        else {[#numbering(h1.numbering,..counter(heading).at(h1.location())) #h1.body]}
      grid(columns:(1fr,auto),gutter:10pt,align:left+top,phrase,str(pg))
      v(2pt)
      line(length:100%,stroke:.5pt)
    }
    set page(header:header-body,footer:none,numbering:none,header-ascent:48%)
    set heading(numbering:"1.1",supplement:tr([Abschnitt],[Section]))
    show heading:set text(font:sans,size:sz,weight:"regular")
    show heading.where(level:1):set text(size:16pt,weight:"bold")
    show heading.where(level:2):set text(size:14pt,weight:"bold")
    show heading.where(level:3):set text(size:12pt,weight:"bold")
    show heading:set par(justify:false,first-line-indent:0pt,leading:3pt)
    show heading:set block(width:100%,above:12pt,below:6pt,sticky:true)
    show heading.where(level:1):set block(above:36pt,below:8pt)
    show heading.where(level:2):set block(above:24pt,below:6pt)
    show heading.where(level:3):set block(above:18pt,below:6pt)
    let front(k,label)=if has(k) {v(32pt,weak:false);heading(level:1,numbering:none,label);s(k);pagebreak(weak:true)}
    if named and has("declaration") {
      v(32pt,weak:false)
      heading(level:1,numbering:none,tr([Ehrenwörtliche Erklärung],[Declaration of honour]))
      s("declaration")
      v(25mm)
      grid(columns:(1fr,1fr),gutter:10mm,align:left+top,
        [#line(length:100%,stroke:.5pt)#linebreak()#text(size:10pt,tr([Ort, Datum],[Place, date]))],
        [#line(length:100%,stroke:.5pt)#linebreak()#text(size:10pt,tr([Unterschrift],[Signature]))])
      pagebreak(weak:true)
    }
    let de-abs=if has("abstract-de") {s("abstract-de")}else if not en {s("abstract")}else{none}
    let en-abs=if has("abstract-en") {s("abstract-en")}else if en {s("abstract")}else{none}
    if de-abs not in (none,[],[ ]) {
      v(32pt,weak:false)
      heading(level:1,numbering:none,[Kurzfassung])
      de-abs
      let keys=if val("keywords_de")!="" {val("keywords_de")}else if not en {meta.keywords}else{none}
      if keys not in (none,"",[],[ ]) { parbreak(); [#strong[Schlagwörter:] #keys] }
    }
    if en-abs not in (none,[],[ ]) {
      if de-abs in (none,[],[ ]) {v(32pt,weak:false)}
      heading(level:1,numbering:none,[Abstract])
      en-abs
      let keys=if val("keywords_en")!="" {val("keywords_en")}else if en {meta.keywords}else{none}
      if keys not in (none,"",[],[ ]) {parbreak();[#strong[Keywords:] #keys]}
    }
    if de-abs not in (none,[],[ ]) or en-abs not in (none,[],[ ]) {pagebreak(weak:true)}
    context if has("body") and query(heading.where(outlined:true)).len()>0 {
      v(32pt,weak:false)
      heading(level:1,numbering:none,tr([Inhaltsverzeichnis],[Contents]))
      show outline.entry:set block(above:0pt,below:6pt)
      show outline.entry:set par(justify:false)
      show outline.entry.where(level:1):set text(weight:"bold")
      outline(title:none,depth:3,indent:18pt)
      pagebreak(weak:true)
    }
    context if query(figure.where(kind:image,outlined:true)).len()>0 {
      v(32pt,weak:false)
      heading(level:1,numbering:none,tr([Abbildungsverzeichnis],[List of figures]))
      outline(title:none,target:figure.where(kind:image,outlined:true))
      pagebreak(weak:true)
    }
    context if query(figure.where(kind:table,outlined:true)).len()>0 {
      v(32pt,weak:false)
      heading(level:1,numbering:none,tr([Tabellenverzeichnis],[List of tables]))
      outline(title:none,target:figure.where(kind:table,outlined:true))
      pagebreak(weak:true)
    }
    front("abbreviations",tr([Abkürzungsverzeichnis],[List of abbreviations]))
    if named {front("acknowledgements",tr([Vorwort],[Preface]))}
    set figure(gap:7pt,numbering:"1")
    show figure.where(kind:image):set figure(supplement:tr([Abbildung],[Figure]))
    show figure.where(kind:table):set figure(supplement:tr([Tabelle],[Table]))
    show figure.caption:set text(size:sz)
    show figure.caption:set align(left)
    show figure.caption:set block(width:100%)
    show figure.where(kind:table):set figure.caption(position:top)
    show figure:set block(above:24pt,below:18pt)
    show table.cell:set text(size:sz - 1pt)
    set table(inset:4pt,align:left+top,stroke:.5pt)
    show footnote.entry:set text(size:10pt)
    set math.equation(numbering:"(1)",number-align:right)
    if has("body") {
      show heading.where(level:1):it=>{pagebreak(weak:true);v(32pt,weak:false);it}
      s("body")
    }
    if has("appendix") {
      pagebreak(weak:true)
      counter(heading).update(0)
      set heading(numbering:(..ns)=>{
        let n=ns.pos()
        if n.len()==1 {[#tr([Anhang],[Appendix]) #numbering("A",..n):]}else{numbering("A.1",..n)}
      },supplement:tr([Anhang],[Appendix]))
      show heading.where(level:1):it=>{pagebreak(weak:true);v(32pt,weak:false);it}
      s("appendix")
    }
    front("glossary",tr([Glossar],[Glossary]))
    if has("bibliography") {
      pagebreak(weak:true)
      v(32pt,weak:false)
      heading(level:1,numbering:none,tr([Quellenverzeichnis],[References]))
      set par(justify:false)
      render-bib(s("bibliography"),size:sz,leading:lead,entry-spacing:6pt)
    }
    if has("index") {
      pagebreak(weak:true)
      v(32pt,weak:false)
      heading(level:1,numbering:none,tr([Stichwortverzeichnis],[Index]))
      s("index")
    }
  }
}
