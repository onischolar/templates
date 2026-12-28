#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let s(k) = slots.at(k, default: none)
  let has(k) = s(k) not in (none, [], [ ])
  let val(k) = {
    let x = meta.at(k, default: "")
    if x == none { "" } else { str(x) }
  }
  let names = if meta.is_blind { () } else { meta.authors.map(a => a.name).filter(n => n not in (none, "")) }
  let title = meta.at("title", default: "")
  let local = val("language") != "en"
  let nn = val("language") == "nn"
  let loc(a,b,c) = if nn {c} else if local {b} else {a}
  let tr(a,b) = if local { b } else { a }
  let mode = val("original_type")
  let work = ("body","abstract","abstract-en","abstract-no","acknowledgements","bibliography","appendix","ai_statement","original_publications","contribution","article-title-pages","abbreviations","summary","dedication").any(has)
  show: oni-academic-defaults
  set document(title: if title in (none,"",[]) { [Thesis] } else { title }, author:names)

  let tnr=("Times New Roman",)+latin-serif
  let teal=rgb("#00a6b4")
  let doc-degree=if val("degree")=="bachelor"{loc([BACHELOR'S THESIS],[BACHELOROPPGAVE],[BACHELOROPPGÅVE])}else{loc([MASTER'S THESIS],[MASTEROPPGAVE],[MASTEROPPGÅVE])}
  let mode=val("output")
  set page(paper:"a4",margin:25mm,numbering:none)
  set text(font:tnr,size:12pt,lang:loc("en","nb","nn"),top-edge:0.9em,bottom-edge:-0.15em)
  set par(justify:false,leading:6pt,spacing:14pt,first-line-indent:0pt)
  set heading(numbering:(..n)=>{let xs=n.pos();if xs.len()==1 {[#xs.first().0]}else{numbering("1.1",..xs)}},supplement:loc([Chapter],[Kapittel],[Kapittel]))
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:20pt,below:8pt,sticky:true)
  show heading:set par(leading:4pt,first-line-indent:0pt)
  show heading.where(level:1):set text(size:14pt)
  show heading.where(level:2):set text(size:13pt)
  set table(align:left+top)
  show figure.caption:set text(size:11pt)
  show figure.caption:set align(left)
  show figure.caption:set par(leading:2pt,spacing:2pt)
  set figure(numbering:"1",gap:5pt)
  show figure.where(kind:image):set figure(supplement:loc([Figure],[Figur],[Figur]))
  show figure.where(kind:table):set figure(supplement:loc([Table],[Tabell],[Tabell]))
  show figure.where(kind:table):set figure.caption(position:top)
  show footnote.entry:set text(size:10pt)
  set math.equation(numbering:"(1)")
  if mode=="appendix" {
    set page(numbering:"1",number-align:center+bottom)
    align(left,text(size:18pt,weight:"bold",loc([Appendix],[Vedlegg],[Vedlegg])))
    if title not in (none,"",[]) {block(width:100%,title)}
    if has("appendix") {
      set heading(numbering:"A.1",supplement:loc([Appendix],[Vedlegg],[Vedlegg]))
      s("appendix")
    }
    if has("bibliography") or has("bib_manual") {
      pagebreak(weak:true)
      heading(numbering:none,loc([References/Literature],[Referanser/Litteratur],[Referansar/Litteratur]))
      if has("bibliography") {
        render-bib(s("bibliography"),size:12pt,leading:6pt,entry-spacing:6pt,hanging-indent:12mm)
      } else {
        s("bib_manual")
      }
    }
  }else{
    page(margin:10mm,numbering:none,context {
      set text(font:latin-sans,size:14pt)
      set par(justify:false,leading:3pt,spacing:0pt)
      let title-height=measure(block(width:153mm,text(size:24pt,weight:"regular",title))).height
      let name-height=if names.len()>0 {measure(block(width:153mm,names.join([, ]))).height}else{0pt}
      let extra-meta=(if val("course_code")!=""{1}else{0})+(if val("date")!=""{1}else{0})+(if val("word_count")!=""{1}else{0})+(if val("total_pages")!=""{1}else{0})
      let subtitle-height=if val("subtitle")!=""{measure(block(width:153mm,text(size:14pt,val("subtitle")))).height}else{0pt}
      let panel-height=calc.max(101mm,title-height+subtitle-height+name-height+extra-meta*18pt+36mm)
      let extra=panel-height - 101mm
      block(width:100%,height:calc.max(35mm,68mm - extra/2),fill:teal,inset:14mm,{
        text(size:28pt,fill:white,doc-degree)
      })
      grid(columns:(15mm,1fr),gutter:0pt,align:left+top,
        block(width:100%,height:panel-height,fill:teal),
        block(width:100%,height:panel-height,inset:(left:8mm,right:14mm,top:7mm,bottom:6mm),{
          if val("course_code")!="" { [#loc([Course code:],[Emnekode:],[Emnekode:]) #val("course_code")] ;linebreak()}
          if names.len()>0 { [#loc([Name:],[Navn:],[Namn:]) #names.join([, ])]}
          v(4pt)
          line(length:100%,stroke:(paint:gray,thickness:.6pt,dash:"dotted"))
          v(4mm)
          v(1fr)
          block(width:100%,text(size:24pt,weight:"regular",title))
          if val("subtitle")!="" {block(width:100%,text(size:14pt,val("subtitle")))}
          v(1fr)
          v(4mm)
          line(length:100%,stroke:1pt)
          v(6pt)
          if val("date")!="" { [#loc([Date:],[Dato:],[Dato:]) #val("date")];linebreak()}
          if val("word_count")!="" {[#loc([Number of words:],[Totalt antall ord:],[Totalt tal på ord:]) #val("word_count")];linebreak()}
          if val("total_pages")!="" {[#loc([Total number of pages:],[Totalt antall sider:],[Totalt tal på sider:]) #val("total_pages")]}
        }))
      block(width:100%,height:calc.max(23mm,64mm - extra/2),fill:teal)
      v(15mm)
      block(width:100%,inset:(left:14mm,right:15mm),grid(columns:(1fr,1fr),align:(left,right),text(size:16pt,weight:"bold",[Nord University]),text(size:10pt,[www.nord.no])))
    })
    if work {
      set page(numbering:"i",number-align:center+bottom)
      counter(page).update(1)
      let summary(k,l,alt:none)=if has(k) or (alt!=none and has(alt)){
        heading(numbering:none,outlined:false,l)
        if alt!=none and has(alt) and has(k){
          s(alt)
          if s(alt)!=s(k){parbreak();s(k)}
        }else if has(k){s(k)}else{s(alt)}
        pagebreak(weak:true)
      }
      if local{
        summary("abstract-no",loc([Abstract],[Sammendrag],[Samandrag]),alt:"abstract")
        summary("abstract-en",[Abstract])
      }else{
        summary("abstract-en",[Abstract],alt:"abstract")
        summary("abstract-no",[Sammendrag])
      }
      if has("acknowledgements") and not meta.is_blind{heading(numbering:none,outlined:false,loc([Preface],[Forord],[Føreord]));s("acknowledgements");pagebreak(weak:true)}
      context if query(heading.where(outlined:true)).len()>0 {
        heading(numbering:none,outlined:false,loc([Index],[Innholdsfortegnelse],[Innhaldsliste]))
        show outline.entry:set text(size:11pt)
        outline(title:none,depth:3,indent:12pt)
        pagebreak(weak:true)
      }
      set page(numbering:"1",number-align:center+bottom)
      counter(page).update(1)
      if has("body"){s("body")}
      if has("bibliography"){
        pagebreak(weak:true)
        heading(numbering:none,loc([References/Literature],[Referanser/Litteratur],[Referansar/Litteratur]))
        render-bib(s("bibliography"),size:12pt,leading:6pt,entry-spacing:6pt,hanging-indent:12mm)
      }
      if mode!="main" and has("appendix"){
        pagebreak(weak:true)
        heading(numbering:none,loc([Appendices],[Vedlegg],[Vedlegg]))
        counter(heading).update(0)
        set heading(numbering:"A.1",supplement:loc([Appendix],[Vedlegg],[Vedlegg]))
        s("appendix")
      }else if mode=="main" and has("appendix"){
        block(width:100%,above:14pt,below:0pt,loc(
          [Appendix material is not included in this PDF. Select Appendix in the export options to create the separate appendix PDF.],
          [Vedlegget er ikke med i denne PDF-filen. Velg Vedlegg i eksportvalget for å lage den separate vedleggsfilen.],
          [Vedlegget er ikkje med i denne PDF-fila. Vel Vedlegg i eksportvalet for å lage den separate vedleggsfila.]
        ))
      }
    }
  }
}
