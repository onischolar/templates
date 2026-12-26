#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let s(k) = slots.at(k,default:none)
  let has(k) = s(k) not in (none,"",[],[ ],())
  let get(k,d:"") = meta.at(k,default:d)
  let names=if meta.is_blind {()}else{meta.authors.map(a=>a.name)}
  let locale=get("language",d:"en")
  let loc(a,b,c)=if locale=="nn"{c}else if locale=="no"{b}else{a}
  let title=meta.at("title",default:"")
  let seq(c)=if c.has("children"){c.children.map(seq).flatten()}else{(c,)}
  let is-top(c)=c.func()==heading and {let level=c.fields().at("level",default:auto);if level==auto{c.fields().at("depth",default:1)==1}else{level==1}}
  let app=if has("appendix"){seq(s("appendix"))}else{()}
  let body=if has("body"){seq(s("body"))}else{()}
  set document(title:if title in (none,"",[]){[Thesis]}else{title},author:names)
  show: oni-academic-defaults

  let helv=("Helvetica",)+latin-sans
  let work=("body","abstract","abstract-en","abstract-no","acknowledgements","dedication","bibliography","appendix").any(has)
  let degree=if get("degree",d:"master")=="bachelor"{[Bachelor]}else{[Master]}
  {
    set page(paper:"a4",margin:(top:15mm,left:21mm,right:55mm,bottom:20mm),numbering:none,background:pdf.artifact({
      place(top+left,rect(width:100%,height:100%,fill:rgb("#f0f0f1"),stroke:none))
      place(top+left,rect(width:6mm,height:100%,fill:rgb("#bd0031"),stroke:none))
      place(top+right,dx:-6mm,dy:20mm,rotate(90deg,text(font:latin-sans,size:31pt,fill:white,degree)))
    }))
    set text(font:helv,size:12pt,lang:loc("en","nb","nn"),top-edge:12pt,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
    text(size:17pt,fill:rgb("#bd0031"),weight:"bold",loc([University of Agder],[Universitetet i Agder],[Universitetet i Agder]))
    v(43mm)
    block(width:100%,{
      set text(size:18pt,weight:"bold",top-edge:18pt,bottom-edge:0pt)
      set par(leading:5pt,spacing:5pt)
      title
    })
    if get("subtitle")!=""{v(9mm);get("subtitle")}
    v(17mm)
    if get("candidate_number")!="" {[#loc([Candidate number],[Kandidatnummer],[Kandidatnummer]): #get("candidate_number")]}
    else if names.len()>0 {text(size:14pt,upper(names.join(linebreak())))}
    v(1fr)
    if not meta.is_blind and get("supervisor")!="" {
      text(size:13pt,fill:rgb("#3a3e40"),loc([SUPERVISOR],[VEILEDER],[RETTLEIAR]))
      linebreak()
      get("supervisor")
      v(9mm)
    }
    text(weight:"bold",[#loc([University of Agder],[Universitetet i Agder],[Universitetet i Agder])#if get("year")!=""{[, #get("year")]}])
    if get("faculty")!=""{linebreak();get("faculty")}
    if get("department")!=""{linebreak();get("department")}
    v(4mm)
    set text(size:11pt)
    if get("course_code")!=""{[#loc([Course code],[Emnekode],[Emnekode]): #get("course_code")];linebreak()}
    if get("course_name")!=""{[#loc([Course name],[Emnenavn],[Emnenamn]): #get("course_name")];linebreak()}
    if get("credits")!=""{[#loc([ECTS credits],[Studiepoeng],[Studiepoeng]): #get("credits")]}
  }
  if work{
    pagebreak(weak:true)
    set page(paper:"a4",margin:25mm,numbering:"i",number-align:center+bottom)
    counter(page).update(1)

  let size=12pt
  let lead=7pt
  let single=2pt
  set text(font:latin-serif,size:size,lang:loc("en","nb","nn"),top-edge:size,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:lead,spacing:lead+size,justify:false)
  set heading(numbering:"1.1",supplement:loc([Section],[Avsnitt],[Avsnitt]))
  show heading:set text(size:size,weight:"bold")
  show heading:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show heading:set block(width:100%,above:2*lead+2*size,below:lead+size,sticky:true)
  show heading.where(level:1):set text(size:16pt)
  show heading.where(level:2):set text(size:14pt)
  show heading.where(level:3):set text(size:12pt)
  show heading.where(level:4):set text(style:"italic")
  set figure(numbering:"1",gap:6pt)
  set figure.caption(separator:[. ])
  show figure:set block(above:lead+size,below:lead+size)
  show figure.caption:set text(size:11pt)
  show figure.caption:set par(first-line-indent:0pt,leading:single,spacing:single)
  show figure.caption:set block(width:100%)
  show figure.caption:set align(left)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set figure(supplement:loc([Table],[Tabell],[Tabell]))
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:image):set figure(supplement:loc([Figure],[Figur],[Figur]))
  set table(align:left+top,inset:(x:4pt,y:4pt))
  show table:set par(first-line-indent:0pt,leading:single,spacing:single)
  set math.equation(numbering:"(1)")
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:single,spacing:single)
  let major(n,c,outlined:true)={
    pagebreak(weak:true)
    {
      show heading:set block(width:100%,above:0pt,below:lead+size,sticky:true)
      heading(level:1,numbering:none,outlined:outlined,n)
    }
    c
  }

  if not meta.is_blind and has("dedication"){major(loc([Dedication],[Dedikasjon],[Dedikasjon]),s("dedication"))}
  if not meta.is_blind and has("acknowledgements"){major(loc([Acknowledgements],[Forord],[Føreord]),s("acknowledgements"))}
  let abstracts(k,title,include-generic)=if has(k) or (include-generic and has("abstract")){
    major(title,{
      if include-generic and has("abstract"){s("abstract")}
      if has(k) and (not include-generic or not has("abstract") or s(k)!=s("abstract")){
        if include-generic and has("abstract"){parbreak()}
        s(k)
      }
    })
  }
  if locale=="en"{
    abstracts("abstract-en",[Abstract],true)
    abstracts("abstract-no",[Sammendrag],false)
  }else{
    abstracts("abstract-no",loc([Sammendrag],[Sammendrag],[Samandrag]),true)
    abstracts("abstract-en",[Abstract],false)
  }
  if has("abbreviations"){major(loc([Abbreviations],[Forkortelser],[Forkortingar]),s("abbreviations"))}
  if has("body") or has("appendix"){
    major(loc([Table of contents],[Innholdsfortegnelse],[Innhaldsliste]),{
      set par(first-line-indent:0pt,leading:single,spacing:single)
      show outline.entry:e=>block(above:if e.level==1{8pt}else{0pt},below:0pt,sticky:e.level==1,e)
      outline(title:none,depth:4,indent:12pt)
    },outlined:false)
    for (kind,n) in ((table,loc([List of tables],[Tabelliste],[Tabelliste])),(image,loc([List of figures],[Figurliste],[Figurliste]))) {
      context {
        let target=figure.where(kind:kind,outlined:true)
        if query(target).len()>0{
          major(n,{
            set par(first-line-indent:0pt,leading:single,spacing:single)
            outline(title:none,target:target)
          })
        }
      }
    }
  }

    pagebreak(weak:true)
    set page(numbering:"1",number-align:center+bottom)
    counter(page).update(1)
    if has("body"){s("body")}

  if has("bibliography") or has("bib_manual"){
    major(loc([References],[Referanser],[Referansar]),{
      set par(first-line-indent:0pt,leading:single,spacing:lead)
      if has("bibliography"){render-bib(s("bibliography"),hanging-indent:.5in,leading:single,entry-spacing:lead)}
      else if has("bib_manual"){s("bib_manual")}
    })
  }
  if has("appendix"){
    pagebreak(weak:true)
    counter(heading).update(0)
    {
      let a=loc([Appendix],[Vedlegg],[Vedlegg])
      set heading(numbering:"A",supplement:a)
      show heading.where(level:1):set heading(numbering:"A",supplement:a)
      show heading.where(level:1):it=>{
        let body=it.body
        let parts=seq(body)
        if parts.len()>=4 and parts.at(0).func()==text and parts.at(1).func()==text {
          if parts.at(0).text in ("Appendix","Vedlegg") and parts.at(1).text==":" and parts.at(2)==[ ] {
            body=parts.slice(3).join()
          }
        }
        block(width:100%,above:0pt,below:lead,sticky:true,[#a #context counter(heading).display("A"): #body])
      }
      show heading.where(level:2):set heading(numbering:"A.1")
      if not app.any(is-top){heading(level:1,loc([Supplementary material],[Tilleggsmateriale],[Tilleggsmateriale]))}
      for node in app{if is-top(node){pagebreak(weak:true)};node}
    }
  }

  }
}
