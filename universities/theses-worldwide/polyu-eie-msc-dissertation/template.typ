#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let has(k)=s(k) not in (none,[])
  let names=if meta.is_blind{()}else{meta.authors.map(a=>a.name)}
  let who=names.join(", ")
  let university=[The Hong Kong Polytechnic University]
  let department=[Department of Electrical and Electronic Engineering]
  let programme=if g("degree_name")==""{[Electronic and Information Engineering]}else{g("degree_name")}
  let pitch=if g("double_spacing")==true{15.6pt}else{8.7pt}
  let pb()=pagebreak(weak:true)
  set document(title:meta.title,author:names)
  set text(font:(..latin-serif,..zh-serif),size:12pt,top-edge:1em,bottom-edge:0pt,lang:"en")
  set par(leading:pitch,spacing:pitch,justify:true)
  let paper=(paper:"a4",margin:25mm)
  let plain(c)=page(..paper,header:none,footer:none,numbering:none,{
    set par(leading:pitch,spacing:pitch,justify:false)
    c
  })
  let centered(c)=align(center,c)
  plain(centered({
    v(.55fr)
    block(text(upper(meta.title),size:16pt,weight:"bold"))
    if who not in (none, ""){v(.25fr);block(upper(who))}
    v(.18fr);block([MSc in #programme])
    v(.18fr);block(university)
    v(.65fr)
    if g("award_year")!=""{block(g("award_year"))}
    if g("submission_stage")!="final"{v(20pt);block([Initial Submission for Examination Purpose])}
    v(.2fr)
  }))
  plain(centered({
    v(.4fr);block(university);v(.18fr);block(department);v(.2fr)
    block(text(meta.title,size:16pt,weight:"bold"))
    if who not in (none, ""){v(.2fr);block(who)}
    v(.5fr)
    block([A dissertation submitted in partial fulfillment of the requirements \
      for the MSc in #programme])
    if g("initial_date")!=""{v(.38fr);block(g("initial_date"))}
    v(.4fr)
  }))
  if not meta.is_blind {
    if g("declaration_pdf")!=""{oni-embed-pdf-pages(g("declaration_pdf"),pages:(1,))}
    else{plain({
      v(25mm);centered(text([CERTIFICATE OF ORIGINALITY],weight:"bold"));v(15mm)
      if has("declaration"){s("declaration")}
      else{
        [I hereby declare that this dissertation is my own work and that, to the best of my knowledge and belief, it reproduces no material previously published or written, nor material that has been accepted for the award of any other degree or diploma, except where due acknowledgement has been made in the text.]
        v(30mm);align(right,block(width:76mm,{
          line(length:100%,stroke:.45pt)
          align(right,[(Signed)])
          v(15mm);line(length:100%,stroke:.45pt)
          align(right,if who in (none, ""){[(Name of student)]}else{who})
        }))
      }
    })}
    if has("dedication"){plain(align(center+horizon,s("dedication")))}
  }
  set heading(numbering:"1.1")
  show heading:set text(weight:"bold")
  show heading:set par(leading:pitch,spacing:pitch,first-line-indent:0pt,justify:false)
  let anchored(t,b,listed:true)={
    pb();centered(heading(t,numbering:none,outlined:listed));b
  }
  {
    set page(..paper,numbering:"i",number-align:center+bottom)
    counter(page).update(1)
    if has("abstract"){anchored([Abstract],s("abstract"))}
    if not meta.is_blind and has("publications"){anchored([Publications Arising from the Dissertation],s("publications"))}
    if not meta.is_blind and has("acknowledgements"){anchored([Acknowledgements],s("acknowledgements"))}
    context if query(heading.where(depth:1)).any(h=>h.numbering!=none){anchored([Table of Contents],outline(title:none,depth:4),listed:false)}
    context if g("list_figures")==true and query(figure.where(kind:image)).any(f=>f.outlined){anchored([List of Figures],outline(title:none,target:figure.where(kind:image)),listed:false)}
    context if g("list_tables")==true and query(figure.where(kind:table)).any(f=>f.outlined){anchored([List of Tables],outline(title:none,target:figure.where(kind:table)),listed:false)}
    if has("abbreviations"){anchored([List of Abbreviations],s("abbreviations"))}
  }
  pb()
  set page(..paper,numbering:"1",number-align:center+bottom)
  counter(page).update(1)
  {
    set par(first-line-indent:18pt)
    show figure.caption:set par(first-line-indent:0pt)
    show table.cell:set par(first-line-indent:0pt)
    show footnote.entry:set par(first-line-indent:0pt)
    show heading.where(level:1): h=>context{
      pb()
      let ns=counter(heading).at(h.location())
      centered(block(below:18pt,sticky:true,text([Chapter #numbering("1",ns.first()) \
        #h.body],size:14pt,weight:"bold")))
    }
    s("body")
  }
  if has("conclusion"){let section-content=s("conclusion")
    let section-nodes=if section-content.has("children"){section-content.children}else{(section-content,)}
    let section-titled=section-nodes.any(it=>it.func()==heading and (it.fields().at("level",default:auto)==1 or (it.fields().at("level",default:auto)==auto and it.fields().at("depth",default:1)==1)))
    if section-titled {
      pb();
      for it in section-nodes {
        if it.func()==heading and it.depth==1{{set heading(numbering:none,outlined:true);show heading:set align(center);it}}else{it}
      }
    } else { anchored([Conclusions],s("conclusion")) }}
  if has("recommendations"){anchored([Suggestions for Future Research],s("recommendations"))}
  if slots.at("bibliography",default:none) not in (none,[],[ ]){
    anchored([References],render-bib(s("bibliography"),size:12pt,leading:pitch,entry-spacing:pitch))
  }
  if has("appendix"){
    counter(heading).update(0)
    set heading(numbering:"A.1", supplement: [Appendix])
    anchored([Appendices],s("appendix"))
  }
}
