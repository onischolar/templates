#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind {slots + ("ai_statement": slots.at("ai_statement-blind", default: none))} else {slots}
  let s(k)=slots.at(k,default:none)
  let has(k)=s(k) not in (none,"",[],[ ],())
  let get(k,d:"")=meta.at(k,default:d)
  let local=get("language",d:"en")=="no"
  let tr(a,b)=if local{b}else{a}
  let names=if meta.is_blind{()}else{meta.authors.map(a=>a.name)}
  let title=meta.at("title",default:"")
  let work=("body","abstract","abstract-en","abstract-no","acknowledgements","ai_statement","abbreviations","original_publications","bibliography","bib_manual","appendix","errata","original-articles").any(has)
  let cover_only=get("output_part",d:"manuscript")=="title-page"
  let seq(c)=if c.has("children"){c.children.map(seq).flatten()}else{(c,)}
  let is-top(c)=c.func()==heading and {let l=c.fields().at("level",default:auto);if l==auto{c.fields().at("depth",default:1)==1}else{l==1}}
  let body=if has("body"){seq(s("body"))}else{()}
  let app=if has("appendix"){seq(s("appendix"))}else{()}
  set document(title:if title in (none,"",[]){[Thesis]}else{title},author:names)
  show: oni-academic-defaults
  let cambria=("Cambria",)+latin-serif
  let arial=("Arial",)+latin-sans
  let tahoma=("Tahoma",)+latin-sans
  {
    set page(width:if cover_only{210mm}else{170mm},height:if cover_only{297mm}else{240mm},margin:if cover_only{(top:25.4mm,bottom:12.7mm,left:31.7mm,right:28mm)}else{(top:20mm,bottom:20mm,left:23mm,right:20mm)},numbering:none)
    set text(font:tahoma,size:12pt,lang:tr("en","nb"),top-edge:12pt,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
    align(center,{
      block(width:100%,{
        set text(size:18pt,top-edge:18pt,bottom-edge:0pt)
        title
      })
      let translated=if local{get("title_en")}else{get("title_no")}
      if translated!="" {v(16mm);text(size:12pt,translated)}
      v(18mm)
      tr([Philosophiae Doctor (PhD) Thesis],[Philosophiae doctor (ph.d.) avhandling])
      if names.len()>0 {v(5mm);names.join(linebreak())}
      v(15mm)
      tr([Norwegian University of Life Sciences],[Norges miljø- og biovitenskapelige universitet])
      if get("faculty")!="" {linebreak();get("faculty")}
      if get("department")!="" {linebreak();get("department")}
      if get("year")!="" {v(8mm);[Ås, #get("year")]}
      if has("cover-logo"){
        v(1fr)
        {
          show figure:set figure(numbering:none,outlined:false)
          show figure:it=>it.body
          block(width:35mm,align(center,s("cover-logo")))
        }
      }
      if not cover_only and not meta.is_blind and get("thesis_number")!=""{
        v(1fr)
        text(size:9pt,[#tr([Thesis number],[Avhandlingsnummer]) #get("thesis_number")])
        linebreak()
        text(size:9pt,[ISSN 1894-6402])
        if get("isbn")!=""{linebreak();text(size:9pt,[ISBN #get("isbn")])}
      }
    })
    if cover_only and not meta.is_blind and (get("thesis_number")!="" or get("isbn")!="") {
      pagebreak(weak:true)
      align(center,{
        text(size:9pt,[#tr([Thesis number],[Avhandlingsnummer]) #get("thesis_number")])
        linebreak()
        text(size:9pt,[ISSN 1894-6402])
        if get("isbn")!=""{linebreak();text(size:9pt,[ISBN #get("isbn")])}
      })
    }
  }
  if not cover_only and work {
    pagebreak(weak:true)
    set page(width:170mm,height:240mm,margin:(top:20mm,bottom:20mm,left:23mm,right:20mm),numbering:"i",footer:context align(center,text(font:cambria,size:9pt,counter(page).display("i"))),footer-descent:10pt)
    counter(page).update(2)
    set text(font:cambria,size:10pt,lang:tr("en","nb"),top-edge:10pt,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:3pt,spacing:6pt,justify:false)
    set heading(numbering:"1.1",supplement:tr([Section],[Avsnitt]))
    show heading:set text(font:arial,size:10.5pt,weight:"bold")
    show heading:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
    show heading:set block(width:100%,above:22pt,below:4pt,sticky:true)
    show heading.where(level:1):set text(size:18pt)
    show heading.where(level:1):set block(above:0pt,below:36pt)
    show heading.where(level:2):set text(size:12pt)
    show heading.where(level:3):set text(size:11pt)
    show heading.where(level:5):set text(weight:"regular")
    show heading.where(level:6):set text(weight:"regular",style:"italic")
    let major(n,c,num:none,outlined:true)={
      pagebreak(weak:true)
      heading(level:1,numbering:num,outlined:outlined,n)
      c
    }
    if not meta.is_blind and (get("supervisor")!="" or get("reviewers")!=""){
      major(tr([Supervisors and Evaluation Committee],[Veiledere og bedømmelseskomité]),{
        if get("supervisor")!=""{strong(tr([Supervisors],[Veiledere]));linebreak();get("supervisor")}
        if get("reviewers")!=""{parbreak();strong(tr([Evaluation committee],[Bedømmelseskomité]));linebreak();get("reviewers")}
      })
    }
    if not meta.is_blind and has("acknowledgements"){major(tr([Acknowledgements],[Takk]),s("acknowledgements"))}
    if has("ai_statement"){major(tr([Declaration on use of Artificial Intelligence (AI)],[Erklæring om bruk av kunstig intelligens (KI)]),s("ai_statement"))}
    major(tr([Table of Contents],[Innholdsfortegnelse]),{
      set par(first-line-indent:0pt,leading:2pt,spacing:3pt)
      show outline.entry:e=>block(above:if e.level==1{7pt}else{0pt},below:0pt,sticky:e.level==1,e)
      outline(title:none,depth:3,indent:10pt)
    },outlined:false)
    pagebreak(weak:true)
    set page(numbering:"1",footer:context align(center,text(font:cambria,size:9pt,counter(page).display("1"))))
    counter(page).update(1)
    counter(heading).update(0)
    if has("abbreviations"){major(tr([Abbreviations and definitions],[Forkortelser og definisjoner]),s("abbreviations"),num:"1")}
    if has("original_publications"){major(tr([List of papers],[Artikkelliste]),s("original_publications"),num:"1")}
    let abstracts(k,title,include-generic)=if has(k) or (include-generic and has("abstract")){
      major(title,{
        if include-generic and has("abstract"){s("abstract")}
        if has(k) and (not include-generic or not has("abstract") or s(k)!=s("abstract")){
          if include-generic and has("abstract"){parbreak()}
          s(k)
        }
      },num:"1")
    }
    abstracts("abstract-en",[Abstract],not local)
    abstracts("abstract-no",[Norsk sammendrag],local)
    set figure(numbering:"1",gap:6pt)
    set figure.caption(separator:[. ])
    show figure:set block(above:13pt,below:13pt)
    show figure.caption:set text(size:10pt,style:"italic")
    show figure.caption:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
    show figure.caption:set block(width:100%)
    show figure.caption:set align(left)
    show figure.where(kind:table):set figure.caption(position:top)
    show figure.where(kind:table):set figure(supplement:tr([Table],[Tabell]))
    show figure.where(kind:image):set figure.caption(position:bottom)
    show figure.where(kind:image):set figure(supplement:tr([Figure],[Figur]))
    set table(inset:(x:3pt,y:3pt),align:left+top)
    show table:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
    show footnote.entry:set text(size:9.5pt)
    show footnote.entry:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
    set math.equation(numbering:"(1)")
    counter(figure.where(kind:image)).update(0)
    for node in body{if is-top(node){pagebreak(weak:true)};node}
    if has("bibliography") or has("bib_manual"){
      major(tr([References],[Referanser]),{
        set par(first-line-indent:0pt,leading:2pt,spacing:6pt)
        if has("bibliography"){render-bib(s("bibliography"),hanging-indent:7mm,leading:2pt,entry-spacing:6pt)}
        else if has("bib_manual"){s("bib_manual")}
      },num:"1")
    }
    if has("original-articles"){major(tr([Articles/Papers],[Artikler]),s("original-articles"),num:"1")}
    if has("appendix"){
      pagebreak(weak:true)
      counter(heading).update(0)
      {
        let a=tr([Appendix],[Vedlegg])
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
          block(width:100%,above:0pt,below:18pt,sticky:true,[#a #context counter(heading).display("A"): #body])
        }
        show heading.where(level:2):set heading(numbering:"A.1")
        if not app.any(is-top){heading(level:1,tr([Supplementary material],[Tilleggsmateriale]))}
        for node in app{if is-top(node){pagebreak(weak:true)};node}
      }
    }
    if has("errata"){major([Errata],s("errata"))}
  }
}
